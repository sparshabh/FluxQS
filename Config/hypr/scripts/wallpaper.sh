#!/usr/bin/env bash

WALLPAPER="$1"

if [ -z "$WALLPAPER" ] || [ ! -f "$WALLPAPER" ]; then
  echo "Wallpaper not found: $WALLPAPER" >&2
  exit 1
fi

# 0. Remove all awww-daemon cache
rm -rf ~/.cache/awww/

# 1. Start awww-daemon cleanly if not already running
if ! pgrep -x "awww-daemon" >/dev/null; then
  rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/awww"
  awww-daemon >/dev/null 2>&1 &
fi

# Wait until daemon is ready
while ! awww query >/dev/null 2>&1; do
  sleep 0.5
done

# 2. Set black screen immediately and hold it briefly
sleep 0.5

awww clear 000000

sleep 1

# 3. Fade into wallpaper & update Matugen
awww img "$WALLPAPER" --transition-type center --transition-duration 2 --transition-fps 60

matugen image "$WALLPAPER" --source-color-index 0

hyprctl reload >/dev/null 2>&1 || true
pywalfox update >/dev/null 2>&1 || true
killall -SIGUSR1 kitty >/dev/null 2>&1 || true
