#!/usr/bin/env bash
# Build one ot8 kernel target. Assumes ZyC Clang is already in PATH.
set -euo pipefail

DEVICE="${1:?usage: $0 <gta7lite|gta7litewifi|ot8|ot8_wifi|o8|o22>}"
cd "$(git rev-parse --show-toplevel)"

case "$DEVICE" in
  gta7lite)      DEFCONFIG=gta7lite_defconfig ;;
  gta7litewifi) DEFCONFIG=gta7litewifi_defconfig ;;
  ot8)            DEFCONFIG=ot8_defconfig ;;
  ot8_wifi)      DEFCONFIG=ot8_wifi_defconfig ;;
  o8)             DEFCONFIG=o8_defconfig ;;
  o22)            DEFCONFIG=o22_defconfig ;;
  *) echo "ERROR: unknown device '$DEVICE'" >&2; exit 1 ;;
esac

export ARCH=arm64
export SUBARCH=arm64
export CC=clang
export CLANG_TRIPLE="${CLANG_TRIPLE:-aarch64-linux-gnu-}"
export CROSS_COMPILE="${CROSS_COMPILE:-aarch64-linux-gnu-}"
export CROSS_COMPILE_ARM32="${CROSS_COMPILE_ARM32:-arm-linux-gnueabi-}"

MAKE_OPTS=(
  -j"$(nproc)"
  O=out
  ARCH=arm64
  CC="$CC"
  CLANG_TRIPLE="$CLANG_TRIPLE"
  KCFLAGS="-Wno-error"
  CROSS_COMPILE="$CROSS_COMPILE"
  CROSS_COMPILE_ARM32="$CROSS_COMPILE_ARM32"
)

rm -rf out build.log
mkdir -p out

echo "==> Defconfig: $DEFCONFIG"
make "${MAKE_OPTS[@]}" "$DEFCONFIG"

echo "==> Building Image.gz for $DEVICE"
make "${MAKE_OPTS[@]}" Image.gz 2>&1 | tee build.log

test -f out/arch/arm64/boot/Image.gz
echo "==> Integration config check"
grep -E '^CONFIG_(KSU|KSU_SUSFS|NOMOUNT|BBG)=' out/.config | sort
