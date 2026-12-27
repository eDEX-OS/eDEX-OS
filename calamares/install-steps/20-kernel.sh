#!/usr/bin/env bash
# eDEX-OS install step: make the copied live tree bootable as a normal system.
# Runs on the LIVE system (not chrooted) with the target root as $1, after unpackfs and before
# Calamares' initcpio module. Shared by the Calamares shellprocess@kernel step and edex-ci-install.
set -euo pipefail
ROOT=${1:?target root}
[ -d "$ROOT/etc" ] || { echo "not a root tree: $ROOT" >&2; exit 1; }

echo "==> kernel images in $ROOT/boot:"; ls "$ROOT/boot"/vmlinuz-* 2>/dev/null || echo "    (none yet)"
[ -f "$ROOT/boot/vmlinuz-linux-cachyos" ] || cp /run/archiso/bootmnt/arch/boot/x86_64/vmlinuz-linux-cachyos "$ROOT/boot/"
# Calamares' unpackfs (rsync) stores the zero tail of vmlinuz as an implicit hole. GRUB's btrfs
# driver then stops short of the file end ("premature end of file", no boot). Rewrite every
# boot file without holes.
for f in "$ROOT"/boot/vmlinuz-* "$ROOT"/boot/*-ucode.img; do
    [ -f "$f" ] || continue
    cp --sparse=never --preserve=mode,ownership,timestamps "$f" "$f.dense" && mv -f "$f.dense" "$f"
done

# Encrypted root with /boot inside it: GRUB must unlock LUKS itself, and grub-install refuses
# ("attempt to install to encrypted disk without cryptodisk enabled") unless this is set.
# Calamares' grubcfg leaves the stock commented line alone, so enable it here.
root_src=$(findmnt -nvo SOURCE "$ROOT" 2>/dev/null || true)
boot_src=$(findmnt -nvo SOURCE "$ROOT/boot" 2>/dev/null || true)
if [ -n "$root_src" ] && grep -qx crypt <<<"$(lsblk -nso TYPE "$root_src" 2>/dev/null)" && [ -z "$boot_src" ] && [ -f "$ROOT/etc/default/grub" ]; then
    if grep -q '^#\?GRUB_ENABLE_CRYPTODISK=' "$ROOT/etc/default/grub"; then
        sed -i 's/^#\?GRUB_ENABLE_CRYPTODISK=.*/GRUB_ENABLE_CRYPTODISK=y/' "$ROOT/etc/default/grub"
    else
        echo 'GRUB_ENABLE_CRYPTODISK=y' >> "$ROOT/etc/default/grub"
    fi
    echo "==> encrypted root: GRUB_ENABLE_CRYPTODISK=y"
fi

# Live-only initramfs configuration goes away; the stock linux-cachyos preset comes back.
rm -f "$ROOT/etc/mkinitcpio.conf.d/archiso.conf"
sed 's|%PKGBASE%|linux-cachyos|g' "$ROOT/usr/share/mkinitcpio/hook.preset" > "$ROOT/etc/mkinitcpio.d/linux-cachyos.preset"
rm -f "$ROOT/boot/initramfs-linux-cachyos.img"
# Nothing from the live boot must leak into the installed system.
rm -f "$ROOT/etc/systemd/system/etc-pacman.d-gnupg.mount" "$ROOT/etc/systemd/system/multi-user.target.wants/pacman-init.service" "$ROOT/etc/systemd/system/pacman-init.service"
rm -f "$ROOT/etc/systemd/system/multi-user.target.wants/edex-setup-live.service" "$ROOT/etc/systemd/system/graphical.target.wants/edex-ci-report.service" "$ROOT/etc/systemd/system/multi-user.target.wants/edex-ci-install.service"
rm -f "$ROOT/etc/pacman.d/hooks/uncomment-mirrors.hook" "$ROOT/etc/pacman.d/hooks/zzzz99-remove-custom-hooks-from-airootfs.hook"
rm -f "$ROOT/etc/motd" "$ROOT/etc/issue"
rm -f "$ROOT/etc/systemd/system/greetd.service.d/live.conf"
rmdir "$ROOT/etc/systemd/system/greetd.service.d" 2>/dev/null || true
rm -f "$ROOT/etc/ssh/sshd_config.d/10-edex-live.conf"
# The live medium masks networkd/resolved outright; installed systems only disable them (services-systemd).
for u in systemd-networkd.service systemd-networkd.socket systemd-networkd-wait-online.service systemd-networkd-varlink.socket systemd-networkd-resolve-hook.socket systemd-resolved.service systemd-resolved-varlink.socket systemd-resolved-monitor.socket; do
    [ -L "$ROOT/etc/systemd/system/$u" ] && [ "$(readlink "$ROOT/etc/systemd/system/$u")" = /dev/null ] && rm -f "$ROOT/etc/systemd/system/$u"
done
# Persistent journal on installed systems.
rm -f "$ROOT/etc/systemd/journald.conf.d/50-edex-live.conf"
rm -f "$ROOT/etc/systemd/logind.conf.d/50-edex-live.conf"
# The keyring initialised on the live system is copied over so pacman works right away.
if [ -d /etc/pacman.d/gnupg ] && [ ! -e "$ROOT/etc/pacman.d/gnupg/pubring.kbx" ]; then
    rm -rf "$ROOT/etc/pacman.d/gnupg"
    cp -a /etc/pacman.d/gnupg "$ROOT/etc/pacman.d/gnupg"
fi
# Drivers the live session already fetched with chwd (edex-gpu-drivers) are reused, so the
# post-install chwd run needs little or no download.
if compgen -G "/var/cache/pacman/pkg/*.pkg.tar.zst" >/dev/null; then
    mkdir -p "$ROOT/var/cache/pacman/pkg" "$ROOT/var/lib/pacman/sync"
    cp -n /var/cache/pacman/pkg/*.pkg.tar.zst "$ROOT/var/cache/pacman/pkg/" 2>/dev/null || true
    cp -n /var/lib/pacman/sync/*.db "$ROOT/var/lib/pacman/sync/" 2>/dev/null || true
    echo "==> seeded the package cache from the live session"
fi
echo "==> kernel step done"
