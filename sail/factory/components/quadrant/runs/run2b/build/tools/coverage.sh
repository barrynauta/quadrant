#!/bin/sh
# Runs every test with coverage and keeps the report in reports/coverage.txt (FOC-R80: core lines >= 80%).
set -eu
cd "$(dirname "$0")/.."
swift test --enable-code-coverage
data="$(dirname "$(swift test --show-codecov-path)")/default.profdata"
mkdir -p reports
core=.build/debug/QuadrantCoreTests.xctest/Contents/MacOS/QuadrantCoreTests
cli=.build/debug/FocusCLITests.xctest/Contents/MacOS/FocusCLITests
app=.build/debug/QuadrantAppTests.xctest/Contents/MacOS/QuadrantAppTests
{
  echo "Coverage of QuadrantCore (all test targets)"
  xcrun llvm-cov report "$core" -object "$cli" -object "$app" -instr-profile "$data" -ignore-filename-regex='(\.build|Tests|QuadrantSystem|QuadrantAppKit|FocusCLIKit|standin|focus/)'
  echo
  echo "Coverage of the whole package"
  xcrun llvm-cov report "$core" -object "$cli" -object "$app" -instr-profile "$data" -ignore-filename-regex='(\.build|Tests)/'
} > reports/coverage.txt
grep TOTAL reports/coverage.txt
