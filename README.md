# BootleggersOS 10 (`queso`) — Unofficial Port for Sony Xperia XZ (`kagura`)

**Unshishufied** BootleggersOS Android 10 (`queso`) port for **Sony Xperia XZ (`kagura` / F8331)** using a **System-as-Root (SAR)** `system.img` + Treble `oem` (`vendor`) layout.

- **Telegram:** [@h3cknn](https://t.me/h3cknn)
- **GitHub:** [realheckerrr-bit](https://github.com/realheckerrr-bit)

## Download
Grab the flashable ZIP from the [Releases](https://github.com/realheckerrr-bit/kagura_bootleggers-ten/releases) page:
- `BootleggersROM-10-UNOFFICIAL-kagura-SAR.zip`

## Flashing Instructions (TWRP / ADB Sideload)
1. Boot into **TWRP** on `kagura`.
2. **Wipe** → **Advanced Wipe** → `Dalvik / ART Cache`, `Cache`, `System`, `Data`.
3. **Install** (or **ADB Sideload** with Zip signature verification unchecked):
   ```bash
   adb sideload BootleggersROM-10-UNOFFICIAL-kagura-SAR.zip
   ```
4. Reboot System.

## Scripts
- `port_sar.sh`: Converts the `z2_plus` (`msm8996`) BootleggersOS 10 `system.new.dat.br` into a SAR `system.img` and repacks it with `kagura`'s Android 10 Treble `NOSYSTEM` base (`boot.img` + `vendor`).
- `build.sh` & `local_manifests/kagura_bootleggers10.xml`: Full source-build manifest for BootleggersOS 10 (`queso`).
