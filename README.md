# niri + DankMaterialShell rice (Fedora 44)

![desktop, mono theme](screenshots/desktop-mono.png)

<details><summary>The gruvbox theme (MacBook)</summary>

![desktop, gruvbox theme](screenshots/desktop.png)
</details>

One setup on two machines with two looks: the desktop (i7-14700K, RTX 5080, 3440x1440 ultrawide) runs
**mono**, black and white with a glass-dispersion wallpaper; the MacBook runs **gruvbox** dark (hard).
See [Themes](#themes). COSMIC stays installed on the desktop as a fallback session.

| Part | What |
|---|---|
| Compositor | [niri](https://github.com/YaLTeR/niri) 26.04 (scrolling tiling), `yalter/niri` COPR |
| Shell | [DankMaterialShell](https://duxlabs.dev/docs) (bar, launcher, notifications, lock, control center), `duxlabs/dms` COPR, fixed theme (no wallpaper colors) |
| Login | GDM (unchanged), pick **Niri** or **COSMIC** |
| Terminal | Ghostty, JetBrains Mono + Nerd Font symbols |
| Shell | zsh + oh-my-zsh, starship, zoxide, fzf, eza, bat, atuin |
| Tools | btop, fastfetch, yazi, Neovim (LazyVim, git submodule) |
| Theming | adw-gtk3 + theme css (GTK3/4/libadwaita), qt5ct/qt6ct palette. mono: Papirus-Mono icons (grey folders and file types), Adwaita cursor, lackluster in Neovim. gruvbox: Gruvbox Plus icons (gold folders), Capitaine gruvbox cursor |

Keybinds: [KEYBINDS.md](KEYBINDS.md), or press **Mod+/** on the desktop.
Status, history and rollback notes: [PROGRESS.md](PROGRESS.md).

## Layout
GNU stow packages: shared ones per app (`bat bin btop dms fontconfig ghostty niri nvim qt wallpapers zsh`), one `host-*`
(see [Machines](#machines)) and one `theme-*` (see [Themes](#themes)). `scripts/relink` stows the right set and clears
links left behind by files that moved in the repo.
Not stowed:

- `dms-settings/rice.json` + `scripts/dms-apply-settings`: DMS rewrites its `settings.json` atomically, so it can't be a
  symlink. Fixed keys (theme, fonts, idle timeouts) are merged in by the script.
- `system/`: files under `/etc` (NVIDIA VRAM profile for niri), installed by `scripts/bootstrap`.
- `scripts/install-themes`: gruvbox icon and cursor themes from pinned GitHub releases (no RPMs exist), and the
  Papirus-Mono-Dark overlay for mono (built from the `papirus-icon-theme` RPM).
- `scripts/bootstrap`: rebuilds everything on a fresh Fedora 44 (packages, stow, themes, services). Idempotent.

COSMIC writes the same GTK/Qt files and gsettings, so the theme is applied on each niri login by
`rice-session-theme.service` (wanted by `niri.service`); COSMIC applies its own when you log into COSMIC.

## Themes
The look lives in `theme-*` stow packages. Each provides the same files under generic names (niri colors
`rice/theme.kdl`, Ghostty `theme.ghostty`, `starship.toml`, btop `themes/rice.theme`, eza, yazi, fastfetch,
`rice/theme.zsh` for fzf/bat/zsh colors, GTK `gtk-rice/theme.css`, Qt `colors/rice.conf`, DMS `themes/rice.json`,
and `rice/theme.conf` with icon theme, cursor and wallpaper). Shared configs only point at those names, and
Neovim reads `RICE_THEME` from `theme.conf` (lackluster for mono, gruvbox otherwise).

| | mono (desktop) | gruvbox (MacBook) |
|---|---|---|
| UI | neutral greys, white accent | gruvbox dark hard, yellow accent |
| Terminal | greys; the six hues kept but nearly desaturated, so diffs and errors stay readable | gruvbox |
| Icons / cursor | Papirus-Mono-Dark / Adwaita | Gruvbox Plus (gold) / Capitaine gruvbox |
| Wallpaper | `mono/glass-dispersion.png` | `gruvbox/gruvbox-dunes.png` |

**Switch** (live, on either machine): `scripts/set-theme mono` or `scripts/set-theme gruvbox`. The choice is saved
in `~/.local/state/rice/theme`; without one, `scripts/theme` picks mono on the desktop and gruvbox on the Mac.
New terminals pick up the shell colors; restart GTK apps such as Nautilus and Firefox.

**Changing mono:** most mono files were generated from their gruvbox counterparts by `scripts/mono-from-gruvbox`
and then tuned by hand (Ghostty palette, btop, zsh highlighting, starship ramp, DMS semantic colors), so edit them
directly rather than regenerating. For more or less color in the terminal, edit the `palette = N=` lines in
`theme-mono/.config/ghostty/theme.ghostty` (1–6 and 9–14 are the hues).

**The wallpaper** is a path-traced 3D scene (Blender Cycles): a thick glass ribbon lit only by light panels the
camera can't see, with native spectral dispersion. Source: `wallpapers/.local/share/wallpapers/mono/src-glass-dispersion.py`.
`scripts/render-glass-wallpaper` re-renders it in about 2 minutes on the RTX 5080: 4096 samples per pixel,
supersampled 2x (rendered at 6880x2880, averaged down to 3440x1440 for sharper edges), denoised on the GPU, then
white-balanced (Cycles' dispersion comes out short on blue). For a quick look that leaves the wallpaper alone:
`OUT=/tmp/preview.png scripts/render-glass-wallpaper --scale 0.25 --samples 256 --supersample 1`.
Needs the official blender.org build (5.3+) in `~/.local/opt/blender`, linked as `~/.local/bin/blender`; Fedora's
RPM has no GPU rendering or native dispersion.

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
- **Wallpapers:** `ntg-gruvbox0*.png` are MIT (ntg-lol/gruvbox-wallpapers); `gruvbox-dunes`/`gruvbox-stripes` and
  `mono/glass-dispersion.png` were made for this repo. Change with Mod+Y.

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

**Moving to the theme packages (2026-12):** the gruvbox files moved into `theme-gruvbox`. After pulling, run
`cd ~/dotfiles && scripts/set-theme gruvbox` (on the desktop: `scripts/set-theme mono` and `scripts/install-themes`).
Until then DMS can't find its theme file and falls back to its default purple.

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
