# Bus Table

[![checks](https://github.com/van-ess0/bus-table/actions/workflows/tests.yml/badge.svg)](https://github.com/van-ess0/bus-table/actions/workflows/tests.yml)
[![build](https://github.com/van-ess0/bus-table/actions/workflows/build.yml/badge.svg)](https://github.com/van-ess0/bus-table/actions/workflows/build.yml)

Departure boards for the stops you choose. Cities are drivers; see
[the list of cities](docs/cities.md) for what is included, which ones need your
own account, and what is still missing. Android and iOS have
[home screen widgets](docs/widgets.md); on Sailfish OS the app's cover does that.

| Platform | State |
|---|---|
| Android | test builds, signed with a debug key |
| Sailfish OS | native Silica UI with a cover, RPM |
| iOS | the `app/` UI; builds, unsigned |

## Tablets and foldables

From 600 points of width, on tablets and on foldable phones when open, the Android
and iOS app shows the stop list on the left and the timetable on the right.
On iPhone Duo this needs a build with the iOS 27.1 SDK (Xcode 27.1), as CI makes;
older SDKs run apps in a narrow window there.

## Layout

- `core/` driver protocol and registry, shared logic, storage (no UI)
- `drivers/` one folder per city ([list](docs/cities.md)), see [docs/drivers.md](docs/drivers.md) and [CONTRIBUTING.md](CONTRIBUTING.md)
- `app/` Qt 6 Quick Controls UI for Android and iOS
- `sailfish/` Silica UI for Sailfish OS; `harbour-bustable.pro` and `rpm/` build it
- `tests/` offline tests
- `tools/bundle.py` makes the script the home screen widgets run

## Android build

Needs JDK 21, the Android SDK (platform `android-37.0`, build-tools 36.0.0),
NDK 30.0.16248370, Qt 6.12.1 for Android in `~/Qt`, and a desktop Qt of the same
version in `/usr` or wherever `QT_HOST_PATH` points. OpenSSL is built once from
its release archive into `~/Android/openssl`. The build also needs `python3`.

```sh
tools/build-openssl-android.sh arm64-v8a
tools/build-android.sh arm64-v8a   # phone; use x86_64 for the emulator
```

## iOS build

On macOS with Xcode and Qt 6.12.1 (iOS and macOS kits):

```sh
cmake -S app -B build/ios -G Xcode -DQT_HOST_PATH=$HOME/Qt/6.12.1/macos \
    -DCMAKE_TOOLCHAIN_FILE=$HOME/Qt/6.12.1/ios/lib/cmake/Qt6/qt.toolchain.cmake
open build/ios/bustable.xcodeproj   # choose your signing team, then run
```

## Replacing Qt

Qt is used under the LGPLv3. To run the app with a modified Qt, build that Qt
for your target and point the commands above at it: `QT_VERSION` and the folders
in `~/Qt` for Android, the toolchain file and `QT_HOST_PATH` for iOS.

The emulator needs `-gpu host`; with SwiftShader parts of the UI are not drawn.

## Sailfish OS build

With the Sailfish SDK, with the sources and the build directory inside its workspace:

```sh
mkdir -p build-rpm && cd build-rpm
sfdk -c target=SailfishOS-5.1.0.11-aarch64 build /path/to/bus-table
sfdk -c target=SailfishOS-5.1.0.11-aarch64 check RPMS/*.rpm
```

## CI builds

The [build workflow](.github/workflows/build.yml) attaches to every run:

| Artifact | Notes |
|---|---|
| `bustable-<version>-android-arm64-v8a`, `-x86_64` | release APKs signed with a throwaway debug key, new in each run, so uninstall the previous one first |
| `bustable-<version>-ios-unsigned` | IPA that has to be signed with your own Apple account before installing |
| `bustable-<version>-sailfishos-aarch64`, `-armv7hl`, `-i486` | RPMs |

## Versions

The release being worked on is written in `rpm/harbour-bustable.spec` and in
`project()` of `app/CMakeLists.txt`, where `QT_ANDROID_VERSION_CODE` goes up
with each release. A build of the tag `v<version>` carries exactly that
version; CI fails if tag and sources differ. Every other build adds the commit
([tools/version.sh](tools/version.sh)): `0.3+1a2b3c4`, or on Sailfish OS
`0.3+202612050130.1a2b3c4`, with the commit time so that newer builds install
as upgrades. File names, artifact names and the About page show it. iOS bundle
metadata keeps the plain number, as Apple requires. CI puts the commit into the
RPM release: `harbour-bustable-0.3-202612050130.1a2b3c4.aarch64.rpm`. Harbour
allows only numbers there, so `sfdk check` rejects such development builds;
release builds are `0.3-1`. A local `sfdk` build keeps the file name the SDK
gives it.

It needs no secrets. It uses only GitHub's own actions, pinned to commits. Qt
comes from download.qt.io and is checked against `.github/qt/`, OpenSSL is
checked against a SHA-256 in its build script, and the Sailfish builds run in the
community Platform SDK images
[coderus/sailfishos-platform-sdk-<arch>](https://hub.docker.com/u/coderus),
pinned by digest. The JDK, Android SDK packages and Gradle downloads are chosen
by version only, and the checks workflow uses the current Arch Linux image.

Artifacts of pull request runs contain unreviewed code.

## Desktop build and checks

```sh
cmake -S app -B build && cmake --build build && ./build/bustable
tools/test.sh       # offline tests
tools/lint.sh       # static checks and secret scan
tools/coverage.sh   # coverage of core/ and drivers/
tools/check.sh      # all of the above
```

CI also builds with warnings as errors. Linting needs ruff, shellcheck, eslint,
gitleaks, cmake, ninja, clang-format, clang-tidy and Qt 6; `QMLLINT` and
`QMLTESTRUNNER` override the Qt tool paths, which default to Arch Linux's. Coverage needs Node 24 or newer and measures the JavaScript in `core/` and
`drivers/`; the QML screens are not covered. The Silica screens are not linted
either, because Silica only exists in the Sailfish SDK.

## Icons

The app icons are original artwork drawn for this project (with Claude Code),
under the same MIT license; no third-party icons or fonts are used. They share
one motif, [design/icon-motif.svg](design/icon-motif.svg): a tram with a
departure clock. Platform versions:

| Platform | Used by the build | Sources |
|---|---|---|
| Android | `app/android/res/` | `design/android/`, with the 512 px Play Store icon |
| iOS | `app/ios/Assets.xcassets` | `design/ios/` (`render.sh` redraws the PNGs) |
| Sailfish OS | `sailfish/icons/` | `sailfish/icons/harbour-bustable.svg` |

## License

[MIT](LICENSE). The Android and iOS apps also contain Qt (LGPLv3), and Android
OpenSSL and AndroidX (Apache 2.0): see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
Transit data belongs to its providers and is subject to their terms. This project
is not affiliated with them. Security reports: [SECURITY.md](SECURITY.md).
