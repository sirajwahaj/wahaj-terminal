& {
  $ErrorActionPreference = 'Stop'
  $roots = @("$env:ProgramFiles\Git", "$env:LOCALAPPDATA\Programs\Git")
  function Find-Bash {
    $git = Get-Command git.exe -ErrorAction SilentlyContinue
    if ($git) { Join-Path (Split-Path (Split-Path $git.Source)) 'bin\bash.exe' | Where-Object { Test-Path $_ } }
    foreach ($root in $roots) { if (Test-Path "$root\bin\bash.exe") { "$root\bin\bash.exe" } }
  }
  $bash = Find-Bash | Select-Object -First 1
  if (!$bash) {
    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
    $bash = Find-Bash | Select-Object -First 1
    if (!$bash) { throw 'Install Git for Windows and retry.' }
  }
  & $bash --noprofile --norc -c 'export PATH=/mingw64/bin:/usr/bin:$PATH; set -eo pipefail; curl -fsSL https://raw.githubusercontent.com/sirajwahaj/wahaj-terminal/main/install.sh | bash'
  if ($LASTEXITCODE) { throw 'Terminal setup failed.' }
}
