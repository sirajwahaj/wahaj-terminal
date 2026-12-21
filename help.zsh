# Keep help local and fast: no pager, network requests or external commands.
function terminal-help {
  emulate -L zsh
  local topic=${1:-all}
  case $topic in
    all|copy|keys|git|tools) ;;
    *) print -r -- 'Usage: help [copy|keys|git|tools]'; return 2 ;;
  esac
  print -r -- 'WAHAJ TERMINAL   ·   help copy   /   help keys   /   help git   /   help tools'
  if [[ $topic == (all|copy) ]]; then
    print -r -- '
COPY   ·   Try: echo hello
  Ctrl+C      Copy the Zsh selection, input line or last command if empty.
              Example: type echo hello without pressing Enter, then Ctrl+C.
  Alt+C       Copy the last command without running it again.
              Example: after echo hello, Alt+C copies echo hello.
  Alt+O       Copy the last captured output, including errors.
              Example: after echo hello, Alt+O copies hello.
  Alt+B       Copy the last command and its output together.
              Example: after echo hello, Alt+B copies echo hello and hello.
  Alt+P       Copy the full path of the current directory.
              Example: run cd ~ then Alt+P to copy your home path.
  Alt+E       Put the last command back on the input line for editing.
              Example: after echo hello, press Alt+E and replace hello.
  Tip: Esc then a letter also works for Alt. For scrollback, use terminal copy.'
  fi
  if [[ $topic == (all|keys) ]]; then
    print -r -- '
EDITING
  Ctrl+C      Interrupt a running program instead of copying.
              Example: run sleep 30 and press Ctrl+C to stop it.
  Ctrl+G      Cancel the current input without executing it.
              Example: type echo test and press Ctrl+G to discard it.
  Ctrl+Space  Accept the gray suggestion from your history.
              Example: after echo hello, type echo h and press Ctrl+Space.
  Up / Down   Search history for commands starting with your input.
              Example: type git and press Up to recall a Git command.
  Ctrl+R      Search backward through command history.
              Example: press Ctrl+R and type status to find git status.
  Tab         Complete a command or path, or show matching choices.
              Example: type cd ~/.oh-my-z and press Tab.'
  fi
  if [[ $topic == (all|git) ]]; then
    print -r -- '
GIT & DIRECTORIES
  gstat       Show branch and changed files.       Example: gstat
  glog        Show the latest 20 commits.          Example: glog
  rootdir     Jump to the root of this repo.      Example: cd src; rootdir
  mkcd        Create and enter a new directory.   Example: mkcd "my project"'
  fi
  if [[ $topic == (all|tools) ]]; then
    print -r -- '
TOOLS & PRIVACY
  capture-off     Clear and pause capture.        Example: capture-off
  capture-on      Resume capture.                 Example: capture-on
  capture-status  Check capture state.            Example: capture-status
  p10k configure  Customize the prompt.           Example: p10k configure
  Tip: start a command with a space to skip capture, e.g. " echo private".'
  fi
}
function help { terminal-help "$@" }
