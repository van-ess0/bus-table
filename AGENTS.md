# Agent notes

Departure boards. Cities are JavaScript drivers. Two apps share `core/`, `drivers/` and `shared/`:

- `app/` — Qt 6.12 Quick Controls (desktop, Android, iOS). CMake: `app/CMakeLists.txt`.
- `sailfish/` — Silica, Qt 5.6. qmake: `harbour-bustable.pro` + `rpm/harbour-bustable.spec`. Not `CONFIG += sailfishapp` (that layout cannot install `core/` and `drivers/` beside the UI).

`core/` and `drivers/` are ES5 on purpose. Sailfish is Qt 5.6; CI's Qt 5 is newer and will not catch `let`, arrows, or template strings. Protocol: [docs/drivers.md](docs/drivers.md).

## Commands

No package manager. Do not invent `npm test` or pytest.

```sh
tools/check.sh       # lint, Qt 6 tests, Qt 5 tests if qmltestrunner exists, coverage
tools/lint.sh        # drivers.py check, ruff, shellcheck, eslint, qmllint, clang-format, clang-tidy, gitleaks
tools/test.sh        # offline QML tests; does not forward arguments
tools/coverage.sh    # Node coverage of core/ and drivers/*/driver.js only
tools/drivers.py check
```

`tools/check.sh` is not the whole CI job. `.github/workflows/tests.yml` also configures `app/` with `-Wall -Wextra -Werror`.

Tool defaults are Arch paths. Elsewhere set `QMLLINT` and `QMLTESTRUNNER` (`/usr/lib/qt6/bin/…`). Qt 5 runner in CI is `/usr/bin/qmltestrunner` (`QT5_QMLTESTRUNNER` in `tools/check.sh`). clang-tidy configures `build/lint` with `clang++` because Qt's GCC flags break it; it only sees `app/*.cpp`. qmllint skips `sailfish/qml` (Silica is not on the host). Coverage needs Node 24+ and fails under 95% lines / 85% branches / 90% functions. QML screens are not covered.

One QML test (names are the `TestCase` `name`, not the filename):

```sh
XDG_DATA_HOME=$(mktemp -d) QT_QPA_PLATFORM=offscreen \
  /usr/lib/qt6/bin/qmltestrunner -input tests Drivers::test_declarations
```

One Node case: `node --test --test-name-pattern='berlin' tests/node/drivers.test.mjs`. Those replay fixtures for coverage. `tests/tst_drivers.qml` is stricter (protocol shape, undeclared hosts, `done` once). A green Node run does not replace it.

Desktop run: `cmake -S app -B build && cmake --build build && ./build/bustable`. Needs Qt 6.9+ (SafeArea). Accounts are stored unencrypted on desktop; only Android, iOS and Sailfish encrypt them.

## Drivers

```sh
tools/drivers.py new <id>    # copies drivers/_template and regenerates the lists
# edit driver.js and fixtures.js; add the city to docs/cities.md
tools/check.sh
```

`drivers/index.js` and `tests/fixtures_index.js` are generated. Do not edit them. If you add or rename a folder by hand, run `tools/drivers.py index` and commit both lists.

`<id>` is permanent (saved stops store it) and must equal `info.id`. A driver folder may contain only `driver.js`, `fixtures.js`, and an optional `README.md`. Imports are only `../../core/util.js` or `../../core/transitous.js`. Network only through `ctx.http`; use `ctx.now`, not `Date.now()`. `info.hosts` is a mistake guard, not a sandbox. Strip credentials from fixtures; gitleaks scans history when `HEAD` exists.

Transitous cities are a thin `core/transitous.js` wrapper (see `drivers/dublin`). A commercial fork has to drop them ([docs/cities.md](docs/cities.md)).

## Widgets and packaging

Android and iOS widgets do not start Qt. CMake runs `tools/bundle.py` at configure time and writes `widget.js` into the build tree. Do not edit that file. The bundle starts at `core/widget.js` and can only follow file `.import`s. Do not pull `core/store.js` (or any `QtQuick.*` import) into that graph; `bundle.py` will fail.

`app/android/` is copied into the build dir at configure time. Bump `QT_ANDROID_VERSION_CODE` in `app/CMakeLists.txt` yourself; nothing checks it.

Keep `Version:` in `rpm/harbour-bustable.spec` and `project(bustable VERSION …)` in `app/CMakeLists.txt` the same. CMake stops if they differ. A tag must be `v<that version>` or `tools/version.sh` fails in CI. Other builds append the commit (`0.3+1a2b3c4`, or `0.3+<time>.<commit>` with `--ordered` on Sailfish). Do not pass `VERSION` into qmake; the `.pro` calls `tools/version.sh`.

Android: `tools/build-openssl-android.sh <abi>` before `tools/build-android.sh`. OpenSSL must already exist for that ABI or CMake fails. CI APKs are signed with a throwaway debug key; uninstall the previous one. `tools/sign-android.sh` and `tools/SIGNING.md` are gitignored local files. Do not commit keystores, `.env`, or tokens.

iOS widgets need a signed app group. Override `-DBUSTABLE_BUNDLE_ID` and `-DBUSTABLE_APP_GROUP` together. Foldable layout needs the iOS 27.1 SDK.

## Sailfish

`shared/` and `sailfish/src/` must build with Qt 5.6 and Qt 6. Do not "simplify" `AlwaysTryingNetworkFactory` in `sailfish/src/main.cpp`: Qt 5.6 bearer management otherwise fails every request after a connectivity change.

`OrganizationName` / `ApplicationName` in `sailfish/src/main.cpp` must match `[X-Sailjail]` in `sailfish/harbour-bustable.desktop` (data path the sandbox allows). New permissions go on that `Permissions=` line. A new QML import needs a Harbour-allowed `Requires:` in the spec; a new install path outside `%{_datadir}/harbour-bustable` needs a `%files` line.

Build with the Sailfish SDK, sources and build dir inside its workspace, target `SailfishOS-5.1.0.11-<arch>`. `sfdk check` rejects a non-numeric RPM `Release`; leave `Release: 1` locally. CI rewrites it. One build directory per architecture.

## C++ / Python style

clang-format: LLVM, indent 4, column 100, Linux braces (`app/*.cpp`, `app/vault/*.cpp`, `sailfish/src/*.cpp`, `shared/*.h`). Python in `tools/` is ruff (`ruff.toml`, line length 100, target 3.10) and is also formatted (`ruff format --check`).
