# Bus Table

[![checks](https://github.com/van-ess0/bus-table/actions/workflows/tests.yml/badge.svg)](https://github.com/van-ess0/bus-table/actions/workflows/tests.yml)

Departure boards for the stops you choose. Cities are drivers; Berlin
(bus, tram, U-Bahn, S-Bahn, trains) and Madrid (EMT buses) are included.

| Platform | State |
|---|---|
| Android | first release, debug builds |
| Sailfish OS | planned: Silica UI on the same `core/` and `drivers/` |
| iOS | planned: the `app/` UI, built on macOS |

## Layout

- `core/` driver protocol and registry, shared logic, storage (no UI)
- `drivers/` one folder per city, see [docs/drivers.md](docs/drivers.md) and [CONTRIBUTING.md](CONTRIBUTING.md)
- `app/` Qt 6 Quick Controls UI for Android (and later iOS)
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
`drivers/`; the QML screens are linted but not covered.

## Madrid

Needs a free account at <https://mobilitylabs.emtmadrid.es>, entered under
Cities. The password is stored unencrypted in the app's private storage.

## License

[MIT](LICENSE). Built apps also contain Qt (LGPLv3) and, on Android, OpenSSL
(Apache 2.0), which keep their own licenses. Transit data belongs to its
providers and is subject to their terms. This project is not affiliated with them.
