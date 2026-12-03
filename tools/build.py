#!/usr/bin/env python3
"""
tools/build.py — assemble the runnable script.

    src/overtonight.lua  +  assets/logo.lua  +  src/ovx/*.lua  ->  overtonight.lua

The logo is stored once, as base64, in assets/logo.lua. The builder inlines it
into the script so the finished file can be pasted into an executor as a single
blob with no extra HTTP request.

The OVX enhancement layer lives in src/ovx as separate modules. They are
inlined as source strings so the generated script stays a single file; the
loader in src/overtonight.lua compiles them at runtime.
"""
import base64
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src", "overtonight.lua")
LOGO = os.path.join(ROOT, "assets", "logo.lua")
OVX_DIR = os.path.join(ROOT, "src", "ovx")
OUT = os.path.join(ROOT, "overtonight.lua")

PLACEHOLDER = "--[[{{LOGO_CHUNKS}}]]"
MODULES_PLACEHOLDER = "--[[{{OVX_MODULES}}]]"
CHUNK = 120

# The order the modules are embedded in. `init` boots the rest, so it is last
# in the file but the loader keeps its own ordering.
MODULE_ORDER = [
    "core",
    "ui",
    "gameplay_features",
    "gameplay_menu",
    "gameplay",
    "tools",
    "nav",
    "statusbar",
    "configmgr",
    "keybinds",
    "motion",
    "preview3d",
    "init",
]


def logo_chunks():
    """Pull the base64 payload out of assets/logo.lua."""
    with open(LOGO, "r", encoding="utf-8") as fh:
        text = fh.read()
    chunks = re.findall(r'^\t"([A-Za-z0-9+/=]+)",$', text, re.MULTILINE)
    if not chunks:
        raise SystemExit("assets/logo.lua: no base64 chunks found")
    return chunks


def rebuild_logo_module(chunks):
    """Keep assets/logo.lua in sync with the chunk list we just read."""
    body = "\n".join('\t"%s",' % c for c in chunks)
    out = (
        "-- OverTonight - Private\n"
        "-- Logo asset, embedded as a base64 PNG data URI (480x160).\n"
        "-- Usage:\n"
        "--   local logo = loadstring(game:HttpGet(\".../assets/logo.lua\"))()\n"
        "--   ImageLabel.Image = logo.image\n"
        "\n"
        "local parts = {\n%s\n}\n"
        "\n"
        'local IMAGE = "data:image/png;base64," .. table.concat(parts)\n'
        "\n"
        "return {\n"
        "\timage = IMAGE,\n"
        "\twidth = 480,\n"
        "\theight = 160,\n"
        "\tget = function()\n"
        "\t\treturn IMAGE\n"
        "\tend,\n"
        "}\n"
    ) % body
    with open(LOGO, "w", encoding="utf-8") as fh:
        fh.write(out)


def module_sources():
    """Read every OVX module and return {name: source}."""
    if not os.path.isdir(OVX_DIR):
        raise SystemExit("missing src/ovx directory")

    found = {}
    for entry in sorted(os.listdir(OVX_DIR)):
        if not entry.endswith(".lua"):
            continue
        name = entry[:-4]
        with open(os.path.join(OVX_DIR, entry), "r", encoding="utf-8") as fh:
            found[name] = fh.read()

    missing = [name for name in MODULE_ORDER if name not in found]
    if missing:
        raise SystemExit("src/ovx is missing: %s" % ", ".join(missing))

    extra = [name for name in found if name not in MODULE_ORDER]
    if extra:
        raise SystemExit(
            "src/ovx has modules that are not in MODULE_ORDER: %s" % ", ".join(sorted(extra))
        )

    return found


def render_modules(sources):
    """Render the module table as Lua source.

    Each module becomes a { name, source } pair; the source is wrapped in a
    long bracket string so it survives verbatim.
    """
    lines = []
    for name in MODULE_ORDER:
        source = sources[name].rstrip("\n")
        if "]=]" in source:
            raise SystemExit("src/ovx/%s.lua contains the sequence ]=]" % name)
        lines.append('\t{ "%s", [==[' % name)
        lines.append(source)
        lines.append("]==] },")
    return "\n".join(lines)


def main():
    if not os.path.exists(SRC):
        raise SystemExit("missing src/overtonight.lua")

    chunks = logo_chunks()

    # sanity check: the chunks must decode to the real png
    raw = base64.b64decode("".join(chunks))
    png = os.path.join(ROOT, "assets", "logo.png")
    if os.path.exists(png):
        with open(png, "rb") as fh:
            if fh.read() != raw:
                raise SystemExit("assets/logo.lua and assets/logo.png are out of sync")

    body = "\n".join('\t"%s",' % c for c in chunks)

    with open(SRC, "r", encoding="utf-8") as fh:
        source = fh.read()

    if PLACEHOLDER not in source:
        raise SystemExit("placeholder %s not found in src/overtonight.lua" % PLACEHOLDER)

    if MODULES_PLACEHOLDER not in source:
        raise SystemExit("placeholder %s not found in src/overtonight.lua" % MODULES_PLACEHOLDER)

    built = source.replace(PLACEHOLDER, body)
    built = built.replace(MODULES_PLACEHOLDER, render_modules(module_sources()))

    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(built)

    rebuild_logo_module(chunks)

    print("built %s (%d lines, %.1f KB)" % (
        os.path.relpath(OUT, ROOT),
        built.count("\n") + 1,
        len(built) / 1024.0,
    ))


if __name__ == "__main__":
    main()
