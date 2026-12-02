#!/bin/sh
# Line, branch and function coverage of core/ and drivers/, measured by running them in Node.
# Writes coverage/lcov.info and fails below the thresholds.
set -e
cd "$(dirname "$0")/.."
mkdir -p coverage
node --test --experimental-test-coverage \
    --test-coverage-include='core/**/*.js' \
    --test-coverage-include='drivers/*/driver.js' \
    --test-coverage-exclude='drivers/_template/**' \
    --test-coverage-lines=95 --test-coverage-branches=85 --test-coverage-functions=90 \
    --test-reporter=spec --test-reporter-destination=stdout \
    --test-reporter=lcov --test-reporter-destination=coverage/lcov.info \
    tests/node/*.test.mjs
