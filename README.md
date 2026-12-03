# OverTonight - Private

Roblox script built on the [vaderpaste](https://github.com/i77lhm/vaderpaste) UI library,
extended with the **OVX** layer: navigation rail, command palette, search, history,
favourites, notifications, tooltips, keybind editor, profile manager, a 3D character
preview, accessibility options and a settings store.

## Layout

| path | what it is |
|---|---|
| `src/overtonight.lua` | source of the script (edit this) |
| `src/ovx/*.lua` | the OVX modules, one file per feature |
| `overtonight.lua` | built, runnable script — logo embedded, ready to paste into an executor |
| `library.lua` | vendored vaderpaste library, patched with `logo` / `watermark` support |
| `assets/logo.lua` | logo as a Lua module (`logo.image` = base64 PNG data URI) |
| `assets/logo.png` | the logo itself, 480×160 with alpha |
| `tools/build.py` | assembles `overtonight.lua` from `src/` + `assets/logo.lua` |
| `tools/luau.js` | shared Luau → Lua rewriting used by all the tools |
| `tools/luacheck.js` | Lua/Luau syntax validator |
| `tools/globals.js` | AST check for unexpected globals |
| `tools/selftest.js` | headless test of the OVX modules (fengari) |
| `tools/e2e.js` | headless test of the generated script (fengari) |
| `tools/test/` | mock Roblox engine, mock vaderpaste API and the test bodies |
| `tools/test.sh` | builds the script and runs every check |
| `preview/index.html` | interactive mockup of the menu |
| `docs/lucky-comparison.md` | every control of the uploaded Lucky artifacts compared with OverTonight |
| `tools/extract_uploaded.py` | pulls the feature inventory out of an uploaded Lucky artifact |
| `tools/lucky_comparison.py` | builds the Lucky vs OverTonight matrix from those inventories |

## OVX modules

| module | what it adds |
|---|---|
| `core.lua` | element registry, settings store, undo/redo, shared helpers, unload |
| `ui.lua` | notifications, tooltips, context menus, confirmation dialog, HUD |
| `tools.lua` | command palette, search overlay, history, favourites, pinned settings |
| `nav.lua` | navigation rail, tab switching, collapsible sections, indicator |
| `statusbar.lua` | the watermark: logo, fps, ping, place id, user, menu button |
| `configmgr.lua` | profiles (save / load / rename / delete), autosave, dirty tracking |
| `keybinds.lua` | keybind capture and the rebinding editor |
| `motion.lua` | reduced motion and tween handling |
| `preview3d.lua` | 3D character preview in its own window: viewport, turntable, camera |
| `init.lua` | boots the modules in order and wires them together |

## The visible interface

* **Status bar (the watermark).** Top left, draggable. It is the chip of
  the library: a two pixel accent line on top, two nested frames and the
  content that hugs its text — 40 pixels high, nothing more. It carries the
  OverTonight logo, the product name and the live `fps`, `ping`, `place id`
  and `user name`. Every line is measured before it is drawn, so the labels
  can never overlap, and the bar is the way back to the menu when the window
  was closed. The `HIDE` / `SHOW` button on the right toggles the menu.
* **Window header.** The logo and the title live in a 30px header band below
  the accent line, with a close button on the right. The stock library drew
  the title through the accent line, that is fixed.
* **Character preview.** Its own window (620×540) next to the menu, opened
  from the misc tab, the command palette or the `open character preview`
  action. It is not a tab of the main menu any more and it stops rendering
  while it is closed.
* **Menu toggle.** The `toggle menu` binding (`Insert` by default) shows and
  hides the whole window, the status bar keeps working while it is hidden.
* **Unload.** `unload everything` sits in the `quick actions` section of the
  config tab, next to the copy button in the `about` section of the misc tab,
  and it is also a command in the command palette (`ctrl+k` → `unload
  everything`). It asks for a confirmation and then removes the complete
  runtime: the menu, the status bar, the character preview, every GUI
  instance, every signal connection and every background loop. The mouse
  cursor and the mouse behaviour go back to the game and the settings are
  written one last time. Running the script again afterwards works just as
  well — a second run unloads the first one on its own.

  The script also publishes itself: `getgenv().OverTonight.unload()` does
  the same thing without opening the menu.

## Build

```bash
python3 tools/build.py
```

## Test

```bash
./tools/test.sh
```

That runs the build, the syntax check, the global check, the module test and the
end-to-end test. The individual steps:

```bash
node tools/luacheck.js overtonight.lua library.lua src/overtonight.lua src/ovx/*.lua
node tools/globals.js library.lua src/ovx/*.lua src/overtonight.lua overtonight.lua
node tools/selftest.js     # drives the OVX modules against a mock Roblox
node tools/e2e.js          # boots the finished overtonight.lua end to end
```

The syntax checker needs `luaparse`, the runtime tests need `fengari`:

```bash
npm install luaparse     # or: LUAPARSE_PATH=/path/to/luaparse node tools/luacheck.js ...
npm install fengari      # or: FENGARI_PATH=/path/to/fengari node tools/selftest.js
```

`tools/luau.js` rewrites the Luau-isms before parsing or running: compound
assignment (`x += y`), `continue`, if-expressions and generalized iteration
(`for key, value in table do`).

## Run

The script fetches the UI library at runtime, in order:

1. `https://raw.githubusercontent.com/vornecc-pixel/Testing/arena/d1ab5f7d-testing/library.lua`
2. `https://raw.githubusercontent.com/i77lhm/vaderpaste/refs/heads/main/library.lua` (upstream fallback)

The logo is embedded in `overtonight.lua`, so no second request is needed.

## Lucky comparison

`docs/lucky-comparison.md` lists **every** user facing control of the three
uploaded Lucky artifacts (backtrack.tech v1.7c, Pin.Reta and Tomboy Hook), one
row per control, with the OverTonight equivalent in the last column. Where
OverTonight has no equivalent the cell reads exactly `- No Comparison`.

The matrix is generated, so it can be rebuilt after an edit:

```bash
python3 tools/lucky_comparison.py \
    --backtrack /tmp/arena-coding-uploads/backtrack_v1.7c.txt \
    --pin-reta  /tmp/arena-coding-uploads/pin.reta.txt \
    --tomboy   /tmp/arena-coding-uploads/tomboy_hook_2.txt \
    --out docs/lucky-comparison.md
```

Current result: **947** controls compared, **39** with an OverTonight
equivalent, **908** without one. Nothing from the gap list has been
implemented yet — the shortlist at the end of the document is what the next
feature round should be picked from.
