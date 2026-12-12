// Tests for z2ui5_cci.cc.NativeBridgeScan: the scan button for the native
// mobile shell, which injects window.abap2ui5Native (abap2UI5-addons/
// embed-mobile, bridge contract v1). Ported with the control from the
// abap2UI5 framework (node/tests/nativeBridgeScan.spec.js), the real module
// through the AMD shim of cc-module.mjs, the real Util with the frontend's
// roundtrip state standing in (util-module.mjs, frontend).
// The contract under test:
//   - "delegate, never decide": a scanned value lands in `value` and fires
//     OnScan; a failure or a cancelled scan fires OnError with the bridge's
//     message - never thrown, no UI.
//   - outside the shell the control renders an invisible placeholder (unless
//     showInBrowser) and renders again once the shim announces itself.
//   - destroyed-guard: a scan settling after teardown is a silent no-op.
//
// What this cannot cover: the shell itself - its camera and its bridge are
// abap2UI5-addons/embed-mobile's, and need a device.
//
// Run: npm test
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";
import { frontend, loadUtil } from "./util-module.mjs";

function load({ native } = {}) {
  const errors = [];
  const app = frontend();
  const Util = loadUtil({ logError: (m) => errors.push(m) }, { require: app.require });

  const listeners = new Map();
  const win = {
    abap2ui5Native: native,
    addEventListener: (name, fn) => listeners.set(name, fn),
    removeEventListener: (name, fn) => {
      if (listeners.get(name) === fn) listeners.delete(name);
    },
  };

  const buttons = [];
  class Button {
    constructor(settings) {
      this.settings = settings;
      this.destroyed = false;
      buttons.push(this);
    }
    setText(t) {
      this.text = t;
    }
    setIcon(i) {
      this.icon = i;
    }
    setEnabled(e) {
      this.enabled = e;
    }
    destroy() {
      this.destroyed = true;
    }
  }

  const NativeBridgeScan = loadModule(
    "NativeBridgeScan",
    {
      "sap/ui/core/Control": {
        extend(_name, def) {
          function Ctrl() {}
          Object.assign(Ctrl.prototype, def);
          Ctrl.renderer = def.renderer;
          return Ctrl;
        },
      },
      "sap/m/Button": Button,
      "z2ui5_cci/cc/Util": Util,
    },
    { window: win },
  );

  function makeInstance(props = {}) {
    const inst = new NativeBridgeScan();
    inst._props = {
      value: "",
      text: "Scan",
      icon: "sap-icon://bar-code",
      enabled: true,
      showInBrowser: false,
      ...props,
    };
    inst.getProperty = (k) => inst._props[k];
    inst.setProperty = (k, v) => (inst._props[k] = v);
    inst.getText = () => inst._props.text;
    inst.getIcon = () => inst._props.icon;
    inst.getEnabled = () => inst._props.enabled;
    inst.getShowInBrowser = () => inst._props.showInBrowser;
    inst.scans = [];
    inst.errorEvents = [];
    inst.invalidations = 0;
    inst.fireOnScan = (p) => inst.scans.push(p);
    inst.fireOnError = (p) => inst.errorEvents.push(p);
    inst.invalidate = () => inst.invalidations++;
    inst._destroyed = false;
    inst.isDestroyed = () => inst._destroyed;
    inst.init();
    return inst;
  }

  // Renders through the control's renderer into a recording RenderManager.
  function render(inst) {
    const out = [];
    const rm = {
      openStart: (tag) => out.push(`open:${tag}`),
      style: () => {},
      openEnd: () => {},
      close: (tag) => out.push(`close:${tag}`),
      renderControl: (c) => out.push(c),
    };
    NativeBridgeScan.renderer.render(rm, inst);
    return out;
  }

  return { makeInstance, render, errors, win, listeners, buttons, app };
}

// A bridge whose scanBarcode( ) the spec settles by hand.
function manualBridge() {
  const calls = [];
  return {
    calls,
    native: {
      available: true,
      scanBarcode: () =>
        new Promise((resolve, reject) => calls.push({ resolve, reject })),
    },
  };
}

test("NativeBridgeScan: a scanned value lands in value and fires OnScan", async () => {
  const { calls, native } = manualBridge();
  const { makeInstance } = load({ native });
  const inst = makeInstance();

  const done = inst.scan();
  calls[0].resolve("4006381333931");
  await done;

  assert.equal(inst._props.value, "4006381333931");
  assert.deepEqual(inst.scans, [{ value: "4006381333931" }]);
  assert.deepEqual(inst.errorEvents, []);
});

// The scan answers whenever the user is done. A roundtrip that started
// meanwhile (a push, a timer tick) met OnScan with its busy guard and eB
// dropped it - the scanned code never reached the backend.
test("NativeBridgeScan: a scan answering while a roundtrip is in flight fires once it landed", async () => {
  const { calls, native } = manualBridge();
  const { makeInstance, app } = load({ native });
  const inst = makeInstance();

  const done = inst.scan();
  app.state.isBusy = true;
  calls[0].resolve("4006381333931");
  await done;

  assert.equal(inst._props.value, "4006381333931");
  assert.deepEqual(inst.scans, []);

  // the roundtrip lands: hooks first, then the busy flag clears
  await app.land();

  assert.deepEqual(inst.scans, [{ value: "4006381333931" }]);
});

test("NativeBridgeScan: a cancelled scan fires OnError without a log line", async () => {
  const { calls, native } = manualBridge();
  const { makeInstance, errors } = load({ native });
  const inst = makeInstance();

  const done = inst.scan();
  calls[0].reject(new Error("cancelled"));
  await done;

  assert.deepEqual(inst.errorEvents, [{ message: "cancelled" }]);
  assert.deepEqual(inst.scans, []);
  assert.deepEqual(errors, []);
});

test("NativeBridgeScan: a failing scan is logged and fired as OnError - never thrown", async () => {
  const { makeInstance, errors } = load({
    native: {
      scanBarcode: () => {
        throw new Error("unsupported");
      },
    },
  });
  const inst = makeInstance();

  await inst.scan();

  assert.deepEqual(inst.errorEvents, [{ message: "unsupported" }]);
  assert.equal(errors.some((m) => m.includes("unsupported")), true);
});

test("NativeBridgeScan: a press outside the shell fires OnError", () => {
  const { makeInstance } = load();
  const inst = makeInstance({ showInBrowser: true });

  assert.equal(inst.scan(), undefined);
  assert.deepEqual(inst.errorEvents, [{ message: "native shell not available" }]);
});

test("NativeBridgeScan: a second press while a scan is open starts no second scan", async () => {
  const { calls, native } = manualBridge();
  const { makeInstance } = load({ native });
  const inst = makeInstance();

  const first = inst.scan();
  assert.equal(inst.scan(), undefined);
  assert.equal(calls.length, 1);

  calls[0].resolve("A");
  await first;
  inst.scan();
  assert.equal(calls.length, 2);
});

test("NativeBridgeScan: a scan settling after teardown fires nothing", async () => {
  const { calls, native } = manualBridge();
  const { makeInstance } = load({ native });
  const inst = makeInstance();

  const done = inst.scan();
  inst._destroyed = true;
  calls[0].resolve("late");
  await done;

  assert.deepEqual(inst.scans, []);
  assert.equal(inst._props.value, "");
});

test("NativeBridgeScan: outside the shell the control renders an invisible placeholder", () => {
  const { makeInstance, render, buttons } = load();
  const inst = makeInstance();

  assert.deepEqual(render(inst), ["open:span", "close:span"]);
  assert.equal(buttons.length, 0);
});

test("NativeBridgeScan: showInBrowser renders the button without a bridge", () => {
  const { makeInstance, render, buttons } = load();
  const inst = makeInstance({ showInBrowser: true, text: "Scan Material" });

  const out = render(inst);
  // inside a root of its own, so UI5 finds the control to re-render it
  assert.deepEqual(out, ["open:span", buttons[0], "close:span"]);
  assert.equal(buttons[0].text, "Scan Material");
});

test("NativeBridgeScan: inside the shell the button carries text, icon and enabled", () => {
  const { native } = manualBridge();
  const { makeInstance, render, buttons, listeners } = load({ native });
  const inst = makeInstance({ enabled: false });

  render(inst);
  render(inst);
  assert.equal(buttons.length, 1);
  assert.equal(buttons[0].icon, "sap-icon://bar-code");
  assert.equal(buttons[0].enabled, false);
  // nothing to wait for when the bridge is already there
  assert.equal(listeners.size, 0);
});

// The Android shell injects the shim after the page has loaded - possibly
// after the first render. The control must not stay invisible for good.
test("NativeBridgeScan: a bridge arriving after the first render renders the control again", () => {
  const { native } = manualBridge();
  const { makeInstance, render, win, listeners } = load();
  const inst = makeInstance();

  render(inst);
  assert.equal(listeners.has("abap2ui5native:ready"), true);

  win.abap2ui5Native = native;
  listeners.get("abap2ui5native:ready")();

  assert.equal(inst.invalidations, 1);
  assert.equal(listeners.size, 0);
});

test("NativeBridgeScan: exit stops waiting for the bridge and destroys the button", () => {
  const { makeInstance, render, listeners, buttons } = load();
  const inst = makeInstance({ showInBrowser: true });

  render(inst);
  inst.exit();

  assert.equal(listeners.size, 0);
  assert.equal(buttons[0].destroyed, true);
});

test("NativeBridgeScan: an object without scanBarcode under the name is no bridge", () => {
  const { makeInstance, render } = load({ native: { available: true } });
  const inst = makeInstance();

  assert.deepEqual(render(inst), ["open:span", "close:span"]);
});
