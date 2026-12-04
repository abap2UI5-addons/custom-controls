// Tests for the ImageMarkup control: app/webapp/cc/ImageMarkupMath.js -
// where the picture sits, which shape a drag draws, the size of the export.
//
// What this cannot cover: Konva's drawing and the PNG - those need a browser.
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

const M = amd("ImageMarkupMath.js");

test("ImageMarkup: tool names and their aliases, anything else the arrow", () => {
  assert.equal(M.tool("Ellipse"), "ellipse");
  assert.equal(M.tool("circle"), "ellipse");
  assert.equal(M.tool("rectangle"), "rect");
  assert.equal(M.tool("freehand"), "pen");
  assert.equal(M.tool("text"), "text");
  assert.equal(M.tool("laser"), "arrow");
  assert.equal(M.tool(undefined), "arrow");
});

test("ImageMarkup: the picture is shown whole, centred, never enlarged", () => {
  assert.deepEqual(M.fit(960, 640, 480, 480), { scale: 0.5, x: 0, y: 80 });
  assert.deepEqual(M.fit(100, 50, 400, 300), { scale: 1, x: 150, y: 125 });
  assert.deepEqual(M.fit(0, 50, 400, 300), { scale: 1, x: 0, y: 0 });
});

test("ImageMarkup: a drag makes an ellipse, a rectangle or an arrow", () => {
  const a = { x: 10, y: 20 };
  const b = { x: 2, y: 60 };
  assert.deepEqual(M.shape("ellipse", a, b), { kind: "ellipse", x: 6, y: 40, radiusX: 4, radiusY: 20 });
  assert.deepEqual(M.shape("rect", a, b), { kind: "rect", x: 2, y: 20, width: 8, height: 40 });
  assert.deepEqual(M.shape("arrow", a, b), { kind: "arrow", points: [10, 20, 2, 60] });
  assert.equal(M.shape("arrow", a, { x: 11, y: 21 }), null);
});

test("ImageMarkup: the export keeps the picture's size up to the limit", () => {
  assert.deepEqual(M.exportSize(960, 640, 1600), { width: 960, height: 640, ratio: 1 });
  assert.deepEqual(M.exportSize(3200, 2400, 1600), { width: 1600, height: 1200, ratio: 0.5 });
  assert.deepEqual(M.exportSize(3200, 2400, 0), { width: 3200, height: 2400, ratio: 1 });
  assert.deepEqual(M.exportSize(0, 0, 100), { width: 1, height: 1, ratio: 1 });
});

test("ImageMarkup: colour lists and data URLs", () => {
  assert.deepEqual(M.colours(" #e00000, ,blue,"), ["#e00000", "blue"]);
  assert.deepEqual(M.colours(undefined), []);
  assert.equal(M.isImageData("data:image/png;base64,AAA"), true);
  assert.equal(M.isImageData("DATA:IMAGE/svg+xml;utf8,<svg/>"), true);
  assert.equal(M.isImageData("https://example.com/a.png"), false);
});
