// Tests for the ImageInspect control: app/webapp/cc/ImageInspectMath.js -
// where a picture differs from its reference, and what of one colour is on
// it.
//
// What this cannot cover: loading and scaling a picture - that needs a
// browser and a canvas.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("ImageInspectMath");

// a picture of one colour, with rectangles painted on it
function picture(w, h, background, shapes = []) {
  const data = new Uint8ClampedArray(w * h * 4);
  const paint = (x0, y0, x1, y1, [r, g, b]) => {
    for (let y = y0; y < y1; y += 1) {
      for (let x = x0; x < x1; x += 1) {
        const n = (y * w + x) * 4;
        data[n] = r;
        data[n + 1] = g;
        data[n + 2] = b;
        data[n + 3] = 255;
      }
    }
  };
  paint(0, 0, w, h, background);
  shapes.forEach(([x, y, width, height, colour]) => paint(x, y, x + width, y + height, colour));
  return data;
}

const LIGHT = [239, 245, 252];
const BOX = [218, 156, 94];
const SHADE = [176, 118, 62];
const RED = [213, 26, 48];

test("ImageInspect: a colour is read from #rgb, #rrggbb and rgb()", () => {
  assert.deepEqual(M.rgb("#da9c5e"), [218, 156, 94]);
  assert.deepEqual(M.rgb(" #F00 "), [255, 0, 0]);
  assert.deepEqual(M.rgb("rgb(1, 2, 3)"), [1, 2, 3]);
  assert.deepEqual(M.rgb("rgba(10 20 30 / 0.5)"), [10, 20, 30]);
  assert.equal(M.rgb("red"), null);
  assert.equal(M.rgb(""), null);
});

test("ImageInspect: a picture is analysed at most as wide as the limit", () => {
  assert.deepEqual(M.size(1920, 1080, 480), { w: 480, h: 270, scale: 0.25 });
  assert.deepEqual(M.size(300, 200, 480), { w: 300, h: 200, scale: 1 });
  assert.deepEqual(M.size(0, 200, 480), { w: 0, h: 0, scale: 1 });
});

test("ImageInspect: the same picture differs nowhere", () => {
  const a = picture(40, 30, LIGHT, [[5, 5, 10, 10, BOX]]);
  assert.deepEqual(M.cells(a, a.slice(), 40, 30), []);
});

test("ImageInspect: a cell counts from enough pixels that are far enough apart", () => {
  const reference = picture(40, 30, LIGHT);
  // a dark scratch of 4 x 3 pixels in the cell at 10 / 10
  const scratched = picture(40, 30, LIGHT, [[12, 12, 4, 3, [17, 17, 17]]]);
  assert.deepEqual(M.cells(reference, scratched, 40, 30), [{ x: 10, y: 10, w: 10, h: 10, pixels: 12 }]);
  // seven pixels are not enough
  const dot = picture(40, 30, LIGHT, [[12, 12, 7, 1, [17, 17, 17]]]);
  assert.deepEqual(M.cells(reference, dot, 40, 30), []);
  assert.equal(M.cells(reference, dot, 40, 30, { min: 5 }).length, 1);
  // a slightly different light is no difference
  const dim = picture(40, 30, [220, 226, 233]);
  assert.deepEqual(M.cells(reference, dim, 40, 30), []);
  assert.equal(M.cells(reference, dim, 40, 30, { threshold: 30 }).length, 12);
});

test("ImageInspect: the cells at the edge are as large as what is left of the picture", () => {
  const reference = picture(25, 15, LIGHT);
  const changed = picture(25, 15, [0, 0, 0]);
  const list = M.cells(reference, changed, 25, 15);
  assert.equal(list.length, 6);
  assert.deepEqual(list[5], { x: 20, y: 10, w: 5, h: 5, pixels: 25 });
});

test("ImageInspect: cells that touch are one region, also at a corner", () => {
  const list = [
    { x: 10, y: 10, w: 10, h: 10, pixels: 20 },
    { x: 20, y: 10, w: 10, h: 10, pixels: 30 },
    { x: 30, y: 20, w: 10, h: 10, pixels: 9 },
    { x: 70, y: 40, w: 10, h: 10, pixels: 50 },
  ];
  assert.deepEqual(M.regions(list), [
    { x: 10, y: 10, w: 30, h: 20, pixels: 59, marked: true },
    { x: 70, y: 40, w: 10, h: 10, pixels: 50, marked: true },
  ]);
  assert.deepEqual(M.regions([]), []);
});

test("ImageInspect: a colour is met in light and in shade, not by grey or another colour", () => {
  const isBox = M.matcher(BOX, 30);
  assert.equal(isBox(...BOX), true);
  assert.equal(isBox(...SHADE), true);
  assert.equal(isBox(241, 202, 148), true, "the light tape");
  assert.equal(isBox(...LIGHT), false);
  assert.equal(isBox(255, 255, 255), false);
  assert.equal(isBox(20, 14, 9), false, "too dark to tell");
  assert.equal(isBox(...RED), false);
  assert.equal(M.matcher(RED, 30)(...RED), true);
  assert.equal(M.matcher(RED, 30)(...BOX), false);
});

test("ImageInspect: things of the colour are counted, the marked ones told", () => {
  const data = picture(200, 100, LIGHT, [
    [10, 10, 50, 30, BOX],
    [10, 36, 50, 4, SHADE],
    [80, 10, 50, 30, BOX],
    [110, 14, 12, 12, RED],
    [140, 60, 50, 30, BOX],
    // a white label on a box is no hole in it
    [150, 70, 10, 8, [255, 255, 255]],
    // a speck is no box
    [5, 90, 3, 3, BOX],
  ]);
  const found = M.objects(data, 200, 100, { object: BOX, mark: RED });
  assert.deepEqual(
    found.map((p) => [p.x, p.y, p.w, p.h, p.marked]),
    [
      [10, 10, 50, 30, false],
      [80, 10, 50, 30, true],
      [140, 60, 50, 30, false],
    ],
  );
  assert.deepEqual(M.summary(found), { count: 3, marked: 1 });
  // without a mark colour nothing is marked
  assert.deepEqual(M.summary(M.objects(data, 200, 100, { object: BOX })), { count: 3, marked: 0 });
});

test("ImageInspect: a thing that is mostly mark, or thin, does not count", () => {
  const sticker = picture(100, 100, LIGHT, [[10, 10, 30, 30, RED]]);
  assert.deepEqual(M.objects(sticker, 100, 100, { object: BOX, mark: RED }), []);
  // an L of two thin bars fills a quarter of its bounding box
  const bars = picture(100, 100, LIGHT, [[10, 10, 60, 6, BOX], [10, 10, 6, 60, BOX]]);
  assert.deepEqual(M.objects(bars, 100, 100, { object: BOX }), []);
});

test("ImageInspect: the rows are numbered, and a result that says the same is no news", () => {
  const list = [
    { x: 1, y: 2, w: 3, h: 4, pixels: 5, marked: true },
    { x: 6, y: 7, w: 8, h: 9, pixels: 10, marked: false },
  ];
  const rows = M.rows(list);
  assert.deepEqual(rows[0], { KEY: "1", X: 1, Y: 2, WIDTH: 3, HEIGHT: 4, PIXELS: 5, MARKED: true });
  assert.equal(rows[1].KEY, "2");
  assert.equal(M.same(rows, rows.map((row) => ({ ...row }))), true);
  // as the backend sends them back
  assert.equal(M.same(rows, [{ ...rows[0], MARKED: "X", X: "1" }, { ...rows[1], MARKED: "" }]), true);
  assert.equal(M.same(rows, [rows[0]]), false);
  assert.equal(M.same(rows, [{ ...rows[0], X: 2 }, rows[1]]), false);
  assert.equal(M.same([], undefined), true);
});
