# eDEX-OS

[![Build ISO](https://github.com/eDEX-OS/eDEX-OS/actions/workflows/build-iso.yml/badge.svg)](https://github.com/eDEX-OS/eDEX-OS/actions/workflows/build-iso.yml)
[![Lint](https://github.com/eDEX-OS/eDEX-OS/actions/workflows/lint.yml/badge.svg)](https://github.com/eDEX-OS/eDEX-OS/actions/workflows/lint.yml)

A privacy-focused, performance-tuned Linux distribution based on [CachyOS](https://cachyos.org/) (Arch)
whose desktop is [eDEX-DE](https://github.com/eDEX-OS/eDEX-DE): a Rust + wgpu sci-fi shell drawn on
Hyprland, with a matching greetd login screen.

## What is on the ISO

| Area | What you get |
|---|---|
| Kernel & packages | `linux-cachyos`; the installer enables the x86-64-v3/v4 CachyOS repositories your CPU supports |
| Desktop | Hyprland + eDEX-DE 4.15: terminal, file browser, dashboard, on-screen keyboard, launcher, 14-category settings, privacy panel, notifications, power menu, eDEX Link (phone on the desktop), Aetheris sidebar, `edex-greeter` under `cage` |
| Tor | `edex-tor-mode off / socks5 / transparent`: transparent mode redirects all TCP and DNS through Tor with a **fail-closed** nftables policy (LAN, DHCP and Tailscale excepted; `--strict` blocks Tailscale too) and rolls back if Tor cannot bootstrap; obfs4 (lyrebird) and Snowflake bridges; Tor Browser launcher, OnionShare, torsocks, proxychains-ng, nyx |
| Tailscale | pre-installed, your user is made the operator, exit nodes / LAN access / advertising from the privacy panel |
| VPN | WireGuard (create tunnels from the privacy panel) and OpenVPN through NetworkManager |
| DNS | dnscrypt-proxy (DNSSEC, no-log resolvers) is the system resolver; NetworkManager never rewrites `resolv.conf` |
| Firewall | nftables `edex-filter`: inbound denied, Tailscale allowed, forwarding only for Tailscale exit-node use |
| Privacy defaults | MAC randomisation, RFC 4941 IPv6 temporary addresses, no connectivity probes, kernel hardening sysctls |
| Drivers | CachyOS `chwd` installs hardware drivers automatically once there is internet (live USB, installer, or first boot), including the NVIDIA driver; pre-installed: Marvell Wi-Fi and NVIDIA firmware, Broadcom STA Wi-Fi (DKMS), Intel VA-API, hybrid-GPU switching, Thunderbolt (bolt), tablet sensors, fwupd, iPhone tethering, ModemManager |
| Installer | Calamares (CachyOS build) with an eDEX-OS configuration: btrfs subvolumes, LUKS, GRUB (UEFI + BIOS), Plymouth, greetd, live bits removed |
| Boot | GRUB (UEFI) and syslinux (BIOS) with eDEX themes, Plymouth splash, copy-to-RAM / safe-graphics / serial entries |
| Software | pacman with the Arch and CachyOS repositories, `yay` and `paru` for the AUR, Flatpak with Flathub, GNOME Software (Flatpak + pacman via PackageKit), KDE Discover (Flatpak), Homebrew (`brew` installs itself into `/home/linuxbrew/.linuxbrew` on first use) |
| Apps | the reference laptop's set: Brave (default browser), VS Code, Proton Pass, Proton Mail, Proton Drive (unofficial client), OnlyOffice, Thunderbird, Signal, Telegram, Discord, qBittorrent, mpv, VLC, Dolphin, Gwenview, Okular, Partition Manager, Meld, ranger, kitty; zsh with Oh My Zsh (default shell) and fish; Qt, GTK and KDE apps follow the eDEX theme (qt6ct, adw-gtk3, Papirus) |
| Gaming | Steam, Heroic, Prism Launcher, GameMode, MangoHud, 32-bit Mesa/Vulkan, Moonlight, Parsec |
| Development | git, git-lfs, GitHub CLI, Neovim, micro, OpenJDK 8/17/21, MinGW-w64, base-devel, kernel headers, QEMU with OVMF |
| Host drives & rescue | `hostdrives` lists and mounts the other drives of the computer under `/mnt/host` (NTFS, FAT/exFAT, HFS+, APFS, ext4/btrfs/xfs/f2fs, LVM, RAID; unlocks LUKS and BitLocker); udiskie automounts removable drives; dislocker, hfsprogs, APFS (apfs-fuse, linux-apfs-rw), FileVault (libfvde), TestDisk, GParted, smartmontools, nwipe |
| Privacy & security tools | VeraCrypt, mat2, BleachBit, GnuPG, age, YubiKey Manager, libfido2, Wireshark (CLI), nmap, aircrack-ng, macchanger |
| Printing | CUPS (enabled), cups-browsed, HPLIP, Gutenprint, Foomatic, SANE + airscan, Avahi/mDNS |
| Extras | pipewire, bluetooth, fprintd, power-profiles-daemon, SSH server (enabled; reachable over Tailscale only), snapper, rclone, aria2, pv |

Live medium: user `liveuser` (no password, passwordless sudo), root password `edex`. The desktop starts
automatically; press the **INSTALL** button in the top bar, run `edex-install`, or pick "Install eDEX-OS"
from the launcher.

## Build

Everything is built from this checkout inside an `archlinux:latest` container: the packages (including
eDEX-DE from the `desktop/` submodule and pinned AUR packages) go into a local `[edex-os]` repository,
then `mkarchiso` builds the ISO.

```bash
git clone --recurse-submodules https://github.com/eDEX-OS/eDEX-OS.git && cd eDEX-OS
docker run --rm --privileged --device /dev/fuse -v "$PWD:/workspace" -w /workspace archlinux:latest \
    bash scripts/ci-build-iso.sh
ls out/            # edex-os-*.iso + checksums, out/repo/ with the packages
```

The ISO is about 5 GB. GitHub releases attach it in parts (`scripts/split-iso.sh`); join them with
`cat edex-os-x86_64-<version>.iso.part* > edex-os-x86_64-<version>.iso` and check the `.sha256`.

On a CachyOS/Arch host `./buildiso.sh` runs the same script with sudo. Needs about 30 GB of disk and
network access to the Arch, CachyOS and AUR mirrors.

## Test

```bash
scripts/lint.sh                     # shellcheck, yamllint, nft syntax, package list sanity
scripts/test-iso.sh --mode both     # QEMU UEFI + BIOS boot: EDEX_CI: boot-ok / installer-ok / shell-ok
scripts/test-install.sh             # unattended install to a virtual disk, then boot it UEFI + BIOS
sudo tests/privacy/tor-mode-test.sh # on a live system: fail-closed policy, rollback, Tor exit check
```

CI runs all of these on every push (`build-iso.yml`), builds the packages on package changes
(`packages.yml`), and publishes tagged builds with checksums once the boot and install tests pass. `bump-desktop.yml` opens a
pull request when eDEX-DE has a new release tag.

## Repository layout

```
desktop/                 git submodule → eDEX-OS/eDEX-DE (built into the edex-de package)
iso/                     archiso profile: profiledef.sh, packages.x86_64, pacman.conf.in, airootfs/, grub/, syslinux/
packages/                PKGBUILDs built from this tree (see packages/README.md)
system-settings/         edex-os-settings: /etc/edex-os/{nftables.conf,dnscrypt-proxy.toml}, helpers, units, polkit (Tor modes come with edex-de)
live/                    edex-os-live: live autologin, live user setup, CI hooks
calamares/               edex-os-calamares-config: /etc/edex-os/calamares, edex-install, install-steps/
packaging/greetd/        edex-os-greetd-config
packaging/portable-tools/ edex-os-portable-tools: hostdrives, polkit rules, udiskie user service, launcher entries
branding/                src/*.svg → generated artwork (scripts/make-artwork.sh); Plymouth + GRUB themes
scripts/                 ci-build-iso.sh, build-packages.sh, make-artwork.sh, test-iso.sh, test-install.sh, lint.sh
tests/privacy/           nft lint and the live Tor-mode test
docs/                    building, testing, architecture, installer, privacy
```

## Privacy semantics

* **Tor off** (default): nothing is routed through Tor; eDEX's `edex-tor.service` is stopped.
* **socks5**: Tor listens on `127.0.0.1:9050`; only applications configured to use it are anonymised.
* **transparent**: `edex-tor-mode transparent` writes `/etc/tor/torrc.d/50-transparent.conf`, loads the
  `inet edex-tor` table (TCP → TransPort 9040, DNS → DNSPort 5353, everything else dropped), waits for Tor
  to bootstrap and rolls back to socks5 on timeout. The mode persists across reboots (`edex-tor-mode.service`
  loads the drop policy *before* Tor starts, so there is no fail-open window). Tailscale keeps working unless
  `--strict` is used; LAN and DHCP are always allowed.
* Tailscale as an exit node forwards only through `tailscale0`; the baseline firewall never forwards
  anything else.
* DNS always goes to dnscrypt-proxy (or Tor's DNSPort in transparent mode); `/etc/resolv.conf` is a
  symlink installed by tmpfiles and NetworkManager runs with `dns=none`.

## Known limitations

* No Secure Boot (shim/MOK) support; disable Secure Boot or enrol your own keys.
* NVIDIA: the live session draws with the open-source driver (nouveau + NVK) even after chwd has
  fetched NVIDIA's driver, since the running kernel module cannot be swapped; the installed system
  boots with NVIDIA's driver. Without internet during and after installation, run `sudo chwd -a`.
* The installer is the CachyOS Calamares build. It is currently linked against Boost 1.92 and KPMcore 13 while
  Arch ships newer ones, so the live medium carries `edex-os-boost-compat` (those runtimes and KPMcore's plugins from the Arch archive,
  checksum-pinned, in a private library directory used only by `edex-install`; removed on install). Drop it
  once CachyOS rebuilds Calamares; the boot test's `installer-ok` marker checks that the installer links.
* Tor transparent mode + Tailscale: Tailscale traffic bypasses Tor by design (WireGuard cannot go through
  Tor); use `--strict` if that matters.
* ARM images and X11 sessions are out of scope.

## License

GPL-3.0. eDEX-OS is not affiliated with CachyOS or Arch Linux.
