// A module of app/webapp/cc for the Node tests, with the modules of this
// library it depends on loaded the same way - through the AMD shim the
// other tests use. A UI5 module (sap/...) is a stub that hands a control's
// definition object back, and Util is the real one (util-module.mjs).
//
// `globals` hands the module browser globals of the test's own - `window`,
// a hand-driven `setTimeout` - under their names; without it the module
// sees Node's.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { loadUtil } from "./util-module.mjs";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const PREFIX = "z2ui5_cci/cc/";

/**
 * @param {string} name the module, e.g. "WorldMapMath"
 * @param {object} [stubs] module id -> what it resolves to, before the default
 * @param {object} [globals] global name -> what the module sees under it
 */
export function loadModule(name, stubs = {}, globals = {}) {
  const source = readFileSync(join(ROOT, "app", "webapp", "cc", `${name}.js`), "utf8");
  let result;
  const sap = {
    ui: {
      define(names, factory) {
        result = factory(
          ...names.map((id) => {
            if (id in stubs) return stubs[id];
            if (id === `${PREFIX}Util`) return loadUtil();
            if (id.startsWith(PREFIX)) return loadModule(id.slice(PREFIX.length), stubs);
            return { extend: (className, definition) => ({ ...definition }) };
          }),
        );
      },
    },
  };
  const names = Object.keys(globals);
  // eslint-disable-next-line no-new-func
  new Function("sap", ...names, source)(sap, ...names.map((key) => globals[key]));
  return result;
}
