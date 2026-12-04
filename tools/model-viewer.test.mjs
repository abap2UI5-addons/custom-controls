// Tests for the ModelViewer control: app/webapp/cc/ModelViewerMath.js - the
// formats and bytes of a value, what a glTF needs that is not shipped, the
// parts table, the part a click means, the camera - and the pump of the demo
// z2ui5_cl_cci_sample_44, which has to be what tools/pump-gltf.mjs writes.
//
// What this cannot cover: WebGL and three's loaders - they need a browser
// (tools/overlay-check.html loads the pump and a GLB with a picture with
// GLTFLoader, under a Content-Security-Policy of its own).
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";
import { abapStatements, pumpGltf } from "./pump-gltf.mjs";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const M = loadModule("ModelViewerMath");

const bytes = (text) => new TextEncoder().encode(text);

// a GLB of a JSON chunk and, if given, a binary chunk
function glb(json, bin = new Uint8Array(0)) {
  const pad = (data, fill) => {
    const out = new Uint8Array(Math.ceil(data.length / 4) * 4).fill(fill);
    out.set(data);
    return out;
  };
  const jsonChunk = pad(bytes(JSON.stringify(json)), 0x20);
  const binChunk = pad(bin, 0);
  const length = 12 + 8 + jsonChunk.length + (bin.length ? 8 + binChunk.length : 0);
  const out = new Uint8Array(length);
  const view = new DataView(out.buffer);
  out.set(bytes("glTF"), 0);
  view.setUint32(4, 2, true);
  view.setUint32(8, length, true);
  view.setUint32(12, jsonChunk.length, true);
  view.setUint32(16, 0x4e4f534a, true);
  out.set(jsonChunk, 20);
  if (bin.length) {
    view.setUint32(20 + jsonChunk.length, binChunk.length, true);
    view.setUint32(24 + jsonChunk.length, 0x004e4942, true);
    out.set(binChunk, 28 + jsonChunk.length);
  }
  return out;
}

// a binary STL of `count` empty triangles, its header starting with "solid"
function binaryStl(count) {
  const out = new Uint8Array(84 + count * 50);
  out.set(bytes("solid exported by a CAD program"), 0);
  new DataView(out.buffer).setUint32(80, count, true);
  return out;
}

const b64 = (data) => Buffer.from(data).toString("base64");

test("ModelViewer: a format from its name, a MIME type or the ending of a file", () => {
  assert.equal(M.formatOf("GLB"), "glb");
  assert.equal(M.formatOf("model/gltf-binary"), "glb");
  assert.equal(M.formatOf("model/gltf+json"), "gltf");
  assert.equal(M.formatOf("application/sla"), "stl");
  assert.equal(M.formatOf("/models/pump.STL?v=2#top"), "stl");
  assert.equal(M.formatOf("part.obj"), "obj");
  assert.equal(M.formatOf("part.fbx"), "");
  assert.equal(M.formatOf(""), "");
});

test("ModelViewer: base64 and data URLs are decoded here, not fetched", () => {
  assert.deepEqual([...M.base64("AQID\nBA==")], [1, 2, 3, 4]);
  assert.deepEqual([...M.base64("-_8")], [251, 255]);
  assert.equal(M.base64("not base64!"), null);
  assert.equal(M.base64(""), null);
  const parsed = M.dataUrl("data:model/gltf-binary;base64,AQID");
  assert.equal(parsed.mime, "model/gltf-binary");
  assert.deepEqual([...parsed.bytes], [1, 2, 3]);
  const text = M.dataUrl("data:,solid%20a%0Aendsolid");
  assert.equal(text.mime, "text/plain");
  assert.equal(new TextDecoder().decode(text.bytes), "solid a\nendsolid");
  assert.equal(M.dataUrl("https://host/x.glb"), null);
  assert.equal(M.dataUrl("data:model/stl;base64,%%%"), null);
});

test("ModelViewer: the bytes show the format", () => {
  assert.equal(M.sniff(glb({ asset: { version: "2.0" } })), "glb");
  assert.equal(M.sniff(binaryStl(3)), "stl");
  assert.equal(M.sniff(bytes("solid pump\nfacet normal 0 0 1\nendsolid pump\n")), "stl");
  assert.equal(M.sniff(bytes('﻿  {"asset":{"version":"2.0"}}')), "gltf");
  assert.equal(M.sniff(bytes("# exported\nmtllib a.mtl\no Housing\nv 0 0 0\n")), "obj");
  assert.equal(M.sniff(bytes("hello")), "");
  assert.equal(M.sniff(new Uint8Array(0)), "");
});

test("ModelViewer: a value is a data URL, base64, the text of the file or a URL", () => {
  assert.deepEqual(M.source("", ""), { kind: "none" });
  assert.deepEqual(M.source("  ", "glb"), { kind: "none" });
  const model = glb({ asset: { version: "2.0" } });

  const fromDataUrl = M.source(`data:model/gltf-binary;base64,${b64(model)}`, "");
  assert.equal(fromDataUrl.kind, "bytes");
  assert.equal(fromDataUrl.format, "glb");
  assert.deepEqual([...fromDataUrl.bytes], [...model]);
  // an unknown MIME type: the bytes decide
  assert.equal(M.source(`data:application/octet-stream;base64,${b64(binaryStl(1))}`, "").format, "stl");

  const fromBase64 = M.source(b64(model), "");
  assert.equal(fromBase64.kind, "bytes");
  assert.equal(fromBase64.format, "glb");
  // the format given wins
  assert.equal(M.source(b64(binaryStl(2)), "STL").format, "stl");

  const gltf = M.source('{"asset":{"version":"2.0"}}', "");
  assert.equal(gltf.kind, "bytes");
  assert.equal(gltf.format, "gltf");
  assert.equal(M.source("solid a\nendsolid a\n", "").format, "stl");
  assert.equal(M.source("o Box\nv 0 0 0\n", "").format, "obj");

  assert.deepEqual(M.source("/sap/public/pump.glb", ""), { kind: "url", url: "/sap/public/pump.glb", format: "glb" });
  assert.deepEqual(M.source("models/part?id=4711", "stl"), { kind: "url", url: "models/part?id=4711", format: "stl" });

  assert.equal(M.source("AAAA", "fbx").kind, "error");
  assert.match(M.source("AAAA", "fbx").message, /unknown format "fbx"/);
  assert.equal(M.source("aGVsbG8gd29ybGQ=", "").kind, "error");
  assert.equal(M.source("data:model/stl;base64,%%%", "").kind, "error");
});

test("ModelViewer: only a URL of the page's origin is fetched", () => {
  const page = "https://erp.example.com/sap/bc/z2ui5?sap-client=100";
  assert.equal(M.sameOrigin("/sap/public/pump.glb", page), true);
  assert.equal(M.sameOrigin("pump.glb", page), true);
  assert.equal(M.sameOrigin("https://erp.example.com/x.stl", page), true);
  assert.equal(M.sameOrigin("https://cdn.example.net/x.stl", page), false);
  assert.equal(M.sameOrigin("http://erp.example.com/x.stl", page), false);
});

test("ModelViewer: the JSON of a GLB and of a .gltf", () => {
  const json = { asset: { version: "2.0" }, nodes: [{ name: "Motor" }] };
  assert.deepEqual(M.gltfJson(glb(json, new Uint8Array([1, 2, 3]))).json, json);
  assert.deepEqual(M.gltfJson(bytes(JSON.stringify(json))).json, json);
  assert.match(M.gltfJson(bytes("{ broken")).error, /cannot be read/);
  const v1 = glb(json);
  new DataView(v1.buffer).setUint32(4, 1, true);
  assert.match(M.gltfJson(v1).error, /version 1/);
});

test("ModelViewer: a compression that needs a decoder, and a file the data refers to, are reported", () => {
  const asset = { version: "2.0" };
  assert.deepEqual(M.gltfProblems({ asset }, false), []);
  assert.match(M.gltfProblems({ asset: { version: "1.0" } }, false)[0], /glTF 2.0 is supported/);
  // Draco even when only used; meshopt and Basis only when required
  assert.match(M.gltfProblems({ asset, extensionsUsed: ["KHR_draco_mesh_compression"] }, false)[0], /^Draco/);
  assert.deepEqual(M.gltfProblems({ asset, extensionsUsed: ["EXT_meshopt_compression", "KHR_texture_basisu"] }, false), []);
  const required = ["EXT_meshopt_compression", "KHR_texture_basisu"];
  assert.equal(M.gltfProblems({ asset, extensionsUsed: required, extensionsRequired: required }, false).length, 2);
  const external = { asset, buffers: [{ uri: "pump.bin" }, { uri: "data:application/octet-stream;base64,AAAA" }], images: [{ uri: "paint.png" }] };
  assert.equal(M.gltfProblems(external, false).length, 2);
  assert.match(M.gltfProblems(external, false)[0], /"pump.bin"/);
  // from a URL the loader fetches them next to it
  assert.deepEqual(M.gltfProblems(external, true), []);
});

test("ModelViewer: the parts table by name - the first row wins, opacity only between 0 and 1", () => {
  const map = M.parts([
    { NAME: "Motor", COLOR: "#2e7d32", LABEL: "Motor 5.5 kW" },
    { NAME: "Coupling", STATE: "Error", OPACITY: "0" },
    { NAME: "Impeller_Housing", OPACITY: "0.25", HIDDEN: "" },
    { NAME: "Base", OPACITY: 1, HIDDEN: true },
    { NAME: "Motor", COLOR: "red" },
    { NAME: "", LABEL: "no name" },
  ]);
  assert.deepEqual([...map.keys()], ["Motor", "Coupling", "Impeller_Housing", "Base"]);
  assert.deepEqual(map.get("Motor"), {
    name: "Motor",
    color: "#2e7d32",
    state: "",
    hidden: false,
    opacity: 1,
    label: "Motor 5.5 kW",
    index: 0,
  });
  assert.equal(map.get("Coupling").opacity, 1);
  assert.equal(map.get("Impeller_Housing").opacity, 0.25);
  assert.equal(map.get("Base").hidden, true);
  assert.equal(M.parts(undefined).size, 0);
});

test("ModelViewer: a mesh is styled and picked by the nearest of it and its parents that has a row", () => {
  const map = M.parts([{ NAME: "Pump_Unit", STATE: "Warning" }, { NAME: "Impeller", LABEL: "Impeller" }]);
  assert.equal(M.styleOf(["Impeller", "Pump_Unit", "Pump"], map).name, "Impeller");
  assert.equal(M.styleOf(["Impeller_Housing", "Pump_Unit", "Pump"], map).name, "Pump_Unit");
  assert.equal(M.styleOf(["Motor", "Motor_Unit"], map), null);
  assert.equal(M.partOf(["Impeller_Housing", "Pump_Unit"], map), "Pump_Unit");
  // no row: the nearest name
  assert.equal(M.partOf(["", "Motor", "Motor_Unit"], map), "Motor");
  assert.equal(M.partOf(["", ""], map), "");
});

test("ModelViewer: the part names for ABAP, each once and in the order of the model", () => {
  assert.deepEqual(
    M.partNames([
      { name: "Pump", parent: "" },
      { name: "Motor", parent: "Pump" },
      { name: "", parent: "Motor" },
      { name: "Motor", parent: "Pump" },
    ]),
    [
      { NAME: "Pump", PARENT: "" },
      { NAME: "Motor", PARENT: "Pump" },
    ],
  );
  assert.deepEqual(M.uniqueNames(["a", "b", "a", "", "a", "a_1"]), ["a", "b", "a_1", "", "a_2", "a_1_1"]);
});

test("ModelViewer: Z is up in an STL, Y in the others, unless the property says", () => {
  assert.equal(M.upAxis("", "stl"), "Z");
  assert.equal(M.upAxis("", "glb"), "Y");
  assert.equal(M.upAxis("", "obj"), "Y");
  assert.equal(M.upAxis("y", "stl"), "Y");
  assert.equal(M.upAxis("Z", "gltf"), "Z");
  assert.equal(M.upAxis("X", "stl"), "Z");
});

test("ModelViewer: the camera sees the whole model, further for a larger one and a narrow control", () => {
  const small = M.fit({ min: { x: -1, y: 0, z: -1 }, max: { x: 1, y: 1, z: 1 } }, 40, 1.6);
  assert.deepEqual(small.center, { x: 0, y: 0.5, z: 0 });
  assert.equal(small.radius, 1.5);
  const offset = Math.hypot(small.position.x - small.center.x, small.position.y - small.center.y, small.position.z - small.center.z);
  assert.ok(Math.abs(offset - small.distance) < 1e-9);
  // the sphere around the box in the vertical field of view, a little closer
  assert.ok(Math.abs(small.distance - (small.radius / Math.sin((20 * Math.PI) / 180)) * 0.85) < 1e-9);
  assert.ok(small.position.y > small.center.y && small.position.z > 0 && small.position.x > 0);
  const large = M.fit({ min: { x: 0, y: 0, z: 0 }, max: { x: 100, y: 20, z: 40 } }, 40, 1.6);
  assert.ok(large.distance > small.distance);
  assert.ok(M.fit({ min: { x: -1, y: 0, z: -1 }, max: { x: 1, y: 1, z: 1 } }, 40, 0.5).distance > small.distance);
  assert.ok(small.near < small.distance - small.radius && small.far > small.maxDistance + small.radius);
  // nothing to fit: a unit cube
  assert.deepEqual(M.fit(null).center, { x: 0, y: 0, z: 0 });
  assert.deepEqual(M.fit({ min: { x: Infinity, y: Infinity, z: Infinity }, max: { x: -Infinity, y: -Infinity, z: -Infinity } }).center, { x: 0, y: 0, z: 0 });
});

test("ModelViewer: a picture becomes an image bitmap where three's GLTFLoader would use one", () => {
  const chrome = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36";
  const safari16 = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Safari/605.1.15";
  const safari17 = safari16.replace("Version/16.6", "Version/17.4");
  const firefox = (v) => `Mozilla/5.0 (X11; Linux x86_64; rv:${v}.0) Gecko/20100101 Firefox/${v}.0`;
  assert.equal(M.imageBitmaps(chrome, true), true);
  assert.equal(M.imageBitmaps(chrome, false), false);
  assert.equal(M.imageBitmaps(safari16, true), false);
  assert.equal(M.imageBitmaps(safari17, true), true);
  assert.equal(M.imageBitmaps(firefox(91), true), false);
  assert.equal(M.imageBitmaps(firefox(128), true), true);
});

test("ModelViewer: the tooltip is the label and the name, or the name alone", () => {
  assert.deepEqual(M.tooltip("Motor", { label: "Motor 5.5 kW" }), ["Motor 5.5 kW", "Motor"]);
  assert.deepEqual(M.tooltip("Motor", { label: "" }), ["Motor"]);
  assert.deepEqual(M.tooltip("Motor", null), ["Motor"]);
});

test("ModelViewer: the pump of the demo is what tools/pump-gltf.mjs writes, a glTF 2.0 of named parts", () => {
  const source = readFileSync(join(ROOT, "src", "00", "z2ui5_cl_cci_sample_44.clas.abap"), "utf8");
  const method = /METHOD pump\.\n([\s\S]*?)\n\s*ENDMETHOD\./.exec(source)[1];
  const statements = method
    .split("\n")
    .filter((line) => !/^\s*("|$)/.test(line))
    .join("\n");
  const text = pumpGltf();
  assert.equal(statements, abapStatements(text), "run node tools/pump-gltf.mjs and paste its output into METHOD pump");
  // the literals keep to what an ABAP system activates
  method.match(/`[^`]*`/g).forEach((literal) => assert.ok(literal.length - 2 <= 200));

  assert.ok(text.length < 8000, `the pump is ${text.length} characters`);
  const json = JSON.parse(text);
  assert.deepEqual(M.gltfProblems(json, false), []);
  assert.equal(M.source(text, "gltf").format, "gltf");
  const names = json.nodes.map((node) => node.name);
  ["Base", "Motor", "Coupling", "Impeller", "Impeller_Housing", "Suction_Flange", "Discharge_Flange"].forEach((name) =>
    assert.ok(names.includes(name), name),
  );
  // the parts the demo styles and prices are parts of the model
  [...source.matchAll(/name = `(\w+)`/g)].forEach(([, name]) => assert.ok(names.includes(name), `${name} is not a node of the pump`));
});
