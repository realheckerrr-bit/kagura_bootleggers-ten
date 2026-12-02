# BootleggersOS Android 10 (`queso`) for Sony Xperia XZ (`kagura`)

Build configuration, `local_manifests`, and automated build script for **BootleggersOS Android 10 (`queso`)** targeting the **Sony Xperia XZ (`kagura` / `msm8996`)**.

## Prerequisites
- **OS:** Linux (Ubuntu 20.04 / 22.04 / 24.04 or WSL2)
- **Disk Space:** ~250–300 GB free
- **RAM:** 16 GB+ recommended (with swap/zram)
- **Tools:** `git`, `repo`, `ccache`, `openjdk-8-jdk`, standard AOSP build dependencies

## Usage

1. Clone this repository:
   ```bash
   git clone https://github.com/realheckerrr-bit/karura_bootleggers10.git
   cd karura_bootleggers10
   ```

2. Run the build script (optionally set `ROM_DIR` to a drive with 250+ GB free):
   ```bash
   chmod +x build.sh
   ROM_DIR=/mnt/d/bootleggers-q ./build.sh
   ```

## Notes
- `local_manifests/kagura_bootleggers10.xml` points to `sony-msm8996` (`lineage-17.1` branch) for `kagura`, `tone-common`, `kernel/sony/msm8996`, and `vendor/sony`.
- Depending on your device tree fork, you may need to adapt `bootleg.dependencies` or `BoardConfig.mk` / `AndroidProducts.mk` to define `bootleg_kagura-userdebug`.
