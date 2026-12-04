#!/usr/bin/env node
/*
 * tools/globals.js — report global reads that are not part of the Roblox /
 * Luau standard library.
 *
 * The syntax checker only proves a file parses. This one walks the AST and
 * lists every identifier that is read but never declared in the file, so
 * typos such as using an undeclared local (which silently becomes a global
 * and is always nil) are caught before the script is shipped.
 *
 *   LUAPARSE_PATH=/tmp/luacheck/node_modules/luaparse node tools/globals.js file.lua
 */
const fs = require("fs");
const path = require("path");

const luau = require("./luau.js");
const luaparse = luau.loadLuaparse();

// Names that exist in the Roblox / Luau runtime and therefore never have to
// be declared.
const KNOWN = new Set([
  "assert", "error", "ipairs", "next", "pairs", "pcall", "print", "select",
  "tonumber", "tostring", "type", "unpack", "xpcall", "math", "string", "table",
  "os", "coroutine", "debug", "utf8", "bit32", "vector", "task", "game", "workspace",
  "script", "shared", "Instance", "Vector2", "Vector3", "CFrame", "Color3",
  "UDim", "UDim2", "Enum", "Ray", "Region3", "BrickColor", "TweenInfo",
  "NumberRange", "NumberSequence", "ColorSequence", "ColorSequenceKeypoint",
  "Rect", "Font", "Random", "DateTime", "Time", "OverlapParams", "RaycastParams",
  "NumberSequenceKeypoint", "UDim", "UDim2", "Enum",
  "ViewportPoint", "PhysicalProperties", "Faces", "Axes", "loadstring",
  "load", "require", "getgenv", "setclipboard", "writefile", "readfile",
  "appendfile", "makefolder", "isfile", "isfolder", "listfiles", "delfile",
  "request", "http_request", "syn", "gethui", "getconnections", "identifyexecutor",
  "isexecutorclosure", "hookfunction", "newproxy", "rawequal", "rawget",
  "getgc", "mouse1click", "mouse1press", "mouse1release", "getexecutors",
  "mousemoverel", "mouse1move", "mouse2click", "mouse2press", "mouse2release",
  "hookmetamethod", "checkcaller", "getcallingscript", "clonefunction",
  "rawlen", "rawset", "setmetatable", "getmetatable", "collectgarbage",
  "warn", "tick", "time", "spawn", "delay", "wait", "elapsedTime",
  "settings", "plugin", "pluginManager", "mouse", "Lighting",
  "SoundService", "TweenService", "RunService", "UserInputService",
  "GuiService", "Players", "HttpService", "TeleportService", "ContextActionService",
  "MarketplaceService", "TextService", "LocalizationService", "Teams",
  "CollectionService", "PathfindingService", "PhysicsService", "Debris",
  "ContentProvider", "RemoteEvent", "RemoteFunction", "BindableEvent",
  "BindableFunction", "Vector3int16", "Float16", "self",
  // the library publishes itself through getgenv(), so `library` is a global
  "library", "getcustomasset", "getcustomassetid", "setcustomasset",
]);

const LUAU_KEYWORDS = new Set([
  "and", "break", "do", "else", "elseif", "end", "false", "for", "function",
  "goto", "if", "in", "local", "nil", "not", "or", "repeat", "return", "then",
  "true", "until", "while", "continue",
]);

function analyse(ast) {
  const leaked = [];
  const unknown = new Map();

  function record(name, line) {
    if (KNOWN.has(name) || LUAU_KEYWORDS.has(name)) return;
    if (!unknown.has(name)) unknown.set(name, line);
  }

  function walkAll(list, scope) {
    for (const item of list || []) walk(item, scope);
  }

  function walk(node, scope) {
    if (!node || typeof node !== "object") return;
    if (Array.isArray(node)) {
      walkAll(node, scope);
      return;
    }

    switch (node.type) {
      case "FunctionDeclaration": {
        if (node.identifier && node.identifier.type === "Identifier" && node.isLocal) {
          // `local function f()` — the name is visible inside its own body
          scope.add(node.identifier.name);
        }
        const inner = new Set(scope);
        if (node.isVararg) inner.add("...");
        for (const p of node.parameters || []) inner.add(p.name);
        walkAll(node.body, inner);
        return;
      }
      case "LocalStatement": {
        for (const v of node.variables || []) scope.add(v.name);
        for (const v of node.variables || []) walkAll(v.init, scope);
        return;
      }
      case "AssignmentStatement": {
        walkAll(node.init, scope);
        for (const v of node.variables || []) {
          if (v.type === "Identifier" && !scope.has(v.name)) {
            leaked.push({ name: v.name, line: v.loc ? v.loc.start.line : 0 });
          } else {
            walk(v, scope);
          }
        }
        return;
      }
      case "ForGenericStatement": {
        const inner = new Set(scope);
        for (const v of node.variables || []) inner.add(v.name);
        walkAll(node.iterators, scope);
        walkAll(node.body, inner);
        return;
      }
      case "ForNumericStatement": {
        const inner = new Set(scope);
        if (node.variable) inner.add(node.variable.name);
        walk(node.start, scope);
        walk(node.end, scope);
        walk(node.step, scope);
        walkAll(node.body, inner);
        return;
      }
      case "MemberExpression": {
        // `a.b` — `b` is a property name, not a variable read.
        walk(node.base, scope);
        return;
      }
      case "CallExpression": {
        const callee = node.base;
        if (callee && callee.type === "MemberExpression") {
          // `a:b()` — the method name is a property, only the base is read.
          walk(callee.base, scope);
        } else if (callee) {
          walk(callee, scope);
        }
        walkAll(node.arguments, scope);
        return;
      }
      case "TableConstructorExpression": {
        for (const field of node.fields || []) {
          if (field.type === "TableKeyString") {
            // `{ name = value }` — the key is a property name
            walk(field.value, scope);
          } else {
            walk(field.key, scope);
            walk(field.value, scope);
          }
        }
        return;
      }
      case "Identifier": {
        if (!scope.has(node.name)) {
          record(node.name, node.loc ? node.loc.start.line : 0);
        }
        return;
      }
      default:
        break;
    }

    for (const key of Object.keys(node)) {
      if (key === "type" || key === "loc" || key === "range") continue;
      walk(node[key], scope);
    }
  }

  walk(ast, new Set());
  return { leaked, unknown };
}

let failed = false;

for (const file of process.argv.slice(2)) {
  const raw = fs.readFileSync(file, "utf8");
  const source = luau.toLua(raw).source;
  let ast;
  try {
    ast = luaparse.parse(source, { luaVersion: "5.3", locations: true });
  } catch (err) {
    console.log(`\x1b[31m✗ ${file}\x1b[0m  ${err.message}`);
    failed = true;
    continue;
  }

  const { leaked, unknown } = analyse(ast);

  if (leaked.length === 0 && unknown.size === 0) {
    console.log(`\x1b[32m✓ ${path.basename(file)}\x1b[0m  no unexpected globals`);
    continue;
  }

  failed = true;
  console.log(`\x1b[33m! ${path.basename(file)}\x1b[0m`);
  for (const item of leaked) {
    console.log(`    writes global  ${item.name}  (line ${item.line})`);
  }
  for (const [name, line] of unknown) {
    console.log(`    reads global   ${name}  (line ${line})`);
  }
}

process.exit(failed ? 1 : 0);
