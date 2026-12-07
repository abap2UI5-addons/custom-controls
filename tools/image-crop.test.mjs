// Tests for the ImageCrop control: app/webapp/cc/ImageCropMath.js - the
// aspect ratio an app writes, the type and quality, how large the cut-out is
// drawn, the attempts that bring it under maxBytes, which bound value is a
// picture to show, and where the frame may go.
//
// What this cannot cover: Cropper.js and Compressor.js themselves -
// tools/overlay-check cuts and compresses a picture in Chromium, under a
// Content-Security-Policy that allows only img-src blob: beyond 'self'.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("ImageCropMath");

test("ImageCrop: aspect ratios as an app writes them", () => {
  assert.equal(M.ratio("1"), 1);
  assert.equal(M.ratio("4:3"), 4 / 3);
  assert.equal(M.ratio(" 16 / 9 "), 16 / 9);
  assert.equal(M.ratio("1.5"), 1.5);
  for (const free of ["", "0", "-1", "a:b", "4:0", null, undefined, "free"]) assert.ok(Number.isNaN(M.ratio(free)), String(free));
});

test("ImageCrop: type and quality fall back to JPEG and 0.85", () => {
  assert.equal(M.type("image/png"), "image/png");
  assert.equal(M.type("webp"), "image/webp");
  assert.equal(M.type("JPG"), "image/jpeg");
  assert.equal(M.type("image/gif"), "image/jpeg");
  assert.equal(M.type(""), "image/jpeg");
  assert.equal(M.quality(0.5), 0.5);
  assert.equal(M.quality(3), 1);
  assert.equal(M.quality(0.01), 0.1);
  assert.equal(M.quality("x"), 0.85);
  assert.equal(M.quality(0), 0.85);
});

test("ImageCrop: the cut-out is as large as it is in the picture, at most the maximum, ratio kept", () => {
  // a 4000 x 3000 photo shown at a tenth: a frame of 300 x 225 is 3000 x 2250
  assert.deepEqual(M.outputSize(300, 225, 0.1, 0, 0), { width: 3000, height: 2250 });
  assert.deepEqual(M.outputSize(300, 225, 0.1, 1600, 1200), { width: 1600, height: 1200 });
  // the height limits a portrait
  assert.deepEqual(M.outputSize(150, 200, 0.1, 1600, 1200), { width: 900, height: 1200 });
  // never larger than the picture has pixels
  assert.deepEqual(M.outputSize(300, 200, 2, 1600, 1200), { width: 150, height: 100 });
  assert.deepEqual(M.outputSize(0, 0, 1, 10, 10), { width: 1, height: 1 });
});

test("ImageCrop: without a byte limit one attempt, with one lower quality then smaller sizes", () => {
  assert.deepEqual(M.attempts({ width: 1600, height: 1200, quality: 0.85 }), [{ quality: 0.85, width: 1600, height: 1200 }]);
  const plan = M.attempts({ width: 1600, height: 1200, quality: 0.85, maxBytes: 150000 });
  assert.deepEqual(
    plan.slice(0, 5).map((a) => a.quality),
    [0.85, 0.75, 0.6, 0.5, 0.4],
  );
  assert.ok(plan.length <= 12);
  assert.deepEqual(plan[5], { quality: 0.4, width: 1280, height: 960 });
  for (let i = 6; i < plan.length; i += 1) assert.ok(plan[i].width < plan[i - 1].width);
  assert.ok(plan.every((a) => a.width >= 64 && a.height >= 64));
  // PNG has no quality: only sizes
  const png = M.attempts({ width: 800, height: 600, quality: 0.85, mimeType: "image/png", maxBytes: 1000 });
  assert.ok(png.every((a) => a.quality === 0.85));
  assert.equal(png[1].width, 640);
  // a small picture stops at 64 pixels
  assert.deepEqual(M.attempts({ width: 80, height: 80, quality: 0.4, maxBytes: 10 }), [
    { quality: 0.4, width: 80, height: 80 },
    { quality: 0.4, width: 64, height: 64 },
  ]);
});

test("ImageCrop: only a data URL of a picture is shown - never a URL that would be requested", () => {
  assert.deepEqual(M.picture("data:image/png;base64,iVBORw0KGgo="), { type: "image/png", base64: "iVBORw0KGgo=" });
  assert.deepEqual(M.picture(" data:image/jpeg;base64,/9j/4AAQ "), { type: "image/jpeg", base64: "/9j/4AAQ" });
  for (const other of [
    "",
    "https://example.com/photo.jpg",
    "//example.com/a.png",
    "blob:https://x/1",
    "data:image/svg+xml;base64,PHN2Zz4=",
    "data:text/html;base64,PGI+",
    "data:image/png,rawtext",
    "data:image/png;base64,abc<script>",
    null,
  ]) {
    assert.equal(M.picture(other), null, String(other));
  }
});

test("ImageCrop: bytes of base64 text", () => {
  assert.equal(M.bytesOf(Buffer.from("abc").toString("base64")), 3);
  assert.equal(M.bytesOf(Buffer.from("abcd").toString("base64")), 4);
  assert.equal(M.bytesOf(Buffer.from("abcde").toString("base64")), 5);
  assert.equal(M.bytesOf(""), 0);
});

test("ImageCrop: the frame stays on the picture, starts centred", () => {
  const image = { x: 100, y: 50, width: 400, height: 300 };
  assert.ok(M.inside({ x: 100, y: 50, width: 400, height: 300 }, image));
  assert.ok(M.inside({ x: 99.8, y: 50, width: 200, height: 100 }, image));
  assert.ok(!M.inside({ x: 90, y: 50, width: 200, height: 100 }, image));
  assert.ok(!M.inside({ x: 400, y: 300, width: 200, height: 100 }, image));
  assert.deepEqual(M.centred(image, NaN, 1), image);
  const square = M.centred(image, 1, 0.9);
  assert.equal(square.width, 270);
  assert.equal(square.height, 270);
  assert.equal(square.x, 100 + (400 - 270) / 2);
  assert.ok(M.inside(square, image));
  const wide = M.centred(image, 16 / 9, 0.9);
  assert.ok(Math.abs(wide.width / wide.height - 16 / 9) < 1e-9);
  assert.ok(M.inside(wide, image));
});

test("ImageCrop: where the picture is, as the selection counts, and its scale", () => {
  const canvas = { left: 100, top: 40 };
  // shown at half size
  assert.deepEqual(M.shown({ left: 110, top: 60, width: 400, height: 300 }, canvas, [0.5, 0, 0, 0.5, 0, 0]), {
    x: 10,
    y: 20,
    width: 400,
    height: 300,
    scale: 0.5,
  });
  // turned by 90 degrees: the box is the browser's, the scale stays
  assert.equal(M.shown({ left: 0, top: 0, width: 300, height: 400 }, canvas, [0, 0.5, -0.5, 0, 0, 0]).scale, 0.5);
});
