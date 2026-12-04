// app/webapp/cc/ChartTypes.js for the Node tests, with its one dependency
// (GeoCountries.js), through the same kind of AMD shim as util-module.mjs.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

function amd(file, deps = {}) {
  const source = readFileSync(join(ROOT, "app", "webapp", "cc", file), "utf8");
  let result;
  const sap = {
    ui: {
      define(names, factory) {
        result = factory(...names.map((name) => deps[name]));
      },
    },
  };
  // eslint-disable-next-line no-new-func
  new Function("sap", source)(sap);
  return result;
}

export const loadGeoCountries = () => amd("GeoCountries.js");

export const loadChartTypes = () =>
  amd("ChartTypes.js", { "z2ui5_cci/cc/GeoCountries": loadGeoCountries() });
