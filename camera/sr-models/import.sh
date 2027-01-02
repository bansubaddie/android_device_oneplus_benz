#!/bin/sh
# From ROM root: sh device/oneplus/benz/camera/sr-models/import.sh ../benz-sr-models.zip
# Also accepts an extracted stock odm directory. CPH2613_16.0.5.1302(EX01).
set -eu
input=${1:?Supply the stock model ZIP or extracted ODM directory}
dst=$(dirname "$(realpath "$0")")
vendor=vendor/oneplus/benz/proprietary/odm/lib64

# Keep existing vendor libraries. Verify them against the tested camera SDK.
(cd "$vendor" && sha256sum -c - <<'HASHES'
92ae753be5d78ef5bda519f2d0f69d41b981c00fafe4e7e844ed6534a3b93755  lib_sr_models.so
35fa58168fb913a2d68f91a5f481fb7090cd52e7d2e052d9a20191c1ea996dae  libsdk_sr.so
f233b7ff791e4d3b584859cfe938b2b2a629479bd3eb2073bc296311f80eb33e  libsdk_sr_ref.so
HASHES
)
if [ -d "$input" ]; then
    src="$input/lib64"
    for sdk in libsdk_sr_ref.so libsdk_sr.so; do
        cmp "$src/$sdk" "$vendor/$sdk" || exit 1
    done
else
    src=$(mktemp -d)
    trap 'rm -f "$src/sr_models.bin" "$src/sr_ref_models.bin"; rmdir "$src"' EXIT
    for f in sr_models.bin sr_ref_models.bin; do
        unzip -p "$(realpath "$input")" "$f" > "$src/$f"
    done
fi

# sr_models.bin and lib_sr_models.so share a SONAME but have different contents.
(cd "$src" && sha256sum -c - <<'HASHES'
d078899e4a421f2f7c8fc2ce13ee76880b1738bfdb6a550576d23c4b07f62944  sr_models.bin
6d75602cbe139b105e0123db2cb37fdeb45443632c616f7a00e9ae82b6ab940a  sr_ref_models.bin
HASHES
)
for f in sr_models.bin sr_ref_models.bin; do
    test -s "$src/$f" || { echo "Missing stock $f"; exit 1; }
    test ! -L "$dst/$f" || exit 1
    if [ -e "$dst/$f" ]; then
        test -f "$dst/$f" && cmp -s "$src/$f" "$dst/$f" || { echo "Conflicting file: $dst/$f"; exit 1; }
    fi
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
    test -e "$dst/$f" || install -m 0644 "$src/$f" "$dst/$f"
    cmp "$src/$f" "$dst/$f"
done
sha256sum "$dst"/*.bin

