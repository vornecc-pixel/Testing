#!/usr/bin/env python3
"""Check that the generated documents still agree with the source.

The gameplay layer, the canonical taxonomy and the two generated documents
have to tell the same story.  This check fails when they do not:

* every gameplay row of src/ovx/gameplay.lua is read by the gameplay source,
  so no setting is a dead switch,
* every gameplay row is annotated with a canonical feature that exists,
* the canonical taxonomy still has zero leftover controls,
* the generated shortlist matches what the generator produces right now,
* the generated comparison matrix matches what the generator produces now,
* the numbers quoted in README.md and in the implementation document are the
  numbers the code actually has.

    python3 tools/docsync.py
"""

import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)

import lucky_features  # noqa: E402

GAMEPLAY = os.path.join(ROOT, "src", "ovx", "gameplay.lua")
GAMEPLAY_FEATURES = os.path.join(ROOT, "src", "ovx", "gameplay_features.lua")
SHORTLIST = os.path.join(ROOT, "docs", "lucky-feature-shortlist.md")
COMPARISON = os.path.join(ROOT, "docs", "lucky-comparison.md")
IMPLEMENTATION = os.path.join(ROOT, "docs", "lucky-gameplay-implementation.md")
README = os.path.join(ROOT, "README.md")
PREVIEW = os.path.join(ROOT, "preview", "gameplay.html")

FAILURES = []


def fail(message):
    FAILURES.append(message)


def read(path):
    with open(path, "r", encoding="utf-8") as handle:
        return handle.read()


def check_gameplay_rows():
    """Every gameplay setting is wired, annotated and unique."""
    source = read(GAMEPLAY)
    behaviour = read(GAMEPLAY_FEATURES)
    ids = re.findall(r'id = "(gp_[a-z0-9_]+)"', source)
    if len(ids) != len(set(ids)):
        duplicates = sorted({i for i in ids if ids.count(i) > 1})
        fail("duplicate gameplay row ids: %s" % ", ".join(duplicates))
    if not ids:
        fail("no gameplay rows found in src/ovx/gameplay.lua")

    # a row counts as wired when the behaviour module or the core module
    # reads it; the core owns the target, adapter and draw logic.  The
    # settings table itself does not count, only the code behind it.
    core = source.split("SETTINGS = {", 1)[-1]
    core = core.split("\n\t}\n", 1)[-1]
    unwired = [row for row in ids if row not in behaviour and row not in core]
    if unwired:
        fail("gameplay rows that no behaviour uses: %s" % ", ".join(unwired))

    annotated = re.findall(r'id = "gp_[a-z0-9_]+", feature = "([^"]+)"', source)
    if len(annotated) != len(ids):
        fail("%d of %d gameplay rows carry a canonical feature" % (len(annotated), len(ids)))
    known = {feature["id"] for feature in lucky_features.FEATURES}
    for group in annotated:
        for feature in group.split("|"):
            if feature not in known:
                fail("gameplay row annotated with unknown feature %r" % feature)
    return len(ids)


def check_taxonomy():
    """The taxonomy still has zero leftover controls."""
    keyed = lucky_features.collect()
    pools = {short: list(rows) for short, rows in keyed.items()}
    positions = {short: lucky_features.section_index(rows) for short, rows in keyed.items()}
    claimed = 0
    for feature in lucky_features.FEATURES:
        for short in ("bt", "pin", "tb"):
            claimed += len(lucky_features.claim(pools[short], feature["keys"].get(short, []), positions[short]))
    total = sum(len(rows) for rows in keyed.values())
    if claimed != total:
        fail("taxonomy claims %d of %d controls, %d are left over" % (claimed, total, total - claimed))
    return total, len(lucky_features.FEATURES)


def check_generated(document, command):
    """The generated document matches a fresh run of its generator."""
    handle, target = tempfile.mkstemp(suffix=".md")
    os.close(handle)
    try:
        subprocess.run(
            [sys.executable] + command + ["--out", target],
            cwd=ROOT, check=True, capture_output=True,
        )
        fresh = read(target)
    finally:
        os.unlink(target)
    if fresh != read(document):
        fail("%s is out of date, run %s" % (os.path.relpath(document, ROOT), os.path.basename(command[0])))


def check_numbers(rows, controls, features):
    """The numbers quoted in the documents are the numbers of the code."""
    built = len(lucky_features.overtonight_rows())
    expected = {
        README: ("**%d rows**" % rows, "**%d** of the %d" % (built, features)),
        IMPLEMENTATION: ("**%d**" % rows, "**%d of %d**" % (built, features)),
    }
    for path, needles in expected.items():
        text = read(path)
        for needle in needles:
            if needle not in text:
                fail("%s does not mention %s" % (os.path.relpath(path, ROOT), needle))
    text = read(SHORTLIST)
    for needle in ("**%d canonical gameplay features**" % features,
                   "* Gameplay controls read from the three artifacts: **%d**" % controls,
                   "* OverTonight gameplay rows: **%d** — they implement **%d** of the %d canonical features."
                   % (rows, built, features)):
        if needle not in text:
            fail("the shortlist does not mention %r" % needle)


def check_preview():
    """The gameplay preview is generated from the source, not written by hand."""
    handle, target = tempfile.mkstemp(suffix=".html")
    os.close(handle)
    try:
        subprocess.run(
            [sys.executable, os.path.join(HERE, "preview_gameplay.py"), "--out", target],
            cwd=ROOT, check=True, capture_output=True,
        )
        fresh = read(target)
    finally:
        os.unlink(target)
    if fresh != read(PREVIEW):
        fail("preview/gameplay.html is out of date, run tools/preview_gameplay.py")


def main():
    rows = check_gameplay_rows()
    controls, features = check_taxonomy()

    check_generated(SHORTLIST, [os.path.join(HERE, "lucky_features.py")])

    uploads = {
        "backtrack": "/tmp/arena-coding-uploads/backtrack_v1.7c.txt",
        "pin": "/tmp/arena-coding-uploads/pin.reta.txt",
        "tomboy": "/tmp/arena-coding-uploads/tomboy_hook_2.txt",
    }
    if all(os.path.exists(path) for path in uploads.values()):
        check_generated(
            COMPARISON,
            [
                os.path.join(HERE, "lucky_comparison.py"),
                "--backtrack", uploads["backtrack"],
                "--pin-reta", uploads["pin"],
                "--tomboy", uploads["tomboy"],
            ],
        )
    else:
        print("note: the uploaded artifacts are not on disk, the matrix was not regenerated")

    check_numbers(rows, controls, features)
    check_preview()

    if FAILURES:
        for message in FAILURES:
            print("FAIL %s" % message)
        return 1
    print("documentation is in sync (%d gameplay rows, %d features, %d controls)" % (rows, features, controls))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
