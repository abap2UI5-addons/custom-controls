// Tests for the DocFlow control: app/webapp/cc/DocFlowMath.js - which nodes
// and edges reach Cytoscape.js and what a box says.
//
// What this cannot cover: the layout and the click - those need a browser.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import test from "node:test";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

function amd(file, dependencies = {}) {
  const source = readFileSync(join(ROOT, "app", "webapp", "cc", file), "utf8");
  let result;
  const sap = {
    ui: {
      define(names, factory) {
        result = factory(...names.map((name) => dependencies[name]));
      },
    },
  };
  // eslint-disable-next-line no-new-func
  new Function("sap", source)(sap);
  return result;
}

const M = amd("DocFlowMath.js");

test("DocFlow: a label is the type with its icon, the title and the subtitle", () => {
  assert.equal(M.label({ ICON: "SO", TYPE: "Sales order", TITLE: "4711", SUBTITLE: "open" }), "SO  Sales order\n4711\nopen");
  assert.equal(M.label({ TYPE: "Invoice", SUBTITLE: " " }), "Invoice");
  assert.equal(M.label(undefined), "");
});

test("DocFlow: the first node of a key wins, a node without a key is left out", () => {
  const out = M.elements([{ KEY: "A", TITLE: "1" }, { KEY: "A", TITLE: "2" }, { KEY: "" }, { KEY: "B", DISABLED: "X" }], []);
  assert.deepEqual(
    out.map((e) => [e.data.id, e.data.label, e.data.disabled]),
    [
      ["A", "1", false],
      ["B", "", true],
    ],
  );
});

test("DocFlow: an edge to nowhere or to itself is dropped, two edges stay two", () => {
  const color = (row) => `c:${row.STATE ?? row.COLOR ?? ""}`;
  const out = M.elements(
    [{ KEY: "A" }, { KEY: "B" }],
    [
      { FROM: "A", TO: "B", LABEL: " 40 CT ", STATE: "Success" },
      { FROM: "A", TO: "B", DASHED: true, COLOR: "red" },
      { FROM: "A", TO: "X" },
      { FROM: "B", TO: "B" },
    ],
    color,
  );
  const edges = out.filter((e) => e.group === "edges").map((e) => e.data);
  assert.deepEqual(edges, [
    { id: "e1", source: "A", target: "B", label: "40 CT", color: "c:Success", dashed: false },
    { id: "e2", source: "A", target: "B", label: "", color: "red", dashed: true },
  ]);
  assert.equal(out.find((e) => e.data.id === "A").data.color, "c:");
});

test("DocFlow: the direction is one dagre knows, default left to right", () => {
  assert.equal(M.rankDir("tb"), "TB");
  assert.equal(M.rankDir(""), "LR");
  assert.equal(M.rankDir("diagonal"), "LR");
  assert.equal(M.signature([{ a: 1 }]), M.signature([{ a: 1 }]));
  assert.deepEqual(M.elements(undefined, null), []);
});
