#!/usr/bin/env bash
set -euo pipefail

WORK=/mnt/i/codex/bootlegger_10_kagura/port_work
OUT=/mnt/i/codex/bootlegger_10_kagura/BootleggersROM-10-UNOFFICIAL-kagura-PORT.zip

rm -rf "$WORK" "$OUT"
mkdir -p "$WORK"

echo "[*] Extracting kagura Android 10 Treble NOSYSTEM base..." >&2
unzip -q /mnt/j/agy/karura_bootleggers10/aosp_f8331_10.0_2020-02-19-TREBLE-NOSYSTEM-NIGHTLY.zip -d "$WORK"

echo "[*] Extracting BootleggersOS 10 system from z2_plus donor..." >&2
unzip -q /mnt/c/Users/realhecker/Downloads/BootleggersROM-Queue4z2_plus.4.7-MadStinky-Unshishufied-20200105-034541.zip \
    system.new.dat.br system.transfer.list system.patch.dat -d "$WORK"

echo "[*] Updating updater-script..." >&2
cat << 'EOF' > "$WORK/META-INF/com/google/android/updater-script"
getprop("ro.product.device") == "kagura" || abort("E3004: This package is for \"kagura\" devices; this is a \"" + getprop("ro.product.device") + "\".");
ui_print("Target: BootleggersOS 10 (queso) for Sony Xperia XZ (kagura)");
ui_print("Patching system image unconditionally...");
show_progress(0.650000, 0);
block_image_update("/dev/block/bootdevice/by-name/system", package_extract_file("system.transfer.list"), "system.new.dat.br", "system.patch.dat") ||
  abort("E1001: Failed to update system image.");
ui_print("Patching vendor image unconditionally...");
show_progress(0.100000, 0);
block_image_update("/dev/block/bootdevice/by-name/oem", package_extract_file("vendor.transfer.list"), "vendor.new.dat.br", "vendor.patch.dat") ||
  abort("E2001: Failed to update vendor image.");
show_progress(0.050000, 5);
package_extract_file("boot.img", "/dev/block/bootdevice/by-name/boot");
show_progress(0.200000, 10);
set_progress(1.000000);
EOF

echo "[*] Repacking $OUT..." >&2
cd "$WORK"
zip -r0 "$OUT" .
ls -lh "$OUT"
