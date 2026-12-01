#!/bin/sh
# Gridline build script — supports Linux/ARM64 (UserLAnd Ubuntu) and Android NDK (--android).
set -e
cd "$(dirname "$0")"

if [ "$1" = "--android" ]; then
  if [ -z "$ANDROID_NDK_HOME" ] && [ -n "$ANDROID_SDK_ROOT" ]; then
    ANDROID_NDK_HOME="$(find "$ANDROID_SDK_ROOT/ndk" -mindepth 1 -maxdepth 1 2>/dev/null | sort -V | tail -n 1)"
  fi
  if [ -z "$ANDROID_NDK_HOME" ]; then
    echo "Error: ANDROID_NDK_HOME is not set."
    exit 1
  fi
  echo "== configuring Gridline for Android (arm64-v8a) =="
  cmake -B build-android \
    -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI=arm64-v8a \
    -DANDROID_PLATFORM=android-26 \
    -DCMAKE_BUILD_TYPE=Release \
    -DGRIDLINE_BUNDLED_SDL2=ON \
    -DGRIDLINE_GUI_TESTS=OFF
  echo "== building libmain.so (gridline-app) =="
  cmake --build build-android --target gridline-app -j"$(nproc 2>/dev/null || echo 4)"
  echo "done: build-android/libmain.so"
  exit 0
fi

echo "== configuring Gridline (Native Linux / ARM64) =="
cmake -B build \
  -DCMAKE_BUILD_TYPE=Release \
  -DGRIDLINE_BUNDLED_SDL2=ON \
  -DGRIDLINE_GUI_TESTS=OFF

echo "== building gridline and gridline-app =="
cmake --build build --target gridline gridline-app -j"$(nproc 2>/dev/null || echo 4)"

echo "== demo render check =="
./build/gridline demo build/demo.gridline
./build/gridline render build/demo.gridline -o build/demo.wav --sr 44100 --bits 16 --normalize
echo "done: build/gridline and build/gridline-app"
