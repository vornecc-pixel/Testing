# OverTonight - Private

Roblox script built on the [vaderpaste](https://github.com/i77lhm/vaderpaste) UI library,
extended with the **OVX** layer: navigation rail, command palette, search, history,
favourites, notifications, tooltips, keybind editor, profile manager, a 3D character
preview, accessibility options and a settings store — and with a **gameplay layer**
that merges the best of the three uploaded Lucky artifacts (backtrack.tech v1.7c,
Pin.Reta and Tomboy Hook).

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
| `preview/gameplay.html` | interactive preview of the gameplay tab, generated from the source |
| `tools/preview_gameplay.py` | generates the gameplay preview from `src/ovx/gameplay.lua` |
| `tools/preview_test.js` | checks the generated gameplay preview against a small DOM harness |
| `docs/lucky-comparison.md` | every control of the uploaded Lucky artifacts compared with OverTonight |
| `tools/extract_uploaded.py` | pulls the feature inventory out of an uploaded Lucky artifact |
| `tools/lucky_comparison.py` | builds the Lucky vs OverTonight matrix from those inventories |
| `tools/lucky_features.py` | the 128 feature taxonomy of the three artifacts and the OverTonight column |
| `tools/docsync.py` | checks that the source, the taxonomy and the generated documents agree |
| `docs/lucky-feature-shortlist.md` | best of the best, tier by tier, with the OverTonight column |
| `docs/lucky-gameplay-implementation.md` | what the gameplay layer implements and where it came from |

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
| `gameplay.lua` | the gameplay layer: settings, engine adapter, menu, hooks and the draw pool |
| `gameplay_features.lua` | what every gameplay feature actually does |
| `gameplay_menu.lua` | the compact quick tabs that organise the gameplay groups |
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

That runs the build, the syntax check, the global check, the module test, the
end-to-end test and the documentation sync check. The individual steps:

```bash
node tools/luacheck.js overtonight.lua library.lua src/overtonight.lua src/ovx/*.lua
node tools/globals.js library.lua src/ovx/*.lua src/overtonight.lua overtonight.lua
node tools/selftest.js     # drives the OVX modules against a mock Roblox
node tools/e2e.js          # boots the finished overtonight.lua end to end
python3 tools/docsync.py   # the source, the taxonomy and the documents agree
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

## The gameplay layer

The `gameplay` tab holds **283 rows** that implement **128** of the 128
canonical gameplay features of the three uploaded Lucky artifacts. Every tier 1,
tier 2 and tier 3 canonical feature is unified in a single private build, and
every stateful row is a normal setting with a flag so it is saved with the
profiles.

| section | what it holds |
|---|---|
| aim | silent aim (Tomboy Hook), aim assist and instant equip (backtrack.tech), hitbox lift and crosshair target status (Pin.Reta), target filters, hit chance, inventory viewer, target panel, tracer, snapline and item finder |
| gun mods | no recoil, no bob, instant aim, instant bullet, instant mosin, rapid fire, rapid knife, sprint animation removal, unlocked fire modes, removed obstructions, double tap and muzzle flash |
| desync | anti aim, fake lag, resolve desync, underground bind, sky peek, tp peek, sit resolve, server resolver, stream sync, ghost of the server position and floor clip |
| esp | boxes, labels, health bar, skeleton, visible markers, chams, object esp, desyncing esp, corpse esp, high-kd marker and surrounding player markers |
| movement | fly, speed, jump hack, bunny hop, no fall damage, instant lean, no drown, water physics removal, landmine removal, multi use, third person, walk on water, long jump, gravity and pickup aura |
| world & view | field of view, zoom, aspect ratio, crosshair, viewmodel, self chams, custom offset, screen removals, whiz volume, look indicator, pitch visualizer, bullet impacts, skybox, potato mode, terrain colours, lighting, glare, haze, clouds, grass, foliage, extractions and cars |
| hud | hitmarker, hit effect, hit vfx, hit logs, hit sound, session data, client data spoofer, ui hider and notifiers |
| utility | freecam, tp kill, position and rotation spoofer, force render, sort inventory, mod and cheater detectors, animation player, custom pitch, trash talk, skin unlocker, character reset, mine detonation, uaz spawn and trader tools |

The behaviour lives in `src/ovx/gameplay_features.lua`, the state, the engine
adapter, the menu and the hooks in `src/ovx/gameplay.lua`. The weapon settings
table, the camera springs and the bullet module of the game are found the way
backtrack.tech and Tomboy Hook find them: through the garbage collector. Every
hook is put back and every instance is destroyed when the script is unloaded.

`docs/lucky-gameplay-implementation.md` has the full list, the donor of every
feature and the reasons behind the merge.

### The quick tabs

283 rows in two columns read as one long list, so the tab opens with a strip of
**compact quick tabs** on top — one button per group plus an `all` button that
shows every group again. The buttons carry the small square of the reference
menus: it is filled while its group is open. Every group header gets the same
accent mark and the shortcut of its group in brackets, the way the reference
shows a key slot.

| key | group |
|---|---|
| `1` | aim |
| `2` | gun mods |
| `3` | desync |
| `4` | esp |
| `5` | movement |
| `6` | world & view |
| `7` | hud |
| `8` | utility |
| `0` | every group |

The number keys only work while the `gameplay` tab is open and never with
`ctrl` or `shift`, so they do not collide with the shortcuts of the menu. A row
that is found through the search overlay opens its group first, and the group
that was open last is remembered with the profile.

The strip is built in `src/ovx/gameplay_menu.lua`. It only moves the groups
around: every row keeps its flag, its tooltip and its behaviour, and the
library keeps ownership of the controls.

### The gameplay preview

`preview/gameplay.html` shows the tab as it will look in the menu, with every
row of the real source, the tooltip of every row and the canonical Lucky
feature it implements. The toggles, sliders, dropdowns, keybinds, textboxes,
buttons and colour pickers work, the quick tabs above the columns open a single
group, the search box filters the rows and the panel on the right lists all
**128** canonical features, marking all **128** that are built.

The page is generated, not written by hand, so it cannot drift away from the
menu:

```bash
python3 tools/preview_gameplay.py     # writes preview/gameplay.html
node tools/preview_test.js            # checks the page against a DOM harness
```

Open it directly in a browser, or serve the folder:

```bash
python3 -m http.server 8791 --directory preview
```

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

Current result: **947** controls compared, **851** with an OverTonight
equivalent, **96** without one. The OverTonight column is joined against the
canonical taxonomy, so every control of all **128** canonical gameplay features
points at the OverTonight rows that answer it. All **819** gameplay controls are
matched; the remaining **96** rows are donor-specific menu chrome, which is not
gameplay.

## The Lucky feature taxonomy

`docs/lucky-feature-shortlist.md` folds the **819** gameplay controls of the
three artifacts into **128 canonical features**, says which artifact does each
one best, what the merged version looks like and which OverTonight row
implements it. The OverTonight column is read back from the source of the
gameplay module, so the document and the menu cannot drift apart.

```bash
python3 tools/lucky_features.py
```

Current result: **819** controls, **819** assigned, **0** left over, and
**128** of the **128** features implemented in OverTonight.
