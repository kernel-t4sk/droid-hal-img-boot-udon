#!/bin/sh
# SPDX-FileCopyrightText: Johannes Meyer zum Alten Borgloh
# SPDX-License-Identifier: GPL-2.0-only
#
# Rebuilds every override in initrd-udon/ from initrd/ + patches/initrd/*.patch
# and verifies exact agreement.

set -eu

top=$(cd "$(dirname "$0")/.." && pwd)
update=0
[ "${1:-}" = "--update" ] && update=1

if [ ! -f "$top/initrd/droid-hal-device-img-boot.inc" ]; then
    echo "initrd/ is not checked out (git submodule update --init)" >&2
    exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

status=0
for p in "$top"/patches/initrd/*.patch; do
    [ -e "$p" ] || continue
    for f in $(sed -n 's#^+++ b/##p' "$p"); do
        mkdir -p "$tmp/$(dirname "$f")"
        cp -p "$top/initrd/$f" "$tmp/$f"
    done
    if ! (cd "$tmp" && patch -p1 --quiet --no-backup-if-mismatch < "$p"); then
        echo "FAIL: $(basename "$p") does not apply to initrd/" >&2
        status=1
        continue
    fi
    for f in $(sed -n 's#^+++ b/##p' "$p"); do
        if [ $update -eq 1 ]; then
            mkdir -p "$top/initrd-udon/$(dirname "$f")"
            cp -p "$tmp/$f" "$top/initrd-udon/$f"
            echo "updated initrd-udon/$f"
        elif cmp -s "$tmp/$f" "$top/initrd-udon/$f"; then
            echo "ok: initrd-udon/$f = initrd/$f + $(basename "$p")"
        else
            echo "FAIL: initrd-udon/$f differs from initrd/$f + $(basename "$p")" >&2
            status=1
        fi
    done
done

for o in $(cd "$top/initrd-udon" && find . -type f | sed 's#^\./##'); do
    if ! grep -q -x -F "+++ b/$o" "$top"/patches/initrd/*.patch; then
        echo "FAIL: initrd-udon/$o has no patch in patches/initrd/" >&2
        status=1
    fi
done

exit $status
