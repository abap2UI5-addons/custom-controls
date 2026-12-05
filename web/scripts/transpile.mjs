/*
 * The transpile: abap2UI5 and this addon into ./output, in one run.
 *
 *   node scripts/transpile.mjs
 *
 * The recipe of abap2UI5/browser-demo (and of app-pdf-forms) with the
 * controls and their samples as "your own apps": the framework comes as the
 * npm package @abap2ui5/node-runtime (its ABAP, downported, the commits of
 * open-abap-core and express-icf-shim it was built against, and the
 * transpile itself). This file
 *
 *   1. copies ../src to ./src - the transpiler reads every folder relative
 *      to the project, and the project is this folder. The library classes
 *      (z2ui5_cl_cci_lib_*) are 14 MB of literals, twice that in the bundle,
 *      so each goes in as an empty one and its text is written next to the
 *      page instead (./cci/lib/<file>, read back from the literals of the
 *      generated classes); app/web.mjs sends the browser there
 *   2. checks out the two libraries at the commits the package records,
 *      once, under ./deps
 *   3. runs the transpiler the package names on the package's own config
 *
 * The addon goes in as it is written: the transpiler reads modern ABAP.
 */
import fs from "node:fs";
import path from "node:path";
import {createRequire} from "node:module";
import {fileURLToPath} from "node:url";
import {abapMethodResult} from "../../tools/abap-text.mjs";

const ROOT = fileURLToPath(new URL("../", import.meta.url));
const RUNTIME = "@abap2ui5/node-runtime";
const SOURCE = path.join(ROOT, "..", "src");
const ABAP = path.join(ROOT, "src");
const OUTPUT = path.join(ROOT, "output");
const STATIC = path.join(ROOT, "cci");
const GENERATED = path.join(SOURCE, "01");
const FACADE = "z2ui5_cl_cci_bundle";

function fail(message) {
  console.error(`transpile: ${message}`);
  process.exit(1);
}

if (!fs.existsSync(SOURCE)) fail(`${SOURCE} does not exist`);
fs.rmSync(ABAP, {recursive: true, force: true});
fs.rmSync(OUTPUT, {recursive: true, force: true});
fs.rmSync(STATIC, {recursive: true, force: true});

// ---- 1. the addon: every class, the library classes empty ----
const LIBRARY = /^z2ui5_cl_cci_lib_\w+\.clas\.abap$/;
fs.cpSync(SOURCE, ABAP, {
  recursive: true,
  // the unit tests run in the repository (npm run test:unit), not here
  filter: (from) => !from.endsWith(".testclasses.abap"),
});
for (const file of fs.readdirSync(path.join(ABAP, "01")).filter((f) => LIBRARY.test(f))) {
  const name = file.replace(".clas.abap", "");
  fs.writeFileSync(path.join(ABAP, "01", file), [
    `CLASS ${name} DEFINITION PUBLIC FINAL CREATE PUBLIC.`,
    "  PUBLIC SECTION.",
    "    CLASS-METHODS get RETURNING VALUE(result) TYPE string.",
    "ENDCLASS.",
    `CLASS ${name} IMPLEMENTATION.`,
    "  METHOD get.",
    "  ENDMETHOD.",
    "ENDCLASS.",
    "",
  ].join("\n"));
}
// with the tests gone, a class must not announce them
for (const dir of [ABAP, ...fs.readdirSync(ABAP, {withFileTypes: true}).filter((e) => e.isDirectory()).map((e) => path.join(ABAP, e.name))]) {
  for (const file of fs.readdirSync(dir).filter((f) => f.endsWith(".clas.xml"))) {
    const xml = path.join(dir, file);
    const text = fs.readFileSync(xml, "utf8");
    const stripped = text.replace(/^[ \t]*<WITH_UNIT_TESTS>X<\/WITH_UNIT_TESTS>\r?\n/m, "");
    if (stripped !== text) fs.writeFileSync(xml, stripped);
  }
}

// ---- the library files, next to the page ----
// The facade answers lib/<file> by a CASE over the file names, each with the
// classes whose get( ) it joins; every class's get( ) is read back from its
// literals - the same reading the repository's tests prove.
{
  const facade = fs.readFileSync(path.join(GENERATED, `${FACADE}.clas.abap`), "utf8");
  const entry = /WHEN `(lib\/[A-Za-z0-9_.]+)`\.\n\s+result = ((?:z2ui5_cl_cci_lib_\w+=>get\( \)(?: &&\s+)?)+)\./g;
  let files = 0;
  let size = 0;
  for (const [, name, expression] of facade.matchAll(entry)) {
    const classes = [...expression.matchAll(/(z2ui5_cl_cci_lib_\w+)=>get/g)].map((m) => m[1]);
    const text = classes
      .map((cls) => abapMethodResult(fs.readFileSync(path.join(GENERATED, `${cls}.clas.abap`), "utf8"), "get"))
      .join("");
    const file = path.join(STATIC, name);
    fs.mkdirSync(path.dirname(file), {recursive: true});
    fs.writeFileSync(file, text);
    files += 1;
    size += text.length;
  }
  if (files === 0) fail(`no library file found in ${FACADE} - has the generator changed its lookup?`);
  console.log(`transpile: ${files} library files next to the page (cci/lib, ${(size / 1e6).toFixed(1)} MB)`);
}

// ---- 2./3. the framework and the transpile ----
const require = createRequire(path.join(ROOT, "package.json"));
let manifest;
try {
  manifest = require(`${RUNTIME}/package.json`);
} catch {
  fail(`${RUNTIME} is not installed - run \`npm ci\` first`);
}
const built = manifest.abap2ui5 || {};
const {transpile, transpileConfig, ensureCheckout, OPEN_ABAP_CORE_URL, EXPRESS_ICF_SHIM_URL} =
  await import(`${RUNTIME}/setup/transpile.mjs`);
console.log(`transpile: ${RUNTIME} ${manifest.version} (abap2UI5 @ ${built.commit}, transpiler ${built.transpiler})`);

// The transpiled output runs on @abaplint/runtime, and the package pins the
// one its transpiler belongs to. output/init.mjs imports it from this
// project's node_modules - another copy there would be the one the bundle
// carries.
const wanted = manifest.dependencies["@abaplint/runtime"];
const found = require("@abaplint/runtime/package.json").version;
if (found !== wanted) fail(`@abaplint/runtime ${found} is installed, ${RUNTIME} ${manifest.version} pins ${wanted}`);

const libs = {};
for (const library of [
  {name: "open-abap-core", url: OPEN_ABAP_CORE_URL, recorded: "openAbapCore"},
  {name: "express-icf-shim", url: EXPRESS_ICF_SHIM_URL, recorded: "expressIcfShim"},
]) {
  const commit = built[library.recorded];
  if (!commit) fail(`${RUNTIME} ${manifest.version} does not record abap2ui5.${library.recorded}`);
  const dir = path.join(ROOT, "deps", `${library.name}-${commit}`);
  try {
    libs[library.name] = ensureCheckout({dir, commit, library, log: (line) => console.log(line)});
  } catch (e) {
    const why = e.cause?.stderr?.toString().trim() || e.cause?.message || e.message;
    fail(`${library.name} @ ${commit} could not be checked out into ${path.relative(ROOT, dir)} (${why})`);
  }
}

try {
  const config = transpileConfig({
    cwd: ROOT,
    abap: ABAP,
    output: OUTPUT,
    core: libs["open-abap-core"],
    shim: libs["express-icf-shim"],
    unitTests: false,
  });
  const configFile = path.join(ROOT, "abap_transpile.run.json");
  fs.writeFileSync(configFile, JSON.stringify(config, null, 2) + "\n");
  transpile({cwd: ROOT, config: path.relative(ROOT, configFile), log: (line) => console.log(line)});
} catch (e) {
  fail(e.message);
}
