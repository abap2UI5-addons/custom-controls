// Tests for the Heatmap control: the arithmetic in
// app/webapp/cc/HeatmapMath.js - the axes, the scale, the share of the scale
// a value stands for and the grid the renderer draws.
//
// What this cannot cover: the drawing and the click - those need a browser.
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

const M = amd("HeatmapMath.js");

const ROWS = [{ KEY: "MO", TEXT: "Monday" }, { KEY: "TU", TEXT: "" }];
const COLUMNS = [{ KEY: "06" }, { KEY: "07" }, { KEY: "08" }];

test("Heatmap: an axis entry without a text shows its key, one without a key is left out", () => {
  assert.deepEqual(M.axis(ROWS), [
    { key: "MO", text: "Monday" },
    { key: "TU", text: "TU" },
  ]);
  assert.deepEqual(M.axis([{ KEY: "" }, "A"]), [{ key: "A", text: "A" }]);
  assert.deepEqual(M.axis(undefined), []);
});

test("Heatmap: the scale runs from the smallest to the largest value", () => {
  assert.deepEqual(M.range([{ VALUE: 4 }, { VALUE: 10 }, { VALUE: "7.5" }]), { min: 4, max: 10 });
});

test("Heatmap: limits the app gives win, and 0 is a limit", () => {
  assert.deepEqual(M.range([{ VALUE: 4 }, { VALUE: 10 }], "0", "20"), { min: 0, max: 20 });
  assert.deepEqual(M.range([{ VALUE: 4 }, { VALUE: 10 }], "", "20"), { min: 4, max: 20 });
});

test("Heatmap: no cells, or one value everywhere, is still a scale", () => {
  assert.deepEqual(M.range([]), { min: 0, max: 0 });
  assert.deepEqual(M.range([{ VALUE: 5 }, { VALUE: 5 }]), { min: 5, max: 5 });
  assert.equal(M.share(5, { min: 5, max: 5 }), 1);
  assert.equal(M.share(0, { min: 0, max: 0 }), 1);
});

test("Heatmap: the share of the scale, cut to 0 and 1", () => {
  const scale = { min: 0, max: 20 };
  assert.equal(M.share(0, scale), 0);
  assert.equal(M.share(5, scale), 0.25);
  assert.equal(M.share(20, scale), 1);
  assert.equal(M.share(30, scale), 1);
  assert.equal(M.share(-3, scale), 0);
});

test("Heatmap: every crossing has its cell or none", () => {
  const plan = M.layout(ROWS, COLUMNS, [
    { ROW: "MO", COLUMN: "06", VALUE: 2 },
    { ROW: "TU", COLUMN: "08", VALUE: 10 },
  ]);
  assert.equal(plan.grid.length, 2);
  assert.equal(plan.grid[0].length, 3);
  assert.equal(plan.grid[0][0].value, 2);
  assert.equal(plan.grid[0][0].share, 0);
  assert.equal(plan.grid[1][2].share, 1);
  assert.equal(plan.grid[0][1], null);
  // the index is the row of the bound table - what a click reports
  assert.equal(plan.grid[1][2].index, 1);
});

test("Heatmap: a cell of an unknown row or column is dropped, the last of two wins", () => {
  const plan = M.layout(ROWS, COLUMNS, [
    { ROW: "WE", COLUMN: "06", VALUE: 99 },
    { ROW: "MO", COLUMN: "06", VALUE: 1 },
    { ROW: "MO", COLUMN: "06", VALUE: 3 },
  ]);
  assert.equal(plan.grid[0][0].value, 3);
  assert.equal(plan.grid[0][0].index, 2);
  // the dropped cell still counts for the scale: it is in the data
  assert.equal(plan.scale.max, 99);
});

test("Heatmap: a cell shows its text, else its value", () => {
  assert.equal(M.label({ text: "n/a", value: 3 }), "n/a");
  assert.equal(M.label({ text: "", value: 3 }), "3");
  assert.equal(M.label({ text: "", value: 2.25 }), "2.3");
  assert.equal(M.label({ text: "", value: null }), "");
  assert.equal(M.label(null), "");
});

test("Heatmap: a cell without a number is drawn empty, not as 0", () => {
  const plan = M.layout(ROWS, COLUMNS, [{ ROW: "MO", COLUMN: "06", TEXT: "closed" }, { ROW: "MO", COLUMN: "07", VALUE: 4 }]);
  assert.equal(plan.grid[0][0].value, null);
  assert.equal(plan.grid[0][0].share, 0);
  assert.equal(M.label(plan.grid[0][0]), "closed");
});
