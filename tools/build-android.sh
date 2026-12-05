#!/bin/sh
# Builds a release APK signed with a debug key, so that it installs directly but
# cannot be attached to with a debugger. Usage: tools/build-android.sh [arm64-v8a|x86_64]
# Run tools/build-openssl-android.sh for the same ABI first.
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
VERSION=$("$REPO/tools/version.sh")

# QT_HOST_PATH must be a desktop Qt of the same version.
cmake -S "$REPO/app" -B "$BUILD" -G Ninja -DCMAKE_MAKE_PROGRAM="$(command -v ninja)" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_TOOLCHAIN_FILE="$QT_DIR/lib/cmake/Qt6/qt.toolchain.cmake" \
    -DQT_HOST_PATH="${QT_HOST_PATH:-/usr}" \
    -DANDROID_SDK_ROOT="$ANDROID_SDK_ROOT" -DANDROID_NDK_ROOT="$ANDROID_NDK_ROOT" \
    -DBUILD_VERSION="$VERSION" \
    -DANDROID_ABI="$ABI" -DQT_ANDROID_ABIS="$ABI" \
    -DOPENSSL_ANDROID_DIR="${OPENSSL_ANDROID_DIR:-$HOME/Android/openssl}"
cmake --build "$BUILD" --target apk

# The usual Android debug key, created if this machine has none. A store release
# needs a key of its own instead.
KEYSTORE=$HOME/.android/debug.keystore
if [ ! -f "$KEYSTORE" ]; then
    mkdir -p "$HOME/.android"
    "$JAVA_HOME/bin/keytool" -genkeypair -keystore "$KEYSTORE" -storepass android -keypass android \
        -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Android Debug,O=Android,C=US"
fi
unsigned=$(find "$BUILD/android-build/build/outputs/apk/release" -name '*-unsigned.apk' | head -n 1)
APK=$BUILD/bustable-$VERSION-$ABI.apk
"$ANDROID_SDK_ROOT/build-tools/36.0.0/apksigner" sign --ks "$KEYSTORE" --ks-pass pass:android \
    --out "$APK" "$unsigned"
echo "$APK"
