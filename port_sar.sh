#!/usr/bin/env bash
set -euo pipefail

WORK=/mnt/i/codex/bootlegger_10_kagura/port_work
SAR_WORK=/mnt/i/codex/bootlegger_10_kagura/sar_work
OUT=/mnt/i/codex/bootlegger_10_kagura/BootleggersROM-10-UNOFFICIAL-kagura-SAR.zip
DONOR_ZIP=/mnt/c/Users/realhecker/Downloads/BootleggersROM-Queue4z2_plus.4.7-MadStinky-Unshishufied-20200105-034541.zip
BASE_ZIP=/mnt/j/agy/karura_bootleggers10/aosp_f8331_10.0_2020-02-19-TREBLE-NOSYSTEM-NIGHTLY.zip

rm -rf "$SAR_WORK" "$OUT"
mkdir -p "$SAR_WORK/mnt_src" "$SAR_WORK/mnt_dst" "$SAR_WORK/ramdisk" "$SAR_WORK/zip_out"

echo "[*] Downloading sdat2img.py..." >&2
curl -fsSL https://raw.githubusercontent.com/xpirt/sdat2img/master/sdat2img.py -o "$SAR_WORK/sdat2img.py"

echo "[*] Extracting kagura base..." >&2
unzip -q "$BASE_ZIP" -d "$SAR_WORK/zip_out"

echo "[*] Extracting donor system & boot.img..." >&2
unzip -q "$DONOR_ZIP" system.new.dat.br system.transfer.list boot.img -d "$SAR_WORK"

echo "[*] Decompressing system.new.dat.br..." >&2
brotli -d "$SAR_WORK/system.new.dat.br" -o "$SAR_WORK/system.new.dat"

echo "[*] Converting sdat2img -> system_nonsar.img..." >&2
python3 "$SAR_WORK/sdat2img.py" "$SAR_WORK/system.transfer.list" "$SAR_WORK/system.new.dat" "$SAR_WORK/system_nonsar.img"
rm -f "$SAR_WORK/system.new.dat" "$SAR_WORK/system.new.dat.br" "$SAR_WORK/system.transfer.list"

echo "[*] Extracting z2_plus ramdisk for SAR rootfs..." >&2
cd "$SAR_WORK/ramdisk"
abootimg -x "$SAR_WORK/boot.img" >/dev/null
gzip -dc initrd.img | cpio -id --quiet 2>/dev/null || true
rm -f bootimg.cfg zImage initrd.img "$SAR_WORK/boot.img"

echo "[*] Creating SAR system.img..." >&2
SRC_SIZE_MB=$(du -m "$SAR_WORK/system_nonsar.img" | cut -f1)
DST_SIZE_MB=$((SRC_SIZE_MB + 256))
truncate -s "${DST_SIZE_MB}M" "$SAR_WORK/zip_out/system.img"
mke2fs -t ext4 -F -L system "$SAR_WORK/zip_out/system.img" >/dev/null

mount -o loop,ro "$SAR_WORK/system_nonsar.img" "$SAR_WORK/mnt_src"
mount -o loop,rw "$SAR_WORK/zip_out/system.img" "$SAR_WORK/mnt_dst"

# Copy SAR rootfs from ramdisk
cp -a "$SAR_WORK/ramdisk/." "$SAR_WORK/mnt_dst/"
# Ensure /system exists and copy non-SAR system into /system
mkdir -p "$SAR_WORK/mnt_dst/system"
cp -a "$SAR_WORK/mnt_src/." "$SAR_WORK/mnt_dst/system/"

umount "$SAR_WORK/mnt_src"
umount "$SAR_WORK/mnt_dst"
rm -f "$SAR_WORK/system_nonsar.img"

echo "[*] Shrinking system.img..." >&2
e2fsck -fy "$SAR_WORK/zip_out/system.img" >/dev/null || true
resize2fs -M "$SAR_WORK/zip_out/system.img" >/dev/null

echo "[*] Writing beautiful updater-script..." >&2
cat << 'EOF' > "$SAR_WORK/zip_out/META-INF/com/google/android/updater-script"
getprop("ro.product.device") == "kagura" || abort("E3004: This package is for \"kagura\" devices; this is a \"" + getprop("ro.product.device") + "\".");

ui_print(" ");
ui_print("================================================");
ui_print("   ____              _   _                      ");
ui_print("  | __ )  ___   ___ | |_| | ___  __ _  __ _  ___ ");
ui_print("  |  _ \ / _ \ / _ \| __| |/ _ \/ _` |/ _` |/ _ \");
ui_print("  | |_) | (_) | (_) | |_| |  __/ (_| | (_| |  __/");
ui_print("  |____/ \___/ \___/ \__|_|\___|\__, |\__, |\___|");
ui_print("                                |___/ |___/      ");
ui_print("================================================");
ui_print("  BootleggersOS 10 (Queso) | UNOFFICIAL PORT    ");
ui_print("  Device   : Sony Xperia XZ (kagura / F8331)    ");
ui_print("  Layout   : System-as-Root (SAR) + Treble OEM  ");
ui_print("  Telegram : @h3cknn                            ");
ui_print("  GitHub   : https://github.com/realheckerrr-bit");
ui_print("================================================");
ui_print(" ");

show_progress(0.650000, 0);
ui_print("[1/3] Flashing BootleggersOS 10 system (SAR)...");
package_extract_file("system.img", "/dev/block/bootdevice/by-name/system") ||
  abort("E1001: Failed to flash system.img.");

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

echo "[*] Repacking $OUT..." >&2
cd "$SAR_WORK/zip_out"
zip -r0 "$OUT" .
ls -lh "$OUT"
