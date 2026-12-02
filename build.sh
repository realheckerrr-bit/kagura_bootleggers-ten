#!/usr/bin/env bash
set -euo pipefail

# BootleggersOS Android 10 (queso) build script for Sony Xperia XZ (kagura)
# Requirements: Ubuntu/WSL2, >= 250GB free disk space, >= 16GB RAM, repo & git installed.

ROM_DIR="${ROM_DIR:-$HOME/bootleggers-q}"
MANIFEST_URL="https://github.com/BootleggersROM/manifest"
MANIFEST_BRANCH="queso"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[*] Target build directory: $ROM_DIR" >&2
mkdir -p "$ROM_DIR"
cd "$ROM_DIR"

if [ ! -d ".repo" ]; then
    echo "[*] Initializing BootleggersOS ($MANIFEST_BRANCH) repo..." >&2
    repo init -u "$MANIFEST_URL" -b "$MANIFEST_BRANCH" --depth=1
fi

echo "[*] Installing local_manifests..." >&2
mkdir -p .repo/local_manifests
cp -f "$SCRIPT_DIR/local_manifests/kagura_bootleggers10.xml" .repo/local_manifests/

echo "[*] Syncing source tree..." >&2
repo sync -c --no-clone-bundle --no-tags --optimized-fetch --prune -j"$(nproc --all)"

echo "[*] Setting up build environment..." >&2
set +u
# shellcheck disable=SC1091
source build/envsetup.sh
lunch bootleg_kagura-userdebug
set -u

export USE_CCACHE=1
export CCACHE_EXEC="${CCACHE_EXEC:-$(command -v ccache || true)}"

echo "[*] Starting build (mka bacon)..." >&2
mka bacon -j"$(nproc --all)"
