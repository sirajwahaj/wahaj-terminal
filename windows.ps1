$env:PSModulePath = "$PSHOME\Modules;$env:PSModulePath"
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$base = Join-Path $env:WAHAJ_HOME '.local\wahaj-terminal'
function Get-Archive($url, $hash, $name) {
    $file = Join-Path $base $name
    if (!(Test-Path $file) -or (Get-FileHash $file).Hash -ne $hash) {
        curl.exe -fsSL --retry 3 $url -o $file
        if ($LASTEXITCODE -or (Get-FileHash $file).Hash -ne $hash) { throw "Download or checksum failed: $name" }
    }
    return $file
}
$zsh = Get-Archive 'https://repo.msys2.org/msys/x86_64/zsh-5.9-3-x86_64.pkg.tar.zst' '3A63911347216D0A6FA46FD7749AE991D8A4FE2E682CF41FDFA30C6DF0B96EE0' 'zsh.tar.zst'
if (!(Test-Path "$base\runtime\usr\bin\zsh.exe")) {
    New-Item -ItemType Directory -Force "$base\runtime" | Out-Null
    & "$env:SystemRoot\System32\tar.exe" -xf $zsh -C "$base\runtime" usr/bin usr/lib usr/share/zsh
    if ($LASTEXITCODE) { throw 'Windows tar needs Zstandard support. Update Windows and retry.' }
}
$zip = Get-Archive 'https://github.com/ryanoasis/nerd-fonts/releases/download/v3.3.0/EnvyCodeR.zip' '1404D84593F2B9FAD926443C4C57F8262E60D7C77F63FA38F950B39A51BC16F7' 'font.zip'
Expand-Archive -LiteralPath $zip -DestinationPath "$base\font" -Force
if ($env:WAHAJ_SKIP_FONT -eq '1') { return }
$fonts = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
$key = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
New-Item -ItemType Directory -Force $fonts | Out-Null
if (!(Test-Path $key)) { New-Item $key | Out-Null }
foreach ($style in 'Regular','Bold','Italic') {
    $name = "EnvyCodeRNerdFontMono-$style.ttf"
    if (!(Test-Path "$fonts\$name")) { Copy-Item "$base\font\$name" $fonts }
    New-ItemProperty $key -Name "EnvyCodeR Nerd Font Mono $style (TrueType)" -Value "$fonts\$name" -PropertyType String -Force | Out-Null
}
