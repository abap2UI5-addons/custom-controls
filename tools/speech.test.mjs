// Tests for z2ui5_cci.cc.Speech: the three functions that decide - which voice
// speaks, what a rate or a volume given as text becomes, and which of the
// recognition results is taken. Loaded through the same AMD shim as
// network-status-clock.test.mjs.
//
// What this cannot cover: the speech itself. Whether a device has a voice for
// a language and whether a browser recognises a word needs a device.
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

const Speech = amd("Speech.js", {
  "sap/ui/core/Control": { extend: (name, definition) => definition },
  "z2ui5_cci/cc/Util": { isDestroyed: () => false, logError: () => {}, triggerFired: () => false },
});
const { pickVoice, clampOption, bestResult } = Speech;

const VOICES = [
  { name: "en", lang: "en-US", localService: true },
  { name: "de-online", lang: "de-DE", localService: false },
  { name: "de-local", lang: "de-DE", localService: true },
  { name: "at", lang: "de-AT", localService: true },
];

test("Speech: the voice of exactly that language, offline first", () => {
  assert.equal(pickVoice(VOICES, "de-DE").name, "de-local");
  assert.equal(pickVoice(VOICES, "de_DE").name, "de-local");
  assert.equal(pickVoice(VOICES, "DE-de").name, "de-local");
});

test("Speech: else a voice of the same language in another region", () => {
  assert.equal(pickVoice(VOICES, "de-CH").lang.slice(0, 2), "de");
  assert.equal(pickVoice(VOICES, "en").name, "en");
});

test("Speech: no voice of the language, or no language, leaves the choice to the browser", () => {
  assert.equal(pickVoice(VOICES, "fr-FR"), null);
  assert.equal(pickVoice(VOICES, ""), null);
  assert.equal(pickVoice([], "de-DE"), null);
  assert.equal(pickVoice(undefined, "de-DE"), null);
});

test("Speech: an option as text - empty is the default, 0 is a value", () => {
  assert.equal(clampOption("", 0, 1, 1), 1);
  assert.equal(clampOption(undefined, 0, 1, 1), 1);
  assert.equal(clampOption("0", 0, 1, 1), 0);
  assert.equal(clampOption("0.5", 0, 1, 1), 0.5);
  assert.equal(clampOption("fast", 0.1, 10, 1), 1);
});

test("Speech: an option is cut to what the API takes", () => {
  assert.equal(clampOption("50", 0.1, 10, 1), 10);
  assert.equal(clampOption("0", 0.1, 10, 1), 0.1);
  assert.equal(clampOption("-1", 0, 2, 1), 0);
});

test("Speech: the last final result is what was understood", () => {
  const results = [
    Object.assign([{ transcript: " next ", confidence: 0.9 }], { isFinal: true }),
    Object.assign([{ transcript: "six", confidence: 0.7 }], { isFinal: true }),
    Object.assign([{ transcript: "sixt", confidence: 0.2 }], { isFinal: false }),
  ];
  assert.deepEqual(bestResult(results), { text: "six", confidence: 0.7 });
});

test("Speech: nothing final is nothing understood", () => {
  assert.equal(bestResult([Object.assign([{ transcript: "si" }], { isFinal: false })]), null);
  assert.equal(bestResult([]), null);
  assert.equal(bestResult(undefined), null);
});
