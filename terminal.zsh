# Use an existing Oh My Zsh session without initializing it twice.
export ZSH="$HOME/.oh-my-zsh"
typeset -g POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
if [[ -n $MSYSTEM ]] && (( ! $+functions[omz] )); then
  source "$HOME/.local/wahaj-terminal/msys.zsh"
elif (( ! $+functions[omz] )); then
  ZSH_THEME=powerlevel10k/powerlevel10k
  plugins=(git z zsh-autosuggestions zsh-syntax-highlighting)
  source "$ZSH/oh-my-zsh.sh"
fi
if (( ! $+functions[p10k] )); then
  # The interactive gitstatus daemon cannot run without job control.
  if [[ -n $MSYSTEM ]]; then
    XDG_CACHE_HOME="$HOME/.local/wahaj-terminal" source "$ZSH/custom/themes/powerlevel10k/powerlevel10k.zsh-theme"
  elif [[ -o monitor && -t 0 ]]; then
    source "$ZSH/custom/themes/powerlevel10k/powerlevel10k.zsh-theme"
  else
    XDG_CACHE_HOME=/dev/null source "$ZSH/custom/themes/powerlevel10k/powerlevel10k.zsh-theme"
  fi
fi
(( $+functions[_zsh_autosuggest_start] )) || source "$ZSH/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
(( $+functions[_zsh_highlight] )) || source "$ZSH/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

[[ -z $MSYSTEM ]] || unset ZSH_AUTOSUGGEST_USE_ASYNC
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_verify auto_pushd pushd_ignore_dups
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward
bindkey '^[OA' history-beginning-search-backward
bindkey '^[OB' history-beginning-search-forward
bindkey '^ ' autosuggest-accept
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
alias glog='git log --graph --decorate --oneline -20'
alias gstat='git status --short --branch'
function mkcd { command mkdir -p -- "$1" && builtin cd -- "$1" }
function rootdir { local top; top=$(git rev-parse --show-toplevel) && builtin cd -- "$top" }
source "$HOME/.local/wahaj-terminal/help.zsh"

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
if (( $+functions[prompt_wt_branch] )); then
  typeset -g POWERLEVEL9K_DISABLE_GITSTATUS=true
  typeset -g POWERLEVEL9K_INSTANT_PROMPT=off
  typeset -ga POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(dir wt_branch newline prompt_char)
  typeset -ga POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(status command_execution_time virtualenv time)
  typeset -g POWERLEVEL9K_TIME_FORMAT='%D{%H:%M}'
fi
source "$HOME/.local/wahaj-terminal/clipboard.zsh"
[[ ! -r ~/.wahaj.local.zsh ]] || source ~/.wahaj.local.zsh
