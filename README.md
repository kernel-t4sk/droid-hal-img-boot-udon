# droid-hal-img-boot-udon

LVM boot images for the Sailfish OS port to the **OnePlus Ace 2 / 11R (`udon`)**, built from `mer-hybris/hybris-initrd` (`initrd` submodule).

- `droid-hal-udon-img-boot`: `/boot/hybris-boot.img` (Boot Header v4, LZ4 ramdisk, LVM `sailfish` VG on GPT `userdata`), flashed to `boot_a`.
- `droid-hal-udon-img-recovery`: `/boot/hybris-recovery.img` (USB RNDIS + telnet debug shell), flashed to `boot_a` manually for recovery/bring-up.

## Build

Checked out at `$ANDROID_ROOT/hybris/mw/droid-hal-img-boot-udon` and built after every `build_packages.sh -d`:

```sh
rpm/dhd/helpers/build_packages.sh -o -N --mw=droid-hal-img-boot-udon
```

Verify initrd overrides after any submodule update:

```sh
sh tools/check-initrd-overrides.sh
```
