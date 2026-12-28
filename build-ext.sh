#!/bin/sh
# Build helper for Rosemary 6.12 KSU extensions (vanilla / droidspaces)
# Usage: ./build-ext.sh <variant: vanilla|droidspaces> [outdir]
set -eu
VARIANT="${1:-vanilla}"
OUT="${2:-out-$VARIANT}"
case "$VARIANT" in
  vanilla|droidspaces) ;;
  *) echo "unknown variant: $VARIANT" >&2; exit 1 ;;
esac
BASE="arch/arm64/configs/raphael/ksu-$VARIANT.config"
[ -f "$BASE" ] || { echo "missing $BASE" >&2; exit 1; }
make O="$OUT" ARCH=arm64 LLVM=1 raphael_android_defconfig
scripts/kconfig/merge_config.sh -m -O "$OUT" "$OUT/.config" "$BASE"
make O="$OUT" ARCH=arm64 LLVM=1 olddefconfig
grep -E '^CONFIG_(KSU|KSU_SUSFS|LOCALVERSION|NF_TABLES|SYSVIPC|IPC_NS|NOMOUNT)=' "$OUT/.config" || true
make O="$OUT" ARCH=arm64 LLVM=1 -j"${JOBS:-$(nproc)}" Image.gz-dtb
