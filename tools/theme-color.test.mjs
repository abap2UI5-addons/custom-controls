// Tests for app/webapp/cc/ThemeColor.js - the colours of the theme for the
// controls that paint on a canvas or in WebGL.
//
// What this cannot cover: the value a real theme gives a variable.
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

const C = amd("ThemeColor.js");

test("ThemeColor: a state is the variable of the theme with a fallback", () => {
  assert.equal(C.state("Success"), "var(--sapPositiveColor,#107e3e)");
  assert.equal(C.state(" error "), "var(--sapNegativeColor,#bb0000)");
  assert.equal(C.state("nonsense"), "var(--sapNeutralColor,#6a6d70)");
  assert.equal(C.state(undefined), C.state("none"));
});

test("ThemeColor: a row's own colour wins over its state", () => {
  assert.equal(C.ofRow({ COLOR: "#123456", STATE: "Error" }), "#123456");
  assert.equal(C.ofRow({ COLOR: " ", STATE: "Warning" }), "var(--sapCriticalColor,#e9730c)");
  assert.equal(C.base("unknown"), C.base("text"));
});

test("ThemeColor: parse splits a variable, anything else is null", () => {
  assert.deepEqual(C.parse("var(--sapTextColor,#32363a)"), ["--sapTextColor", "#32363a"]);
  assert.deepEqual(C.parse("var( --x )"), ["--x", ""]);
  assert.equal(C.parse("#fff"), null);
  assert.equal(C.parse("rgb(1,2,3)"), null);
});

test("ThemeColor: resolve reads the element, else takes the fallback", () => {
  assert.equal(C.resolve("#abcdef"), "#abcdef");
  assert.equal(C.resolve("var(--sapPositiveColor,#107e3e)"), "#107e3e");
  const saved = globalThis.getComputedStyle;
  try {
    globalThis.getComputedStyle = () => ({ getPropertyValue: (name) => (name === "--a" ? " #010203 " : "") });
    assert.equal(C.resolve("var(--a,#ffffff)", {}), "#010203");
    assert.equal(C.resolve("var(--b,#ffffff)", {}), "#ffffff");
    globalThis.getComputedStyle = () => {
      throw new Error("detached");
    };
    assert.equal(C.resolve("var(--a,#ffffff)", {}), "#ffffff");
  } finally {
    globalThis.getComputedStyle = saved;
  }
});
