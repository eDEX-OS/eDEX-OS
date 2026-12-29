# Changelog

## 2.1.5 — 2026-12-28

Ships **eDEX-DE 4.16.7** (from 4.16.6).

* **eDEX Link relay:** after a new pairing, until the phone first uses the relay, the laptop asks
  the relay whether the pair is ready once a minute instead of every 2 seconds.

## 2.1.4 — 2026-12-27

Ships **eDEX-DE 4.16.6** (from 4.16.4).

* **eDEX Link relay:** the relay connection no longer drops and reconnects every 90 seconds while
  the phone is away (keepalive every 60 s, inside the proxy's idle timeout).
* **eDEX Link diagnostics:** each link that ends logs its duration, frame counts and why it ended.

## 2.1.3 — 2026-12-27

Ships **eDEX-DE 4.16.4** (from 4.15.0).

* **eDEX Link 1.2** (with the eDEX Launcher's Link 1.2 on the phone): keepalive in step with the
  phone, a Link mark in the bar, Link app panes for devices, calls, transfers, phone media in the
  MEDIA panel, and an eDEX Link section in Settings.
* **Pairing:** pair again at any time (PHONE panel, Link app, Settings → Bluetooth → eDEX Link),
  the `edexlink://pair` link shown as text with COPY PAIRING LINK, and Forget this phone in Settings.
* All eDEX-DE 4.15.1–4.16.4 fixes; see eDEX-DE's changelog.

## 2.1.2 — 2026-12-26

Encrypted installs with the graphical installer work end to end (tested in QEMU: install with
"Encrypt system", one passphrase at boot, eDEX greeter).

* **Fix: grubcfg never ran.** CachyOS' grubcfg only acts when the bootloader choice
  (`packagechooser_bootloader`) is GRUB, and eDEX-OS shows no such page, so `/etc/default/grub`
  was never configured: no `cryptdevice=` (encrypted installs dropped to an emergency shell), no
  `GRUB_ENABLE_CRYPTODISK` (grub-install refused to install to an encrypted disk), no eDEX kernel
  parameters. A small `edexbootloader` job now sets it; the kernel step also enables cryptodisk.
* **Fix: second passphrase prompt for encrypted swap.** The LUKS keyfile is created before fstab
  writes `/etc/crypttab`, and crypttab uses plain `luks` options (no Debian-only `keyscript`).

## 2.1.1 — 2026-12-26

* **Fix: systems installed with the graphical installer did not boot.** Calamares copies the live
  tree with rsync, which stored the zero tail of `vmlinuz` as a btrfs hole; GRUB's btrfs driver
  then read the kernel 512 bytes short ("premature end of file"). The kernel step now rewrites the
  boot files without holes. (The unattended install path was not affected.)

## 2.1.0 — 2026-12-26

Ships **eDEX-DE 4.15.0** and the package set chosen for the eDEX-OS USB stick.

* **eDEX-DE 4.15.0** (from 4.13.1): Wispr dictation in the Aetheris window and sidebar, Aetheris
  stop controls and resizable panels, many fixes; see eDEX-DE's changelog.
* **Proton apps:** Proton Pass and Proton Mail (CachyOS repository) and the unofficial Proton
  Drive client `proton-drive-for-linux-bin` (AUR, pinned).
* **New package `edex-os-portable-tools`:** `hostdrives` lists, mounts (`/mnt/host`), unlocks
  (LUKS, BitLocker) and unmounts the other drives of the computer, and clears Windows Fast Startup
  only after you type YES; "Host Drives" and "Host Files (root)" launcher entries; a polkit rule
  lets the active local wheel user mount and unlock drives without a password (formatting still
  asks); udiskie automounts removable drives in the eDEX-DE session.
* **Host-drive and rescue tools:** NILFS, UDF, mtools, APFS (`apfsprogs`, `linux-apfs-rw-dkms`),
  gvfs-smb, TestDisk, GParted, hdparm; from the AUR (pinned): dislocker, hfsprogs, apfs-fuse-git,
  libfvde-git, nwipe.
* **Tor and privacy tools:** Tor Browser launcher, OnionShare, proxychains-ng, VeraCrypt, mat2,
  BleachBit, wireshark-cli, aircrack-ng, GnuPG, age, YubiKey Manager, libfido2.
* **Drivers for more machines:** Marvell Wi-Fi and NVIDIA (nouveau) firmware, Intel VA-API
  (`intel-media-driver`, `libva-intel-driver`), Broadcom STA Wi-Fi (`broadcom-wl-dkms`),
  switcheroo-control, bolt (Thunderbolt), iio-sensor-proxy, fwupd, usbmuxd, ModemManager,
  usb_modeswitch, and `mesa-utils`, `vulkan-tools`, `libva-utils` for diagnostics.
* **Laptop parity:** aria2, pv, QEMU (`qemu-base`, `qemu-ui-gtk`, `edk2-ovmf`).
* **Live ISO:** udiskie automounting is masked in the live session, so it cannot grab a disk the
  installer has just partitioned; installed systems keep it.

## 2.0.0 — 2026-12-24

**eDEX-OS is now the same system as the reference eDEX-OS laptop**, with eDEX-DE 4.13.1.

* **eDEX-DE 4.13.1** (from 3.3.1): eDEX Link (your Android phone on the desktop over LAN,
  Bluetooth, Tailscale or an end-to-end encrypted relay), the Aetheris sidebar and app, Bluetooth
  pairing with on-screen confirmation, Brave themed to the eDEX accent, Wispr Flow dictation,
  screen recording and much more; see eDEX-DE's changelog.
* **The laptop's software, pre-installed:** Brave, VS Code, OnlyOffice, Thunderbird, Signal,
  Telegram, Discord, qBittorrent, mpv and VLC, Dolphin, Gwenview, Okular, KDE Partition Manager,
  Meld; Steam, Heroic, Prism Launcher, GameMode, MangoHud and 32-bit Vulkan; Moonlight and Parsec;
  GitHub CLI, git-lfs, Neovim, micro, OpenJDK 8/17/21, MinGW-w64, kernel headers; CUPS with
  HPLIP, Gutenprint and Foomatic drivers, SANE scanning; Avahi/mDNS, OpenConnect VPN, rclone,
  nmap, snapper; Noto CJK, Fira, Liberation and Open Sans fonts.
* **Services as on the laptop:** printing (CUPS, cups-browsed), Avahi, and the SSH server are
  enabled on installed systems (the firewall still only lets inbound traffic in over Tailscale);
  GameMode, GNOME Keyring and xdg-user-dirs run for every user.
* As on the laptop, the login screen unlocks GNOME Keyring / KWallet with your password, and
  `.local` names resolve through Avahi (nss-mdns).
* **zsh with Oh My Zsh is the default shell** (theme darkblood, git plugin); fish stays installed.
* Brave comes from `brave-bin` and is the default browser (replaces Brave Origin).
* NVIDIA drivers are still chosen per machine by `chwd`.
* The installer starts again: `edex-os-boost-compat` now carries the Boost 1.92 and KPMcore 13
  (26.08) runtimes that the current CachyOS Calamares build needs.
* Packages built from a checkout with a strict umask no longer ship unreadable files (DNS failed
  to start because dnscrypt-proxy could not read its resolver list).
* The Tor modes (`edex-tor-mode`, `edex-tor-bridges`, `edex-tor-mode.service`) now come from
  eDEX-DE, which runs its own `edex-tor.service`; eDEX-OS no longer ships its copies or a
  `tor.service` override. Behaviour is unchanged: off by default, socks5, fail-closed transparent.
* **The ISO is about 5 GB**, more than GitHub's 2 GiB file limit, so the release attaches it in
  parts: `cat edex-os-x86_64-2.0.0.iso.part* > edex-os-x86_64-2.0.0.iso`, then check it against
  the `.sha256`. Installing needs a 32 GB disk.

## 1.4.2 — 2026-10-08

* **Hardware drivers install themselves (CachyOS `chwd -a`), including NVIDIA's driver**, which
  does not fit on the ISO:
  * on the live USB, `edex-gpu-drivers.service` waits in the background for internet, runs chwd
    once and shows a notification;
  * the installer copies what the live session downloaded into the new system and runs chwd
    there (step "hardware drivers");
  * if the installer had no internet, the installed system does it on its first boot with a
    network and asks for a restart afterwards.
  `sudo chwd -a` repeats it by hand. Automated tests (`edex.ci`) skip it.
* CI: AUR downloads fall back to GitHub's AUR mirror; package artifacts upload as a tarball; the
  eDEX-DE bump job no longer fails when Actions may not open pull requests; AUR publishing in
  eDEX-DE retries.

## 1.4.1 — 2026-10-02

Ships eDEX-DE 3.3.1.

* **Hardware GPU drivers:** `vulkan-radeon`, `vulkan-intel` and `vulkan-nouveau` are installed.
  Without them, an NVIDIA RTX card on nouveau had no working OpenGL (Mesa runs it on NVK), so the
  live session and the login screen could not start on machines with that card (seen on a
  Ryzen 7950X + GeForce desktop), and eDEX-DE drew with the CPU even on AMD and Intel GPUs.
* **Login never ends at a console:** if the graphical login cannot start, it retries on the GPUs
  that have a monitor attached and then falls back to a text login (tuigreet) that still starts
  eDEX-DE. The session retries Hyprland the same way.

## 1.4.0 — 2026-10-02

Ships eDEX-DE 3.3.0.

* **GPU and temperature monitoring** in the system panel for every GPU, and memory shown as the
  eDEX-UI point grid.
* **ranger is the file manager:** SUPER+E, the file panel's RANGER button and folders opened from
  any app start ranger in an eDEX terminal tab. Preview helpers (highlight, atool, poppler,
  mediainfo, ffmpegthumbnailer) are installed; nemo stays available.
* **Login screen** redesigned in the shell's style, in each user's own theme.
* No more "XDG_CURRENT_DESKTOP managed externally" warning from Hyprland at login.

## 1.3.0 — 2026-10-01

Ships eDEX-DE 3.2.0.

* **Software:** Flatpak with Flathub configured system-wide, GNOME Software (Flatpak and pacman
  packages through PackageKit), KDE Discover (Flatpak), Homebrew (`brew` bootstraps itself into
  `/home/linuxbrew/.linuxbrew` on first run; shells pick it up afterwards), Brave Origin as the
  default browser.
* **paru works:** the AUR `paru-bin` build was linked against an older libalpm and failed to start;
  `yay` and `paru` now come from the CachyOS repository, built against the shipped pacman.
* **Themed apps:** Qt 6 (qt6ct), GTK 3/4 (adw-gtk3, libadwaita colours) and KDE/Kirigami apps use
  the eDEX colours, font and Papirus-Dark icons.
* **Privacy panel:** Tor and Tailscale show their real state in the live session; WireGuard tunnels
  can be created and managed.
* eDEX Settings and eDEX Privacy appear in app search.
* **Window controls:** apps get minimize (into a tab in the centre panel), maximize (full width,
  controls stay visible) and close buttons in the centre tab strip.
* Smaller live initramfs (no `kms` hook: GPU drivers load from the root image) and no Qt 5 Wayland
  or Breeze icons, keeping the ISO under GitHub's 2 GiB limit.
* The live session's writable overlay is half of RAM instead of 256 MB, so installing with
  pacman, the AUR helpers, Flatpak or Homebrew in the live session no longer runs out of space.
* Local package builds no longer reuse stale versions.

## 1.2.0 — 2026-09-30

Ships eDEX-DE 3.1.0.

* **Keyboard and mouse work in the live session and on installed systems** (the shell and the
  greeter never picked up the input devices); the terminal has focus from login.
* Tapping the Windows key opens the launcher; SUPER+Return shows and focuses the terminal.
* Workspace buttons, Log out, launching apps and screen blanking work with Hyprland 0.56.
* The on-screen keyboard is off by default (a setting for touchscreens).
* Much lower idle CPU, especially without a GPU driver (VMs).
* Releases can be started from the Actions tab (Build ISO with `release_tag`); publishing now waits
  for the boot and install tests. Release notes take only the matching changelog section.

Tested in QEMU: live boot (UEFI and BIOS), typing and launcher in the live session, unattended
install booting both ways.

## 1.1.0 — 2026-09-29

Same build as 1.0.0 (CI fixes for the release: git in the build container, `CAP_NET_ADMIN` for the
nft lint, `bsdtar` for the boot test, xz-compressed root image to fit GitHub's 2 GiB asset limit).

## 1.0.0 — 2026-09-29

First stable release: everything in 1.0.0-rc.1, plus

* Installer: post-install now runs before the live-only packages are removed (the script ships in one
  of them), in Calamares and in the CI install test.
* dnscrypt-proxy starts offline: a signed resolver list pinned to a dnscrypt-resolvers commit seeds its
  cache, so DNS works when the list cannot be downloaded (refresh with
  `scripts/update-dnscrypt-resolvers.sh`).
* `edex-os-boost-compat` supplies the Boost 1.91 libraries `cachyos-calamares` is linked against (live
  medium only).
* The ISO fits GitHub's 2 GiB release-asset limit (xz-compressed root image).
* CI fixes: the ISO build installs git before using it; the nft lint runs with `CAP_NET_ADMIN`.

Tested: live boot (UEFI and BIOS) and unattended install to disk booting both ways in QEMU. Not yet
tested on real hardware: GPU drivers, Tor/Tailscale end to end, fingerprint login.

## 1.0.0-rc.1 — 2026-09-28

First release candidate of the rebuilt distribution.

* eDEX-DE 3 (Rust shell on Hyprland) and `edex-greeter` replace the Tauri desktop; the submodule is
  pinned and built into a local `[edex-os]` package repository during the ISO build.
* archiso profile completed: live initramfs (`archiso.conf`, `linux-cachyos.preset`), users, keyring init,
  greetd autologin, Plymouth, GRUB (UEFI) and syslinux (BIOS) menus with eDEX themes.
* Calamares configuration under `/etc/edex-os/calamares` with a working exec sequence (kernel copy,
  stock preset, btrfs subvolumes, LUKS, GRUB with EFI fallback, greetd, live cleanup, CPU-optimised
  CachyOS repositories).
* Privacy stack rewrite: `edex-tor-mode` (off/socks5/transparent, fail-closed, rollback, persisted),
  `edex-tor-bridges`, `edex-tailscale-operator`, `edex-logind-conf`, `edex-enable-cachy-repos`,
  `edex-filter` firewall without ruleset flushes, dnscrypt as the real resolver, tmpfiles/systemd drop-ins
  instead of overwriting package-owned files.
* CI: lint, package build, ISO build in an Arch container, QEMU UEFI/BIOS boot tests asserting
  `EDEX_CI` markers, unattended install test, release publishing, daily eDEX-DE bump PRs.
