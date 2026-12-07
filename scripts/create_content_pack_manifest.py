#!/usr/bin/env python3
"""Create a bounded, data-only content-pack manifest for GitHub hosting."""

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

MAX_PACK_SIZE = 512 * 1024
LANGUAGES = ("fa", "en", "ru")
COLOR_KEYS = {
    "bg", "bg2", "card", "card2", "line", "txt", "dim", "dim2",
    "acc", "acc2", "warn", "err", "ok",
}
FEATURE_KEYS = {
    "translationOverrides", "customThemes", "layoutTemplates", "mozillaAuthPreview"
}
NATIVE_TEXT_KEYS = {
    "tileLabel", "tileDisconnected", "tileConnected",
    "notificationFailure", "notificationDisconnect",
}


def safe_text(value, limit):
    return (
        isinstance(value, str)
        and 0 < len(value) <= limit
        and not any(ord(char) < 0x20 or char in "<>&\"'`\\" for char in value)
    )


def validate_pack(pack, version):
    if not isinstance(pack, dict) or set(pack) != {
        "schema", "version", "translations", "themes", "layouts", "featureFlags", "nativeText"
    }:
        raise ValueError("pack must contain only the documented data fields")
    if pack["schema"] != 1 or pack["version"] != version:
        raise ValueError("pack schema/version does not match the requested version")
    translations = pack["translations"]
    if not isinstance(translations, dict) or set(translations) != set(LANGUAGES):
        raise ValueError("translations must provide fa, en, and ru dictionaries")
    for dictionary in translations.values():
        if not isinstance(dictionary, dict) or len(dictionary) > 500:
            raise ValueError("invalid translation dictionary")
        if any(not safe_text(key, 180) or not safe_text(value, 400)
               for key, value in dictionary.items()):
            raise ValueError("translation keys and values must be safe plain text")

    themes = pack["themes"]
    if not isinstance(themes, dict) or len(themes) > 12:
        raise ValueError("invalid theme collection")
    for theme_id, theme in themes.items():
        if not re.fullmatch(r"[a-z0-9_-]{1,24}", theme_id) or not isinstance(theme, dict):
            raise ValueError("invalid theme identifier or object")
        if set(theme) != {"name", "colors"} or not isinstance(theme["name"], dict):
            raise ValueError("themes must contain localized names and colors only")
        if set(theme["name"]) != set(LANGUAGES) or any(
            not safe_text(name, 80) for name in theme["name"].values()
        ):
            raise ValueError("invalid localized theme names")
        colors = theme["colors"]
        if not isinstance(colors, dict) or not colors or any(
            key not in COLOR_KEYS or not re.fullmatch(r"#[0-9a-fA-F]{6}", color)
            for key, color in colors.items()
        ):
            raise ValueError("theme colors must use the allowlisted hex color tokens")

    layouts = pack["layouts"]
    if not isinstance(layouts, dict) or len(layouts) > 8:
        raise ValueError("invalid layout collection")
    for layout_id, layout in layouts.items():
        if not re.fullmatch(r"[a-z0-9_-]{1,24}", layout_id) or not isinstance(layout, dict):
            raise ValueError("invalid layout identifier or object")
        if set(layout) != {"name", "density"} or layout["density"] not in {
            "compact", "comfortable"
        }:
            raise ValueError("layout templates support only compact or comfortable density")
        if not isinstance(layout["name"], dict) or set(layout["name"]) != set(LANGUAGES) or any(
            not safe_text(name, 80) for name in layout["name"].values()
        ):
            raise ValueError("invalid localized layout names")

    features = pack["featureFlags"]
    if not isinstance(features, dict) or set(features) != FEATURE_KEYS or any(
        not isinstance(value, bool) for value in features.values()
    ):
        raise ValueError("featureFlags must use the supported boolean data-only switches")
    native_text = pack["nativeText"]
    if not isinstance(native_text, dict) or not set(native_text).issubset(NATIVE_TEXT_KEYS):
        raise ValueError("nativeText contains an unsupported field")
    for localized in native_text.values():
        if not isinstance(localized, dict) or set(localized) != set(LANGUAGES) or any(
            not safe_text(text, 160) for text in localized.values()
        ):
            raise ValueError("nativeText must contain safe fa, en, and ru strings")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pack-file", required=True, type=Path)
    parser.add_argument("--version", required=True, type=int)
    parser.add_argument("--min-version-code", type=int, default=5)
    parser.add_argument("--description-fa", required=True)
    parser.add_argument("--description-en", required=True)
    parser.add_argument("--description-ru", required=True)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()

    if args.version < 1 or args.min_version_code < 1:
        parser.error("version values must be positive integers")
    expected_name = f"content-pack-{args.version}.json"
    if args.pack_file.name != expected_name:
        parser.error(f"--pack-file must be named {expected_name}")
    descriptions = {
        "fa": args.description_fa,
        "en": args.description_en,
        "ru": args.description_ru,
    }
    if any(not safe_text(text, 600) for text in descriptions.values()):
        parser.error("descriptions must be safe plain text of 1–600 characters")

    try:
        data = args.pack_file.read_bytes()
        if not data or len(data) > MAX_PACK_SIZE:
            raise ValueError("pack must be between 1 byte and 512 KiB")
        pack = json.loads(data.decode("utf-8"))
        validate_pack(pack, args.version)
        manifest = {
            "schema": 1,
            "packageName": "io.repower.vpn",
            "version": args.version,
            "minVersionCode": args.min_version_code,
            "file": expected_name,
            "size": len(data),
            "sha256": hashlib.sha256(data).hexdigest(),
            "description": descriptions,
        }
        output = args.output or args.pack_file.parent / "manifest.json"
        output.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    except (OSError, UnicodeDecodeError, json.JSONDecodeError, ValueError) as error:
        print(f"content-pack manifest generation failed: {error}", file=sys.stderr)
        return 1

    print(f"Wrote {output} ({len(data)} bytes, SHA-256 {manifest['sha256']})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
