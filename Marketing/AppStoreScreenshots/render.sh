#!/bin/zsh
# Render Wakey App Store posters (3 languages × 3 platforms).
# Poster sources live in ../src; outputs are written next to this script.
#   iphone-<lang>/   1320 × 2868  (iPhone 6.9", rendered at 2× from a 660 × 1434 canvas)
#   ipad-<lang>/     2064 × 2752  (iPad 13",   rendered at 2× from a 1032 × 1376 canvas)
#   mac-<lang>/      2880 × 1800  (Mac,        rendered at 3× from a 960 × 600 canvas)
# <lang> is one of hans hant en.
set -euo pipefail

cd "$(dirname "$0")"

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
# Isolated profile so renders don't collide with a running Chrome instance.
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT

render() {
  local name="$1" lang="$2" platform="$3" scale="$4" size="$5"
  mkdir -p "$platform-$lang"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --user-data-dir="$PROFILE" --no-first-run --no-default-browser-check \
    --force-device-scale-factor="$scale" --window-size="$size" \
    --virtual-time-budget=4000 \
    --screenshot="$platform-$lang/${name}.png" \
    "file://$PWD/../src/$lang/$platform/${name}.html" 2>/dev/null
}

mac_posters=(01-intro 02-caffeinate 03-eyecare 04-stretch 05-hydration 06-pro)
mobile_posters=(01-intro 02-eyecare 03-stretch 04-hydration)
langs=(hans hant en)

for lang in $langs; do
  for name in $mac_posters; do
    render "$name" "$lang" mac 3 960,600
    echo "rendered mac-$lang/${name}.png"
  done
  for name in $mobile_posters; do
    render "$name" "$lang" iphone 2 660,1434
    echo "rendered iphone-$lang/${name}.png"
    render "$name" "$lang" ipad 2 1032,1376
    echo "rendered ipad-$lang/${name}.png"
  done
done
