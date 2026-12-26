#!/usr/bin/env bash

WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
CURRENT_WALLPAPER="$WALLPAPER_DIR/.current_wallpaper"

# Pick a random image (jpg, jpeg, png, webp, gif)
WALLPAPER=$(find "$WALLPAPER_DIR" -type f \( \
  -iname "*.jpg" -o \
  -iname "*.jpeg" -o \
  -iname "*.png" -o \
  -iname "*.webp" -o \
  -iname "*.gif" \
  \) | shuf -n 1)

# Exit cleanly if the folder is empty
if [ -z "$WALLPAPER" ]; then
  echo "No wallpapers found in $WALLPAPER_DIR" >&2
  exit 1
fi

awww img "$WALLPAPER" \
  --transition-type wave \
  --transition-wave 10,10 \
  --transition-duration 2 \
  --transition-fps 60 &&
  matugen image "$WALLPAPER" --source-color-index 0 &&
  ln -sf "$WALLPAPER" "$CURRENT_WALLPAPER"
hyprctl reload >/dev/null 2>&1 || true
pywalfox update >/dev/null 2>&1 || true
