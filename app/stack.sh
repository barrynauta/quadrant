#!/bin/sh
# stack.sh up | release | down | images
#   up      builds the test build (QUADRANT_TEST_SEAMS on, decision E1) of the CLI, the app and the two
#           stand-ins, and places them:
#           build/focus (APP_CLI), build/Quadrant.app (APP_BUNDLE), build/kb-write-standin,
#           build/stint-standin. The app holds its own copy of focus in Contents/Helpers.
#           Everything is signed with the local certificate. Idempotent.
#   release builds the app for daily use, without the test seams, into build/release/Quadrant.app
#           (own build folder .build-release, so the two builds do not rebuild each other).
#   down    stops the app of this build when it runs; the files stay.
#   images  prints nothing: this build uses no container images.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
app="$here/build/Quadrant.app"
# The signing identity: QUADRANT_SIGN_IDENTITY, else the maintainer's local certificate when this Mac has it,
# else ad hoc ("-"). An ad hoc or local signature makes macOS warn at the first start.
local_cert="Barry Local Code Signing"
if [ -n "${QUADRANT_SIGN_IDENTITY:-}" ]; then sign_as="$QUADRANT_SIGN_IDENTITY"
elif security find-identity -p codesigning 2>/dev/null | grep -q "\"$local_cert\""; then sign_as="$local_cert"
else sign_as="-"; fi

stop_app() {
  # only the app of this build: matched by its full path
  pkill -TERM -f "^$app/Contents/MacOS/Quadrant" 2>/dev/null || return 0
  for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
    pgrep -f "^$app/Contents/MacOS/Quadrant" >/dev/null || return 0
    sleep 0.25
  done
  pkill -KILL -f "^$app/Contents/MacOS/Quadrant" 2>/dev/null || true
}

case "${1:-}" in
  up)
    cd "$here"
    seams="-Xswiftc -DQUADRANT_TEST_SEAMS"
    for p in focus Quadrant kb-write-standin stint-standin; do swift build -c release $seams --product "$p" >&2; done
    bin="$(swift build -c release $seams --show-bin-path)"
    mkdir -p build
    chmod 755 build
    for p in focus kb-write-standin stint-standin; do
      cp "$bin/$p" "build/.$p.new"
      chmod 755 "build/.$p.new"
      mv -f "build/.$p.new" "build/$p"
    done
    codesign --force --options runtime --entitlements packaging/focus.entitlements -s "$sign_as" build/focus >&2

    stop_app
    new="build/.Quadrant.app.new"
    rm -rf "$new"
    mkdir -p "$new/Contents/MacOS" "$new/Contents/Helpers" "$new/Contents/Resources"
    cp packaging/Info.plist "$new/Contents/Info.plist"
    cp packaging/AppIcon.icns "$new/Contents/Resources/AppIcon.icns"
    cp "$bin/Quadrant" "$new/Contents/MacOS/Quadrant"
    cp "$bin/focus" "$new/Contents/Helpers/focus"
    chmod 755 "$new/Contents/MacOS/Quadrant" "$new/Contents/Helpers/focus"
    codesign --force --options runtime --entitlements packaging/focus.entitlements -s "$sign_as" "$new/Contents/Helpers/focus" >&2
    codesign --force --options runtime --entitlements packaging/Quadrant.entitlements -s "$sign_as" "$new" >&2
    rm -rf "$app"
    mv "$new" "$app"
    codesign --verify --strict --deep "$app"
    echo "CLI placed at $here/build/focus"
    echo "App placed at $app (signed, verified)"
    ;;
  release)
    cd "$here"
    bp=.build-release
    for p in focus Quadrant; do swift build -c release --build-path "$bp" --product "$p" >&2; done
    bin="$(swift build -c release --build-path "$bp" --show-bin-path)"
    out=build/release/Quadrant.app
    rm -rf "$out"
    mkdir -p "$out/Contents/MacOS" "$out/Contents/Helpers" "$out/Contents/Resources"
    cp packaging/Info.plist "$out/Contents/Info.plist"
    cp packaging/AppIcon.icns "$out/Contents/Resources/AppIcon.icns"
    cp "$bin/Quadrant" "$out/Contents/MacOS/Quadrant"
    cp "$bin/focus" "$out/Contents/Helpers/focus"
    chmod 755 "$out/Contents/MacOS/Quadrant" "$out/Contents/Helpers/focus"
    codesign --force --options runtime --entitlements packaging/focus.entitlements -s "$sign_as" "$out/Contents/Helpers/focus" >&2
    codesign --force --options runtime --entitlements packaging/Quadrant.entitlements -s "$sign_as" "$out" >&2
    codesign --verify --strict --deep "$out"
    echo "Release app placed at $here/$out (signed, verified, no test seams)"
    ;;
  down)
    stop_app
    echo "Quadrant.app is stopped."
    ;;
  images)
    ;;
  *)
    echo "usage: stack.sh up|release|down|images" >&2
    exit 1
    ;;
esac
