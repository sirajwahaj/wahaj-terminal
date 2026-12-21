# Run from the repo in Git Bash: zsh ./test-msys.zsh
emulate -L zsh
setopt errexit
zmodload zsh/zpty
zmodload zsh/datetime
export TERM=xterm
export ZDOTDIR=$(mktemp -d)
export TEST_ROOT=$ZDOTDIR
export TEST_SRC=$PWD
trap 'zpty -d wt 2>/dev/null || true' EXIT
cat > "$ZDOTDIR/.zshrc" <<'EOF'
HISTFILE=$TEST_ROOT/history
[[ -z $WT_FULL ]] || source "$HOME/.zshrc"
bindkey -e
function _test_prompt { PS1='READY> '; RPS1='' }
precmd_functions+=(_test_prompt)
[[ -n $WT_FULL ]] || source "$TEST_SRC/clipboard.zsh"
_wt_clip() { command cat > "$TEST_ROOT/clip"; }
EOF
cp "$HOME/.zshenv" "$ZDOTDIR/.zshenv"

float start=$EPOCHREALTIME
if [[ -n $WT_FULL ]]; then
  zpty wt /usr/bin/bash --login -i
else
  zpty wt zsh -i
fi
function expect_text {
  print -r -- "Expect: $1"
  local data
  zpty -r wt data "*$1*" || exit 1
  if [[ $data == *("not found:"|"no such file or directory"|"failed to initialize"|"parse error"|"not enough arguments")* ]]; then
    print -u2 "Unexpected terminal error before $1"
    exit 1
  fi
}
function check_clip {
  zpty -w -n wt "$1"
  expect_text Copied

  [[ $(<"$TEST_ROOT/clip") == "$2" ]] || { cat "$TEST_ROOT/clip"; exit 1; }
}
expect_text '2004h'
if [[ -n $WT_FULL ]]; then
  printf "Login to first prompt: %.3f s\n" $(( EPOCHREALTIME - start ))
  zpty -w wt 'help'
  expect_text 'Example: after echo hello'
  expect_text 'Example: mkcd'
  expect_text '2004h'
  zpty -w wt 'help keys'
  expect_text 'Ctrl+Space'
  expect_text '2004h'
fi
zpty -w wt 'echo hello'
expect_text '2004h'
sleep 0.6
check_clip $'\ep' "$PWD"
check_clip $'\ec' 'echo hello'
check_clip $'\eo' hello
check_clip $'\eb' $'echo hello\nhello'
check_clip $'\003' 'echo hello'
check_clip $'\ee\003' 'echo hello'
zpty -w -n wt $'\025'
if [[ -n $WT_FULL ]]; then
  check_clip $'echo h\000\003' 'echo hello'
  zpty -w -n wt $'\025'
  check_clip $'echo h\e[A\003' 'echo hello'
  zpty -w -n wt $'\025'
  check_clip $'cd ~/.oh-my-z\t\003' 'cd ~/.oh-my-zsh/'
  zpty -w -n wt $'\025'
fi
check_clip $'unfinished\003' unfinished
zpty -w -n wt $'\025'
zpty -w wt 'sleep 60'
sleep 2
zpty -w -n wt $'\003'
expect_text '2004h'
zpty -w wt 'exit'
print 'PASS: MSYS clipboard shortcuts and interrupt'
