# dotfiles

Hyprland configured in Lua, Caelestia as the desktop shell, Arch only. Nothing from HyDE.

Two machines, selected by hostname:

- `highwind`: ROG Flow X13 laptop, AMD iGPU plus NVIDIA dGPU
- `seventh-heaven`: desktop, AMD, LG 4K main, Xeneon Edge touch strip, Samsung side monitor

## Layout

```
config/      symlinked to ~/.config/<name>
  hypr/      hyprland.lua entry; env, options, scheme, rules, binds, autostart; devices/<hostname>.lua last
  caelestia/ shell.json, cli.json (scheme postHook), custom schemes, user templates, shell-patches/ applied to the packaged shell
  nvim/      NvChad config, neovim itself comes from bob
  ghostty/ fuzzel/ gh-dash/ zsh/ tmux/ satty/ zathura/ MangoHud/ gtk-3.0/ xsettingsd/ xdg-desktop-portal/ starship.toml, electron and app flag files, dolphinrc kdeglobals baloofilerc
bin/         symlinked to ~/.local/bin: audio-pick bt-pick win-pick keys-hint idle-suspend screenshot screenshot-unblocked swappy (satty shim) sddm-sync qt-sync polkit-agent game-mode shell-json-clean (git filter that keeps VPN and game mode toggles out of shell.json diffs) clip-menu ocr idle-inhibit status-tray note kill-pick zen-sync
home/        symlinked to ~ (.zshenv .gitconfig); identity and signing key go in ~/.gitconfig.local, not synced
claude/      symlinked to ~/.claude: global CLAUDE.md, the docs it references, settings.json, skills
sddm/        the login theme, copied to /usr/share/sddm/themes/caelestia
zen/         Zen without an account: policies.json (extensions, search) to /etc/zen/policies, user.js linked and profile/ (mods, shortcuts) copied by bin/zen-sync
system/      root-run helpers: xorg-primary-gpu and its unit (install/gpu.sh), caelestia-shell-patch (install/caelestia.sh and a pacman hook, which run root-owned copies under /usr/local; rerun `--only caelestia` after editing a scheme or shell patch), sudoers-pwfeedback (install/sudo.sh copies it to /etc/sudoers.d/pwfeedback)
packages/    desktop.ts, apps.ts, <hostname>.ts: typed { group: { package: "reason" } }
             flatpak/apps.ts: the same shape keyed by flathub application id, installed per user by the packages step
install/     one file per install step
wallpapers.txt  links install/wallpapers.sh downloads into ~/Pictures/Wallpapers
docs/adr/    decisions worth remembering
CONTEXT.md   glossary
```

## Install

```
git clone <this repo> ~/dotfiles
cd ~/dotfiles
./install.sh
```

Steps, in order: `bootstrap`, `packages`, `dotfiles`, `sudo`, `services`, `theming`, `sddm`, `wallpapers`, `caelestia`, `zen`, `boot`, `gpu`, `extras`.
Run one with `--only <step>`, drop one with `--skip <step>`. Every step is safe to run again.
Anything the symlinks displace goes to `~/.dotfiles-backup/<timestamp>/`.

The installer never refreshes the package database on its own, so it cannot cause a partial upgrade. If a download 404s because the database is stale, run `sudo pacman -Syu` yourself and rerun the step.

The `dotfiles` step asks for your git name and email, then lists the keys in 1Password's SSH agent so you can pick the one that signs commits. On a fresh machine there is no agent yet, so the first run leaves commits unsigned. After the first login, sign in to 1Password, turn on Settings > Developer > Use the SSH agent, and run `./install.sh --only dotfiles`.

`boot` turns on the fallback initramfs, sets systemd-boot to default to the last picked entry and use the highest menu resolution, updates systemd-boot on the ESP and enables `systemd-boot-update.service`. It does nothing on a machine without systemd-boot.

`gpu` edits `/etc/mkinitcpio.conf` and rebuilds the initramfs when it changes something. Reboot after.
It also installs `xorg-primary-gpu.service`, which pins SDDM's Xorg to the GPU that has monitors attached on every boot (docs/adr/0003).

The Caelestia VPN button toggles a NetworkManager WireGuard connection named `sg-sin`, which holds a private key and is not in the repo. Download a Singapore WireGuard config from your Mullvad account, then:

```
nmcli connection import type wireguard file sg-sin-wg-001.conf
nmcli connection modify sg-sin-wg-001 connection.id sg-sin connection.interface-name sg-sin
```

## Checks

`./check.sh` runs stylua, luacheck, shellcheck and `luac -p`. Linters that are not installed are skipped with a warning.
It also warns, without failing, when an AUR package that depends on `qt6-base` (quickshell, so Caelestia) was built before the installed Qt and needs `yay -S --rebuild`.
Hook it up with `ln -s ../../check.sh .git/hooks/pre-commit`.

To smoke test the Hyprland config from inside a running session, `DOTFILES_SMOKE_TEST=1 Hyprland -c ~/.config/hypr/hyprland.lua` opens a nested window. Check `hyprctl configerrors` in it, then close it.

The Lua LSP reads `/usr/share/hypr/stubs` through `.luarc.json`.
