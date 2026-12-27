#!/usr/bin/env bash
# Package out/arch/arm64/boot/Image.gz into an AnyKernel3 flashable zip.
set -euo pipefail

DEVICE="${1:?usage: $0 <device>}"
cd "$(git rev-parse --show-toplevel)"

test -f out/arch/arm64/boot/Image.gz
test -f ci/anykernel.sh

rm -rf ak3
git clone --depth 1 https://github.com/osm0sis/AnyKernel3 ak3
rm -rf ak3/.git

cp out/arch/arm64/boot/Image.gz ak3/Image.gz
cp ci/anykernel.sh ak3/anykernel.sh

SHORT_SHA="${GITHUB_SHA:-$(git rev-parse HEAD)}"
SHORT_SHA="${SHORT_SHA::7}"
ZIP_NAME="BakaSU-SUSFS-CIP-${DEVICE}-${SHORT_SHA}-$(date -u +%Y%m%d).zip"

(cd ak3 && zip -r9 "../$ZIP_NAME" . -x 'README.md' -x '.git*')
echo "$ZIP_NAME"
