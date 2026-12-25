#!/usr/bin/env bash
# Rebuilds gta4-ps5's installer payload with firmware 14.42 support.
# Needs: git, curl, unzip, make, LLVM 18 with lld.
# macOS: brew install llvm@18 && LLVM_CONFIG=/opt/homebrew/opt/llvm@18/bin/llvm-config ./build.sh
set -euo pipefail
: "${LLVM_CONFIG:=llvm-config-18}"; export LLVM_CONFIG
PORT=85fb601a7c10133c43f87ca248d8cdbea8fa4cfe      # elripalda/gta4-ps5, v1.5
SDK=dfcd88c5b30c6afd60a8ee771e46fef23e6a6aa0       # ps5-payload-dev/sdk, "Added 14.42 Support"
SDKZIP=2993a69e52fea04a32bf1753318fc60b3f918ab635bdf946870e7d1849557bb2
ZLIB=9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23
here=$(cd "$(dirname "$0")" && pwd); w=${WORK:-$(mktemp -d)}; mkdir -p "$w"; cd "$w"
check() { echo "$1  $2" | { shasum -a 256 -c - 2>/dev/null || sha256sum -c -; }; }

curl -fsSL -o sdk.zip https://github.com/ps5-payload-dev/sdk/releases/download/v0.50/ps5-payload-sdk.zip
curl -fsSL -o zlib.tar.gz https://github.com/madler/zlib/releases/download/v1.3.1/zlib-1.3.1.tar.gz
check "$SDKZIP" sdk.zip; check "$ZLIB" zlib.tar.gz
unzip -q sdk.zip; tar xzf zlib.tar.gz; sdk=$w/ps5-payload-sdk

# Release v0.50 stops at 14.22: its startup code is replaced with the 14.42 one.
git init -q sdk-src; git -C sdk-src fetch -q --depth 1 https://github.com/ps5-payload-dev/sdk.git "$SDK"
git -C sdk-src checkout -q FETCH_HEAD
make -s -C sdk-src/crt install DESTDIR="$sdk"
cp -R sdk-src/include/ps5/. "$sdk/target/include/ps5/"

(cd zlib-1.3.1; mkdir -p o ../z/lib ../z/include
 for f in adler32 crc32 inffast inflate inftrees trees deflate zutil compress uncompr infback; do
   "$sdk/bin/prospero-clang" -O2 -c -I. -o o/$f.o $f.c; done
 "$sdk/bin/prospero-ar" rcs ../z/lib/libz.a o/*.o; cp zlib.h zconf.h ../z/include)

git init -q port; cd port
git sparse-checkout set --no-cone /ps5/payload/ /glue/rexglue-sdk-main/include/rex/ \
  /glue/rexglue-sdk-main/thirdparty/crypto/ /glue/rexglue-sdk-main/gta4-recomp/src/install/
git fetch -q --depth 1 --filter=blob:none https://github.com/elripalda/gta4-ps5.git "$PORT"
git checkout -q FETCH_HEAD
make -s -C ps5/payload/installer PS5_PAYLOAD_SDK="$sdk" ZLIB="$w/z"
cp ps5/payload/installer/gta4-ps5-installer.elf "$here/"
echo "built: $here/gta4-ps5-installer.elf"
