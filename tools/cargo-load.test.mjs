// Tests for the CargoLoad control: app/webapp/cc/CargoLoadMath.js - what may
// stand where on the load floor, what a drop does, how the load is balanced.
// The same rules are in z2ui5_cl_cci_cargo_load in ABAP, with the same cases
// in its unit tests.
//
// What this cannot cover: WebGL and the drag itself - those need a browser.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const C = loadModule("CargoLoadMath");
const floor = C.deck(10, 5, 1000, 2);
const row = (KEY, X, Y, more = {}) => ({ KEY, X, Y, WIDTH: 3, DEPTH: 2, HEIGHT: 2, WEIGHT: 100, LOADED: true, ...more });

test("CargoLoad: the floor has at least a cell, a row without a key or a footprint is no item", () => {
  assert.deepEqual(C.deck("", 0, "", ""), { w: 1, d: 1, payload: 0, levels: 2 });
  assert.equal(C.item({ KEY: "", WIDTH: 1, DEPTH: 1 }), null);
  assert.equal(C.item({ KEY: "A", WIDTH: 0, DEPTH: 1 }), null);
  const list = C.items([row("A", 0, 0), row("A", 5, 0), row("B", 3, 0, { LOADED: "X" }), row("C", 0, 0, { LOADED: false })]);
  assert.deepEqual(list.map((p) => [p.key, p.x, p.loaded, p.index]), [["A", 0, true, 0], ["B", 3, true, 2], ["C", 0, false, 3]]);
});

test("CargoLoad: an item stands on the floor, inside it, where no other one is", () => {
  const list = C.items([row("A", 0, 0), row("B", 3, 0)]);
  const at = (x, y) => C.refusal(list, { ...list[1], x, y }, floor);
  assert.equal(at(3, 0), "");
  assert.equal(at(7, 3), "");
  assert.equal(at(8, 0), "outside");
  assert.equal(at(3, 4), "outside");
  assert.equal(at(-1, 0), "outside");
  assert.equal(at(2, 1), "occupied");
  // its own row is not in its way
  assert.equal(C.refusal(list, list[0], floor), "");
});

test("CargoLoad: an item that waits on the dock is in nobody's way", () => {
  const list = C.items([row("A", 0, 0, { LOADED: false }), row("B", 5, 0)]);
  assert.equal(C.refusal(list, { ...list[1], x: 0, y: 0 }, floor), "");
});

test("CargoLoad: the payload counts every loaded item", () => {
  const list = C.items([row("A", 0, 0, { WEIGHT: 600 }), row("B", 3, 0, { WEIGHT: 300 }), row("C", 0, 0, { WEIGHT: 200, LOADED: false })]);
  assert.equal(C.refusal(list, { ...list[2], x: 6, y: 0, loaded: true }, floor), "payload");
  assert.equal(C.refusal(list, { ...list[2], x: 6, y: 0, loaded: true }, C.deck(10, 5, 0, 2)), "");
  assert.equal(C.refusal(list, { ...list[2], x: 6, y: 0, loaded: true, kg: 100 }, floor), "");
});

test("CargoLoad: an item stands on one that carries it fully, alone, and not too high", () => {
  const list = C.items([
    row("A", 0, 0),
    row("B", 3, 0, { WIDTH: 2 }),
    row("C", 6, 0),
    row("D", 6, 0, { ON: "C" }),
    row("E", 0, 3, { LOADED: false }),
  ]);
  const e = list[4];
  assert.equal(C.refusal(list, C.stackOn(e, list[0]), floor), "");
  // smaller than the item
  assert.equal(C.refusal(list, C.stackOn(e, list[1]), floor), "support");
  // already carries one
  assert.equal(C.refusal(list, C.stackOn(e, list[2]), floor), "support");
  // a third level
  assert.equal(C.refusal(list, C.stackOn(e, list[3]), floor), "support");
  assert.equal(C.refusal(list, C.stackOn(e, list[3]), C.deck(10, 5, 0, 3)), "");
  // not there
  assert.equal(C.refusal(list, { ...e, on: "Z", loaded: true }, floor), "support");
  // not at the place of its base
  assert.equal(C.refusal(list, { ...e, on: "A", x: 1, y: 0, loaded: true }, floor), "support");
  // and the one below may not move away
  assert.equal(C.refusal(list, { ...list[2], x: 6, y: 3 }, floor), "covered");
});

test("CargoLoad: an item is turned by a quarter when only that fits on its base", () => {
  const base = C.item({ KEY: "A", X: 4, Y: 1, WIDTH: 2, DEPTH: 3, LOADED: true });
  const on = C.stackOn(C.item({ KEY: "B", WIDTH: 3, DEPTH: 2 }), base);
  assert.deepEqual([on.x, on.y, on.w, on.d, on.on, on.loaded], [4, 1, 2, 3, "A", true]);
  const straight = C.stackOn(C.item({ KEY: "B", WIDTH: 2, DEPTH: 2 }), base);
  assert.deepEqual([straight.w, straight.d], [2, 2]);
});

test("CargoLoad: the levels and the elevation follow the stack", () => {
  const list = C.items([row("A", 0, 0, { HEIGHT: 2 }), row("B", 0, 0, { ON: "A", HEIGHT: 1.5 }), row("C", 0, 0, { ON: "B" })]);
  assert.deepEqual(list.map((p) => C.level(list, p)), [1, 2, 3]);
  assert.deepEqual(list.map((p) => C.elevation(list, p)), [0, 2, 3.5]);
  assert.equal(C.covered(list, "A"), true);
  assert.equal(C.covered(list, "C"), false);
});

test("CargoLoad: a drop moves, stacks, unloads - or is refused with its reason", () => {
  const list = C.items([row("A", 0, 0), row("B", 3, 0), row("C", 0, 0, { LOADED: false })]);
  const moved = C.drop(list, "B", { cell: [6, 3] }, floor);
  assert.deepEqual([moved.ok, moved.entry.x, moved.entry.y, moved.entry.loaded], [true, 6, 3, true]);
  assert.deepEqual([C.drop(list, "B", { cell: [1, 1] }, floor).ok, C.drop(list, "B", { cell: [1, 1] }, floor).reason], [false, "occupied"]);
  const stacked = C.drop(list, "C", { on: "A" }, floor);
  assert.deepEqual([stacked.ok, stacked.entry.on, stacked.entry.x], [true, "A", 0]);
  const off = C.drop(list, "A", { dock: true }, floor);
  assert.deepEqual([off.ok, off.entry.loaded, off.entry.on], [true, false, ""]);
  assert.equal(C.drop(list, "Z", { dock: true }, floor).reason, "unknown");
  assert.equal(C.drop(list, "C", { on: "C" }, floor).reason, "support");
  // what carries another item stays
  const tower = C.items([row("A", 0, 0), row("B", 0, 0, { ON: "A" })]);
  assert.equal(C.drop(tower, "A", { dock: true }, floor).reason, "covered");
  assert.equal(C.drop(tower, "A", { cell: [5, 0] }, floor).reason, "covered");
  assert.equal(C.drop(tower, "B", { cell: [5, 0] }, floor).ok, true);
});

test("CargoLoad: an item turns where it stands when it has the room", () => {
  const list = C.items([row("A", 0, 0), row("B", 3, 0), row("C", 7, 3)]);
  const a = C.turn(list, "A", floor);
  assert.deepEqual([a.ok, a.entry.w, a.entry.d], [true, 2, 3]);
  // turned, C would reach beyond the floor
  assert.equal(C.turn(list, "C", floor).reason, "outside");
  // on the dock anything turns
  const waiting = C.items([row("A", 0, 0, { LOADED: false, WIDTH: 9, DEPTH: 1 })]);
  assert.equal(C.turn(waiting, "A", floor).ok, true);
});

test("CargoLoad: the first free place is the one nearest the front, turned if need be", () => {
  const list = C.items([row("A", 0, 0), row("B", 0, 2), row("C", 0, 0, { LOADED: false })]);
  const placed = C.place(list, list[2], floor);
  assert.deepEqual([placed.x, placed.y, placed.w, placed.d, placed.loaded], [3, 0, 3, 2, true]);
  // 1 x 5 only fits across a floor that is 5 deep and has a column left
  const narrow = C.deck(4, 5, 0, 2);
  const long = C.items([row("A", 0, 0, { WIDTH: 3, DEPTH: 5 }), row("L", 0, 0, { WIDTH: 5, DEPTH: 1, LOADED: false })]);
  const turned = C.place(long, long[1], narrow);
  assert.deepEqual([turned.x, turned.y, turned.w, turned.d], [3, 0, 1, 5]);
  const full = C.items([row("A", 0, 0, { WIDTH: 10, DEPTH: 5 }), row("C", 0, 0, { LOADED: false })]);
  assert.equal(C.place(full, full[1], floor), null);
});

test("CargoLoad: the balance is the weight, the two ends, the centre and the covered share", () => {
  const empty = C.balance([], floor);
  assert.deepEqual(empty, { count: 0, weight: 0, front: 0, rear: 0, x: 5, y: 2.5, fill: 0 });
  const list = C.items([
    row("A", 0, 0, { WEIGHT: 300 }),
    row("B", 7, 3, { WEIGHT: 100 }),
    row("C", 0, 0, { ON: "A", WEIGHT: 100 }),
    row("D", 0, 0, { LOADED: false, WEIGHT: 999 }),
  ]);
  const b = C.balance(list, floor);
  // moment along: 300 * 1.5 + 100 * 8.5 + 100 * 1.5 = 1450
  assert.deepEqual(b, { count: 3, weight: 500, front: 355, rear: 145, x: 2.9, y: 1.6, fill: 24 });
});

test("CargoLoad: what waits stands in rows beside the floor", () => {
  const list = C.items([
    row("A", 0, 0),
    row("B", 0, 0, { LOADED: false }),
    row("C", 0, 0, { LOADED: false, DEPTH: 3 }),
    row("D", 0, 0, { LOADED: false }),
    row("E", 0, 0, { LOADED: false }),
  ]);
  const at = C.dock(list, floor);
  assert.equal(at.has("A"), false);
  assert.deepEqual([at.get("B"), at.get("C"), at.get("D")], [{ x: 0, y: 7 }, { x: 4, y: 7 }, { x: 0, y: 11 }]);
  assert.deepEqual(at.get("E"), { x: 4, y: 11 });
});

test("CargoLoad: only the row of the item is written, with what the control changes", () => {
  const rows = [row("A", 0, 0, { TITLE: "kept" }), row("B", 3, 0)];
  const list = C.items(rows);
  const next = C.write(rows, { ...list[0], x: 6, y: 3, w: 2, d: 3, on: "", loaded: false });
  assert.deepEqual(next[0], { KEY: "A", X: 6, Y: 3, WIDTH: 2, DEPTH: 3, HEIGHT: 2, WEIGHT: 100, LOADED: false, ON: "", TITLE: "kept" });
  assert.equal(next[1], rows[1]);
  assert.notEqual(next, rows);
});

test("CargoLoad: the camera stands where everything is in the picture", () => {
  const box = (w, h, d) => [-1, 1].flatMap((x) => [0, 1].flatMap((y) => [-1, 1].map((z) => [(x * w) / 2, y * h, (z * d) / 2])));
  // it looks at the middle of what is there
  assert.deepEqual(C.fit(box(10, 4, 6), 0, 5, 40, 10).target, [0, 2, 0]);
  // seen from the front and nearly level: the lower front edge decides - how far it is
  // from the line of sight against the half angle, plus how far it is in front of the middle
  const up = (5 * Math.PI) / 180;
  const tall = Math.tan((20 * Math.PI) / 180);
  const level = C.fit(box(10, 4, 6), 0, 5, 40, 10).distance;
  assert.ok(Math.abs(level - ((2 * Math.cos(up) + 3 * Math.sin(up)) / tall + 3 * Math.cos(up) - 2 * Math.sin(up))) < 1e-9);
  // a long floor needs a wide picture: in a narrow one the camera has to go back
  assert.ok(C.fit(box(34, 4, 6), 30, 32, 40, 0.8).distance > C.fit(box(34, 4, 6), 30, 32, 40, 2.4).distance * 1.5);
  // nothing to show, or no numbers: a camera all the same
  assert.deepEqual(C.fit([], 30, 32, 40, 2), { target: [0, 0, 0], distance: 1 });
  assert.deepEqual(C.fit([[0, 0, NaN], "x"], 30, 32, 40, 2), { target: [0, 0, 0], distance: 1 });
});
