# Gruvbox niri desktop (Fedora 44)

![desktop](screenshots/desktop.png)

A gruvbox dark (hard) desktop for my Fedora 44 workstation (i7-14700K, RTX 5080, 3440x1440 ultrawide).
COSMIC stays installed as a fallback session.

| Part | What |
|---|---|
| Compositor | [niri](https://github.com/YaLTeR/niri) 26.04 (scrolling tiling), `yalter/niri` COPR |
| Shell | [DankMaterialShell](https://duxlabs.dev/docs) (bar, launcher, notifications, lock, control center), `duxlabs/dms` COPR, fixed gruvbox theme |
| Login | GDM (unchanged), pick **Niri** or **COSMIC** |
| Terminal | Ghostty, JetBrains Mono + Nerd Font symbols |
| Shell | zsh + oh-my-zsh, starship, zoxide, fzf, eza, bat, atuin |
| Tools | btop, fastfetch, yazi, Neovim (LazyVim, git submodule) |
| Theming | adw-gtk3 + gruvbox css (GTK3/4/libadwaita), qt5ct/qt6ct, Gruvbox Plus icons (gold folders), Capitaine gruvbox cursor |

Keybinds: [KEYBINDS.md](KEYBINDS.md), or press **Mod+/** on the desktop.
Status, history and rollback notes: [PROGRESS.md](PROGRESS.md).

## Layout
GNU stow packages, one per app (`bat bin btop dms eza fastfetch fontconfig ghostty gtk niri nvim qt starship wallpapers yazi zsh`).
Not stowed:

- `dms-settings/rice.json` + `scripts/dms-apply-settings`: DMS rewrites its `settings.json` atomically, so it can't be a
  symlink. Fixed keys (theme, fonts, idle timeouts) are merged in by the script.
- `system/`: files under `/etc` (NVIDIA VRAM profile for niri), installed by `scripts/bootstrap`.
- `scripts/install-themes`: icon and cursor themes from pinned GitHub releases (no RPMs exist).
- `scripts/bootstrap`: rebuilds everything on a fresh Fedora 44 (packages, stow, themes, services). Idempotent.

COSMIC writes the same GTK/Qt files and gsettings, so the gruvbox look is applied on each niri login by
`rice-session-theme.service` (wanted by `niri.service`); COSMIC applies its own when you log into COSMIC.

## Falling back to COSMIC
Log out (Mod+X → Log out, or Mod+Ctrl+Shift+Q), click your user on the GDM screen, then the **gear icon**
(bottom right) and choose **COSMIC**. DMS and the rice theme service only start with niri, so COSMIC is
unaffected. GDM remembers the last session you picked.

If niri ever fails to start, GDM drops you back at the login screen; choose COSMIC there, or switch to a text
console (Ctrl+Alt+F3) and check `journalctl --user -b -u niri`.

## Updating
```sh
sudo dnf upgrade --refresh          # Fedora, RPM Fusion and the COPRs (niri, dms, yazi, nerd-fonts, ghostty)
niri validate                        # after a niri update, check the config still parses
dms doctor                           # after a DMS update
cd ~/dotfiles && git submodule update --remote nvim/.config/nvim   # pull my LazyVim config
```
Then in Neovim run `:Lazy sync` for plugins. Icon/cursor themes: bump the versions in
`scripts/install-themes` and re-run it.

Changes to a stowed config are live in git right away (`cd ~/dotfiles && git diff`). niri reloads its
config on save; DMS reloads on save too. After editing `dms-settings/rice.json`, run `scripts/dms-apply-settings`.

## Notes
- **No suspend, ever:** this box serves LM Studio. `sleep/suspend/hibernate` targets are masked
  (`sudo systemctl unmask suspend.target sleep.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target`
  to undo). Idle: lock after 10 min, monitors off 60 s later.
- **VRR** is on-demand: only for games and mpv (`rice/rules.kdl`). Remove `on-demand=true` in `config.kdl` for always-on.
- **NVIDIA:** `/etc/nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json`
  (from the niri wiki) keeps niri at about 80 MiB of VRAM instead of about 1 GiB.
- **Wallpapers:** `ntg-gruvbox0*.png` are MIT (ntg-lol/gruvbox-wallpapers); `gruvbox-dunes`/`gruvbox-stripes` were made for this repo.
  Change with Mod+Y.

## Restoring on a new install
```sh
git clone --recurse-submodules git@github.com:amarquez28/dotfiles.git ~/dotfiles
~/dotfiles/scripts/bootstrap
```

## Machines
Shared packages live at the top level. Each machine adds one `host-*` stow package plus matching files:

| | Desktop | MacBook (Fedora Asahi) |
|---|---|---|
| niri | `host-desktop/` (ultrawide output, numlock) | `host-mac/` (panel, touchpad, laptop keys) |
| DMS | `dms-settings/host-desktop.json` | `dms-settings/host-mac.json` |
| `/etc` | `system/desktop/` (NVIDIA) | `system/mac/` (notch, lid, probe-rs udev) |

`scripts/host` detects the machine. **Moving an existing desktop checkout to this layout:** run
`cd ~/dotfiles && git submodule update --init && stow --no-folding -t ~ host-desktop` right after pulling. Until then niri can't find
`rice/host.kdl` and refuses the new config.

## MacBook (Fedora Asahi Remix)
16" M1 Max. Plasma stays installed as the fallback: pick it on the login screen.

**Update**
```sh
sudo dnf upgrade --refresh                     # system, Asahi kernel, niri, DMS, Ghostty, yazi
rustup update && cargo install --locked starship probe-rs-tools   # these two are built with cargo
niri validate
```
Zed updates itself. CLion lives in `~/.local/opt/clion` (a symlink to the version folder): unpack the new
arm64 tarball next to it and move the link. Only ever install kernels from the Asahi repo.

**Roll back to before the rice** (snapshots from 2026-12-11). Log out, press Ctrl+Alt+F3 (add Fn if needed), then:
```sh
sudo mount -o subvolid=5 /dev/nvme0n1p6 /mnt && cd /mnt
sudo mv root root-broken && sudo btrfs subvolume snapshot snapshots/root-pre-rice-2026-12-11 root
sudo mv home home-broken && sudo btrfs subvolume snapshot snapshots/home-pre-rice-2026-12-11 home
cd / && sudo umount /mnt && sudo reboot
```
This takes `/home` back too; newer files stay in `home-broken`. `/boot` is not in the snapshots, so boot a kernel
the snapshot has modules for (7.2.12-402 or 7.3.4-401). If both are gone from the boot menu, don't roll back root.

**Notes**
- Charge limit: 80%. For a full charge before a trip:
  `echo 100 | sudo tee /sys/class/power_supply/macsmc-battery/charge_control_end_threshold` (80 to go back).
- Notch strip: `system/mac/etc/modprobe.d/90-notch.conf`. Undo by deleting it from `/etc/modprobe.d` and rebuilding the initramfs.
- Display scale and layout set in the DMS settings go to `~/.config/niri/dms/outputs.kdl`, which overrides `host-mac`.
- External monitors work over HDMI only. Don't touch the asahi-audio or speakersafetyd configs: they protect the speakers.
