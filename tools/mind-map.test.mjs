// Tests for the MindMap control: app/webapp/cc/MindMapMath.js - the tree of
// topics Mind Elixir draws from the flat rows ABAP binds, the rows it gets
// back, and what an operation of Mind Elixir is for ABAP.
//
// What this cannot cover: Mind Elixir itself - tools/overlay-check draws a
// map in Chromium and adds, renames and removes topics with the keyboard.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("MindMapMath");

const ROWS = [
  { KEY: "ROOT", TOPIC: "Launch of the e-bike Mk 3", NOTE: "kept" },
  { KEY: "MKT", PARENT: "ROOT", TOPIC: "Marketing", STATE: "Warning" },
  { KEY: "TRADE", PARENT: "MKT", TOPIC: "Trade fair Eurobike", TAGS: "June, Frankfurt" },
  { KEY: "PRD", PARENT: "ROOT", TOPIC: "Production", COLLAPSED: true },
  { KEY: "BAT", PARENT: "PRD", TOPIC: "Battery supplier", STATE: "Error" },
  { KEY: "LOST", PARENT: "NONE", TOPIC: "Parent missing" },
  { KEY: "MKT", PARENT: "ROOT", TOPIC: "duplicate" },
  { TOPIC: "no key" },
];

test("MindMap: a tree from the rows, the root first, orphans under the root", () => {
  const root = M.tree(ROWS);
  assert.equal(root.id, "ROOT");
  assert.deepEqual(root.children.map((c) => c.id), ["MKT", "PRD", "LOST"]);
  assert.equal(root.children[0].children[0].topic, "Trade fair Eurobike");
  assert.deepEqual(root.children[0].children[0].tags, ["June", "Frankfurt"]);
  assert.equal(root.children[1].expanded, false);
  assert.equal(root.children[0].expanded, true);
  assert.match(root.children[0].style.color, /^var\(--sapCriticalTextColor/);
  assert.equal(root.children[0].children.length, 1, "the duplicate key is not drawn");
  assert.equal(M.tree([]), null);
  assert.equal(M.tree(null), null);
});

test("MindMap: only text goes in - no picture, link or HTML", () => {
  const root = M.tree([{ KEY: "A", TOPIC: "<img src=x onerror=alert(1)>", IMAGE: "https://example.com/x.png", HYPERLINK: "https://example.com", DANGEROUSLYSETINNERHTML: "<b>x</b>" }]);
  assert.deepEqual(Object.keys(root).sort(), ["children", "expanded", "id", "topic"]);
  assert.equal(root.topic, "<img src=x onerror=alert(1)>", "the topic is text - Mind Elixir sets textContent");
});

test("MindMap: a circle of parents hangs under the root", () => {
  const root = M.tree([
    { KEY: "R", TOPIC: "Root" },
    { KEY: "A", PARENT: "B" },
    { KEY: "B", PARENT: "A" },
  ]);
  const ids = [];
  const walk = (n) => { ids.push(n.id); n.children.forEach(walk); };
  walk(root);
  assert.deepEqual(ids.sort(), ["A", "B", "R"]);
});

test("MindMap: the rows back - depth first, fields kept, new topics as rows", () => {
  const root = M.tree(ROWS);
  root.children[0].topic = "Marketing and PR";
  root.children[1].children.push({ id: "me-123", topic: "Second battery supplier", children: [] });
  root.children.splice(2, 1);
  const rows = M.rowsOf(root, ROWS);
  assert.deepEqual(rows.map((r) => r.KEY), ["ROOT", "MKT", "TRADE", "PRD", "BAT", "me-123"]);
  assert.equal(rows[0].NOTE, "kept");
  assert.equal(rows[0].PARENT, "");
  assert.equal(rows[1].TOPIC, "Marketing and PR");
  assert.equal(rows[1].STATE, "Warning");
  assert.equal(rows[3].COLLAPSED, true);
  assert.equal(rows[1].COLLAPSED, false);
  assert.deepEqual(rows[5], { KEY: "me-123", PARENT: "PRD", TOPIC: "Second battery supplier", COLLAPSED: false });
  // and back again: the same tree, the same signature
  const again = M.tree(rows);
  assert.deepEqual(again.children[1].children.map((c) => c.id), ["BAT", "me-123"]);
  assert.equal(M.signature(rows), M.signature(M.rowsOf(again, rows)));
  assert.notEqual(M.signature(rows), M.signature(ROWS));
});

test("MindMap: what an operation of Mind Elixir is for ABAP", () => {
  assert.equal(M.kindOf({ name: "addChild" }), "add");
  assert.equal(M.kindOf({ name: "insertSibling" }), "add");
  assert.equal(M.kindOf({ name: "finishEdit" }), "rename");
  assert.equal(M.kindOf({ name: "moveNodesBefore" }), "move");
  assert.equal(M.kindOf({ name: "removeNodes" }), "remove");
  assert.equal(M.kindOf({ name: "collapseNode" }), "fold");
  assert.equal(M.kindOf({ name: "beginEdit" }), "");
  assert.equal(M.kindOf({ name: "createArrow" }), "");
  assert.equal(M.kindOf(null), "");
  assert.equal(M.keyOf({ name: "addChild", target: { id: "X" } }), "X");
  assert.equal(M.keyOf({ name: "removeNodes", target: [{ id: "Y" }, { id: "Z" }] }), "Y");
  assert.equal(M.keyOf({}), "");
});
