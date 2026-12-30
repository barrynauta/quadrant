#!/bin/sh
# stack.sh up | down | images
#   up      builds the release CLI and places it at build/focus (APP_CLI), with the two stand-ins
#           next to it. Idempotent: running it again rebuilds and replaces the same files.
#   down    nothing runs in the background, so there is nothing to stop; the files stay.
#   images  prints nothing: this build uses no container images.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
case "${1:-}" in
  up)
    cd "$here"
    swift build -c release --product focus >&2
    swift build -c release --product kb-write-standin >&2
    swift build -c release --product stint-standin >&2
    bin="$(swift build -c release --show-bin-path)"
    mkdir -p build
    chmod 755 build
    for p in focus kb-write-standin stint-standin; do
      cp "$bin/$p" "build/.$p.new"
      chmod 755 "build/.$p.new"
      mv -f "build/.$p.new" "build/$p"
    done
    echo "CLI placed at $here/build/focus"
    echo "The macOS app is not in scope for run 1 (APP_BUNDLE: none); nothing else to start."
    ;;
  down)
    echo "Nothing runs in the background; nothing to stop."
    ;;
  images)
    ;;
  *)
    echo "usage: stack.sh up|down|images" >&2
    exit 1
    ;;
esac
