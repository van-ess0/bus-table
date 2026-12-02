#!/bin/sh
# Driver checks and offline tests. QMLTESTRUNNER overrides the runner.
set -e
cd "$(dirname "$0")/.."
python3 tools/drivers.py check
RUNNER=${QMLTESTRUNNER:-/usr/lib/qt6/bin/qmltestrunner}
HOME_DIR=$(mktemp -d)
trap 'rm -rf "$HOME_DIR"' EXIT
XDG_DATA_HOME=$HOME_DIR QT_QPA_PLATFORM=offscreen "$RUNNER" -input tests
