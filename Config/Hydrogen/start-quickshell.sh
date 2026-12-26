#!/usr/bin/env bash
set -euo pipefail

SETTINGS_DIR="$HOME/.config/Hydrogen/Settings"
PROFILE_PATH="$SETTINGS_DIR/UserProfile.json"
AVATAR_OUT="$SETTINGS_DIR/qs_avatar_rounded.png"
LOG_FILE="/tmp/qs.log"
LOCK_FILE="/tmp/qs-start.lock"

mkdir -p "$SETTINGS_DIR"

# 1. Ensure UserProfile.json exists
if [[ ! -f "$PROFILE_PATH" ]]; then
    cat > "$PROFILE_PATH" <<JSON
{
  "user": {
    "name": "${USER:-pc}",
    "username": "${USER:-pc}",
    "avatar": "$AVATAR_OUT",
    "avatarSource": "$HOME/Pictures/user"
  },
  "preferences": {
    "clockFormat": "12h",
    "temperatureUnit": "C",
    "fontFamily": "Google Sans Flex"
  }
}
JSON
fi

# 2. Refresh rounded avatar if a source image exists (non-fatal)
python3 - "$PROFILE_PATH" "$AVATAR_OUT" <<'PY' || true
import json, pathlib, sys
from PIL import Image, ImageDraw

profile_path = pathlib.Path(sys.argv[1])
out_path = pathlib.Path(sys.argv[2])
home = pathlib.Path.home()

try:
    data = json.loads(profile_path.read_text())
except Exception:
    data = {}

user = data.setdefault("user", {})
raw_src = str(user.get("avatarSource") or "").strip()

candidates = []
if raw_src:
    p = pathlib.Path(raw_src).expanduser()
    if p.is_file():
        candidates.append(p)
    elif p.is_dir():
        candidates.extend(sorted(
            f for f in p.iterdir()
            if f.is_file() and f.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp", ".bmp"}
        ))

for fallback in [home / ".face", home / ".face.icon", pathlib.Path("/tmp/qs_avatar.png")]:
    if fallback.is_file():
        candidates.append(fallback)

src = next((c for c in candidates if c.exists()), None)
if src is not None:
    im = Image.open(src).convert("RGBA")
    side = min(im.size)
    left = (im.width - side) // 2
    top = (im.height - side) // 2
    im = im.crop((left, top, left + side, top + side)).resize((256, 256), Image.Resampling.LANCZOS)

    scale = 4
    radius = 48 * scale
    mask = Image.new("L", (256 * scale, 256 * scale), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, 256 * scale - 1, 256 * scale - 1),
        radius=radius,
        fill=255,
    )
    mask = mask.resize((256, 256), Image.Resampling.LANCZOS)
    im.putalpha(mask)
    im.save(out_path)

if out_path.exists() and user.get("avatar") != str(out_path):
    user["avatar"] = str(out_path)
    profile_path.write_text(json.dumps(data, indent=2) + "\n")
PY

# 3. Prevent overlapping restarts, then start Quickshell if not already running
exec 9>"$LOCK_FILE"
flock 9

if [[ "${1:-}" == "--restart" ]]; then
    pkill -x qs || true
    sleep 0.4
fi

if ! pgrep -x qs >/dev/null 2>&1; then
    setsid -f qs -d >"$LOG_FILE" 2>&1
fi
