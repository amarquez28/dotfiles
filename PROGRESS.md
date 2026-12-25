# Rice progress

Spec: `~/rice/desktop-rice.md`. Resume a Claude session with `cd ~/rice && claude --continue`.

## Status
**All 6 phases done (2026-12-08).** Maintenance notes are in README.md.

## Inventory (2026-12-08)
- Fedora 44 Workstation, kernel 7.3.3-200.fc44, COSMIC session, GDM greeter.
- RTX 5080, NVIDIA 620.70.06 (akmod, RPM Fusion), `nvidia_drm modeset=Y`, nouveau blacklisted.
- Monitor: **HDMI-A-1**, Dell S3425DW, 3440x1440 @ 120 Hz max, adaptive sync supported.
- `/` and `/home`: btrfs subvolumes `root` and `home` on `/dev/nvme1n1p3`. `/boot` is ext4, `/boot/efi` vfat.
  Windows: `nvme0n1` (not touched).
- LM Studio: AppImage `~/Downloads/LM-Studio-0.4.30-2-linux-x64.AppImage`, server on 0.0.0.0:1234,
  `autoStartOnLaunch: false` (you start it by hand). Not modified.

## Backups and rollback
- Read-only btrfs snapshots (top level of the btrfs volume):
  `snapshots/root-pre-rice-2026-12-08` and `snapshots/home-pre-rice-2026-12-08`.
- `~/config-backup-2026-12-08.tar.gz`: all of `~/.config` before any change.
- `~/home-dotfiles-backup-2026-12-08.tar.gz`: `~/.zshrc`, `~/.bashrc` before any change.

**Light rollback** (keep packages, drop configs): log into COSMIC, then
`cd ~/dotfiles && stow -D bat bin btop dms eza fastfetch fontconfig ghostty gtk niri qt starship wallpapers yazi zsh nvim`,
then `tar -xzf ~/config-backup-2026-12-08.tar.gz -C ~` and `tar -xzf ~/home-dotfiles-backup-2026-12-08.tar.gz -C ~`.
(Restore nvim first: `mv ~/dotfiles/nvim/.config/nvim ~/.config/nvim`.)

**Full rollback** (system + home to the pre-rice state). Do it from a text console (Ctrl+Alt+F3, logged out of the desktop) or a live USB:
```sh
sudo mount -o subvolid=5 /dev/nvme1n1p3 /mnt
cd /mnt
sudo mv root root-broken && sudo btrfs subvolume snapshot snapshots/root-pre-rice-2026-12-08 root
sudo mv home home-broken && sudo btrfs subvolume snapshot snapshots/home-pre-rice-2026-12-08 home
cd / && sudo umount /mnt && sudo reboot
# after checking everything is fine:
#   sudo mount -o subvolid=5 /dev/nvme1n1p3 /mnt && sudo btrfs subvolume delete /mnt/root-broken /mnt/home-broken
```
The kernel cmdline mounts the subvolume by name (`rootflags=subvol=root`), so no bootloader change is needed.
`/boot` is not in the snapshot, but the rice does not touch the kernel or `/boot`.

## Done
- [x] Inventory, btrfs snapshots, `~/.config` tarball.
- [x] Packages (RPMs only, no Flatpak):
  - niri 26.04 (yalter/niri COPR), xwayland-satellite.
  - DMS 2.1.2 + quickshell. The project renamed itself; `dms doctor` flagged `avengemedia/dms` as legacy,
    so I ran its official `dms migrate dux`: same packages, now from **`duxlabs/dms`**.
  - yazi (lihaohong/yazi COPR), Nerd Font symbols (che/nerd-fonts COPR), cliphist, grim, slurp, stow,
    Inter, JetBrains Mono (all weights), papirus, kvantum, matugen, dgop, cava, brightnessctl, pavucontrol,
    zsh-autosuggestions, zsh-syntax-highlighting.
  - Already present: ghostty (scottames COPR), neovim, zoxide, fzf, eza, bat, btop, fastfetch, atuin,
    adw-gtk3, qt5ct/qt6ct, portals, nautilus, gnome-keyring. starship is your existing `/usr/local/bin` binary.
  - niri also pulled in weak deps alacritty, fuzzel, waybar, swaylock (unused, harmless).
- [x] Gruvbox **dark hard** everywhere (bg `#1d2021`, accent yellow `#d79921`):
  - niri `config.kdl` + `rice/binds.kdl` + `rice/rules.kdl` (`niri validate` passes).
  - DMS custom theme `~/.config/dms/themes/gruvbox.json`. DMS wallpaper theming (matugen) is off.
  - GTK3/4/libadwaita: adw-gtk3-dark + `~/.config/gtk-rice/gruvbox.css`.
  - Qt5/6: qt5ct/qt6ct gruvbox palette, Fusion style.
  - Icons: Gruvbox Plus Dark. Cursor: Capitaine Cursors (Gruvbox). Installed by `scripts/install-themes` from
    GitHub releases (no RPM exists).
  - Ghostty, starship (gruvbox-rainbow preset), bat, eza, fzf, btop, fastfetch, yazi, zsh highlighting.
  - Neovim: your LazyVim config is now a git submodule at `nvim/.config/nvim`. The only change is a fix in
    `lua/plugins/colorscheme.lua`: `priority` and `contrast = "hard"` were outside the gruvbox spec, so they
    were being ignored. Committed in that repo locally, not pushed.
  - Wallpapers: 2 MIT-licensed (ntg-lol) + 2 ultrawide ones made for this rice. Default: `gruvbox-dunes.png`.
- [x] NVIDIA: niri wiki VRAM fix in `/etc/nvidia/nvidia-application-profiles-rc.d/` (copy in `system/`).
- [x] Never suspend: sleep/suspend/hibernate targets are **masked** system-wide. GDM's greeter was set to
  suspend on idle, which would have taken LM Studio down after a reboot. Undo with `sudo systemctl unmask ...`.
  DMS idle: lock after 10 min idle, monitors off 60 s after locking, suspend never.
- [x] DMS starts only in the niri session (`niri.service.wants/dms.service`), never in COSMIC.
- [x] Smoke test: niri ran nested inside COSMIC, Ghostty opened in it, theme looked right.

- [x] First niri login (2026-12-08): 3440x1440@120, scale 1, VRR supported (on-demand). niri renders on the
  RTX 5080 (renderD128) using **81 MiB VRAM** (VRAM fix works). LM Studio GUI runs native Wayland; server on
  :1234 answered a gpt-oss-20b request on the GPU (model unloaded, server stopped again after the test).
- [x] Polish round 1 (screenshots in `screenshots/polish-before.png` / `polish-after.png`):
  - Bug: `rice-session-theme` was not executable, so GTK/Qt theming never ran at login (Nautilus was stock
    Adwaita). Now `rice-session-theme.service`, wanted by niri.service, after dms.service; logs to the journal.
  - Gruvbox Plus folders were the default blue: now gold (`FOLDER_COLOR` in `scripts/install-themes`).
  - DMS added `include "dms/cursor.kdl"` and `include "dms/input.kdl"` to config.kdl so its settings UI
    works (you set cursor size 20, mouse natural scroll, accel -0.2 there). Kept; the theme script also
    follows the DMS cursor choice for GTK apps.
  - fastfetch key column widened.
- [x] Verified in session: notifications (DMS is the server, gruvbox popup), clipboard history (text + images),
  screenshot -> file + clipboard, portals (fresh gnome/gtk backends, FileChooser works and is themed,
  ScreenCast offers monitor/window), launcher + control center + overview look right.

- [x] Reboot test: niri, DMS, portals and `rice-session-theme.service` all start on their own; theme applied;
  suspend still masked; 3440x1440@120. You checked media keys, lock screen, notifications and clipboard by hand.
  Screen sharing: skipped at your request (the ScreenCast portal is available if you ever need it).
- [x] Polish round 2: yazi's theme failed to parse on yazi 26.x (`name` -> `url` in filetype rules,
  `hovered` -> `[indicator]`, `**/` mime prefixes, renamed help/confirm keys); folder icons made gruvbox.
- [x] README.md with screenshot, fallback and update instructions. Final commit.
- [x] Removed `/etc/sudoers.d/99-claude-temp`.
- [x] 2026-12-25: mono (black & white) theme for the desktop. The look moved into `theme-gruvbox` /
  `theme-mono` packages (MacBook stays gruvbox); `scripts/set-theme` switches live. Papirus-Mono-Dark icon overlay,
  lackluster in Neovim, glass-dispersion wallpaper rendered with Blender (`scripts/render-glass-wallpaper`;
  official Blender 5.3 in ~/.local/opt/blender: GPU/OptiX, native dispersion, white balance,
  4096 samples, 2x supersampled).
  Open question from you: whether the terminal hues need more or less color (Ghostty palette in theme-mono).

## Next
Nothing outstanding. Ideas if you want more later: a matching GDM/greeter theme (DMS has `dms-greeter`),
Firefox theme to match, Kvantum for Qt apps that ignore qt5ct palettes.

## Known issues / notes
- COSMIC and the rice share GTK/Qt config files and gsettings. Each niri login runs `rice-session-theme`
  to apply the rice theme; COSMIC applies its own theme when you log into COSMIC.
- DMS writes its own `settings.json`, so it can't be a stow symlink. The fixed keys live in
  `dms-settings/rice.json`; apply them with `scripts/dms-apply-settings`.
- VRR is `on-demand`: active only for games/mpv windows (rules in `rice/rules.kdl`). Switch to always-on by
  removing `on-demand=true` in `config.kdl` if you prefer.
