# Run from the repo in Git Bash: zsh ./test-msys.zsh
emulate -L zsh
setopt errexit
zmodload zsh/zpty
export TERM=xterm
export ZDOTDIR=$(mktemp -d)
export TEST_ROOT=$ZDOTDIR
export TEST_SRC=$PWD
trap 'zpty -d wt 2>/dev/null || true' EXIT
cat > "$ZDOTDIR/.zshrc" <<'EOF'
[[ -z $WT_FULL ]] || source "$HOME/.zshrc"
bindkey -e
function _test_prompt { PS1='READY> '; RPS1='' }
precmd_functions+=(_test_prompt)
[[ -n $WT_FULL ]] || source "$TEST_SRC/clipboard.zsh"
_wt_clip() { command cat > "$TEST_ROOT/clip"; }
EOF
cp "$HOME/.zshenv" "$ZDOTDIR/.zshenv"

zpty wt zsh -i
function expect_text {
  print -r -- "Expect: $1"
  local data
  zpty -r wt data "*$1*" || exit 1
}
function check_clip {
  zpty -w -n wt "$1"
  expect_text Copied

  [[ $(<"$TEST_ROOT/clip") == "$2" ]] || { cat "$TEST_ROOT/clip"; exit 1; }
}
expect_text '2004h'
sleep 1
zpty -w wt 'echo hello'
expect_text '2004h'
sleep 0.6
check_clip $'\ec' 'echo hello'
check_clip $'\eo' hello
check_clip $'\eb' $'echo hello\nhello'
check_clip $'unfinished\003' unfinished
zpty -w -n wt $'\025'
zpty -w wt 'sleep 60'
sleep 2
zpty -w -n wt $'\003'
expect_text '2004h'
zpty -w wt 'exit'
print 'PASS: MSYS clipboard shortcuts and interrupt'
