#!/bin/sh
# Everything CI runs: static checks, tests on Qt 6 (and Qt 5 if present), coverage.
set -e
cd "$(dirname "$0")/.."
tools/lint.sh
tools/test.sh
if [ -x "${QT5_QMLTESTRUNNER:-/usr/bin/qmltestrunner}" ]; then
    QMLTESTRUNNER=${QT5_QMLTESTRUNNER:-/usr/bin/qmltestrunner} tools/test.sh
fi
tools/coverage.sh
