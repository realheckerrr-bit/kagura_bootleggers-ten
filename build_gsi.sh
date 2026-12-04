#!/usr/bin/env bash
set -euo pipefail

# Builds BootleggersOS 10 (qiDroid ARM64 AB GSI) + kagura Treble NOSYSTEM base
# Usage: ./build_gsi.sh [output_dir]

OUT_DIR="${1:-/mnt/i/codex/bootlegger_10_kagura}"
WORK="$OUT_DIR/gsi_work"
OUT="$OUT_DIR/BootleggersROM-10-UNOFFICIAL-kagura-GSI.zip"
GSI_URL="https://sourceforge.net/projects/treblerom/files/qiDroid/2020.10.21/qidroid-v224-201021-arm64-bgN.img.xz/download"
BASE_URL="https://github.com/realheckerrr-bit/kagura_bootleggers-ten/releases/download/v10.0-sar/aosp_f8331_10.0_2020-02-19-TREBLE-NOSYSTEM-NIGHTLY.zip"
BASE_ZIP="$OUT_DIR/aosp_f8331_10.0_2020-02-19-TREBLE-NOSYSTEM-NIGHTLY.zip"
if [ -f "/mnt/j/agy/karura_bootleggers10/aosp_f8331_10.0_2020-02-19-TREBLE-NOSYSTEM-NIGHTLY.zip" ]; then
    BASE_ZIP="/mnt/j/agy/karura_bootleggers10/aosp_f8331_10.0_2020-02-19-TREBLE-NOSYSTEM-NIGHTLY.zip"
fi

mkdir -p "$OUT_DIR" "$WORK/zip_out"

if [ ! -f "$BASE_ZIP" ]; then
    echo "[*] Downloading kagura Treble NOSYSTEM base..." >&2
    curl -fL --progress-bar "$BASE_URL" -o "$BASE_ZIP"
fi

if [ ! -f "$OUT_DIR/qidroid-v224-201021-arm64-bgN.img.xz" ]; then
    echo "[*] Downloading qiDroid BootleggersOS 10 ARM64 AB GSI..." >&2
    curl -fL --progress-bar "$GSI_URL" -o "$OUT_DIR/qidroid-v224-201021-arm64-bgN.img.xz"
fi

echo "[*] Extracting kagura Treble NOSYSTEM base..." >&2
unzip -qo "$BASE_ZIP" -d "$WORK/zip_out"

echo "[*] Decompressing GSI image -> system.img..." >&2
xz -dc "$OUT_DIR/qidroid-v224-201021-arm64-bgN.img.xz" > "$WORK/zip_out/system.img"

echo "[*] Writing updater-script..." >&2
cat << 'EOF' > "$WORK/zip_out/META-INF/com/google/android/updater-script"
getprop("ro.product.device") == "kagura" || abort("E3004: This package is for \"kagura\" devices; this is a \"" + getprop("ro.product.device") + "\".");

ui_print(" ");
ui_print("================================================");
ui_print("   BootleggersOS 10 (Queso) | qiDroid GSI PORT  ");
ui_print("================================================");
ui_print("  Device   : Sony Xperia XZ (kagura / F8331)    ");
ui_print("  Build    : qiDroid v224 (ARM64 AB + GApps)    ");
ui_print("  Telegram : @h3cknn                            ");
ui_print("  GitHub   : https://github.com/realheckerrr-bit");
ui_print("================================================");
ui_print(" ");

show_progress(0.650000, 0);
ui_print("[1/3] Flashing BootleggersOS 10 GSI system.img...");
package_extract_file("system.img", "/dev/block/bootdevice/by-name/system");

show_progress(0.200000, 0);
ui_print("[2/3] Flashing kagura Treble vendor (oem)...");
block_image_update("/dev/block/bootdevice/by-name/oem", package_extract_file("vendor.transfer.list"), "vendor.new.dat.br", "vendor.patch.dat") ||
  abort("E2001: Failed to update vendor image.");

show_progress(0.100000, 5);
ui_print("[3/3] Flashing kagura Android 10 boot.img...");
package_extract_file("boot.img", "/dev/block/bootdevice/by-name/boot");

show_progress(0.050000, 5);
set_progress(1.000000);
ui_print(" ");
ui_print("================================================");
ui_print("  [OK] Flash complete! Enjoy BootleggersOS 10!  ");
ui_print("================================================");
ui_print(" ");
EOF

echo "[*] Packing $OUT..." >&2
cd "$WORK/zip_out"
rm -f "$OUT"
zip -r3 "$OUT" .
ls -lh "$OUT"
