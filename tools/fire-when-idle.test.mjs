// Tests for the three helpers of app/webapp/cc/Util.js that came with
// ExcelBridge and NativeBridgeScan from the abap2UI5 framework, where they
// were frontend-internal (core/Lib toText, cc/lib fireWhenIdle and
// renderInvisibleSpan): the same behaviour, without a dependency on the
// frontend.
//
// fireWhenIdle is the one that has to ask the frontend whether a roundtrip
// is in flight - through sap.ui.require( "z2ui5/core/Context" ), never as a
// dependency. Held here: it waits for the roundtrip and for one started
// meanwhile, takes its callback off without disturbing the frontend's walk
// over the list, cancels, and fires at once wherever the frontend does not
// answer in the shape expected.
//
// Run: npm test
import assert from "node:assert/strict";
import test from "node:test";
import { frontend, loadUtil } from "./util-module.mjs";

const owner = () => {
  const control = { destroyed: false };
  control.isDestroyed = () => control.destroyed;
  return control;
};

test("fireWhenIdle: fires at once when no roundtrip is in flight", () => {
  const app = frontend();
  const { fireWhenIdle } = loadUtil({}, { require: app.require });
  const fired = [];
  fireWhenIdle(owner(), () => fired.push("x"));
  assert.deepEqual(fired, ["x"]);
  assert.equal(app.state.onRoundtripEnd.length, 0);
});

test("fireWhenIdle: waits for the roundtrip in flight, one macrotask past its end", async () => {
  const app = frontend({ isBusy: true });
  const { fireWhenIdle } = loadUtil({}, { require: app.require });
  const fired = [];
  fireWhenIdle(owner(), () => fired.push("x"));
  assert.deepEqual(fired, []);

  // the frontend runs onRoundtripEnd while isBusy is still true
  for (const fn of app.state.onRoundtripEnd) fn();
  assert.deepEqual(fired, []);
  app.state.isBusy = false;
  await new Promise((resolve) => setTimeout(resolve, 0));
  assert.deepEqual(fired, ["x"]);
  assert.equal(app.state.onRoundtripEnd.length, 0);
});

test("fireWhenIdle: a roundtrip started meanwhile is waited for too", async () => {
  const app = frontend({ isBusy: true });
  const { fireWhenIdle } = loadUtil({}, { require: app.require });
  const fired = [];
  fireWhenIdle(owner(), () => fired.push("x"));

  for (const fn of app.state.onRoundtripEnd) fn();
  // the busy flag never cleared: the next roundtrip went out at once
  await new Promise((resolve) => setTimeout(resolve, 0));
  assert.deepEqual(fired, []);
  assert.equal(app.state.onRoundtripEnd.length, 1);

  await app.land();
  assert.deepEqual(fired, ["x"]);
});

// The frontend walks the list itself (Lib.runCallbacks, for...of): a
// callback that spliced itself out made it skip the one behind it.
test("fireWhenIdle: taking its callback off leaves the frontend's walk whole", async () => {
  const app = frontend({ isBusy: true });
  const { fireWhenIdle } = loadUtil({}, { require: app.require });
  const fired = [];
  fireWhenIdle(owner(), () => fired.push("first"));
  app.state.onRoundtripEnd.push(() => fired.push("frontend"));
  fireWhenIdle(owner(), () => fired.push("second"));

  await app.land();
  assert.deepEqual(fired, ["frontend", "first", "second"]);
});

test("fireWhenIdle: the cancel stops the wait, before and after the roundtrip ended", async () => {
  const app = frontend({ isBusy: true });
  const { fireWhenIdle } = loadUtil({}, { require: app.require });
  const fired = [];
  const cancelEarly = fireWhenIdle(owner(), () => fired.push("early"));
  const cancelLate = fireWhenIdle(owner(), () => fired.push("late"));
  cancelEarly();
  assert.equal(app.state.onRoundtripEnd.length, 1);

  for (const fn of app.state.onRoundtripEnd) fn();
  app.state.isBusy = false;
  cancelLate();
  await new Promise((resolve) => setTimeout(resolve, 0));
  assert.deepEqual(fired, []);
});

test("fireWhenIdle: a control destroyed meanwhile gets nothing", async () => {
  const app = frontend({ isBusy: true });
  const { fireWhenIdle } = loadUtil({}, { require: app.require });
  const control = owner();
  const fired = [];
  fireWhenIdle(control, () => fired.push("x"));
  control.destroyed = true;
  await app.land();
  assert.deepEqual(fired, []);
  assert.equal(app.state.onRoundtripEnd.length, 0);

  fireWhenIdle(control, () => fired.push("y"));
  assert.deepEqual(fired, []);
});

// No frontend module (the controls loaded some other way), a frontend that
// changed, a control outside a component: the event goes out at once, as
// before the wait existed - never an exception.
test("fireWhenIdle: fires at once wherever the frontend does not answer as expected", () => {
  const cases = [
    undefined,
    () => undefined,
    () => ({}),
    () => ({ of: () => null }),
    () => ({ of: () => ({ state: { isBusy: "yes", onRoundtripEnd: [] } }) }),
    () => ({ of: () => ({ state: { isBusy: true } }) }),
    () => ({
      of: () => {
        throw new Error("changed");
      },
    }),
    () => {
      throw new Error("no loader");
    },
  ];
  for (const require of cases) {
    const { fireWhenIdle } = loadUtil({}, { require });
    const fired = [];
    fireWhenIdle(owner(), () => fired.push("x"));
    assert.deepEqual(fired, ["x"]);
  }
});

test("toText: null and undefined are empty, everything else String( )", () => {
  const { toText } = loadUtil();
  assert.equal(toText(undefined), "");
  assert.equal(toText(null), "");
  assert.equal(toText(0), "0");
  assert.equal(toText(false), "false");
  assert.equal(toText("A1"), "A1");
  assert.equal(toText({ toString: () => "obj" }), "obj");
});

test("renderInvisibleSpan: a hidden span under the control's id", () => {
  const { renderInvisibleSpan } = loadUtil();
  const control = {};
  const calls = [];
  renderInvisibleSpan(
    {
      openStart: (tag, ctrl) => calls.push(["openStart", tag, ctrl === control]),
      style: (name, value) => calls.push(["style", name, value]),
      openEnd: () => calls.push(["openEnd"]),
      close: (tag) => calls.push(["close", tag]),
    },
    control,
  );
  assert.deepEqual(calls, [
    ["openStart", "span", true],
    ["style", "display", "none"],
    ["openEnd"],
    ["close", "span"],
  ]);
});
