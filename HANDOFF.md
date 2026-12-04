# Handoff Notes for Next Agent

## Goal
Build & flash **BootleggersOS 10 (`queso`)** for **Sony Xperia XZ (`kagura` / F8331)** using a **qiDroid BootleggersOS 5.2 (Android 10) ARM64 AB Phh-Treble GSI** + `kagura` Treble `NOSYSTEM` base, and automate it via **GitHub Actions**.

## Repositories
- **Main repo:** `https://github.com/realheckerrr-bit/kagura_bootleggers-ten` (remote: `kagura-ten`)
- **Local workspace:** `J:\agy\karura_bootleggers10`
- **Build output dir:** `I:\codex\bootlegger_10_kagura`
- **WSL2 distro:** `Ubuntu-24.04-I`

## Key Files
- `.github/workflows/build-gsi.yml` — GitHub Actions (`workflow_dispatch`) that runs `build_gsi.sh` and uploads `BootleggersROM-10-UNOFFICIAL-kagura-GSI.zip` to GitHub Releases.
- `build_gsi.sh` — Downloads `qidroid-v224-201021-arm64-bgN.img.xz` (SourceForge) and `aosp_f8331_10.0_2020-02-19-TREBLE-NOSYSTEM-NIGHTLY.zip` (from `v10.0-sar` release if not local), extracts `system.img`, writes `updater-script` (with `@h3cknn` & `https://github.com/realheckerrr-bit` banner), and packs `BootleggersROM-10-UNOFFICIAL-kagura-GSI.zip`.
- `aosp_f8331_10.0_2020-02-19-TREBLE-NOSYSTEM-NIGHTLY.zip` — `kagura` Android 10 Treble base (`boot.img` + `vendor` flashed to `oem`).

## Current Status
1. `BootleggersROM-10-UNOFFICIAL-kagura-GSI.zip` is currently building locally in WSL2 (`build_gsi.sh`).
2. `aosp_f8331_10.0_2020-02-19-TREBLE-NOSYSTEM-NIGHTLY.zip` is uploading to `v10.0-sar` release so GitHub Actions can download it.
3. **Next step:** Once the upload finishes, trigger **Build BootleggersOS 10 GSI for kagura** in GitHub Actions (`https://github.com/realheckerrr-bit/kagura_bootleggers-ten/actions`), and flash `BootleggersROM-10-UNOFFICIAL-kagura-GSI.zip` via TWRP `adb sideload`.
