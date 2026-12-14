# SPDX-FileCopyrightText: Johannes Meyer zum Alten Borgloh
# SPDX-License-Identifier: GPL-2.0-only
#
# LVM boot image for the OnePlus Ace 2 / 11R (udon): builds hybris-boot.img
# (flashed to boot_a) and hybris-recovery.img (USB telnet debug shell; flashed
# to boot_a by hand, never to recovery_a).
#
# Does NOT build vendor_boot.img: droid-hal-udon ships the Android-built
# vendor_boot.img (dtb, cmdline, bootconfig and first-stage modules).
#
# rpm expands macros in comments too, so no comment in this file may contain a
# percent sign.

%define device udon

# Boot header v4 matching BoardConfigCommon.mk (BOOT_SECURITY_PATCH 2026-11-01).
%define mkbootimg_cmd mkbootimg --header_version 4 --os_version 16.0.0 --os_patch_level 2026-11 --kernel %{kernel} --ramdisk %{initrd} --output

%define root_part_label userdata
%define lvm_root_size 10000

# vendor_boot's ramdisk is LZ4-compressed (BOARD_RAMDISK_USE_LZ4 := true).
%define initrd_use_lz4 1

%define display_brightness_path /sys/class/backlight/panel0-backlight/brightness
%define display_brightness 1024

BuildRequires:  python3-base
BuildRequires:  busybox-static >= 1.36.1+git9

%define udon_dhd_vr %(rpm -q --qf '[%%{version}-%%{release}]' droid-hal-%{device}-kernel 2>/dev/null | grep -v 'is not installed' || :)
%if "%{udon_dhd_vr}" != ""
Requires:       droid-hal-%{device}-vendor_boot = %{udon_dhd_vr}
Requires:       droid-hal-%{device}-kernel-dtbo = %{udon_dhd_vr}
Requires:       droid-hal-%{device}-vendor_dlkm = %{udon_dhd_vr}
Requires:       droid-hal-%{device}-system_dlkm = %{udon_dhd_vr}
%endif

%define img_boot_release %(date +'%%Y%%m%%d%%H%%M')

%include initrd-udon/droid-hal-device-img-boot.inc
