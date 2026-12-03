#!/usr/bin/env python3
"""Extract the user-facing feature inventory out of the uploaded Lucky artifacts.

The three sources live outside the repository (they were uploaded by the user),
so the paths are arguments and the extractor is intentionally standalone.

    python3 tools/extract_uploaded.py /tmp/arena-coding-uploads/backtrack_v1.7c.txt ...
"""

import json
import re
import sys

Q = r"""(?:"([^"]*)"|'([^']*)')"""

CONTROL_KINDS = {
    "toggle",
    "slider",
    "dropdown",
    "keybind",
    "textbox",
    "button",
    "colorpicker",
    "label",
    "picker",
}


def val(body, key):
    """Return the first string assigned to `key` inside `body` (case insensitive)."""
    match = re.search(r"\b" + key + r"\s*=\s*" + Q, body, re.IGNORECASE)
    if not match:
        return ""
    return match.group(1) if match.group(1) is not None else (match.group(2) or "")


def indent_of(line):
    width = 0
    for char in line:
        if char == "\t":
            width += 1
        elif char == " ":
            width += 0.25
        else:
            break
    return width


def extract_backtrack(path):
    """backtrack.tech v1.7c uses `recv:kind({ name = ..., flag = ... })`.

    The options of a setting live in a `configuration({ name = ... }, function(v)`
    block, so the walk keeps a stack of those blocks and names the section
    after the one the control was created in.
    """
    lines = open(path, encoding="utf-8", errors="replace").read().split("\n")

    base = {}
    for index, line in enumerate(lines):
        match = re.search(r"(?:local\s+)?(\w+)\s*=\s*(\w+):tab\(\{", line)
        if match:
            base[match.group(1)] = (val(line[match.end():], "name"), "")
        match = re.search(r"local\s+(\w+)\s*=\s*(\w+):column\(\)", line)
        if match and match.group(2) in base:
            base[match.group(1)] = base[match.group(2)]
        match = re.search(r"local\s+(\w+)\s*=\s*(\w+):section\(\{", line)
        if match and match.group(2) in base:
            base[match.group(1)] = (base[match.group(2)][0], val(line[match.end():], "name"))
        match = re.search(r"local\s+(\w+)\s*,\s*(\w+)\s*=\s*(\w+):multi_section\(\{", line)
        if match:
            block = line[match.end():] + " " + (lines[index + 1] if index + 1 < len(lines) else "")
            names = [a or b for a, b in re.findall(r'"([^"]*)"|\'([^\']*)\'', block)][:2]
            parent = base.get(match.group(3), ("?", ""))
            for var, name in zip((match.group(1), match.group(2)), names):
                base[var] = (parent[0], name)

    kinds = (
        "toggle|slider|dropdown|keybind|textbox|button|label|colorpicker"
        "|notification|splitter|button_holder|multi_section|hovering|tool_tip"
    )
    rows = []
    stack = []
    pending = []

    for index, line in enumerate(lines):
        width = indent_of(line)
        while stack and width <= stack[-1][0]:
            stack.pop()
        for match in re.finditer(r"configuration\(\{", line):
            name = val(line[match.end():], "name")
            func = re.search(r"function\((\w+)", line[match.end():])
            if not func:
                continue
            owner = None
            for back in re.finditer(
                r"(\w+):(toggle|slider|dropdown|keybind|textbox|button|label|colorpicker)\(",
                line[: match.start()],
            ):
                owner = back.group(1)
            if owner is None:
                for back in range(index - 1, max(-1, index - 20), -1):
                    found = re.findall(
                        r"(\w+):(toggle|slider|dropdown|keybind|textbox|button|label|colorpicker)\(",
                        lines[back],
                    )
                    if found:
                        owner = found[-1][0]
                        break
            parent = base.get(owner, ("", ""))[1] if owner else ""
            label = (parent + " / " + name) if parent else name
            pending.append((width, func.group(1), label))

        for match in re.finditer(r"(\w+|\)):(" + kinds + r")\(\s*\{", line):
            receiver, kind = match.group(1), match.group(2)
            if receiver == ")":
                previous = None
                for back in re.finditer(
                    r"(\w+):(toggle|slider|dropdown|keybind|textbox|button|label|colorpicker)\(",
                    line[: match.start()],
                ):
                    previous = back.group(1)
                receiver = previous or "?"
            # the whole element block, so the flag is found no matter how
            # long the callback is
            start_width = indent_of(line)
            block = [line[match.end():]]
            for follow in range(index + 1, len(lines)):
                if indent_of(lines[follow]) <= start_width and lines[follow].strip():
                    break
                block.append(lines[follow])
            body = "\n".join(block)
            tab, section = base.get(receiver, ("?", ""))
            for scope in stack:
                if scope[1] == receiver:
                    section = (section + " / " if section else "") + scope[2]
            number = index + 1
            if tab in ("?", ""):
                if 12061 <= number <= 12990:
                    tab, section = "Players", "ESP"
                elif number < 16600:
                    tab = "Settings"
                elif number < 18179:
                    tab = "Combat"
                elif number < 18781:
                    tab = "Players"
                elif number < 19978:
                    tab = "Misc"
                else:
                    tab = "Visuals"
            rows.append(
                {
                    "tab": tab,
                    "section": section,
                    "kind": kind,
                    "flag": val(body, "flag"),
                    "name": val(body, "name"),
                    "tooltip": val(body, "tooltip"),
                }
            )

        stack.extend(pending)
        pending = []

    return rows


def extract_pin_reta(path):
    """Pin.Reta uses `box:AddToggle('flag', { Text = '...' })` style elements."""
    text = open(path, encoding="utf-8", errors="replace").read()

    def quoted(*groups):
        for group in groups:
            if group:
                return group
        return ""

    tabs = {}
    for match in re.finditer(r"(\w+)\s*=\s*ui\.window:AddTab\(\s*" + Q, text):
        tabs[match.group(1)] = quoted(match.group(2), match.group(3)).upper()

    boxes = {}
    for match in re.finditer(
        r"(\w+)\s*=\s*ui\.tabs\.(\w+):(AddLeftTabbox|AddRightTabbox|AddLeftGroupbox|AddRightGroupbox)\(\s*(?:" + Q + r")?",
        text,
    ):
        boxes["ui.box." + match.group(1)] = [tabs.get(match.group(2), match.group(2).upper()), ""]

    scopes = dict(boxes)
    for match in re.finditer(r"local\s+(\w+)\s*=\s*([\w.]+):AddTab\(\s*" + Q, text):
        parent = scopes.get(match.group(2), [str(match.group(2)), ""])
        scopes[match.group(1)] = parent + [quoted(match.group(3), match.group(4)).upper()]
    for match in re.finditer(r"(?:local\s+)?(\w+)\s*=\s*([\w.]+):Add(?:Left|Right)Groupbox\(\s*" + Q, text):
        parent = scopes.get(match.group(2), [str(match.group(2)), ""])
        scopes[match.group(1)] = parent + [quoted(match.group(3), match.group(4)).upper()]
        if match.group(2).startswith("ui.tabs."):
            # the script also addresses the group box through `ui.box.<name>`
            scopes["ui.box." + match.group(1)] = [
                tabs.get(match.group(2).split(".")[-1], match.group(2).split(".")[-1].upper()),
                quoted(match.group(3), match.group(4)).upper(),
            ]
    for match in re.finditer(r"local\s+(\w+)\s*=\s*([\w.]+):AddDependencyBox\(\)", text):
        parent = scopes.get(match.group(2), [str(match.group(2)), ""])
        scopes[match.group(1)] = parent + ["DEPENDENCIES"]

    rows = []
    kinds = "Toggle|Slider|Dropdown|Button|Label|TextBox|Colorpicker|ComboBox|Hotkey"
    pattern = re.compile(r"([\w.]+):Add(" + kinds + r")\(\s*" + Q + r"\s*,\s*\{(.{0,320}?)(?:\}\s*[,)]|\}\s*:)", re.S)
    for match in pattern.finditer(text):
        receiver, kind = match.group(1), match.group(2)
        flag = quoted(match.group(3), match.group(4))
        body = match.group(5)
        path = scopes.get(receiver, [str(receiver)])
        rows.append(
            {
                "tab": path[0],
                "section": " / ".join(str(part) for part in path[1:] if part),
                "kind": kind,
                "flag": flag,
                "name": val(body, "Text"),
                "tooltip": "",
            }
        )

    for match in re.finditer(r":AddKeyPicker\(\s*" + Q + r"\s*,\s*\{(.{0,200}?)Text\s*=\s*" + Q, text, re.S):
        rows.append(
            {
                "tab": "KEYBINDS",
                "section": "key picker",
                "kind": "KeyPicker",
                "flag": quoted(match.group(1), match.group(2)),
                "name": val(match.group(0), "Text"),
                "tooltip": "",
            }
        )
    return rows


def extract_tomboy(path):
    """Tomboy Hook uses `section:Toggle({ Name = ..., Flag = ... })`."""
    text = open(path, encoding="utf-8", errors="replace").read()

    def quoted(*groups):
        for group in groups:
            if group:
                return group
        return ""

    pages = {}
    for match in re.finditer(r"local\s+(\w+)\s*=\s*Window:Page\(\{\s*Name\s*=\s*" + Q, text):
        pages[match.group(1)] = quoted(match.group(2), match.group(3))

    alias = dict(pages)
    for match in re.finditer(r"local\s+(\w+)\s*=\s*(\w+)\s*\r?\n", text):
        if match.group(1) not in alias and match.group(2) in alias:
            alias[match.group(1)] = alias[match.group(2)]

    sections = {}
    for match in re.finditer(r"local\s+(\w+)\s*=\s*(\w+):Section\(\{\s*Name\s*=\s*" + Q, text):
        sections[match.group(1)] = (alias.get(match.group(2), match.group(2)), quoted(match.group(3), match.group(4)))

    rows = []
    kinds = "Toggle|Slider|Dropdown|Button|Label|TextBox|Colorpicker|Hotkey|ComboBox"
    for match in re.finditer(r"([\w.]+):(" + kinds + r")\(\s*\{", text):
        receiver, kind = match.group(1), match.group(2)
        body = text[match.end(): match.end() + 500]
        section = sections.get(receiver)
        if section:
            tab, name = section
        else:
            tab, name = alias.get(receiver, receiver), ""
        rows.append(
            {
                "tab": tab,
                "section": name,
                "kind": kind,
                "flag": val(body, "Flag"),
                "name": val(body, "Name"),
                "tooltip": "",
            }
        )

    for match in re.finditer(r"([\w.]+):Label\(\s*" + Q, text):
        body = text[match.end(): match.end() + 400]
        section = sections.get(match.group(1))
        if section:
            tab, name = section
        else:
            tab, name = alias.get(match.group(1), match.group(1)), ""
        rows.append(
            {
                "tab": tab,
                "section": name,
                "kind": "Label",
                "flag": val(body, "Flag"),
                "name": quoted(match.group(2), match.group(3)),
                "tooltip": "",
            }
        )

    for match in re.finditer(r"\):Colorpicker\(\s*\{[^}]*?Flag\s*=\s*" + Q, text):
        owner = None
        for back in re.finditer(r"(\w+):(?:Toggle|Slider|Dropdown|Label|Button|TextBox)\(", text[: match.start()]):
            owner = back.group(1)
        section = sections.get(owner) if owner else None
        if section:
            tab, name = section
        else:
            tab, name = (alias.get(owner, owner), "") if owner else ("(chained)", "")
        rows.append(
            {
                "tab": tab,
                "section": name,
                "kind": "Colorpicker",
                "flag": quoted(match.group(1), match.group(2)),
                "name": "",
                "tooltip": "",
            }
        )
    return rows


EXTRACTORS = {
    "backtrack": extract_backtrack,
    "pin_reta": extract_pin_reta,
    "tomboy": extract_tomboy,
}


def main():
    if len(sys.argv) < 3:
        print("usage: extract_uploaded.py <kind> <path> [...]", file=sys.stderr)
        return 2
    kind = sys.argv[1]
    if kind not in EXTRACTORS:
        print("unknown kind: %s" % kind, file=sys.stderr)
        return 2
    out = []
    for path in sys.argv[2:]:
        out.extend(EXTRACTORS[kind](path))
    json.dump(out, sys.stdout, indent=1, ensure_ascii=False)
    print()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
