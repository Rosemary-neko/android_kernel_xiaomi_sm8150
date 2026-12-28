#!/bin/sh
# Build helper for Rosemary 6.12 KSU extensions (vanilla / droidspaces)
# Usage: ./build-ext.sh <variant: vanilla|droidspaces> [outdir]
set -e
VARIANT="${1:-vanilla}"
OUT="${2:-out-$VARIANT}"
CFG=arch/arm64/configs/raphael/ksu.config
BASE=arch/arm64/configs/raphael/ksu-$VARIANT.config
if [ ! -f "$BASE" ]; then
  echo "missing $BASE" >&2
  exit 1
fi
cp "$BASE" "$CFG"
make ARCH=arm64 LLVM=1 raphael_android_defconfig
make ARCH=arm64 LLVM=1 -j"$(nproc)" O="$OUT" Image.gz-dtb dtbo.img 2>&1 | tail -40
