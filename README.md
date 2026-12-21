# Wahaj Terminal

A two-line Powerlevel10k prompt with Git status, command timing, Python environments, syntax highlighting and history suggestions.

## Windows · PowerShell

```powershell
irm https://raw.githubusercontent.com/sirajwahaj/wahaj-terminal/main/install.ps1 | iex
```

Open a new Git Bash window. First startup builds a completion cache; allow a minute. Requires x64 Git for Windows (installed via winget if missing) and Windows tar with Zstandard support. Zsh 5.9 and EnvyCodeR are SHA-256 checked, installed per user, and kept separate from Git's DLLs. If icons look wrong, sign out and back in and select EnvyCodeR Nerd Font Mono. Existing Mintty font settings and other terminal defaults are preserved.

## Existing Git Bash, macOS or Linux

```bash
curl -fsSL https://raw.githubusercontent.com/sirajwahaj/wahaj-terminal/main/install.sh | bash
```

Requires Bash, Git and curl. Linux setup can install missing Zsh using apt, dnf or pacman with sudo. On Unix run zsh or choose it in your terminal profile; the installer doesn't change your login shell.

These commands execute code from main and clone missing dependencies from upstream. To review first, download and extract this repository, then run `bash install.sh` in its directory.

## Shortcuts

| Key or command | Action |
| --- | --- |
| Ctrl+Space | Accept suggestion |
| Up / Down | Search history by typed prefix |
| Ctrl+R | Search shared history |
| Tab | Select a completion |
| gstat / glog | Changes / recent commit graph |
| rootdir | Jump to repository root |
| mkcd "new folder" | Create a directory and enter it |
| terminal-help | Show shortcuts |
| p10k configure | Design your own prompt |

## Customize, update or undo

Put private settings in ~/.wahaj.local.zsh. Existing ~/.p10k.zsh takes priority. An older exec zsh in .bashrc takes precedence over the new launch hook.

Rerun setup to refresh the managed prompt without resetting existing plugin checkouts. Setup checks the theme and plugins before enabling automatic launch.

To undo, restore changed files from ~/.local/wahaj-terminal/backups/ or remove the appended # wahaj-terminal: blocks from your Bash profile, .bashrc, .zshenv, .zshrc and .minttyrc. Newly created files have no previous version. Preserve any later edits. After removing the hooks, you can remove ~/.local/wahaj-terminal. Shared fonts and plugins remain installed.
