#!/usr/bin/env bash
set -euo pipefail
base="$HOME/.local/wahaj-terminal"
mkdir -p "$base"
if [[ -f "$0" && -f "$(dirname "$0")/terminal.zsh" ]]; then
  src=$(cd "$(dirname "$0")" && pwd)
else
  src=$(mktemp -d)
  git clone -q --depth 1 https://github.com/sirajwahaj/wahaj-terminal.git "$src"
fi
win=false
case "$(uname -s)" in
  MINGW*|MSYS*)
    win=true
    export WAHAJ_HOME="$(cygpath -w "$HOME")"
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$src/windows.ps1")"
    export PATH="$base/runtime/usr/bin:$PATH"
    ;;
  Linux*)
    packages=()
    for tool in zsh perl; do
      command -v "$tool" >/dev/null || packages+=("$tool")
    done
    if ! command -v clip.exe >/dev/null; then
      if [[ -n ${WAYLAND_DISPLAY:-} ]] && ! command -v wl-copy >/dev/null; then
        packages+=(wl-clipboard)
      elif [[ -n ${DISPLAY:-} ]] && ! command -v xclip >/dev/null && ! command -v xsel >/dev/null; then
        packages+=(xclip)
      fi
    fi
    if (( ${#packages[@]} )); then
      elevate=()
      if (( EUID != 0 )); then elevate=(sudo); fi
      if command -v apt-get >/dev/null; then
        "${elevate[@]}" apt-get update
        "${elevate[@]}" apt-get install -y "${packages[@]}"
      elif command -v dnf >/dev/null; then "${elevate[@]}" dnf install -y "${packages[@]}"
      elif command -v pacman >/dev/null; then "${elevate[@]}" pacman -S --needed --noconfirm "${packages[@]}"
      else echo "Install these packages first: ${packages[*]}" >&2; exit 1; fi
    fi ;;
  Darwin*) ;;
  *) echo 'Unsupported platform' >&2; exit 1 ;;
esac
zsh --version
clone() {
  if [[ ! -e "$2" ]]; then git clone -q --depth 1 "https://github.com/$1.git" "$2"; fi
  [[ -f "$2/$3" ]] || { echo "Incomplete installation: $2" >&2; exit 1; }
}
omz="$HOME/.oh-my-zsh"
clone ohmyzsh/ohmyzsh "$omz" oh-my-zsh.sh
clone romkatv/powerlevel10k "$omz/custom/themes/powerlevel10k" powerlevel10k.zsh-theme
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  clone "zsh-users/$plugin" "$omz/custom/plugins/$plugin" "$plugin.zsh"
done
cp "$src/fpath.zsh" "$src/msys.zsh" "$src/help.zsh" "$src/terminal.zsh" "$src/clipboard.zsh" "$src/capture.pl" "$base/"
backup="$base/backups/$(date +%Y%m%d-%H%M%S)-$$"
append_once() {
  local file=$1 block=$2
  if [[ -f "$file" ]] && grep -Fqx "# wahaj-terminal: $block" "$file"; then cat >/dev/null; return; fi
  mkdir -p "$backup"
  if [[ -f "$file" ]]; then cp -p "$file" "$backup/"; fi
  { printf '\n# wahaj-terminal: %s\n' "$block"; cat; } >> "$file"
}
if $win; then
  # Migrate only the exact recursive lookup shipped with the first release.
  old_lookup='  fpath=("$HOME"/.local/wahaj-terminal/runtime/usr/share/zsh/functions/**/*(/N) /usr/local/share/zsh/site-functions /usr/share/zsh/site-functions)'
  if grep -Fqx '# wahaj-terminal: runtime' "$HOME/.zshenv" 2>/dev/null &&
     grep -Fqx "$old_lookup" "$HOME/.zshenv"; then
    mkdir -p "$backup"
    cp -p "$HOME/.zshenv" "$backup/"
    awk -v old="$old_lookup" '$0 == old { print "  source \"$HOME/.local/wahaj-terminal/fpath.zsh\""; next } { print }' "$backup/.zshenv" > "$HOME/.zshenv"
  fi
  append_once "$HOME/.zshenv" runtime <<'EOF'
if [[ -n $MSYSTEM && $ZSH_VERSION == 5.9 ]]; then
  module_path=("$HOME/.local/wahaj-terminal/runtime/usr/lib/zsh/5.9" $module_path)
  source "$HOME/.local/wahaj-terminal/fpath.zsh"
fi
EOF
  if [[ ! -f "$HOME/.minttyrc" ]] || ! grep -q '^Font=' "$HOME/.minttyrc"; then
    append_once "$HOME/.minttyrc" palette <<'EOF'
Font=EnvyCodeR Nerd Font Mono
FontHeight=12
BackgroundColour=26,27,38
ForegroundColour=192,202,245
CursorColour=125,207,255
ScrollbackLines=10000
Term=xterm-256color
Charset=UTF-8
BellType=0
EOF
  fi
fi
append_once "$HOME/.zshrc" prompt <<'EOF'
[[ -r ~/.local/wahaj-terminal/terminal.zsh ]] && source ~/.local/wahaj-terminal/terminal.zsh
EOF
XDG_CACHE_HOME="$base/smoke-cache" zsh -ic '(( $+functions[help] && $+functions[omz] && $+functions[p10k] && $+functions[_zsh_highlight] && $+functions[_zsh_autosuggest_start] )) || exit 1'
if $win; then
  append_once "$HOME/.bashrc" launch <<'EOF'
export PATH="$HOME/.local/wahaj-terminal/runtime/usr/bin:$PATH"
if [[ $- == *i* && -z $BASH_EXECUTION_STRING && -n $MSYSTEM && -t 0 && -t 1 && -x "$HOME/.local/wahaj-terminal/runtime/usr/bin/zsh.exe" ]]; then
  exec "$HOME/.local/wahaj-terminal/runtime/usr/bin/zsh"
fi
EOF
  profile="$HOME/.bash_profile"
  for candidate in .bash_profile .bash_login .profile; do
    if [[ -f "$HOME/$candidate" ]]; then profile="$HOME/$candidate"; break; fi
  done
  if ! grep -Eq '^[^#]*[.]bashrc' "$profile" 2>/dev/null; then
    append_once "$profile" login <<'EOF'
[[ -f ~/.bashrc ]] && source ~/.bashrc
EOF
  fi
fi
[[ ! -d "$backup" ]] || echo "Original files: $backup"
echo 'Ready. Open Git Bash on Windows or run zsh on Unix. Type help for shortcuts and examples.'
