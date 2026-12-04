#!/usr/bin/env bash
set -euo pipefail
# Experimental native build; upstream TinyASR is GPL-3.0-or-later.
# Preserve upstream notices and review distribution licensing before packaging.
: "${ANDROID_NDK_HOME:?Set ANDROID_NDK_HOME to an installed Android NDK}"
ROOT="$(cd "$(dirname "$0")" && pwd)"
REV=074a32767c4e9a1088355399156372b38ee09354
WORK="$ROOT/build"
mkdir -p "$WORK"
if [ ! -d "$WORK/upstream/.git" ]; then
  git clone https://github.com/dkaraush/tinyasr.git "$WORK/upstream"
fi
git -C "$WORK/upstream" fetch origin "$REV"
git -C "$WORK/upstream" checkout --detach "$REV"
TOOLCHAIN="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin"
export CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER="$TOOLCHAIN/aarch64-linux-android24-clang"
rustup target add aarch64-linux-android
cargo build --manifest-path "$WORK/upstream/Cargo.toml" --release --features c-api --target aarch64-linux-android
mkdir -p "$WORK/out"
cp "$WORK/upstream/target/aarch64-linux-android/release/libtinyasr.a" "$WORK/out/"
cp "$WORK/upstream/include/tinyasr.h" "$WORK/out/"
cp "$WORK/upstream/LICENSE" "$WORK/out/LICENSE"
echo "Native static library prepared; JNI and APK integration are separate steps."
