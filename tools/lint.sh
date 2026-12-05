#!/bin/sh
# All static checks. Needs ruff, shellcheck, eslint, Qt 6 (qmllint), cmake, ninja,
# clang-format, clang-tidy and gitleaks.
set -e
cd "$(dirname "$0")/.."
QMLLINT=${QMLLINT:-/usr/lib/qt6/bin/qmllint}

step() { printf '== %s\n' "$1"; }

step "drivers"
python3 tools/drivers.py check
step "ruff"
ruff check tools
ruff format --check tools
step "shellcheck"
shellcheck tools/*.sh design/ios/*.sh
step "eslint"
eslint --max-warnings 0 .
step "qmllint"
# Not sailfish/qml: Silica exists only in the Sailfish SDK.
"$QMLLINT" --max-warnings 0 app/qml/*.qml core/*.qml tests/*.qml
step "clang-format"
clang-format --dry-run --Werror app/*.cpp app/vault/*.cpp sailfish/src/*.cpp shared/*.h
step "clang-tidy"
# Configured for clang: Qt passes GCC options that clang-tidy rejects.
cmake -S app -B build/lint -G Ninja -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_EXPORT_COMPILE_COMMANDS=ON >/dev/null
clang-tidy --quiet -p build/lint app/*.cpp
step "secrets"
# The history once there is one, otherwise the files themselves.
if git rev-parse --verify -q HEAD >/dev/null; then
    gitleaks git --no-banner --redact .
fi
