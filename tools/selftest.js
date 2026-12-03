#!/usr/bin/env node
/*
 * tools/selftest.js — run the headless OVX self test.
 *
 * The test needs a Lua VM, so fengari (a Lua 5.3 implementation in JavaScript)
 * is used. It is resolved from FENGARI_PATH, the local node_modules or the
 * usual temporary checkout.
 *
 *   node tools/selftest.js
 */
const fs = require("fs");
const path = require("path");

const ROOT = path.dirname(__dirname);
const TEST_DIR = path.join(ROOT, "tools", "test");

function loadFengari() {
  const candidates = [
    process.env.FENGARI_PATH,
    "fengari",
    path.join(ROOT, "tools", "node_modules", "fengari"),
    "/tmp/luatest/node_modules/fengari",
  ].filter(Boolean);

  for (const candidate of candidates) {
    try {
      return require(candidate);
    } catch (e) {
      /* try the next one */
    }
  }
  throw new Error("fengari not found — run `npm install fengari` in tools/");
}

const { lua, lauxlib, lualib, to_luastring, to_jsstring } = loadFengari();
const luau = require("./luau.js");

function read(file) {
  return fs.readFileSync(file, "utf8");
}

// The OVX modules are handed to the test as source strings, exactly like the
// generated script does at runtime.
const MODULE_ORDER = [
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
];

// The modules are Luau, the test VM is plain Lua, so the Luau-isms are
// rewritten the same way the syntax checker does it.
const moduleTable = MODULE_ORDER.map((name) => {
  const raw = read(path.join(ROOT, "src", "ovx", `${name}.lua`)).replace(/\n+$/, "");
  const source = luau.generalizedIteration(
    luau.expandTernary(luau.expandCompound(luau.stripContinue(raw)))
  );
  if (source.includes("]=]")) {
    throw new Error(`src/ovx/${name}.lua contains the sequence ]=]`);
  }
  return `\t{ "${name}", [==[\n${source}\n]==] },`;
}).join("\n");

// The mock files end with a `return`, so they are wrapped in a function to
// turn them into values that the test can use.
const source = [
  `local mockRoblox = (function()\n${read(path.join(TEST_DIR, "mock_roblox.lua"))}\nend)()`,
  `local makeMockLibrary = (function()\n${read(path.join(TEST_DIR, "mock_library.lua"))}\nend)()`,
  `local OVX_MODULES = {\n${moduleTable}\n}\n`,
  read(path.join(TEST_DIR, "selftest.lua")),
].join("\n\n");

const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);

const chunk = lauxlib.luaL_loadbuffer(
  L,
  to_luastring(source),
  null,
  to_luastring("=selftest")
);

if (chunk !== lua.LUA_OK) {
  console.error(to_jsstring(lua.lua_tostring(L, -1)));
  process.exit(1);
}

const status = lua.lua_pcall(L, 0, 1, 0);
if (status !== lua.LUA_OK) {
  console.error(to_jsstring(lua.lua_tostring(L, -1)));
  process.exit(1);
}

const result = lua.lua_tointeger(L, -1);
process.exit(result === 0 ? 0 : 1);
