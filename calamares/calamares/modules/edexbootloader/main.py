#!/usr/bin/env python3
# eDEX-OS Calamares job: CachyOS' grubcfg (and pacstrap) only act when the global storage key
# "packagechooser_bootloader" is "grub"; CachyOS sets it from a bootloader-choice page that
# eDEX-OS does not show. Without it grubcfg silently skips: no cryptdevice= on the kernel
# command line (encrypted installs drop to an emergency shell), no GRUB_ENABLE_CRYPTODISK.
import libcalamares


def pretty_name():
    return "Selecting the GRUB bootloader"


def run():
    if libcalamares.globalstorage.value("packagechooser_bootloader") != "grub":
        libcalamares.globalstorage.insert("packagechooser_bootloader", "grub")
    return None
