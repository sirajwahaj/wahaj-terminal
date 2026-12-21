# Wahaj Terminal

A two-line Powerlevel10k prompt with Git status, command timing, Python environments, syntax highlighting and history suggestions.

## Windows · PowerShell

```powershell
irm https://raw.githubusercontent.com/sirajwahaj/wahaj-terminal/main/install.ps1 | iex
```

Open a new Git Bash window. Setup builds the initial completion cache before you open a new window. Requires x64 Git for Windows (installed via winget if missing) and Windows tar with Zstandard support. Zsh 5.9 and EnvyCodeR are SHA-256 checked, installed per user, and kept separate from Git's DLLs. If icons look wrong, sign out and back in and select EnvyCodeR Nerd Font Mono. Existing Mintty font settings and other terminal defaults are preserved.

## Existing Git Bash, macOS or Linux

```bash
curl -fsSL https://raw.githubusercontent.com/sirajwahaj/wahaj-terminal/main/install.sh | bash
```

Requires Bash, Git and curl. Linux setup can install missing Zsh using apt, dnf or pacman with sudo. On Unix run zsh or choose it in your terminal profile; the installer doesn't change your login shell.

These commands execute code from main and clone missing dependencies from upstream. To review first, download and extract this repository, then run `bash install.sh` in its directory.

## Shortcuts

Type **`help`** for the full guide with an example for every shortcut. Use `help copy`, `help keys`, `help git` or `help tools` to see just one section.

| Key or command | Action |
| --- | --- |
| Ctrl+Space | Accept suggestion |
| Up / Down | Search history by typed prefix |
| Ctrl+R | Search shared history |
| Tab | Select a completion |
| gstat / glog | Changes / recent commit graph |
| rootdir | Jump to repository root |
| mkcd "new folder" | Create a directory and enter it |
| help or terminal-help | Show shortcuts with examples |
| p10k configure | Design your own prompt |

## Copy without selecting terminal output

Press these keys **at the Zsh prompt**. Alt can also be sent as Esc followed by the letter. Nothing is re-executed.

| Keys | Result |
| --- | --- |
| Ctrl+C | Copy the active Zsh region, otherwise the input line, or the last command if empty |
| Alt+C | Copy the last command |
| Alt+O | Copy the last output, including errors |
| Alt+B | Copy both command and output |
| Alt+P | Copy the current directory |
| Alt+E | Load the last command for editing without running it |
| Ctrl+G | Cancel the input line |

Ctrl+C still interrupts running programs. For mouse-selected scrollback, use your terminal's native copy shortcut (often Ctrl+Shift+C on Linux). Zsh cannot read a terminal emulator's selection. Terminal shortcuts may intercept keys before Zsh receives them.

**Privacy:** Output capture is on by default. Start a command with a space to skip capture, or run `capture-off` to clear and pause it. Resume with `capture-on`. Set `WAHAJ_CAPTURE=off` in ~/.wahaj.local.zsh to start paused. This does not clear your OS clipboard or control other history tools.

The relay streams ordinary foreground output and saves up to 1 MiB in a private temporary directory. It clears the previous result on the next command and cleans up on normal exit; crashes can leave files behind. Captured streams use a pipe, so some programs change colors, buffering, or paging. Editors, interactive shells, sudo, Docker, kubectl and other terminal-sensitive commands bypass output capture. Use a leading space for other tools that require a real TTY. Redirected output is not available.

If an older Git Bash profile sources a cached Powerlevel10k instant prompt and the first output is missing, disable that instant-prompt block on MSYS. The regular theme still works.

Git Bash uses /dev/clipboard. Linux desktop setup checks for wl-clipboard on Wayland or xclip/xsel on X11. WSL can use clip.exe, and macOS uses pbcopy. Headless SSH sessions need access to a clipboard backend.

## Customize, update or undo

Put private settings in ~/.wahaj.local.zsh. On Windows, the managed profile loads only the Oh My Zsh components it uses, caches completions, and reads the Git branch directly instead of starting gitstatusd. Use `gstat` for changed files. It keeps your Powerlevel10k colors and uses a compact segment list. Override segments in ~/.wahaj.local.zsh. A pre-existing full Oh My Zsh session keeps its own loader. An older exec zsh in .bashrc takes precedence over the new launch hook.

Rerun setup to refresh the managed prompt without resetting existing plugin checkouts. Setup checks the theme and plugins before enabling automatic launch.

To undo, restore changed files from ~/.local/wahaj-terminal/backups/ or remove the appended # wahaj-terminal: blocks from your Bash profile, .bashrc, .zshenv, .zshrc and .minttyrc. Newly created files have no previous version. Preserve any later edits. After removing the hooks, you can remove ~/.local/wahaj-terminal. Shared fonts and plugins remain installed.
