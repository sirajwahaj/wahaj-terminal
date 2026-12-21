# Fixed directory list for the pinned 5.9 runtime; avoid walking 800 files per shell.
_wt_fn="$HOME/.local/wahaj-terminal/runtime/usr/share/zsh/functions"
fpath=("$_wt_fn"/{Misc,Completion,Zle,Completion/{Base,Linux,Unix,X,Zsh},Calendar,Chpwd,Exceptions,MIME,Math,Newuser,Prompts,TCP,VCS_Info,VCS_Info/Backends,Zftp} /usr/local/share/zsh/site-functions /usr/share/zsh/site-functions)
unset _wt_fn
