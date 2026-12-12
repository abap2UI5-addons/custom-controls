// The real app/webapp/cc/Util.js for the Node tests of the controls that
// call its pure helpers (camelCase, coerce, toFlag, ...), loaded through the
// same kind of AMD shim the tests use for the controls. Its two UI5
// dependencies are stubs: none of the pure helpers reaches them.
//
// `env` is for the tests of the loading half: `libUrls` stands in for
// z2ui5_cci/cc/LibUrls, `require` for sap.ui.require (absent by default, as
// it is wherever the controls were not loaded by UI5).
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

export function loadUtil(overrides = {}, env = {}) {
  const source = readFileSync(join(ROOT, "app", "webapp", "cc", "Util.js"), "utf8");
  const deps = {
    "sap/ui/core/Element": {},
    "z2ui5_cci/cc/LibUrls": env.libUrls ?? { hashes: {} },
  };
  let result;
  const sap = {
    ui: {
      define(names, factory) {
        result = factory(...names.map((name) => deps[name]));
      },
    },
  };
  if (env.require) sap.ui.require = env.require;
  // eslint-disable-next-line no-new-func
  new Function("sap", source)(sap);
  return { ...result, ...overrides };
}

// The abap2UI5 frontend as Util.fireWhenIdle sees it, for `env.require`:
// z2ui5/core/Context, whose context of every control holds `isBusy` and the
// `onRoundtripEnd` list. land( ) is how the frontend ends a roundtrip
// (View1._processAfterRendering): it walks the list as it stands - the
// array itself, as Lib.runCallbacks does - then clears isBusy; the promise
// settles one macrotask later, when a waiting event has gone out.
export function frontend(seed = {}) {
  const state = { isBusy: false, onRoundtripEnd: [], ...seed };
  const Context = { of: () => ({ state }) };
  return {
    state,
    require: (id) => (id === "z2ui5/core/Context" ? Context : undefined),
    land() {
      for (const fn of state.onRoundtripEnd) fn();
      state.isBusy = false;
      return new Promise((resolve) => setTimeout(resolve, 0));
    },
  };
}
