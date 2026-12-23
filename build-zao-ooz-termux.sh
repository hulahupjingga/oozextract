#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

# Build zao/ooz locally on-device for personal use.
# The upstream encoder sources carry an educational-use-only notice.
# This script downloads them at build time; it does not copy them into this repo.

pkg install -y git cmake clang

WORK_DIR="${TMPDIR:-$PREFIX/tmp}/zao-ooz-termux-build"
SRC_DIR="$WORK_DIR/ooz"
BUILD_DIR="$WORK_DIR/build"

rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"

git clone --depth 1 https://github.com/zao/ooz.git "$SRC_DIR"

cmake -S "$SRC_DIR" -B "$BUILD_DIR" \
  -DCMAKE_BUILD_TYPE=Release \
  -DOOZ_BUILD_EXE=ON \
  -DOOZ_BUILD_BUN=OFF \
  -DOOZ_BUILD_VALIDATE=OFF

cmake --build "$BUILD_DIR" --parallel "$(nproc)"

OOZ_BIN="$(find "$BUILD_DIR" -type f -name ooz -perm -u+x -print -quit)"
if [ -z "$OOZ_BIN" ]; then
  echo "Build finished, but the ooz executable was not found." >&2
  exit 1
fi

install -Dm755 "$OOZ_BIN" "$PREFIX/bin/ooz"
echo
echo "Installed: $PREFIX/bin/ooz"
ooz --help
