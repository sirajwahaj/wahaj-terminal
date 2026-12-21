# Record only the latest ordinary foreground command, never replay it.
[[ -o interactive && -o zle ]] || return 0
autoload -Uz add-zsh-hook
# Leave the interrupt signal enabled for programs, not the line editor.
zmodload zsh/zselect
zmodload -F zsh/files b:zf_rm b:zf_rmdir
typeset -g _wt_dir='' _wt_line='' _wt_output=''
typeset -gi _wt_seq=0
typeset -g WAHAJ_CAPTURE=${WAHAJ_CAPTURE:-on}

_wt_finish() {
  emulate -L zsh
  (( ${+_wt_stdout} )) || return 0
  exec 1>&$_wt_stdout 2>&$_wt_stderr
  exec {_wt_stdout}>&- {_wt_stderr}>&-
  unset _wt_stdout _wt_stderr
  # Let the relay drain before the prompt. Bound the wait for inherited pipes.
  local -i tries=0
  while [[ ! -f $_wt_output ]] && (( tries++ < 25 )); do
    zselect -t 1 || :
  done
  return 0
}

_wt_discard() {
  [[ -n $_wt_dir ]] || return 0
  local -a files=("$_wt_dir"/*(N))
  (( ! $#files )) || zf_rm -f -- "$files[@]"
}

_wt_clear() {
  _wt_finish
  if [[ -n $_wt_dir && -d $_wt_dir ]]; then
    _wt_discard
    zf_rmdir -- "$_wt_dir" 2>/dev/null
  fi
  _wt_dir='' _wt_line='' _wt_output=''
}

_wt_begin() {
  emulate -L zsh
  _wt_finish
  _wt_line='' _wt_output=''
  _wt_discard
  [[ $1 != ' '* && $WAHAJ_CAPTURE == on ]] || return 0
  _wt_line=$1
  local -a words
  words=(${(z)2})
  local cmd=${words[1]:t}
  # Preserve real terminals for editors, pagers, REPLs and job control.
  case $cmd in
    python*|node) [[ $#words -gt 1 && $1 != *" -i"* ]] || return 0 ;;
    git) [[ $1 != *" add -p"* && $1 != *" rebase -i"* && $1 != *" commit"* ]] || return 0 ;;
    vim|vi|nvim|nano|emacs|less|more|man|ssh|mosh|sudo|su|tmux|screen|top|htop|fzf|watch|zsh|bash|sh|fish|pwsh|powershell*|ipython|irb|mysql|psql|docker|kubectl|winpty|fg|bg|exec|exit|logout|reset|clear|stty|read|capture-*|source|.|reload|p10k|omz) return 0 ;;
  esac
  [[ $1 != *'&' && $1 != *'<<'* && -t 1 && -t 2 ]] || return 0
  (( $+commands[perl] )) && [[ -r $HOME/.local/wahaj-terminal/capture.pl ]] || return 0
  [[ -n $_wt_dir ]] || _wt_dir=$(command mktemp -d "${TMPDIR:-/tmp}/wahaj.XXXXXXXX") || return 0
  _wt_output=$_wt_dir/$(( ++_wt_seq ))
  typeset -g _wt_stdout _wt_stderr
  exec {_wt_stdout}>&1 {_wt_stderr}>&2
  exec > >(command perl "$HOME/.local/wahaj-terminal/capture.pl" "$_wt_output") 2>&1
}

_wt_clip() {
  if [[ -n $MSYSTEM && -e /dev/clipboard ]]; then
    command cat > /dev/clipboard
  elif [[ -n $WAYLAND_DISPLAY ]] && (( $+commands[wl-copy] )); then
    command wl-copy
  elif [[ -n $DISPLAY ]] && (( $+commands[xclip] )); then
    command xclip -selection clipboard -in
  elif [[ -n $DISPLAY ]] && (( $+commands[xsel] )); then
    command xsel --clipboard --input
  elif (( $+commands[pbcopy] )); then
    command pbcopy
  elif (( $+commands[clip.exe] )); then
    command iconv -f UTF-8 -t UTF-16LE | command clip.exe
  else
    return 1
  fi
}

_wt_copy() {
  emulate -L zsh
  local text label
  case $WIDGET in
    wt-copy-line)
      if (( REGION_ACTIVE )); then
        local a=$MARK b=$CURSOR
        (( a > b )) && { a=$CURSOR; b=$MARK; }
        text=${BUFFER[a+1,b]} label=selection
      elif [[ -n $BUFFER ]]; then
        text=$BUFFER label=line
      else
        text=$_wt_line label=command
      fi ;;
    wt-copy-command) text=$_wt_line label=command ;;
    wt-copy-path) text=$PWD label=directory ;;
    wt-copy-output|wt-copy-both)
      if [[ ! -f $_wt_output ]]; then
        zle -M 'No completed output available. Check capture-status.'
        return 0
      fi
      text=$(command perl -0777 -pe 's/\e\][^\a\e]*(?:\a|\e\\)//g; s/\e\[[0-?]*[ -\/]*[@-~]//g; s/\r//g' "$_wt_output"; print -rn -- .)
      text=${text%.}
      label=output
      if [[ $WIDGET == wt-copy-both ]]; then
        text="$_wt_line"$'\n'"$text"
        label='command + output'
      fi ;;
  esac
  if [[ -z $text ]]; then
    zle -M 'Nothing to copy'
  elif print -rn -- "$text" | _wt_clip; then
    zle -M "Copied $label"
  else
    zle -M 'Clipboard unavailable. Install wl-clipboard (Wayland) or xclip (X11).'
  fi
}

function capture-off { WAHAJ_CAPTURE=off; _wt_clear; }
function capture-on { WAHAJ_CAPTURE=on; }
function capture-status { print -r -- "Capture: $WAHAJ_CAPTURE; requires Perl. Prefix a private command with a space to skip it." }
function _wt_edit { [[ -n $_wt_line ]] && { BUFFER=$_wt_line; CURSOR=$#BUFFER; } }
for _wt_key in line command path output both; do zle -N wt-copy-$_wt_key _wt_copy; done
unset _wt_key
zle -N wt-edit _wt_edit
for _wt_map in emacs viins; do
  bindkey -M $_wt_map '^C' wt-copy-line
  bindkey -M $_wt_map '^[c' wt-copy-command
  bindkey -M $_wt_map '^[o' wt-copy-output
  bindkey -M $_wt_map '^[b' wt-copy-both
  bindkey -M $_wt_map '^[p' wt-copy-path
  bindkey -M $_wt_map '^[e' wt-edit
  bindkey -M $_wt_map '^G' send-break
done
unset _wt_map
add-zsh-hook preexec _wt_begin
add-zsh-hook precmd _wt_finish
precmd_functions=(_wt_finish ${precmd_functions:#_wt_finish})
add-zsh-hook zshexit _wt_clear

_wt_edit_mode() { [[ -t 0 ]] || return 0; command stty intr undef < /dev/tty 2>/dev/null; }
_wt_run_mode() { [[ -t 0 ]] || return 0; command stty intr '^C' < /dev/tty 2>/dev/null; }
add-zsh-hook precmd _wt_edit_mode
add-zsh-hook preexec _wt_run_mode
preexec_functions=(_wt_run_mode ${preexec_functions:#_wt_run_mode})
add-zsh-hook zshexit _wt_run_mode
