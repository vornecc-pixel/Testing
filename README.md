# OverTonight - Private

Roblox script built on the [vaderpaste](https://github.com/i77lhm/vaderpaste) UI library.

## Layout

| path | what it is |
|---|---|
| `src/overtonight.lua` | source of the script (edit this) |
| `overtonight.lua` | built, runnable script — logo embedded, ready to paste into an executor |
| `library.lua` | vendored vaderpaste library, patched with `logo` / `watermark` support |
| `assets/logo.lua` | logo as a Lua module (`logo.image` = base64 PNG data URI) |
| `assets/logo.png` | the logo itself, 480×160 with alpha |
| `tools/build.py` | assembles `overtonight.lua` from `src/` + `assets/logo.lua` |
| `tools/luacheck.js` | Lua/Luau syntax validator (handles `+=`, `continue`, if-expressions) |
| `preview/index.html` | interactive mockup of the menu |

## Build

```bash
python3 tools/build.py
node tools/luacheck.js overtonight.lua
```

`tools/luacheck.js` needs `luaparse`:

```bash
npm install luaparse     # or: LUAPARSE_PATH=/path/to/luaparse node tools/luacheck.js ...
```

## Run

The script fetches the UI library at runtime, in order:

1. `https://raw.githubusercontent.com/vornecc-pixel/Testing/arena/d1ab5f7d-testing/library.lua`
2. `https://raw.githubusercontent.com/i77lhm/vaderpaste/refs/heads/main/library.lua` (upstream fallback)

The logo is embedded in `overtonight.lua`, so no second request is needed.
