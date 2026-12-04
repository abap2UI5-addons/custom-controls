// Tests for tools/embed-json.mjs.
//
// A data file travels as a script that registers it (the world atlas the geo
// charts draw). The central test takes every data file this repository
// vendors, prints it the way tools/vendor.mjs does, runs the script and
// compares what it registered with the parsed file.
//
// Run: npm test
import { readFileSync } from "node:fs";
import { basename, dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import test from "node:test";
import { embedJson, GLOBAL } from "./embed-json.mjs";
import { printJs } from "./print.mjs";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const config = JSON.parse(readFileSync(join(ROOT, "tools", "libs.json"), "utf8"));

// Runs the script against a stand-in window and returns what it registered.
function run(script, window = {}) {
  // eslint-disable-next-line no-new-func
  new Function("window", script)(window);
  return window[GLOBAL];
}

test("every vendored data file comes back as it was parsed", () => {
  const entries = config.entries.filter((entry) => entry.kind === "json");
  assert.ok(entries.length > 0, "libs.json declares no data file");

  for (const entry of entries) {
    const text = readFileSync(join(ROOT, "node_modules", entry.package, entry.file), "utf8");
    const name = basename(entry.file);
    const script = printJs(embedJson(text, name, `${entry.package} ${entry.file}`), entry.package);
    assert.deepEqual(run(script)[name], JSON.parse(text), `${entry.package}: the data differs`);
  }
});

test("the world atlas has the countries the geo charts draw", () => {
  const entry = config.entries.find((candidate) => candidate.key === "worldAtlas110m");
  const atlas = JSON.parse(readFileSync(join(ROOT, "node_modules", entry.package, entry.file), "utf8"));
  assert.equal(atlas.type, "Topology");
  assert.ok(atlas.objects.countries.geometries.length > 150);
});

test("a second file is registered beside the first, and a file that is no JSON is refused", () => {
  const window = {};
  run(embedJson('{"a":1}', "a.json", "a"), window);
  run(embedJson("﻿[2]", "b.json", "b"), window);
  assert.deepEqual(window[GLOBAL], { "a.json": { a: 1 }, "b.json": [2] });
  assert.throws(() => embedJson("{a:1}", "c.json", "c"));
});
