#!/bin/sh
# Builds a debug APK. Usage: tools/build-android.sh [arm64-v8a|x86_64]
set -e
ABI=${1:-arm64-v8a}
REPO=$(cd "$(dirname "$0")/.." && pwd)
QT_VERSION=${QT_VERSION:-6.12.1}
case $ABI in
    arm64-v8a) QT_DIR=$HOME/Qt/$QT_VERSION/android_arm64_v8a ;;
    x86_64)    QT_DIR=$HOME/Qt/$QT_VERSION/android_x86_64 ;;
    *) echo "unsupported ABI: $ABI" >&2; exit 1 ;;
esac
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}"
export ANDROID_NDK_ROOT="${ANDROID_NDK_ROOT:-$ANDROID_SDK_ROOT/ndk/30.0.16248370}"
export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-21-openjdk}"
BUILD=${BUILD_DIR:-$REPO/build/android-$ABI}

# QT_HOST_PATH must be a desktop Qt of the same version.
cmake -S "$REPO/app" -B "$BUILD" -G Ninja -DCMAKE_MAKE_PROGRAM="$(command -v ninja)" -DCMAKE_BUILD_TYPE=Debug \
    -DCMAKE_TOOLCHAIN_FILE="$QT_DIR/lib/cmake/Qt6/qt.toolchain.cmake" \
    -DQT_HOST_PATH="${QT_HOST_PATH:-/usr}" \
    -DANDROID_SDK_ROOT="$ANDROID_SDK_ROOT" -DANDROID_NDK_ROOT="$ANDROID_NDK_ROOT" \
    -DANDROID_ABI="$ABI" -DQT_ANDROID_ABIS="$ABI"
# A release build would need a signing key; the debug-signed APK can be installed directly.
cmake --build "$BUILD" --target apk
find "$BUILD" -name '*.apk'
