#!/usr/bin/env node
/*
 * tools/luau.js — Luau to Lua source rewriting shared by the project tools.
 *
 * Roblox runs Luau; luaparse only speaks Lua. These Luau-isms are rewritten
 * before parsing so real exploit scripts can be checked:
 *
 *   1. compound assignment   x += y            ->  x = x + y
 *   2. `continue` statement   continue          ->  do end
 *   3. ternary expression     x = if C then A else B
 *                             x = if C then A elseif D then B else E end
 *                                                 ->  (C and A) or (D and B) or E
 *
 * Strings and comments are skipped while rewriting, so message text is safe.
 */
/* ---------- literal / comment skipping ---------- */
function skipLiteral(src, i) {
	const ch = src[i];
	if (ch === '"' || ch === "'") {
		i++;
		while (i < src.length) {
			if (src[i] === "\\") i += 2;
			else if (src[i] === ch) return i + 1;
			else i++;
		}
		return i;
	}
	if (ch === "[" && (src[i + 1] === "[" || src[i + 1] === "=")) {
		const long = /\[(=*)\[/.exec(src.slice(i));
		if (long) {
			const close = "]" + long[1] + "]";
			const end = src.indexOf(close, i + long[0].length);
			return end === -1 ? src.length : end + close.length;
		}
	}
	if (ch === "-" && src[i + 1] === "-") {
		const nl = src.indexOf("\n", i);
		return nl === -1 ? src.length : nl;
	}
	return i + 1;
}

const WORD_AT = (src, i, word) => src.startsWith(word, i) && !/[A-Za-z0-9_]/.test(src[i + word.length] || "");

/* ---------- 1. `continue` -> `do end` ---------- */
function stripContinue(src) {
	let out = "";
	let i = 0;
	while (i < src.length) {
		const ch = src[i];
		if (ch === '"' || ch === "'" || (ch === "[" && (src[i + 1] === "[" || src[i + 1] === "="))) {
			const e = skipLiteral(src, i);
			out += src.slice(i, e);
			i = e;
			continue;
		}
		if (ch === "-" && src[i + 1] === "-") {
			const e = skipLiteral(src, i);
			out += src.slice(i, e);
			i = e;
			continue;
		}
		if (/[A-Za-z_]/.test(ch)) {
			let j = i;
			while (j < src.length && /[A-Za-z0-9_]/.test(src[j])) j++;
			const word = src.slice(i, j);
			out += word === "continue" ? "do end" : word;
			i = j;
			continue;
		}
		out += ch;
		i++;
	}
	return out;
}

/* ---------- 2. compound assignment ---------- */
const COMPOUND = [
	["+=", "+"],
	["-=", "-"],
	["*=", "*"],
	["/=", "/"],
	["%=", "%"],
	["^=", "^"],
	["..=", ".."],
];

/* Take one statement (to end of line / `;` / comment), honouring string literals. */
function takeStatement(src, from) {
	let j = from;
	let depth = 0;
	while (j < src.length) {
		const c = src[j];
		if (c === '"' || c === "'" || (c === "[" && (src[j + 1] === "[" || src[j + 1] === "="))) {
			j = skipLiteral(src, j);
			continue;
		}
		if (c === "-" && src[j + 1] === "-") break;
		if (c === "(" || c === "[" || c === "{") depth++;
		else if (c === ")" || c === "]" || c === "}") depth--;
		else if (c === ";" && depth <= 0) break;
		else if (c === "\n") break;
		j++;
	}
	return src.slice(from, j);
}

function expandCompound(src) {
	let out = "";
	let i = 0;
	while (i < src.length) {
		const ch = src[i];
		if (ch === '"' || ch === "'" || (ch === "[" && (src[i + 1] === "[" || src[i + 1] === "="))) {
			const e = skipLiteral(src, i);
			out += src.slice(i, e);
			i = e;
			continue;
		}
		if (ch === "-" && src[i + 1] === "-") {
			const e = skipLiteral(src, i);
			out += src.slice(i, e);
			i = e;
			continue;
		}
		let matched = false;
		for (const [op, sym] of COMPOUND) {
			if (!src.startsWith(op, i)) continue;
			const m = /([A-Za-z_][A-Za-z0-9_]*(?:\s*\.\s*[A-Za-z_][A-Za-z0-9_]*)*|\[[^\]\n]*\])\s*$/.exec(out);
			if (!m) continue;
			const rest = src.slice(i + op.length);
			const stmt = takeStatement(rest, 0);
			const rhs = stmt.trim().replace(/;$/, "");
			if (!rhs) continue;
			const lhs = m[1].replace(/\s+/g, "");
			out = out.slice(0, out.length - m[0].length);
			out += `${lhs} = ${lhs} ${sym} ${rhs}`;
			i += op.length + stmt.length;
			matched = true;
			break;
		}
		if (matched) continue;
		out += ch;
		i++;
	}
	return out;
}

/* ---------- 3. Luau ternary (chain aware) ---------- */
const EXPR_OK_AFTER = new Set([
	"=", "(", ",", "return", "{", "[", "and", "or", "==", "~=", "<=", ">=", "<", ">", "..", "?", ":",
]);

function prevToken(src, endIdx) {
	let i = endIdx - 1;
	while (i >= 0 && /\s/.test(src[i])) i--;
	if (i < 0) return "";
	const ch = src[i];
	if (/[A-Za-z0-9_]/.test(ch)) {
		let s = i;
		while (s >= 0 && /[A-Za-z0-9_]/.test(src[s])) s--;
		return src.slice(s + 1, i + 1);
	}
	if (ch === ")" || ch === "]" || ch === "}") return "CLOSED";
	return ch;
}

/* forward declarations (mutual recursion) */
let scanIfChain, chainEndPos, scanBranchEnd;

/*
 * Scan an `if` construct starting at index i.
 * Returns {thenPos, term:{type,pos}, term2, endPos}
 *   term  – terminator of the first branch  (elseif | else | end)
 *   term2 – terminator of the else branch    (only when term.type == "else")
 *   endPos– position just past the whole construct
 */
scanIfChain = function (src, i, exprMode) {
	let depth = 0;
	let j = i + 2;
	let thenPos = -1;
	while (j < src.length) {
		const c = src[j];
		if (c === '"' || c === "'" || (c === "[" && (src[j + 1] === "[" || src[j + 1] === "="))) {
			j = skipLiteral(src, j);
			continue;
		}
		if (c === "-" && src[j + 1] === "-") {
			j = skipLiteral(src, j);
			continue;
		}
		if (c === "(" || c === "[" || c === "{") depth++;
		else if (c === ")" || c === "]" || c === "}") depth--;
		else if (depth === 0 && WORD_AT(src, j, "then")) {
			thenPos = j;
			j += 4;
			break;
		}
		j++;
	}
	if (thenPos === -1) return { thenPos: -1, term: null, endPos: src.length };

	const term = scanBranchEnd(src, thenPos + 4, exprMode);
	if (!term) return { thenPos, term: null, endPos: src.length };

	if (term.type === "end") return { thenPos, term, term2: null, endPos: term.pos + 3 };
	if (term.type === "elseif") {
		const sub = scanIfChain(src, term.pos + 4, exprMode);
		return { thenPos, term, term2: null, endPos: sub.endPos };
	}
	// term.type === "else"
	const term2 = scanBranchEnd(src, term.pos + 4, exprMode);
	let endPos;
	if (term2) {
		endPos = term2.type === "end" ? term2.pos + 3 : term2.pos;
	} else {
		endPos = exprMode ? endOfExpression(src, term.pos + 4) : src.length;
	}
	return { thenPos, term, term2, endPos };
};

/* position just past this if construct */
chainEndPos = function (src, info) {
	if (!info || !info.term) return src.length;
	return info.endPos;
};

/* end of an expression: newline, `,` or a closing bracket at depth 0 */
function endOfExpression(src, from) {
	let depth = 0;
	let j = from;
	while (j < src.length) {
		const c = src[j];
		if (c === '"' || c === "'" || (c === "[" && (src[j + 1] === "[" || src[j + 1] === "="))) {
			j = skipLiteral(src, j);
			continue;
		}
		if (c === "-" && src[j + 1] === "-") break;
		if (c === "(" || c === "[" || c === "{") depth++;
		else if (c === ")" || c === "]" || c === "}") {
			if (depth === 0) break;
			depth--;
		} else if (depth === 0 && (c === "," || c === ";" || c === "\n")) break;
		j++;
	}
	return j;
}

/*
 * Where does the branch starting at `from` end?
 * In expression mode an `end` may belong to an enclosing statement, so the
 * scan also stops at the end of the expression.
 */
scanBranchEnd = function (src, from, exprMode) {
	let depth = 0;
	let j = from;
	while (j < src.length) {
		const c = src[j];
		if (c === '"' || c === "'" || (c === "[" && (src[j + 1] === "[" || src[j + 1] === "="))) {
			j = skipLiteral(src, j);
			continue;
		}
		if (c === "-" && src[j + 1] === "-") {
			j = skipLiteral(src, j);
			continue;
		}
		if (c === "(" || c === "[" || c === "{") depth++;
		else if (c === ")" || c === "]" || c === "}") {
			if (depth === 0 && exprMode) return { type: "eof", pos: j };
			depth--;
		} else if (depth === 0) {
			if (WORD_AT(src, j, "if")) {
				j = chainEndPos(src, scanIfChain(src, j, true));
				continue;
			}
			if (WORD_AT(src, j, "elseif")) return { type: "elseif", pos: j };
			if (WORD_AT(src, j, "else")) return { type: "else", pos: j };
			if (WORD_AT(src, j, "end")) return { type: "end", pos: j };
			if (exprMode) {
				if (c === "," || c === ";" || c === "\n") return { type: "eof", pos: j };
			}
		}
		j++;
	}
	return null;
};

/* convert one branch (which may itself be an if-expression) */
function convertBranchExpr(src, from, to, depth) {
	const text = src.slice(from, to);
	const trimmed = text.trim();
	if (/^if\b/.test(trimmed)) {
		const lead = from + text.indexOf("if");
		const chain = convertChain(src, lead + 2, depth + 1);
		if (chain) return chain;
	}
	return trimmed;
}

/* convert an if/elseif/else chain whose condition starts at `condStart` */
function convertChain(src, condStart, depth) {
	if (depth > 8) return null;
	const info = scanIfChain(src, condStart - 2, true);
	if (info.thenPos === -1 || !info.term) return null;

	const cond = src.slice(condStart, info.thenPos).trim();
	const branchStart = info.thenPos + 4;

	if (info.term.type === "elseif") {
		const inner = convertChain(src, info.term.pos + 6, depth + 1);
		if (!inner) return null;
		const a = convertBranchExpr(src, branchStart, info.term.pos, depth);
		return `((${cond}) and (${a}) or ${inner})`;
	}
	if (info.term.type === "else") {
		const bEnd = info.term2 ? info.term2.pos : info.endPos;
		const a = convertBranchExpr(src, branchStart, info.term.pos, depth);
		const b = convertBranchExpr(src, info.term.pos + 4, bEnd, depth);
		return `((${cond}) and (${a}) or (${b}))`;
	}
	return null; // plain statement (no else) -> not a ternary
}

function expandTernary(src, depth = 0) {
	if (depth > 6) return src;
	let out = "";
	let i = 0;
	while (i < src.length) {
		const ch = src[i];
		if (ch === '"' || ch === "'" || (ch === "[" && (src[i + 1] === "[" || src[i + 1] === "="))) {
			const e = skipLiteral(src, i);
			out += src.slice(i, e);
			i = e;
			continue;
		}
		if (ch === "-" && src[i + 1] === "-") {
			const e = skipLiteral(src, i);
			out += src.slice(i, e);
			i = e;
			continue;
		}
		if (WORD_AT(src, i, "if")) {
			const prev = prevToken(src, i);
			if (EXPR_OK_AFTER.has(prev)) {
				const expr = convertChain(src, i + 2, 0);
				if (expr) {
					const end = chainEndPos(src, scanIfChain(src, i, true));
					out += expr;
					i = end;
					continue;
				}
			}
			out += "if";
			i += 2;
			continue;
		}
		out += ch;
		i++;
	}
	return out;
}


/* ---------- 4. generalized iteration ---------- */
/*
	Luau can iterate a table directly: `for key, value in table do`. Plain Lua
	needs an iterator function, so the expression is wrapped in `pairs()`.

	Only single expression lists are rewritten; `for k, v in next, t do` and
	`for k, v in pairs(t) do` are already valid Lua.
 */
function generalizedIteration(src) {
	let out = "";
	let i = 0;

	while (i < src.length) {
		const ch = src[i];

		if (ch === '"' || ch === "'" || (ch === "[" && (src[i + 1] === "[" || src[i + 1] === "="))) {
			const e = skipLiteral(src, i);
			out += src.slice(i, e);
			i = e;
			continue;
		}
		if (ch === "-" && src[i + 1] === "-") {
			const e = skipLiteral(src, i);
			out += src.slice(i, e);
			i = e;
			continue;
		}
		if (WORD_AT(src, i, "for")) {
			const parsed = readFor(src, i);
			if (parsed) {
				out += src.slice(i, parsed.start);
				out += parsed.lead;
				out += `pairs(${parsed.expr})`;
				out += parsed.trail;
				i = parsed.end;
				continue;
			}
			out += "for";
			i += 3;
			continue;
		}
		out += ch;
		i++;
	}
	return out;
}

/*
	Read a `for` statement and return the expression list that follows `in`.
	Returns null when the loop is numeric or already uses an iterator.
 */
function readFor(src, start) {
	let j = start + 3;

	// the variable list, up to `in`
	while (j < src.length) {
		const c = src[j];
		if (c === '"' || c === "'" || (c === "[" && (src[j + 1] === "[" || src[j + 1] === "="))) {
			j = skipLiteral(src, j);
			continue;
		}
		if (c === "-" && src[j + 1] === "-") {
			j = skipLiteral(src, j);
			continue;
		}
		if (WORD_AT(src, j, "in")) break;
		j++;
	}
	if (j >= src.length) return null;

	const exprStart = j + 2;

	// the expression list, up to the matching `do`
	let depth = 0;
	let k = exprStart;
	let comma = false;
	while (k < src.length) {
		const c = src[k];
		if (c === '"' || c === "'" || (c === "[" && (src[k + 1] === "[" || src[k + 1] === "="))) {
			k = skipLiteral(src, k);
			continue;
		}
		if (c === "-" && src[k + 1] === "-") {
			k = skipLiteral(src, k);
			continue;
		}
		if (c === "(" || c === "[" || c === "{") depth++;
		else if (c === ")" || c === "]" || c === "}") depth--;
		else if (depth === 0) {
			if (c === ",") comma = true;
			else if (WORD_AT(src, k, "do")) break;
		}
		k++;
	}
	if (k >= src.length) return null;

	const raw = src.slice(exprStart, k);
	const expr = raw.trim();
	if (!expr || comma) return null;
	if (/^(pairs|ipairs|next)\b/.test(expr)) return null;
	// already an iterator call
	if (/^[A-Za-z_][A-Za-z0-9_.]*\s*\(/.test(expr)) return null;

	const leadLength = raw.indexOf(expr);
	const lead = raw.slice(0, leadLength);
	const trail = raw.slice(leadLength + expr.length);

	return { start: exprStart, end: k, expr, lead, trail };
}

/* ---------- public helpers ---------- */

// Rewrite a source file into something luaparse understands. The plain Lua
// form is tried first; when that fails the Luau ternary form is used.
// luaparse is not vendored in the repository, so it is resolved from
// LUAPARSE_PATH with a couple of common fallbacks.
function loadLuaparse() {
	const candidates = [
		process.env.LUAPARSE_PATH,
		"luaparse",
		"/tmp/luacheck/node_modules/luaparse",
	].filter(Boolean);

	for (const candidate of candidates) {
		try {
			return require(candidate);
		} catch (e) {
			/* try the next one */
		}
	}

	throw new Error("luaparse not found — set LUAPARSE_PATH to its directory");
}

function toLua(raw) {
	const luaparse = loadLuaparse();
	const base = expandCompound(stripContinue(raw));
	try {
		luaparse.parse(base, { luaVersion: "5.3" });
		return { source: base, mode: "lua" };
	} catch (e) {
		const luau = expandTernary(base);
		return { source: luau, mode: "luau" };
	}
}

module.exports = {
	loadLuaparse,
	skipLiteral,
	stripContinue,
	expandCompound,
	expandTernary,
	generalizedIteration,
	toLua,
};
