#!/usr/bin/env python3
import os
import re
import shutil
import subprocess
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent
QML_COLLISION = re.compile(
    r"^\s*(?:readonly\s+)?property\s+\S+\s+(on[A-Z]\S*|\S*Changed)\s*:", re.MULTILINE
)
RELOADS = [
    ("hyprland", ["hyprctl", "reload"]),
    ("kitty", ["killall", "-SIGUSR1", "kitty"]),
    ("cava", ["killall", "-SIGUSR1", "cava"]),
    ("pywalfox", ["pywalfox", "update"]),
]
data = tomllib.loads((ROOT / "Config.toml").read_text())

for section, entry in data.items():
    if not isinstance(entry, dict):
        continue
    src_raw = entry.get("input", "")
    dst_raw = entry.get("output", "")
    if not src_raw or not dst_raw or "blah" in src_raw or "blah" in dst_raw:
        continue

    src = Path(os.path.expanduser(src_raw))
    if not src.is_absolute():
        src = ROOT / src

    dst = Path(os.path.expanduser(dst_raw))
    if dst.suffix == ".qml":
        collision = QML_COLLISION.search(src.read_text())
        if collision:
            raise SystemExit(
                f"[{section}] refusing illegal QML property `{collision.group(1)}` in {src}"
            )
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.is_symlink():
        dst.unlink()
    shutil.copy2(src, dst)
    print(f"[{section}] {src} -> {dst}")

for name, cmd in RELOADS:
    print(f"[reload] {name}: {' '.join(cmd)}")
    try:
        subprocess.run(
            cmd,
            check=False,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=5,
        )
    except Exception as exc:
        print(f"[reload] {name} skipped: {exc}")
