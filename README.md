# Bus Table

[![checks](https://github.com/van-ess0/bus-table/actions/workflows/tests.yml/badge.svg)](https://github.com/van-ess0/bus-table/actions/workflows/tests.yml)
[![build](https://github.com/van-ess0/bus-table/actions/workflows/build.yml/badge.svg)](https://github.com/van-ess0/bus-table/actions/workflows/build.yml)

Departure boards for the stops you choose. Cities are drivers; Berlin
(bus, tram, U-Bahn, S-Bahn, trains) and Madrid (EMT buses) are included.

| Platform | State |
|---|---|
| Android | first release, debug builds |
| Sailfish OS | native Silica UI with a cover, RPM |
| iOS | the `app/` UI; builds, unsigned |

## Layout

- `core/` driver protocol and registry, shared logic, storage (no UI)
- `drivers/` one folder per city, see [docs/drivers.md](docs/drivers.md) and [CONTRIBUTING.md](CONTRIBUTING.md)
- `app/` Qt 6 Quick Controls UI for Android and iOS
- `sailfish/` Silica UI for Sailfish OS; `harbour-bustable.pro` and `rpm/` build it
- `tests/` offline tests

## Android build

Needs JDK 21, the Android SDK, NDK r30, Qt 6.12.1 for Android in `~/Qt`, a
desktop Qt of the same version, and
[android_openssl](https://github.com/KDAB/android_openssl) in `~/Android`.

```sh
tools/build-android.sh arm64-v8a   # phone
tools/build-android.sh x86_64      # emulator
```

The emulator needs `-gpu host`; with SwiftShader parts of the UI are not drawn.

## Sailfish OS build

With the Sailfish SDK, from a directory inside its workspace:

```sh
mkdir -p build-rpm && cd build-rpm
sfdk -c target=SailfishOS-5.1.0.11-aarch64 build /path/to/bus-table
sfdk -c target=SailfishOS-5.1.0.11-aarch64 check RPMS/*.rpm
```

## CI builds

The [build workflow](.github/workflows/build.yml) attaches to every run:

| Artifact | Notes |
|---|---|
| `android-arm64-v8a`, `android-x86_64` | debug APKs; each run signs with a new throwaway key, so uninstall the previous one first |
| `ios-unsigned` | IPA that has to be signed with your own Apple account before installing |
| `sailfishos-aarch64`, `-armv7hl`, `-i486` | RPMs |

It needs no secrets. It uses only GitHub's own actions, pinned to commits; Qt
comes from download.qt.io and is checked against `.github/qt/`, android_openssl
is pinned to a commit, and the Sailfish builds run in the community Platform SDK
images [coderus/sailfishos-platform-sdk-<arch>](https://hub.docker.com/u/coderus),
pinned by digest.

## Desktop build and checks

```sh
cmake -S app -B build && cmake --build build && ./build/bustable
tools/test.sh       # offline tests
tools/lint.sh       # static checks and secret scan
tools/coverage.sh   # coverage of core/ and drivers/
tools/check.sh      # all of the above, as CI does
```

Linting needs ruff, shellcheck, eslint, gitleaks, clang-format, clang-tidy and
Qt 6. Coverage needs Node 24 or newer and measures the JavaScript in `core/` and
`drivers/`; the QML screens are not covered. The Silica screens are not linted
either, because Silica only exists in the Sailfish SDK.

## Madrid

Needs a free account at <https://mobilitylabs.emtmadrid.es>, entered under
Cities. The password is stored unencrypted in the app's private storage.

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

[MIT](LICENSE). Built apps also contain Qt (LGPLv3) and, on Android, OpenSSL
(Apache 2.0), which keep their own licenses. Transit data belongs to its
providers and is subject to their terms. This project is not affiliated with them.
