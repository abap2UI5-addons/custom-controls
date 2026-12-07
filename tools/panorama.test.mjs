// Tests for the Panorama control: app/webapp/cc/PanoramaMath.js - where the
// picture may come from (a data URL, a path of the same server, never
// another host), the hot spots and the view.
//
// What this cannot cover: Pannellum and WebGL - tools/overlay-check shows a
// panorama in Chromium under a policy that allows no request.
import assert from "node:assert/strict";
import test from "node:test";
import { readFileSync } from "node:fs";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("PanoramaMath");
const ORIGIN = "https://erp.example.com";

test("Panorama: a data URL of a picture, a path of the same server", () => {
  assert.deepEqual(M.source("data:image/jpeg;base64,/9j/AA==", ORIGIN), { kind: "data", type: "image/jpeg", base64: "/9j/AA==" });
  assert.deepEqual(M.source("/sap/public/hall-3.jpg", ORIGIN), { kind: "url", url: "https://erp.example.com/sap/public/hall-3.jpg" });
  assert.deepEqual(M.source("pics/hall.jpg", ORIGIN), { kind: "url", url: "https://erp.example.com/pics/hall.jpg" });
  assert.deepEqual(M.source("https://erp.example.com/a.jpg", ORIGIN).kind, "url");
  assert.deepEqual(M.source("", ORIGIN), { kind: "none" });
  assert.deepEqual(M.source(null, ORIGIN), { kind: "none" });
});

test("Panorama: never another host, never a script", () => {
  for (const other of [
    "https://cdn.example.org/pano.jpg",
    "//cdn.example.org/pano.jpg",
    "http://erp.example.com/a.jpg",
    "javascript:alert(1)",
    "blob:https://erp.example.com/1",
    "data:image/svg+xml;base64,PHN2Zz4=",
    "data:image/jpeg,raw",
  ]) {
    assert.equal(M.source(other, ORIGIN).kind, "refused", other);
  }
  assert.match(M.source("https://cdn.example.org/p.jpg", ORIGIN).reason, /cdn\.example\.org/);
});

test("Panorama: the angles in range", () => {
  assert.equal(M.yaw(190), -170);
  assert.equal(M.yaw(-190), 170);
  assert.equal(M.yaw(360), 0);
  assert.equal(M.yaw("x"), 0);
  assert.equal(M.pitch(120), 90);
  assert.equal(M.pitch(-100), -90);
  assert.equal(M.hfov(0), 100);
  assert.equal(M.hfov(10), 30);
  assert.equal(M.hfov(200), 120);
  assert.equal(M.hfov(75), 75);
  assert.equal(M.round(12.345), 12.3);
  assert.ok(M.sameView({ pitch: 1, yaw: 2, hfov: 90 }, { pitch: 1.04, yaw: 2, hfov: 90 }));
  assert.ok(!M.sameView({ pitch: 1, yaw: 2, hfov: 90 }, { pitch: 1, yaw: 3, hfov: 90 }));
});

test("Panorama: hot spots with a key, once, the class of the state", () => {
  const spots = M.hotSpots([
    { KEY: "F1", PITCH: -10, YAW: 200, TEXT: "Upright bent", STATE: "Error" },
    { KEY: "F2", PITCH: 5, YAW: 90 },
    { KEY: "F1", TEXT: "duplicate" },
    { TEXT: "no key" },
  ]);
  assert.deepEqual(spots, [
    { id: "F1", pitch: -10, yaw: -160, text: "Upright bent", cssClass: "z2ui5CciPanoSpot z2ui5CciPanoSpot-error" },
    { id: "F2", pitch: 5, yaw: 90, text: "F2", cssClass: "z2ui5CciPanoSpot" },
  ]);
  assert.deepEqual(M.hotSpots(null), []);
  assert.equal(M.bytesOf(Buffer.from("abcd").toString("base64")), 4);
});

// the photo of the demo, as tools/panorama-photo.mjs printed it: a JPEG,
// twice as wide as high, small enough to travel in a roundtrip
test("Panorama: the photo of the demo is an equirectangular JPEG", () => {
  const abap = readFileSync(new URL("../src/00/z2ui5_cl_cci_sample_51.clas.abap", import.meta.url), "utf8");
  const method = abap.slice(abap.indexOf("METHOD photo_base64."), abap.indexOf("ENDMETHOD.", abap.indexOf("METHOD photo_base64.")));
  const base64 = [...method.matchAll(/\( `([A-Za-z0-9+/=]+)` \)/g)].map((m) => m[1]).join("");
  const bytes = Buffer.from(base64, "base64");
  assert.equal(bytes[0], 0xff);
  assert.equal(bytes[1], 0xd8);
  assert.equal(M.bytesOf(base64), bytes.length);
  // the size from the frame header (SOF0 or SOF2)
  let i = 2;
  let size;
  while (i < bytes.length && !size) {
    const marker = bytes[i + 1];
    const length = bytes.readUInt16BE(i + 2);
    if (marker === 0xc0 || marker === 0xc2) size = { height: bytes.readUInt16BE(i + 5), width: bytes.readUInt16BE(i + 7) };
    i += 2 + length;
  }
  assert.deepEqual(size, { width: 1024, height: 512 });
  assert.ok(bytes.length < 40 * 1024, `${bytes.length} bytes`);
  assert.equal(M.source(`data:image/jpeg;base64,${base64}`, "https://sap.example").kind, "data");
});
