# BACKLOG

## INFRASTRUCTURE

- [x] use flake = false inputs to lock files that use manual hashes
- [ ] replace current implementation of manual yaml key acquisition in sops.nix with a proper yaml parser
- [ ] remove the hardcoded username from mpv script-opts
- [ ] replace nuenv with a custom nushell script builder from sundry
- [ ] drop values listed in .agent-docs/HARDCODED-VALUES.txt
- [ ] move into separate flakes 
  - [ ] system assembly pipeline
  - [ ] sops-nix
  - [ ] sing-box


## DESIGN SYSTEM

- [x] add various native representations for color tokens to not have to slice strings manually
- [ ] add design system integration into hyprland.lua


## COMPOSITOR

- [ ] split hyprland.lua into modules
- [ ] add a touchpad switch
- [ ] center and float modal windows 
  - [ ] onlyoffice save prompt
  - [ ] imv window
  - [ ] file chooser


## DESKTOP

### zen-browser
- [ ] fix transparent context menus (gtk theme export colors)
- [ ] apply the system color scheme
- [ ] declare workspaces
- [ ] declare keybinds 
  - [ ] tab switching
  - [ ] workspace switching

### luciole
- [ ] set it as the default file chooser in the desktop portal
  - [ ] file chooser
  - [x] open in folder
  - [ ] save dialogue
- [x] configure the theme
- [ ] configure context menu options
  - [ ] open with vscode
  - [ ] open in terminal

- [ ] rofi instead of wofi
  - [x] add it 
  - [ ] actually style it
  - [ ] add fulltext search
- [ ] lock screen and idle scenario with screen dimming
- [ ] add a power menu
- [ ] add power-profiles-daemon for asus
- [ ] add a display manager
- [x] add a terminal entry to the thunar context menu


## QUICKSHELL

- [ ] quickshell notification center instead of mako
- [ ] keyboard layout indicator
- [ ] volume, brightness, mic-mute and keyboard-layout osds
- [ ] network, bluetooth and sound menus, networkmanager with keyring


## TOOLING

- [ ] add a keybind to vscode that runs the formatter from flake outputs
- [ ] make carapace work with nixos-cli
- [ ] add nu-plugin-plotters package to programs.nushell.plugins
- [ ] disable terminal bell


## STORAGE

- [ ] move to zfs, add disk layout management via disko ([plan](.agent-docs/zfs.md))

