# Load Oh My Zsh components directly on Git for Windows. Avoid update probes,
# repeated completion scans and the cost of forking a shell on every keypress.
typeset -gU path fpath
export SHELL="$HOME/.local/wahaj-terminal/runtime/usr/bin/zsh.exe"
ZSH_CUSTOM=$ZSH/custom
ZSH_CACHE_DIR=$ZSH/cache
ZSH_THEME=powerlevel10k/powerlevel10k
plugins=(git z zsh-autosuggestions zsh-syntax-highlighting)
fpath=("$ZSH/functions" "$ZSH/completions" "$ZSH_CACHE_DIR/completions" $fpath)
autoload -Uz compinit add-zsh-hook is-at-least
ZSH_COMPDUMP=$HOME/.local/wahaj-terminal/compdump-$ZSH_VERSION
if [[ -s $ZSH_COMPDUMP ]]; then
  compinit -C -d "$ZSH_COMPDUMP"
else
  # Only publish a complete, audited cache. A concurrent new tab can't read
  # a half-written file from the first installation.
  compinit -i -d "$ZSH_COMPDUMP.$$"
  if [[ -s $ZSH_COMPDUMP.$$ ]]; then
    command mv -f -- "$ZSH_COMPDUMP.$$" "$ZSH_COMPDUMP"
  fi
fi
zstyle ':omz:alpha:lib:git' async-prompt no
bindkey -e
for _wt_lib in history key-bindings git cli; do
  source "$ZSH/lib/$_wt_lib.zsh"
done
unset _wt_lib
source "$ZSH/plugins/git/git.plugin.zsh"
source "$ZSH/plugins/z/z.plugin.zsh"
typeset -g ZSH_AUTOSUGGEST_MANUAL_REBIND=1

# A local HEAD lookup works even with Git for Windows builds that cannot run
# gitstatusd. No git subprocess, repository scan or network access per prompt.
function prompt_wt_branch {
  emulate -L zsh
  local dir=$PWD gitdir ref
  while [[ $dir != / ]]; do
    gitdir=$dir/.git
    if [[ -f $gitdir ]]; then
      IFS= read -r ref < "$gitdir" || return 0
      gitdir=${ref#gitdir: }
      if [[ $gitdir == [A-Za-z]:/* ]]; then
        gitdir="/${(L)gitdir[1]}${gitdir[3,-1]}"
      elif [[ $gitdir != /* ]]; then
        gitdir=$dir/$gitdir
      fi
    fi
    if [[ -r $gitdir/HEAD ]]; then
      IFS= read -r ref < "$gitdir/HEAD" || return 0
      if [[ $ref == 'ref: refs/heads/'* ]]; then
        ref=${ref#ref: refs/heads/}
      else
        ref=${ref[1,8]}
      fi
      p10k segment -b 114 -f 0 -t " ${ref//\%/%%}"
      return 0
    fi
    [[ $dir != $dir:h ]] || break
    dir=$dir:h
  done
  return 0
}
