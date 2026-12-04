#!/usr/bin/env node
/*
 * tools/preview_test.js — checks the generated gameplay preview.
 *
 * The preview page is generated from the real source, so it has to keep
 * working.  There is no browser in this environment, so the page is run
 * against a small DOM harness and the result is inspected:
 *
 *   * every row of the source shows up in the page,
 *   * the sections land in the right column,
 *   * the search box filters,
 *   * the feature panel lists every canonical feature and marks the ones
 *     the gameplay layer implements.
 *
 *   node tools/preview_test.js
 */
"use strict";

const fs = require("fs");
const path = require("path");
const vm = require("vm");

const ROOT = path.dirname(__dirname);
const PAGE = path.join(ROOT, "preview", "gameplay.html");

/* ------------------------------------------------------------------ DOM */
class ClassList {
  constructor(node) {
    this.node = node;
  }
  get list() {
    return (this.node.className || "").split(/\s+/).filter(Boolean);
  }
  set list(value) {
    this.node.className = value.join(" ");
  }
  contains(name) {
    return this.list.indexOf(name) !== -1;
  }
  add(name) {
    if (!this.contains(name)) this.list = this.list.concat([name]);
  }
  remove(name) {
    this.list = this.list.filter((entry) => entry !== name);
  }
  toggle(name, force) {
    const want = force === undefined ? !this.contains(name) : !!force;
    if (want) this.add(name);
    else this.remove(name);
    return want;
  }
}

class Element {
  constructor(tag) {
    this.tagName = String(tag || "div").toUpperCase();
    this.className = "";
    this.children = [];
    this.parentNode = null;
    this.style = {};
    this.dataset = {};
    this.listeners = {};
    this._text = "";
    this.id = "";
    this.title = "";
    this.value = "";
    this.type = "";
    this.classList = new ClassList(this);
  }
  get textContent() {
    if (this.children.length) return this.children.map((child) => child.textContent).join("");
    return this._text;
  }
  set textContent(value) {
    this.children = [];
    this._text = value === undefined || value === null ? "" : String(value);
  }
  get firstChild() {
    return this.children[0] || null;
  }
  get nextSibling() {
    if (!this.parentNode) return null;
    const index = this.parentNode.children.indexOf(this);
    return this.parentNode.children[index + 1] || null;
  }
  set innerHTML(value) {
    this.children = [];
    this._text = "";
  }
  appendChild(child) {
    child.parentNode = this;
    this.children.push(child);
    return child;
  }
  insertBefore(node, reference) {
    node.parentNode = this;
    if (!reference) {
      this.children.push(node);
      return node;
    }
    const index = this.children.indexOf(reference);
    this.children.splice(index === -1 ? this.children.length : index, 0, node);
    return node;
  }
  addEventListener(type, fn) {
    (this.listeners[type] = this.listeners[type] || []).push(fn);
  }
  click() {
    (this.listeners.click || []).forEach((fn) => fn({ stopPropagation() {}, preventDefault() {} }));
  }
  getBoundingClientRect() {
    return { left: 0, top: 0, width: 100, height: 10 };
  }
  descendants() {
    const out = [];
    const walk = (node) => {
      node.children.forEach((child) => {
        out.push(child);
        walk(child);
      });
    };
    walk(this);
    return out;
  }
  matches(selector) {
    const trimmed = selector.trim();
    if (trimmed.startsWith(".")) return this.classList.contains(trimmed.slice(1));
    if (trimmed.startsWith("#")) return this.id === trimmed.slice(1);
    return this.tagName === trimmed.toUpperCase();
  }
  querySelectorAll(selector) {
    const parts = selector.split(",").map((part) => part.trim()).filter(Boolean);
    const all = this.descendants();
    return all.filter((node) => parts.some((part) => {
      const tokens = part.split(/\s+/);
      if (tokens.length === 1) return node.matches(tokens[0]);
      const ancestor = tokens[tokens.length - 2];
      const leaf = tokens[tokens.length - 1];
      let ok = node.matches(leaf);
      let parent = node.parentNode;
      while (ok && parent) {
        if (parent.matches(ancestor)) {
          ok = true;
          break;
        }
        parent = parent.parentNode;
      }
      return ok && node.matches(leaf);
    }));
  }
  querySelector(selector) {
    return this.querySelectorAll(selector)[0] || null;
  }
}

const document = {
  createElement(tag) {
    return new Element(tag);
  },
  body: new Element("body"),
  getElementById(id) {
    return this.body.querySelector("#" + id);
  },
  querySelectorAll(selector) {
    return this.body.querySelectorAll(selector);
  },
  addEventListener() {},
};

/* --------------------------------------------------------------- setup */
const html = fs.readFileSync(PAGE, "utf8");
if (!fs.existsSync(PAGE)) {
  console.error("FAIL preview/gameplay.html is missing, run tools/preview_gameplay.py");
  process.exit(1);
}

const script = html.slice(html.lastIndexOf("<script>") + 8, html.lastIndexOf("</script>"));
const container = new Element("div");
container.id = "stage";
// the same nodes the page expects, with the markup the page ships
[
  ["colL", "col"], ["colR", "col"], ["stats", "stats"], ["features", "features"],
  ["search", ""], ["count", "count"], ["showTags", "toggle on"], ["quicktabs", "quicktabs"],
].forEach((pair) => {
  const node = new Element("div");
  node.id = pair[0];
  node.className = pair[1];
  container.appendChild(node);
});
document.body.appendChild(container);

const context = vm.createContext({
  document,
  console,
  window: {},
  setTimeout,
  clearTimeout,
  Math,
  JSON,
  String,
  Number,
  Array,
  Object,
  Set,
});
context.globalThis = context;

let failed = false;
try {
  vm.runInContext(script, context, { filename: "preview/gameplay.html" });
} catch (error) {
  console.error("FAIL the preview script threw: " + error.message);
  failed = true;
}

/* ------------------------------------------------------------- checks */
let checks = 0;
function check(condition, message) {
  checks += 1;
  if (!condition) {
    console.error("FAIL " + message);
    failed = true;
  }
}

if (!failed) {
  const left = document.getElementById("colL");
  const right = document.getElementById("colR");
  const data = vm.runInContext("DATA", context);

  const rendered = left.querySelectorAll(".grow").length + right.querySelectorAll(".grow").length;
  check(rendered === data.rows.length,
    "the page renders " + rendered + " rows, the source has " + data.rows.length);
  check(data.rows.length === 283, "the source has 283 gameplay rows, found " + data.rows.length);

  const sections = left.querySelectorAll(".section").length + right.querySelectorAll(".section").length;
  check(sections === data.sections.length, "the page renders " + sections + " sections");

  // the sections have to land in the column their side asks for
  const wrongSide = data.sections.filter((section) => {
    const node = (section.side === "right" ? right : left).querySelectorAll(".section");
    const heads = node.map((s) => s.querySelector(".shead").querySelector(".name").textContent);
    return heads.indexOf(section.name) === -1;
  });
  check(wrongSide.length === 0,
    "sections on the wrong side: " + wrongSide.map((s) => s.id).join(", "));

  // the quick tabs: one compact button per group and the all button
  const quicktabs = document.getElementById("quicktabs");
  const tabs = quicktabs.querySelectorAll(".qtab");
  check(tabs.length === data.groups.length + 1,
    "the quick tab strip carries " + tabs.length + " buttons, expected "
      + (data.groups.length + 1));
  const tabGroups = tabs.map((t) => t.dataset.group);
  check(tabGroups.indexOf("all") !== -1, "the quick tabs have no all button");
  check(data.groups.every((g) => tabGroups.indexOf(g.id) !== -1),
    "a group is missing from the quick tabs: "
      + data.groups.filter((g) => tabGroups.indexOf(g.id) === -1).map((g) => g.id).join(", "));

  // the group headers carry the mark and the shortcut of the group
  const heads = left.querySelectorAll(".section").concat(right.querySelectorAll(".section"));
  const missingMark = heads.filter((s) => !s.querySelector(".shead").querySelector(".mark"));
  check(missingMark.length === 0, "a group header is missing its mark");
  const keys = heads.map((s) => s.querySelector(".shead").querySelector(".key"));
  check(keys.every((k) => k !== null), "a group header is missing its shortcut");

  // a quick tab opens its group and hides the others
  const sectionsOf = (id) => heads.filter((s) => s.dataset.group === id);
  const shownSections = () => heads.filter((s) => !s.classList.contains("hidden"));
  const first = tabs.filter((t) => t.dataset.group === data.groups[0].id)[0];
  check(first.classList.contains("active"),
    "the tab does not open with the first group, like the menu does");
  check(shownSections().length === 1,
    "the tab opens " + shownSections().length + " groups, expected 1");

  first.click();
  check(shownSections().length === 1,
    "a quick tab shows " + shownSections().length + " groups, expected 1");
  check(sectionsOf(data.groups[0].id)[0].classList.contains("hidden") === false,
    "the group of the quick tab is hidden");
  check(first.classList.contains("active"), "the quick tab is not marked as active");

  // the all button opens every group again
  const all = tabs.filter((t) => t.dataset.group === "all")[0];
  all.click();
  check(shownSections().length === data.sections.length,
    "the all button shows " + shownSections().length + " groups, expected "
      + data.sections.length);

  // the search box filters
  const search = document.getElementById("search");
  search.value = "silent";
  search.listeners.input.forEach((fn) => fn({}));
  const visible = left.querySelectorAll(".grow").filter((n) => !n.classList.contains("hidden")).length
    + right.querySelectorAll(".grow").filter((n) => !n.classList.contains("hidden")).length;
  check(visible > 0 && visible < data.rows.length,
    "the search filters, " + visible + " of " + data.rows.length + " rows match");
  check(document.getElementById("count").textContent.indexOf("/ " + data.rows.length) !== -1,
    "the counter shows the total");

  search.value = "";
  search.listeners.input.forEach((fn) => fn({}));

  // the feature panel
  const featureIds = Object.keys(data.features);
  const features = document.getElementById("features").querySelectorAll(".feat");
  check(features.length === featureIds.length,
    "the feature panel lists " + features.length + " of " + featureIds.length + " features");
  const off = features.filter((f) => f.classList.contains("off")).length;
  check(off === featureIds.length - data.implemented.length,
    "the panel marks " + off + " features as not implemented, expected "
      + (featureIds.length - data.implemented.length));

  // the feature tags can be switched off
  const tags = left.querySelectorAll(".tag").length + right.querySelectorAll(".tag").length;
  check(tags === data.rows.length, "every row carries a feature tag, found " + tags);
  const tagToggle = document.getElementById("showTags");
  tagToggle.click();
  const hidden = left.querySelectorAll(".tag").filter((t) => t.style.display === "none").length
    + right.querySelectorAll(".tag").filter((t) => t.style.display === "none").length;
  check(hidden === tags, "the tag toggle hides all " + tags + " tags, hidden " + hidden);
  tagToggle.click();

  // the stats
  const stats = document.getElementById("stats").querySelectorAll(".stat");
  check(stats.length === 4, "the panel shows four numbers");
  const values = stats.map((s) => s.children[0].textContent);
  check(values.indexOf(String(data.rows.length)) !== -1, "the row count is on the panel");
  check(values.indexOf(data.implemented.length + "/" + data.totals.features) !== -1,
    "the coverage is on the panel");

  // the compact rows put the small square in front of the label
  const rows = left.querySelectorAll(".row").concat(right.querySelectorAll(".row"));
  const behind = rows.filter((row) => {
    const chk = row.querySelector(".chk");
    const lbl = row.querySelector(".lbl");
    if (!chk || !lbl) return false;
    return row.children.indexOf(chk) > row.children.indexOf(lbl);
  });
  check(behind.length === 0, behind.length + " rows put the checkbox behind the label");
}

if (failed) {
  console.error("preview checks failed");
  process.exit(1);
}
console.log("\u2713 " + checks + " preview checks passed");
