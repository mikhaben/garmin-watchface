#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# dependencies = []
# ///
import json
import sys
import zlib
from pathlib import Path

COLORS = ["yellow", "green", "cyan", "magenta", "red", "violet", "white"]
MODES = ["light", "dark", "auto"]
DATE_MODES = ["weekday", "month", "both"]
BOOLEANS = ["ampm"]
KEYS = ["color", "mode", "date", *BOOLEANS]


def fail(message: str) -> None:
    raise SystemExit(f"settings.json: {message}")


def load(path: Path) -> dict:
    try:
        settings = json.loads(path.read_text())
    except json.JSONDecodeError as error:
        fail(f"not valid JSON ({error})")
    unknown = sorted(set(settings) - set(KEYS))
    missing = sorted(set(KEYS) - set(settings))
    if unknown:
        fail(f"unknown keys {unknown}; allowed keys are {KEYS}")
    if missing:
        fail(f"missing keys {missing}")
    if settings["color"] not in COLORS:
        fail(f"color must be one of {COLORS}, got {settings['color']!r}")
    if settings["mode"] not in MODES:
        fail(f"mode must be one of {MODES}, got {settings['mode']!r}")
    if settings["date"] not in DATE_MODES:
        fail(f"date must be one of {DATE_MODES}, got {settings['date']!r}")
    for key in BOOLEANS:
        if not isinstance(settings[key], bool):
            fail(f"{key} must be true or false, got {settings[key]!r}")
    return settings


def monkey_c(settings: dict) -> str:
    normalized = json.dumps({key: settings[key] for key in KEYS}, sort_keys=True)
    preset_hash = zlib.crc32(normalized.encode()) & 0x7FFFFFFF
    flag = lambda key: "true" if settings[key] else "false"
    return "\n".join([
        "import Toybox.Lang;",
        "",
        "module DevPreset {",
        f"    const HASH = {preset_hash};",
        f"    const COLOR = {COLORS.index(settings['color'])};",
        f"    const MODE = {MODES.index(settings['mode'])};",
        f"    const DATE = {DATE_MODES.index(settings['date'])};",
        f"    const AMPM = {flag('ampm')};",
        "}",
        "",
    ])


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit("usage: make_preset.py <settings.json> <DevPreset.mc>")
    source, target = Path(sys.argv[1]), Path(sys.argv[2])
    target.write_text(monkey_c(load(source)))
    print(f"{target}: written from {source}")


if __name__ == "__main__":
    main()
