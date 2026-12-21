# Use an existing Oh My Zsh session without initializing it twice.
export ZSH="$HOME/.oh-my-zsh"
typeset -g POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
if (( ! $+functions[omz] )); then
  ZSH_THEME=powerlevel10k/powerlevel10k
  plugins=(git z zsh-autosuggestions zsh-syntax-highlighting)
  source "$ZSH/oh-my-zsh.sh"
fi
(( $+functions[p10k] )) || source "$ZSH/custom/themes/powerlevel10k/powerlevel10k.zsh-theme"
(( $+functions[_zsh_autosuggest_start] )) || source "$ZSH/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
(( $+functions[_zsh_highlight] )) || source "$ZSH/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_verify auto_pushd pushd_ignore_dups
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^ ' autosuggest-accept
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
alias glog='git log --graph --decorate --oneline -20'
alias gstat='git status --short --branch'
function mkcd { command mkdir -p -- "$1" && builtin cd -- "$1" }
function rootdir { local top; top=$(git rev-parse --show-toplevel) && builtin cd -- "$top" }
function terminal-help {
  print -r -- 'Ctrl+Space  accept suggestion     Up/Down  search by prefix
Ctrl+R      search history        Tab      completion menu
gstat       branch and changes    glog     recent commit graph
rootdir     repository root       mkcd     create and enter directory
Ctrl+C      copy input/selection   Ctrl+G   cancel input
Alt+C       last command           Alt+O    last output
Alt+B       command + output       Alt+P    directory path
Alt+E       edit last command      Ctrl+C   interrupt running program
capture-off / capture-on   pause or resume output capture
p10k configure   customize prompt'
}

if [[ -r ~/.p10k.zsh ]]; then
  [[ -n $POWERLEVEL9K_MODE ]] || source ~/.p10k.zsh
else
  typeset -g POWERLEVEL9K_MODE=compatible
  [[ -n $MSYSTEM ]] && typeset -g POWERLEVEL9K_MODE=nerdfont-complete
  typeset -ga POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(dir vcs newline prompt_char)
  typeset -ga POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(status command_execution_time virtualenv context time)
  typeset -g POWERLEVEL9K_BACKGROUND=
  typeset -g POWERLEVEL9K_DIR_FOREGROUND=117
  typeset -g POWERLEVEL9K_VCS_CLEAN_FOREGROUND=114
  typeset -g POWERLEVEL9K_VCS_MODIFIED_FOREGROUND=215
  typeset -g POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_unique
  typeset -g POWERLEVEL9K_SHORTEN_DIR_LENGTH=2
  typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_THRESHOLD=3
  typeset -g POWERLEVEL9K_CONTEXT_DEFAULT_CONTENT_EXPANSION=
  typeset -g POWERLEVEL9K_TIME_FORMAT='%D{%H:%M}'
  typeset -g POWERLEVEL9K_TIME_FOREGROUND=245
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIINS_CONTENT_EXPANSION='❯'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_VIINS_CONTENT_EXPANSION='❯'
  p10k reload
fi
source "$HOME/.local/wahaj-terminal/clipboard.zsh"
[[ ! -r ~/.wahaj.local.zsh ]] || source ~/.wahaj.local.zsh
