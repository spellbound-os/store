#!/bin/sh
# shots.sh <spellbound tool> <web directory> <address of the live site>
# Pictures for the shop window: each app's first screen, and the one after a tap.
# The apps run in the watch's own sandbox. A picture that is already online is
# taken from there, so only new apps cost time.
set -eu
tool=$1 web=$2 live=$3
mkdir -p "$web/shots"
export tool web live
find "$web/files" -name '*.wasm' -print0 | xargs -0 -r -n 1 -P 4 sh -c '
  name=$(basename "$1" .wasm)
  app=$1
  shot() {
    out=$web/shots/$name-$1.png
    curl -sfm 20 -o "$out" "$live/shots/$name-$1.png" && return 0
    rm -f "$out"
    timeout 30 "$tool" apps shot -do "$2" "$app" "$out" >/dev/null 2>&1 || echo "no picture $1 of $name"
  }
  shot 1 "wait:800"
  shot 2 "wait:300 tap:228,228 wait:3500"
' sh
