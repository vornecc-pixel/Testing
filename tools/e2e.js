#!/usr/bin/env node
/*
 * tools/e2e.js — boot the generated script end to end.
 *
 * The finished overtonight.lua is run inside the mock engine: the library
 * is "downloaded" over http and the OVX modules are compiled at runtime,
 * exactly like they are in Roblox.
 *
 *   node tools/e2e.js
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

/* The generated script is Luau (the modules are inlined as source strings),
 * the test VM is plain Lua, so the Luau-isms are rewritten first. */
function preprocess(source) {
  return luau.generalizedIteration(
    luau.expandTernary(luau.expandCompound(luau.stripContinue(source)))
  );
}

let generated = preprocess(read(path.join(ROOT, "overtonight.lua")));
const library = preprocess(read(path.join(ROOT, "library.lua")));

// The rewriters skip string literals, so the modules that are embedded in
// the generated script are still Luau. They are replaced with the rewritten
// sources here.
generated = generated.replace(
  /\{ "([a-z0-9_]+)", \[==\[\n([\s\S]*?)\n\]==\] \},/g,
  (match, name) => {
    const file = path.join(ROOT, "src", "ovx", `${name}.lua`);
    if (!fs.existsSync(file)) {
      throw new Error(`the generated script embeds an unknown module: ${name}`);
    }
    const body = preprocess(read(file)).replace(/\n+$/, "");
    return `{ "${name}", [==[\n${body}\n]==] },`;
  }
);

if (generated.includes("]====]") || library.includes("]====]")) {
  throw new Error("the sources contain the sequence ]====]");
}

const source = [
  `local mockRoblox = (function()\n${read(path.join(TEST_DIR, "mock_roblox.lua"))}\nend)()`,
  `local makeMockLibrary = (function()\n${read(path.join(TEST_DIR, "mock_library.lua"))}\nend)()`,
  `local GENERATED_SOURCE = [====[\n${generated}\n]====]`,
  `local LIBRARY_SOURCE = [====[\n${library}\n]====]`,
  `local LOADER_SOURCE = [====[\n${read(path.join(ROOT, "tools", "loader.lua"))}\n]====]`,
  read(path.join(TEST_DIR, "e2e.lua")),
].join("\n\n");

const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);

const chunk = lauxlib.luaL_loadbuffer(L, to_luastring(source), null, to_luastring("=e2e"));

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
