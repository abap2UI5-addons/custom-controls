// Tests for the Hall3D control: app/webapp/cc/Hall3DMath.js - the boxes of
// the plan in space, the pieces of a route, the camera.
//
// What this cannot cover: WebGL - three.js needs a browser and a graphics
// card.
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

const M = amd("Hall3DMath.js");

test("Hall3D: the floor is the size given, else what holds every box and door", () => {
  assert.deepEqual(M.floor("64", 44, [], []), { w: 64, d: 44 });
  assert.deepEqual(
    M.floor("", "", [{ X: 2, Y: 3, WIDTH: 10, DEPTH: 2 }], [{ X: 20, Y: 40, WIDTH: 4, DEPTH: "0.6" }]),
    { w: 24, d: 40.6 },
  );
  assert.deepEqual(M.floor(0, 0, [], []), { w: 1, d: 1 });
});

test("Hall3D: a box is centred on the middle of the hall, its fill cut to 0..1", () => {
  const hall = { w: 64, d: 44 };
  assert.deepEqual(M.box({ KEY: "01-01", X: "4", Y: 4, WIDTH: 2, DEPTH: 1, HEIGHT: 6, FILL: "0.5", DISABLED: "X" }, hall), {
    key: "01-01",
    x: -27,
    z: -17.5,
    y: 0,
    w: 2,
    d: 1,
    h: 6,
    fill: 0.5,
    fillHeight: 3,
    disabled: true,
  });
  assert.equal(M.box({ KEY: "A", X: 0, Y: 0, WIDTH: 1, DEPTH: 1, HEIGHT: 2, FILL: 7 }, hall).fillHeight, 2);
  assert.equal(M.box({ KEY: "A", WIDTH: 1, DEPTH: 1, HEIGHT: 0 }, hall), null);
  assert.equal(M.box({ KEY: "", WIDTH: 1, DEPTH: 1, HEIGHT: 1 }, hall), null);
});

test("Hall3D: a box floats at its elevation, never below the floor", () => {
  const hall = { w: 10, d: 10 };
  const shelf = M.box({ KEY: "01-02-03", X: 0, Y: 0, WIDTH: 2, DEPTH: 1, HEIGHT: "0.8", ELEVATION: "2.4", FILL: "0.25" }, hall);
  assert.equal(shelf.y, 2.4);
  assert.equal(shelf.fillHeight, 0.2);
  assert.equal(M.box({ KEY: "A", WIDTH: 1, DEPTH: 1, HEIGHT: 1, ELEVATION: -3 }, hall).y, 0);
  assert.equal(M.top([shelf, M.box({ KEY: "B", WIDTH: 1, DEPTH: 1, HEIGHT: 3 }, hall)]), 3.2);
  assert.equal(M.top([]), 0);
});

test("Hall3D: the tooltip says how full a box is - or the info of the row instead", () => {
  assert.deepEqual(M.tooltip({ KEY: "A", TITLE: "Lane A", TEXT: "P-100", FILL: "0.5" }), ["Lane A", "P-100", "50 % full"]);
  assert.deepEqual(M.tooltip({ KEY: "A", TEXT: "", FILL: 1, INFO: "100 % belegt" }), ["A", "100 % belegt"]);
});

test("Hall3D: the first box of a key wins and keeps its row index", () => {
  const hall = { w: 10, d: 10 };
  const rows = [
    { KEY: "A", WIDTH: 1, DEPTH: 1, HEIGHT: 1 },
    { KEY: "", WIDTH: 1, DEPTH: 1, HEIGHT: 1 },
    { KEY: "A", WIDTH: 2, DEPTH: 1, HEIGHT: 1 },
    { KEY: "B", WIDTH: 1, DEPTH: 1, HEIGHT: 1 },
  ];
  assert.deepEqual(
    M.boxes(rows, hall).map((b) => [b.key, b.w, b.index]),
    [
      ["A", 1, 0],
      ["B", 1, 3],
    ],
  );
  assert.deepEqual(M.boxes(undefined, hall), []);
});

test("Hall3D: a route is cut into pieces, a piece of length 0 left out", () => {
  const hall = { w: 10, d: 10 };
  const pieces = M.segments(
    [
      { X: 0, Y: 5 },
      { X: 4, Y: 5 },
      { X: 4, Y: 5 },
      { X: 4, Y: 8 },
    ],
    hall,
  );
  assert.equal(pieces.length, 2);
  assert.deepEqual(pieces[0], { x: -3, z: 0, length: 4, angle: -0 });
  assert.equal(pieces[1].length, 3);
  assert.equal(pieces[1].angle, -Math.PI / 2);
  assert.deepEqual(M.segments([{ X: 1, Y: 1 }], hall), []);
});

test("Hall3D: the camera looks from above and the front, further for a larger hall", () => {
  const small = M.home({ w: 10, d: 10 }, 2);
  const large = M.home({ w: 100, d: 60 }, 8);
  assert.ok(large.distance > small.distance);
  assert.ok(small.y > 0 && small.z > 0 && small.x > 0);
  assert.ok(Math.abs(Math.hypot(small.x, small.y, small.z) - small.distance) < 1e-9);
  // a narrow control needs more distance than a wide one
  assert.ok(M.home({ w: 10, d: 10 }, 2, 45, 0.5).distance > small.distance);
});

test("Hall3D: the tooltip is the title, the text and how full the box is", () => {
  assert.deepEqual(M.tooltip({ KEY: "01-01", TITLE: "Bay 01-01", TEXT: "3 of 4 pallets", FILL: "0.75" }), [
    "Bay 01-01",
    "3 of 4 pallets",
    "75 % full",
  ]);
  assert.deepEqual(M.tooltip({ KEY: "X", FILL: "" }), ["X"]);
});
