#!/bin/sh
# From ROM root: sh device/oneplus/benz/camera/sr-models/import.sh /path/to/stock/odm
# Use the same benz firmware as the camera SDK. Never substitute another device's models.
set -eu
src=${1:?Supply extracted benz stock odm directory}/lib64
dst=$(dirname "$(realpath "$0")")
vendor=vendor/oneplus/benz/proprietary/odm/lib64
for sdk in libsdk_sr_ref.so libsdk_sr.so; do
    cmp "$src/$sdk" "$vendor/$sdk" || { echo "Stock SDK mismatch: $sdk"; exit 1; }
done
for f in sr_models.bin sr_ref_models.bin; do
    test -s "$src/$f" || { echo "Missing stock $f"; exit 1; }
    test ! -e "$dst/$f" && test ! -L "$dst/$f" || { echo "Already exists: $dst/$f"; exit 1; }
    report=$(LC_ALL=C readelf -h -l -d "$src/$f" 2>&1) || exit 1
    case "$report" in *"Error:"*|*"Warning:"*) echo "Invalid ELF: $f"; exit 1;; esac
    printf '%s\n' "$report" | grep -Eq 'Machine: +AArch64' || { echo "Unexpected model format: $f"; exit 1; }
    printf '%s\n' "$report" | grep -Eq 'Type: +DYN ' || exit 1
done
if cmp -s "$src/sr_models.bin" "$src/sr_ref_models.bin"; then
    echo "Refusing duplicate model data"
    exit 1
fi
for f in sr_models.bin sr_ref_models.bin; do
    install -m 0644 "$src/$f" "$dst/$f"
    cmp "$src/$f" "$dst/$f"
done
sha256sum "$dst"/*.bin
