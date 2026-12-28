# dotfiles

Windows is a clusterfuck and taking time to learn to navigate it would take a lifetime. I made it somewhat usable with the help of Claude Code. Here are some apps and configs that made my setup daily driveable and usable. Maybe someone else finds it helpful too, granted it's all CC written and only opinionated by me (people use this word a lot lately).

I use [Colemak](https://colemak.com/) to write, so Kanata is for that. Keep that in mind.

I turned many (and I mean _many_) settings off. You can find them in [CHECKLIST.md](CHECKLIST.md). I do not want to automate this step, because it messes with Windows core "features" and they may change during updates. Do these by hand or ask an agent to help.

I don't know how reproducible this is by itself, partly because Windows sucks and partly because I do not know Windows well enough. I will update it as time goes by.

## Install

1. Get Git and the repo, in PowerShell:
   ```
   winget install --id Git.Git -e
   ```
   Close PowerShell, open it again, then:
   ```
   git clone https://github.com/stavros-mhs/dotfiles.git $HOME\projects\dotfiles
   cd $HOME\projects\dotfiles
   git switch windows
   ```
2. Preview what it would do (changes nothing):
   ```
   powershell -ExecutionPolicy Bypass -File .\windows\install.ps1 -Plan
   ```
3. Run it from an **admin** PowerShell:
   ```
   powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
   ```
4. Go through [CHECKLIST.md](CHECKLIST.md), then restart.

**Kanata and KeePassXC are optional.** Add `-With kanata,keepassxc`, or just one of them, to install them. Kanata remaps the laptop keyboard to Colemak, so leave it out unless you type Colemak. (If you install it by accident: hold **Left Ctrl + Space + Esc** to go back to QWERTY.)

Other options:
- `-ConfigsOnly` only copies the configs, and needs no admin.
- Apps already installed are left alone.
- A config it replaces is backed up first, to `%LOCALAPPDATA%\dotfiles\backup\`.

## What's in it

**Apps** ([windows/apps.txt](windows/apps.txt)), installed with winget, ARM64 builds where they exist:
- Git (with Git Bash), Windows Terminal, GlazeWM, Zebar, Brave, Neovim, Node.js, Claude Code, fastfetch, Lightshot, File Pilot;
- optional: Kanata, KeePassXC.

Lightshot and File Pilot run emulated on ARM. Herdr isn't in winget, so install it from its website; its config is still copied.

**Configs**, each exactly the file the app reads:

| Folder | Goes to |
|---|---|
| `windows/git-bash/` | `~\.minttyrc`, `~\.bashrc`, `~\.bash_profile`, `~\.inputrc`, `~\.config\git\git-prompt.sh` |
| `windows/windows-terminal/` | Windows Terminal's `LocalState\settings.json` |
| `windows/glazewm/` | `~\.glzr\glazewm\config.yaml` |
| `windows/zebar/` | `~\.glzr\zebar\` |
| `windows/herdr/` | `%APPDATA%\herdr\config.toml` |
| `windows/fastfetch/` | `~\.config\fastfetch\config.jsonc` |
| `windows/kanata/` | `%APPDATA%\kanata\`, only with `-With kanata` ([how it works](windows/kanata/README.md)) |

To change a config, edit it in the repo, then run `install.ps1 -ConfigsOnly`.

The wallpaper lives in `walls/` on the `main` branch.

## Colors

Everything uses the dark theme of [stavros-mhs.com](https://github.com/stavros-mhs/stavros-mhs.github.io) (`assets/css/style.css`). That theme is inspired by [Flexoki](https://stephango.com/flexoki) by Steph Ango (MIT), with subtle changes. The terminal colors (red, green, blue and the rest) are Flexoki's dark tones.

| Role | Color |
|---|---|
| background | `#282726` |
| surface | `#343331` |
| text | `#cecdc3` |
| muted | `#b7b5ac` |
| rule / borders | `#403e3c` |
| accent | `#ec8b49` |

## Third-party files

- **Noto Sans Mono** (`windows/fonts/`, `windows/zebar/stavros-bar/fonts/`): SIL Open Font License. The licence file sits next to the fonts.
- **`windows/zebar/stavros-bar/zebar.js`:** a bundle of the [Zebar](https://github.com/glzr-io/zebar) 3.3.1 client, GPL-3.0 (`zebar.js.LICENSE.md`).
