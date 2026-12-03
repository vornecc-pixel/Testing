#!/usr/bin/env node
/*
 * tools/luacheck.js — lightweight Lua/Luau syntax validator for this project.
 *
 * Roblox runs Luau; luaparse only speaks Lua 5.3. These Luau-isms are rewritten
 * before parsing so real exploit scripts can be checked:
 *
 *   1. compound assignment   x += y            ->  x = x + y
 *   2. `continue` statement   continue          ->  do end
 *   3. ternary expression     x = if C then A else B
 *                             x = if C then A elseif D then B else E end
 *                                                 ->  (C and A) or (D and B) or E
 *
 * Strings and comments are skipped while rewriting, so message text is safe.
 *
 * Usage: node tools/luacheck.js <file.lua> [more.lua ...]
 */
const fs = require("fs");
const path = require("path");


/* ---------- run ---------- */
const luau = require("./luau.js");

let failed = 0;
for (const file of process.argv.slice(2)) {
	let raw;
	try {
		raw = fs.readFileSync(file, "utf8");
	} catch (e) {
		console.error(`\x1b[31m✗ ${file}\x1b[0m  cannot read: ${e.message}`);
		failed++;
		continue;
	}

	const rewritten = luau.toLua(raw);
	let ok = false;
	let err = null;
	try {
		luau.loadLuaparse().parse(rewritten.source, { luaVersion: "5.3" });
		ok = true;
	} catch (e) {
		err = e;
	}

	if (ok) {
		const tag = rewritten.mode === "luau" ? " \x1b[33m(luau)\x1b[0m" : "";
		console.log(`\x1b[32m✓ ${path.basename(file)}\x1b[0m  syntax OK  (${raw.split("\n").length} lines)${tag}`);
	} else {
		failed++;
		const line = err.line ? `line ${err.line}` : "unknown line";
		console.error(`\x1b[31m✗ ${file}\x1b[0m  ${line}: ${err.message}`);
	}
}
process.exit(failed ? 1 : 0);
