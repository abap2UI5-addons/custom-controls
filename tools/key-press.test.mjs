// Tests for the pure part of z2ui5_cci.cc.KeyPress: which keys a list names,
// which keydown is one of them, and where the user is typing.
//
// Loaded through the same AMD shim as network-status-clock.test.mjs:
// Control.extend hands the definition object back, which carries the
// functions.
//
// What this cannot cover: the listener on the document and the control the
// focus has to be in - those need a browser and a UI5 runtime.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import test from "node:test";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

function amd(file) {
  const source = readFileSync(join(ROOT, "app", "webapp", "cc", file), "utf8");
  const stub = { extend: (name, definition) => ({ ...definition }) };
  let result;
  const sap = {
    ui: {
      define(names, factory) {
        result = factory(...names.map(() => stub));
      },
    },
  };
  // eslint-disable-next-line no-new-func
  new Function("sap", "document", source)(sap, { addEventListener() {}, removeEventListener() {} });
  return result;
}

const { parseKeys, match, isField } = amd("KeyPress.js");
const event = (key, modifiers = {}) => ({ key, ctrlKey: false, shiftKey: false, altKey: false, metaKey: false, ...modifiers });

test("KeyPress: the keys of a list, with their modifiers", () => {
  const specs = parseKeys("Delete, ctrl + Enter ,F2, Shift+Alt+a");
  assert.deepEqual(specs.map((spec) => spec.text), ["Delete", "ctrl + Enter", "F2", "Shift+Alt+a"]);
  assert.deepEqual(specs.map((spec) => spec.key), ["delete", "enter", "f2", "a"]);
  assert.equal(specs[1].ctrl, true);
  assert.equal(specs[1].shift, false);
  assert.equal(specs[3].shift && specs[3].alt, true);
  assert.equal(specs[0].ctrl || specs[0].shift || specs[0].alt || specs[0].meta, false);
});

test("KeyPress: the spellings of a key and a modifier", () => {
  assert.equal(parseKeys("Del")[0].key, "delete");
  assert.equal(parseKeys("Esc")[0].key, "escape");
  assert.equal(parseKeys("Space")[0].key, " ");
  assert.equal(parseKeys("Cmd+k")[0].meta, true);
  assert.equal(parseKeys("Control+k")[0].ctrl, true);
  // the key + is the last part
  assert.equal(parseKeys("Ctrl++")[0].key, "+");
  assert.equal(parseKeys("+")[0].key, "+");
});

test("KeyPress: an entry that names no key is none", () => {
  assert.deepEqual(parseKeys(""), []);
  assert.deepEqual(parseKeys(undefined), []);
  assert.deepEqual(parseKeys(" , ,"), []);
  assert.deepEqual(parseKeys("Ctrl+Shift"), []);
  assert.equal(parseKeys("Ctrl, Delete").length, 1);
});

test("KeyPress: a keydown is the entry with the same key and the same modifiers", () => {
  const specs = parseKeys("Delete, Ctrl+Enter, a");
  assert.equal(match(specs, event("Delete")).text, "Delete");
  assert.equal(match(specs, event("Enter", { ctrlKey: true })).text, "Ctrl+Enter");
  assert.equal(match(specs, event("A")).text, "a");
  // Delete is not Shift+Delete, Ctrl+Enter is not Enter
  assert.equal(match(specs, event("Delete", { shiftKey: true })), undefined);
  assert.equal(match(specs, event("Enter")), undefined);
  assert.equal(match(specs, event("Backspace")), undefined);
  assert.equal(match(specs, {}), undefined);
  assert.equal(match(specs, undefined), undefined);
});

test("KeyPress: where the user is typing", () => {
  const inside = (selector) => ({ closest: (asked) => (asked.includes(selector) ? {} : null) });
  assert.equal(isField(inside("input")), true);
  assert.equal(isField(inside("textarea")), true);
  assert.equal(isField(inside('[contenteditable="true"]')), true);
  assert.equal(isField({ closest: () => null }), false);
  assert.equal(isField(null), false);
  assert.equal(isField({}), false);
});
