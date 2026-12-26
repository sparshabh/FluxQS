#!/usr/bin/env bash
set -euo pipefail

WALLPAPER="$HOME/Pictures/Wallpapers/.current_wallpaper"
AUDIO_FILE="$HOME/Hydrogen/Assets/Audio/startup.ogg"
STATE_FILE="/run/user/$(id -u)/hydrogen_booted"
LOCK_FILE="/tmp/hydrogen-boot.lock"
LOG_FILE="/tmp/qs.log"

FORCE=0
NO_AUDIO=0
for arg in "$@"; do
    case "$arg" in
        --force) FORCE=1 ;;
        --no-audio) NO_AUDIO=1 ;;
    esac
done

exec 9>"$LOCK_FILE"
flock 9

if [[ "$FORCE" -eq 1 ]]; then
    rm -f "$STATE_FILE"
fi

FIRST_BOOT=0
if [[ ! -f "$STATE_FILE" ]]; then
    FIRST_BOOT=1
    # 1–2. Hold dark for exactly 2 seconds before bringing up anything else
    sleep 2
fi

# Start awww daemon if needed so wallpaper transition is ready
if command -v awww-daemon >/dev/null 2>&1 && ! pgrep -x awww-daemon >/dev/null 2>&1; then
    setsid -f awww-daemon >/tmp/awww.log 2>&1 || true
    sleep 0.3
fi

# 4. Wallpaper transition (1.5s center) + matugen palette
if [[ -e "$WALLPAPER" ]] && command -v awww >/dev/null 2>&1; then
    awww img "$WALLPAPER" \
        --transition-type center \
        --transition-duration 1.5 \
        --transition-fps 60 >/tmp/awww-img.log 2>&1 || true
fi

if [[ -e "$WALLPAPER" ]] && command -v matugen >/dev/null 2>&1; then
    matugen image "$WALLPAPER" --mode dark >/tmp/matugen.log 2>&1 || true
fi

# 4b. Launch Quickshell with HYDROGEN_FIRST_BOOT driving Startup.qml
export HYDROGEN_FIRST_BOOT="$FIRST_BOOT"
if ! pgrep -x qs >/dev/null 2>&1; then
    setsid -f qs -d >"$LOG_FILE" 2>&1
fi

# 8. Startup sound on first boot (skipped if Startup.qml plays it or --no-audio is passed)
if [[ "$FIRST_BOOT" -eq 1 && "$NO_AUDIO" -eq 0 && -f "$AUDIO_FILE" ]]; then
    if command -v pw-play >/dev/null 2>&1; then
        pw-play "$AUDIO_FILE" >/dev/null 2>&1 &
    elif command -v paplay >/dev/null 2>&1; then
        paplay "$AUDIO_FILE" >/dev/null 2>&1 &
    elif command -v mpv >/dev/null 2>&1; then
        mpv --no-video --really-quiet "$AUDIO_FILE" >/dev/null 2>&1 &
    fi
fi

if [[ "$FIRST_BOOT" -eq 1 ]]; then
    touch "$STATE_FILE"
fi
