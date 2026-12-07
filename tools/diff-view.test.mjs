// Tests for the DiffView control: app/webapp/cc/DiffViewMath.js - which
// unified diff is drawn (the one bound, or the one of the two texts), the
// options of diff2html and what a diff adds and deletes - with jsdiff and
// diff2html from node_modules, as lib/diff2html.js bundles them.
//
// What this cannot cover: the drawing and the colours - tools/overlay-check
// draws a diff in Chromium.
import assert from "node:assert/strict";
import test from "node:test";
import { createTwoFilesPatch } from "diff";
import { html, parse } from "diff2html";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("DiffViewMath");

const BEFORE = "Payment terms: 30 days net.\nDelivery: ex works.\nWarranty: 12 months.\n";
const AFTER = "Payment terms: 14 days 2% discount, 30 days net.\nDelivery: ex works.\nWarranty: 24 months.\nPlace of jurisdiction: Hamburg.\n";

test("DiffView: two texts become a unified diff with their names", () => {
  const made = M.unified({ oldValue: BEFORE, newValue: AFTER, oldName: "Version 3", newName: "Version 4" }, createTwoFilesPatch);
  assert.equal(made.error, "");
  assert.match(made.diff, /^=+\n--- Version 3\n\+\+\+ Version 4\n/);
  assert.match(made.diff, /^-Warranty: 12 months\.$/m);
  assert.match(made.diff, /^\+Place of jurisdiction: Hamburg\.$/m);
  const stats = M.stats(parse(made.diff));
  assert.deepEqual(stats, { added: 3, deleted: 2, files: 1 });
});

test("DiffView: a bound diff wins over the texts, line ends of Windows are not a change", () => {
  const given = "--- a/x\n+++ b/x\n@@ -1 +1 @@\n-a\n+b\n";
  assert.equal(M.unified({ diff: given, oldValue: "x", newValue: "y" }, createTwoFilesPatch).diff, given);
  assert.equal(M.unified({ diff: given.replace(/\n/g, "\r\n") }, createTwoFilesPatch).diff, given);
  assert.deepEqual(M.unified({ oldValue: "a\r\nb\r\n", newValue: "a\nb\n" }, createTwoFilesPatch), { diff: "", error: "" });
});

test("DiffView: the same texts are no diff; names are one line with a fallback", () => {
  assert.deepEqual(M.unified({ oldValue: "same", newValue: "same" }, createTwoFilesPatch), { diff: "", error: "" });
  assert.deepEqual(M.stats(parse("")), { added: 0, deleted: 0, files: 0 });
  assert.equal(M.name("a\nb\tc", "x"), "a b c");
  assert.equal(M.name("  ", "before"), "before");
  const made = M.unified({ oldValue: "a", newValue: "b" }, createTwoFilesPatch);
  assert.match(made.diff, /--- before\n\+\+\+ after/);
});

test("DiffView: context - three lines around a change, -1 the whole text", () => {
  const long = Array.from({ length: 20 }, (_, i) => `line ${i + 1}`).join("\n");
  const changed = long.replace("line 10", "line ten");
  const near = M.unified({ oldValue: long, newValue: changed }, createTwoFilesPatch).diff;
  assert.doesNotMatch(near, /^ line 1$/m);
  assert.match(near, /^ line 7$/m);
  const whole = M.unified({ oldValue: long, newValue: changed, context: -1 }, createTwoFilesPatch).diff;
  assert.match(whole, /^ line 1$/m);
  assert.match(whole, /^ line 20$/m);
});

test("DiffView: a text of too many lines is a message, not a hanging browser", () => {
  const huge = "x\n".repeat(M.MAX_LINES + 1);
  const made = M.unified({ oldValue: huge, newValue: "y" }, createTwoFilesPatch);
  assert.equal(made.diff, "");
  assert.match(made.error, /more than 20000 lines/);
});

test("DiffView: the options - layout, word or character marks, no file list", () => {
  assert.equal(M.options({ layout: "Inline" }).outputFormat, "line-by-line");
  assert.equal(M.options({ layout: "nonsense" }).outputFormat, "side-by-side");
  assert.equal(M.options({ wordLevel: false }).diffStyle, "char");
  assert.equal(M.options().drawFileList, false);
});

test("DiffView: a line of the texts is escaped in diff2html's HTML", () => {
  const made = M.unified({ oldValue: "a\n", newValue: "<img src=x onerror=alert(1)>\n" }, createTwoFilesPatch);
  const out = html(parse(made.diff), M.options());
  assert.doesNotMatch(out, /<img/);
  assert.match(out, /&lt;img/);
  const inline = html(parse(made.diff), M.options({ layout: "Inline" }));
  assert.doesNotMatch(inline, /<img/);
});

test("DiffView: several files of a bound diff are counted together", () => {
  const two = "--- a/one\n+++ b/one\n@@ -1 +1,2 @@\n a\n+b\n--- a/two\n+++ b/two\n@@ -1,2 +1 @@\n-c\n d\n";
  assert.deepEqual(M.stats(parse(two)), { added: 1, deleted: 1, files: 2 });
});
