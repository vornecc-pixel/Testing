#!/usr/bin/env python3
"""Build the interactive preview of the gameplay tab.

The preview is generated from the real source, so it cannot drift away from
the menu that actually ships:

* every row, its kind, its default, its tooltip and the canonical Lucky
  feature it implements are read out of `src/ovx/gameplay.lua`,
* the section layout comes from the `WORLD_SECTIONS` table of the same file,
* the feature names and their tier come from the taxonomy in
  `tools/lucky_features.py`,
* the toolbar numbers are counted from the source, not typed in.

    python3 tools/preview_gameplay.py
    python3 tools/preview_gameplay.py --out preview/gameplay.html
"""

import argparse
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)

import lucky_features  # noqa: E402

GAMEPLAY = os.path.join(ROOT, "src", "ovx", "gameplay.lua")
SHORTLIST = os.path.join(ROOT, "docs", "lucky-feature-shortlist.md")


def read(path):
    with open(path, "r", encoding="utf-8") as handle:
        return handle.read()


def lua_string_list(source, name):
    """Read a local table of strings, e.g. `local HIT_PARTS = { "Head", ... }`."""
    match = re.search(r"local\s+" + name + r"\s*=\s*\{(.*?)\}", source, re.S)
    if not match:
        return []
    return re.findall(r'"([^"]*)"', match.group(1))


def read_sections(source):
    """The section layout across the gameplay tabs."""
    block = re.search(r"local\s+WORLD_SECTIONS\s*=\s*\{(.*?)\n\t\}", source, re.S)
    sections = []
    if not block:
        return sections
    for match in re.finditer(
        r'\{\s*id = "([^"]+)",(?: tab = "([^"]+)",)? name = "([^"]+)",(?: short = "([^"]+)",)? side = "([^"]+)"',
        block.group(1),
    ):
        sections.append(
            {
                "id": match.group(1),
                "tab": match.group(2) or "combat",
                "name": match.group(3),
                "short": match.group(4) or match.group(1),
                "side": match.group(5),
            }
        )
    return sections


def read_settings(source):
    """Every row of the gameplay tab, with everything the menu shows."""
    block = source.split("local SETTINGS = {", 1)[1]
    rows = []
    pattern = re.compile(
        r'\{\s*id = "([^"]+)", feature = "([^"]+)", group = "([^"]+)", kind = "([^"]+)",(.*?)\n\t\t\},',
        re.S,
    )
    for row_id, feature, group, kind, rest in pattern.findall(block):
        row = {
            "id": row_id,
            "feature": feature.split("|"),
            "group": group,
            "kind": kind,
            "name": value(rest, "name"),
            "tooltip": value(rest, "tooltip"),
        }
        if kind == "toggle":
            row["default"] = "default = true" in rest
        elif kind == "slider":
            row["default"] = number(rest, "default")
            row["min"] = number(rest, "min")
            row["max"] = number(rest, "max")
            row["interval"] = number(rest, "interval")
            row["suffix"] = value(rest, "suffix")
        elif kind == "dropdown":
            row["multi"] = "multi = true" in rest
            if row["multi"]:
                default_match = re.search(r"\bdefault\s*=\s*\{(.*?)\}", rest, re.S)
                row["default"] = re.findall(r'"([^"]*)"', default_match.group(1)) if default_match else []
            else:
                row["default"] = value(rest, "default")
            row["items"] = dropdown_items(rest, source)
        elif kind == "colorpicker":
            row["default"] = colour(rest)
            row["alpha"] = number(rest, "alpha")
        elif kind == "keybind":
            key_match = re.search(r"\bdefault\s*=\s*Enum\.(?:KeyCode|UserInputType)\.([A-Za-z0-9_]+)", rest)
            row["default"] = key_match.group(1) if key_match else "None"
            row["mode"] = value(rest, "mode") or "hold"
        elif kind == "textbox":
            row["default"] = value(rest, "default")
            row["placeholder"] = value(rest, "placeholder")
        elif kind == "button":
            row["default"] = None
        rows.append(row)
    return rows


def value(body, key):
    match = re.search(r'\b' + key + r'\s*=\s*"([^"]*)"', body)
    return match.group(1) if match else ""


def number(body, key):
    match = re.search(r"\b" + key + r"\s*=\s*(-?[\d.]+)", body)
    if not match:
        return None
    text = match.group(1)
    return int(text) if text.isdigit() or (text.startswith("-") and text[1:].isdigit()) else float(text)


def dropdown_items(body, source):
    """The choices of a dropdown, resolved against the source tables."""
    match = re.search(r"\bitems\s*=\s*([A-Z_]+)\s*,", body)
    if match:
        return lua_string_list(source, match.group(1))
    match = re.search(r"\bitems\s*=\s*\{(.*?)\}", body, re.S)
    if match:
        return re.findall(r'"([^"]*)"', match.group(1))
    return []


def colour(body):
    """The default colour of a colourpicker, as a hex string."""
    match = re.search(r"Color3\.fromRGB\((\d+),\s*(\d+),\s*(\d+)\)", body)
    if not match:
        return "#FFFFFF"
    return "#%02X%02X%02X" % tuple(int(part) for part in match.groups())


def feature_table():
    """The canonical features, with their name, domain and tier."""
    out = {}
    for feature in lucky_features.FEATURES:
        out[feature["id"]] = {
            "name": feature["name"],
            "domain": feature["domain"],
            "tier": feature["tier"],
            "best": feature["best"],
            "why": feature["why"],
        }
    return out


def build():
    source = read(GAMEPLAY)
    rows = read_settings(source)
    sections = read_sections(source)
    features = feature_table()

    implemented = set(lucky_features.overtonight_rows().keys())
    for row in rows:
        row["feature_names"] = [
            features.get(feature, {}).get("name", feature) for feature in row["feature"]
        ]

    counts = {}
    for row in rows:
        counts[row["kind"]] = counts.get(row["kind"], 0) + 1

    TAB_LABELS = [
        ("combat", "Combat"),
        ("esp", "ESP"),
        ("world", "World Visuals"),
        ("misc", "Misc/Exploits"),
        ("settings", "Settings"),
    ]
    tabs = [
        {
            "id": tab_id,
            "name": tab_name,
            "key": idx + 1,
            "rows": len([r for r in rows if any(s["id"] == r["group"] and s["tab"] == tab_id for s in sections)]),
        }
        for idx, (tab_id, tab_name) in enumerate(TAB_LABELS)
    ]

    groups = []
    for index, section in enumerate(sections):
        group = dict(section)
        group["key"] = index + 1
        group["rows"] = len([row for row in rows if row["group"] == section["id"]])
        groups.append(group)

    return {
        "tabs": tabs,
        "sections": sections,
        "groups": groups,
        "rows": rows,
        "features": features,
        "implemented": sorted(implemented),
        "totals": {
            "rows": len(rows),
            "features": len(lucky_features.FEATURES),
            "implemented": len(implemented),
            "kinds": counts,
        },
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default=os.path.join(ROOT, "preview", "gameplay.html"))
    args = parser.parse_args()

    data = build()
    template = read(os.path.join(HERE, "preview_gameplay.html"))
    html = template.replace("/*__GAMEPLAY_DATA__*/null", json.dumps(data, indent=1))

    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    with open(args.out, "w", encoding="utf-8") as handle:
        handle.write(html)
    print("wrote %s (%d rows, %d features)" % (args.out, data["totals"]["rows"], data["totals"]["features"]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
