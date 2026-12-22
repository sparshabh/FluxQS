#!/usr/bin/env python3
"""Generate per-module Colors.qml singletons from Colors/Colors.json.

Reads Colors/config.toml, loads every section's input_path once, and writes
each output_path atomically. Called by Matugen after the palette is written.
"""

import json
import os
import tempfile
import tomllib
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
CONFIG_PATH = BASE_DIR / "Colors" / "config.toml"


def resolve(path_text: str) -> Path:
    path = Path(os.path.expanduser(str(path_text)))
    return path if path.is_absolute() else BASE_DIR / path


def load_colors(path: Path) -> dict:
    with path.open(encoding="utf-8") as handle:
        data = json.load(handle)
    colors = {
        key: str(value)
        for key, value in data.items()
        if isinstance(key, str)
        and key.isidentifier()
        and isinstance(value, str)
        and value.startswith("#")
    }
    # Convenience alias: let components use Colors.text or Colors.on_surface.
    if "text" not in colors and "on_surface" in colors:
        colors["text"] = colors["on_surface"]
    return colors


def build_qml(colors: dict, singleton: bool) -> str:
    lines = []
    if singleton:
        lines += ["pragma Singleton", ""]
    lines.append("import QtQuick")
    if singleton:
        lines.append("import Quickshell")
    lines += ["", "Singleton {" if singleton else "QtObject {", "    id: root", ""]
    for key in sorted(colors):
        lines.append(f'    property color {key}: "{colors[key]}"')
    lines += ["}", ""]
    return "\n".join(lines)


def atomic_write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(dir=path.parent, prefix=".colors-", suffix=".qml")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            handle.write(text)
        os.replace(tmp_name, path)
    except BaseException:
        try:
            os.unlink(tmp_name)
        except FileNotFoundError:
            pass
        raise


def iter_sections(table: dict, prefix: str = ""):
    """Yield (dotted-name, section) including nested tables like colors_Modules.Bar."""
    for key, value in table.items():
        if not isinstance(value, dict):
            continue
        name = f"{prefix}.{key}" if prefix else key
        if "input_path" in value and "output_path" in value:
            yield name, value
        else:
            yield from iter_sections(value, name)


def main() -> None:
    with CONFIG_PATH.open("rb") as handle:
        config = tomllib.load(handle)

    cache = {}
    for name, section in iter_sections(config):
        input_path = section["input_path"]
        output_path = section["output_path"]

        source = resolve(input_path)
        if source not in cache:
            cache[source] = load_colors(source)

        qml = build_qml(cache[source], bool(section.get("singleton", True)))
        target = resolve(output_path)
        atomic_write(target, qml)
        print(f"[{name}] {source} -> {target}")


if __name__ == "__main__":
    main()
