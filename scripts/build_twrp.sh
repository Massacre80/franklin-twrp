#!/bin/bash
# Build TWRP 3.7.1_12 for the Jio JHSD200 (franklin) from source.
# Usage: scripts/build_twrp.sh [twrp-source-dir]   (default: ~/twrp)
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
SRC="${1:-$HOME/twrp}"

if [ ! -d "$SRC/.repo" ]; then
  echo "== sync TWRP twrp-12.1 into $SRC (pinned to the revisions used for the release)"
  mkdir -p "$SRC" && cd "$SRC"
  repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
  cp "$REPO/manifests/twrp-12.1-franklin.xml" .repo/manifests/franklin.xml
  repo init -m franklin.xml
  repo sync -c -j8 --force-sync --no-clone-bundle --no-tags
fi
cd "$SRC"

echo "== device tree"
mkdir -p device/jio
rm -rf device/jio/franklin
cp -r "$REPO/device/jio/franklin" device/jio/franklin

echo "== patches"
git -C bootable/recovery apply --check "$REPO/patches/bootable_recovery.patch" 2>/dev/null \
  && git -C bootable/recovery apply "$REPO/patches/bootable_recovery.patch" || echo "   bootable/recovery: already applied"
git -C external/magisk-prebuilt apply --check "$REPO/patches/external_magisk-prebuilt.patch" 2>/dev/null \
  && git -C external/magisk-prebuilt apply "$REPO/patches/external_magisk-prebuilt.patch" || echo "   external/magisk-prebuilt: already applied"

echo "== build"
export ALLOW_MISSING_DEPENDENCIES=true
export LC_ALL=C
source build/envsetup.sh
lunch omni_franklin-eng
# a stale recovery root from an earlier build can leak into the ramdisk: start clean
rm -rf out/target/product/franklin/recovery
rm -f out/target/product/franklin/obj/PACKAGING/recovery_intermediates/ramdisk_files-timestamp
mka recoveryimage

OUT=out/target/product/franklin/recovery.img
sha256sum "$OUT"
echo "Built: $SRC/$OUT"
