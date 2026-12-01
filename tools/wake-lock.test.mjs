// Tests for z2ui5_cci.cc.WakeLock: next( ), the decision what the control
// does given what it knows. Loaded through the same AMD shim as
// network-status-clock.test.mjs - Control.extend hands the definition back.
//
// What this cannot cover: the Screen Wake Lock API itself - whether a browser
// grants the lock is the browser's business and needs a device.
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

const WakeLock = amd("WakeLock.js", {
  "sap/ui/core/Control": { extend: (name, definition) => definition },
  "z2ui5_cci/cc/Util": { isDestroyed: () => false, logError: () => {} },
});
const { next } = WakeLock;

const state = (over = {}) => ({ supported: true, active: true, visible: true, held: false, pending: false, ...over });

test("WakeLock: asks for the lock when it is wanted and the page is shown", () => {
  assert.equal(next(state()), "request");
});

test("WakeLock: does not ask twice", () => {
  assert.equal(next(state({ held: true })), "none");
  assert.equal(next(state({ pending: true })), "none");
});

test("WakeLock: a hidden page asks for nothing - the browser would refuse", () => {
  assert.equal(next(state({ visible: false })), "none");
});

test("WakeLock: switched off releases a held lock and asks for none", () => {
  assert.equal(next(state({ active: false, held: true })), "release");
  assert.equal(next(state({ active: false })), "none");
});

test("WakeLock: a browser without the API is left alone", () => {
  assert.equal(next(state({ supported: false })), "none");
  assert.equal(next(state({ supported: false, active: false, held: true })), "none");
});

test("WakeLock: the page coming back asks again", () => {
  // the browser released the lock while the page was hidden
  assert.equal(next(state({ visible: false, held: false })), "none");
  assert.equal(next(state({ visible: true, held: false })), "request");
});
