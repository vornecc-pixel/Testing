#!/usr/bin/env python3
"""
tools/build.py — assemble the runnable script.

    src/overtonight.lua  +  assets/logo.lua  ->  overtonight.lua

The logo is stored once, as base64, in assets/logo.lua. The builder inlines it
into the script so the finished file can be pasted into an executor as a single
blob with no extra HTTP request.
"""
import base64
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src", "overtonight.lua")
LOGO = os.path.join(ROOT, "assets", "logo.lua")
OUT = os.path.join(ROOT, "overtonight.lua")

PLACEHOLDER = "--[[{{LOGO_CHUNKS}}]]"
CHUNK = 120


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

    built = source.replace(PLACEHOLDER, body)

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
