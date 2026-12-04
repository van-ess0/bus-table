#!/bin/sh
# Builds the OpenSSL libraries that Qt for Android loads (libssl_3.so, libcrypto_3.so).
# Usage: tools/build-openssl-android.sh [arm64-v8a|x86_64]
# Needs the Android NDK, curl, shasum, perl and make.
set -eu
ABI=${1:-arm64-v8a}
# A long-term support release; change the version and checksum together.
VERSION=3.5.10
SHA256=809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03
ANDROID_API=28
OUT=${OPENSSL_ANDROID_DIR:-$HOME/Android/openssl}
SDK=${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}
NDK=${ANDROID_NDK_ROOT:-$SDK/ndk/30.0.16248370}
case $ABI in
    arm64-v8a) target=android-arm64 ;;
    x86_64)    target=android-x86_64 ;;
    *) echo "unsupported ABI: $ABI" >&2; exit 1 ;;
esac
if [ "$(cat "$OUT/$ABI/VERSION" 2>/dev/null)" = "$VERSION" ]; then
    echo "OpenSSL $VERSION for $ABI is already in $OUT/$ABI"
    exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
archive=openssl-$VERSION.tar.gz
curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 -o "$tmp/$archive" \
    "https://github.com/openssl/openssl/releases/download/openssl-$VERSION/$archive"
printf '%s  %s\n' "$SHA256" "$tmp/$archive" | shasum -a 256 -c -
tar -xzf "$tmp/$archive" -C "$tmp"
cd "$tmp/openssl-$VERSION"

# Qt looks for libraries with the suffix "_3", with the usual symbol versions.
sed -i.orig 's/^\( *\)shared_extension *=> *"\.so",$/&\n\1shlib_variant    => "_3",/' Configurations/15-android.conf
grep -q 'shlib_variant *=> "_3"' Configurations/15-android.conf
# shellcheck disable=SC2016 # a literal Perl expression
sed -i.orig 's/OPENSSL\${SO_VARIANT}_/OPENSSL_/g' util/mkdef.pl

export ANDROID_NDK_ROOT="$NDK"
PATH=$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH
export PATH
./Configure "$target" shared no-tests no-apps -D__ANDROID_API__=$ANDROID_API \
    -Wl,-z,max-page-size=16384 >configure.log
make -j"$(nproc)" SHLIB_VERSION_NUMBER= build_libs >build.log 2>&1 || { tail -40 build.log; exit 1; }
llvm-strip --strip-unneeded libcrypto_3.so libssl_3.so

mkdir -p "$OUT/$ABI"
cp libcrypto_3.so libssl_3.so "$OUT/$ABI/"
cp LICENSE.txt "$OUT/"
echo "$VERSION" >"$OUT/$ABI/VERSION"
echo "OpenSSL $VERSION for $ABI is in $OUT/$ABI"
