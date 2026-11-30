#!/bin/zsh
# Render the Wakey promo posters (2880×1800) into mac/.
set -euo pipefail

cd "$(dirname "$0")"

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

render() {
  local name="$1"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
    --force-device-scale-factor=1 --window-size=2880,1800 \
    --virtual-time-budget=4000 \
    --screenshot="mac/${name}.png" \
    "file://$PWD/src/${name}.html" 2>/dev/null
}

for name in 01-wakey-overview 02-caffeinate 03-eyecare 04-stretch 05-hydration; do
  render "$name"
  echo "rendered mac/${name}.png"
done
