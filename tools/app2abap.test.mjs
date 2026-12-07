// Tests for the generator of src/01 (tools/app2abap.mjs, tools/abap-text.mjs,
// tools/print.mjs, tools/vendor.mjs).
//
// Nothing here runs on an ABAP system. What can be proven without one:
//
//   - the text an ABAP class hands back is the text that went in - the
//     generated literals are read back (abapMethodResult) and compared, for
//     hostile texts and for EVERY committed class
//   - the answer to a control list: which modules, each once, in a script
//     that parses, evaluates nothing from a string and defines Origin
//   - src/01, LibUrls.js and the licence file are what the generator writes
//     from the sources (the same drift check CI runs with git diff)
//   - a class name that is too long or taken is refused
//
// Run: npm test
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import assert from "node:assert/strict";
import test from "node:test";
import { parse } from "acorn";
import {
  CHUNK,
  CLASS_PARTS,
  MAX_ABAP_LINE,
  PART_LINES,
  STATEMENT_OPERANDS,
  abapLiteralLines,
  abapMethodResult,
  abapTextClass,
  abapTextParts,
} from "./abap-text.mjs";
import {
  CC_CLASS,
  FACADE,
  MAX_CLASS_NAME,
  abapLookup,
  closure,
  controlModule,
  controlModules,
  controlScript,
  controlsHash,
  generate,
  libraryClasses,
  readBundle,
  serve,
} from "./app2abap.mjs";
import { asciiCss, externalCssUrls, hashOf, printJs } from "./print.mjs";
import { LICENSES, ROOT, dropFontFaces, inlineFonts, libUrlsSource, licenseText } from "./vendor.mjs";

const SRC01 = join(ROOT, "src", "01");
const abap = (name) => readFileSync(join(SRC01, `${name}.clas.abap`), "utf8");

// the real thing, read once: 45 libraries through terser take a few seconds
const bundle = readBundle();
const taken = readdirSync(join(ROOT, "src"))
  .filter((file) => file.endsWith(".clas.xml"))
  .map((file) => file.split(".")[0]);
const plan = libraryClasses(bundle.libs, taken);

// ---------------------------------------------------------------------------
// text -> ABAP literals -> text
// ---------------------------------------------------------------------------

// A class of one text, read back.
function roundTrip(text) {
  const classes = abapTextParts(text);
  const sources = classes.map((bodies, i) => abapTextClass(`zcl_t_${i}`, bodies, ["a test"]));
  for (const source of sources) {
    for (const line of source.split("\n")) assert.ok(line.length <= MAX_ABAP_LINE, `line of ${line.length}`);
    assertStatementSize(source);
  }
  return sources.map((source) => abapMethodResult(source, "get")).join("");
}

// No statement joins more operands than the 7.02 scanner takes.
function assertStatementSize(source) {
  for (const statement of source.split(/\.\n/)) {
    if (!/^\s*result = /.test(statement)) continue;
    const operands = statement.split("\n").filter((line) => line.trim()).reduce((sum, line) => sum + (line.match(/ && \|/g)?.length ?? 0) + 1, 0);
    assert.ok(operands <= STATEMENT_OPERANDS, `a statement of ${operands} operands`);
  }
}

test("a text comes back from its ABAP literals unchanged", () => {
  const texts = [
    "",
    "plain",
    "a backtick ` two `` and three ```",
    "`",
    "quotes ' \" pipes | braces { } a backslash \\ and \\n written out",
    "line one\nline two\n",
    "\n\nleading and trailing breaks\n\n",
    "a tab\there, a carriage return\r\n and trailing blanks   \n   ",
    "ends in a period.\nresult = result && `x`.\n",
    "*\n* looks like an ABAP comment\n\" and so does this\n",
    // a doubled backtick may not be split across two literals
    "x".repeat(CHUNK - 1) + "`" + "y".repeat(CHUNK),
    "`".repeat(3 * CHUNK + 1),
    "\t".repeat(95) + "\n".repeat(50),
  ];
  for (const text of texts) assert.equal(roundTrip(text), text);
});

test("a long text is cut into statements, part methods and classes - and comes back", () => {
  // lines of every length around the literal size, more than one class holds
  let text = "";
  for (let i = 0; text.length < (CLASS_PARTS * PART_LINES + 300) * CHUNK; i += 1) {
    text += `${String(i).padEnd((i * 37) % (2 * CHUNK + 3), "`ab |{}\\")}\n`;
  }
  const classes = abapTextParts(text);
  assert.ok(classes.length > 1, "the text has to need a second class");
  for (const bodies of classes) assert.ok(bodies.length <= CLASS_PARTS);
  assert.equal(roundTrip(text), text);
});

test("a character an ABAP literal cannot carry is refused", () => {
  for (const text of ["café", "a\u0000b", "bell\u0007", " ", "emoji \u{1F600}"]) {
    assert.throws(() => abapLiteralLines(text), /cannot be written into an ABAP literal/);
  }
});

// ---------------------------------------------------------------------------
// the print
// ---------------------------------------------------------------------------

test("a printed script is 7-bit ASCII, without comments, and the same program", () => {
  const source = [
    "/*! a licence banner */",
    "// a comment",
    "const text = `café \u{1F600}`, re = /[ä-ü]/u, tab = '\t';",
    "window.x = { text, re, tab, über: 1 };",
  ].join("\n");
  const code = printJs(source, "test.js");

  // eslint-disable-next-line no-control-regex
  assert.match(code, /^[\x20-\x7e]*$/);
  assert.ok(!code.includes("licence") && !code.includes("a comment"));
  const run = (program) => {
    const window = {};
    // eslint-disable-next-line no-new-func
    new Function("window", program)(window);
    return window.x;
  };
  const { re, ...rest } = run(code);
  const { re: original, ...expected } = run(source);
  assert.deepEqual(rest, expected);
  assert.equal(rest.text, "caf\u00e9 \u{1F600}");
  // the same expression, written with escapes
  for (const ch of ["\u00e4", "\u00f6", "\u00fc", "a", "\u00ff"]) assert.equal(re.test(ch), original.test(ch));
});

test("a script that does not parse is refused with its name", () => {
  assert.throws(() => printJs("const = ;", "broken.js"), /broken\.js: does not parse/);
});

test("non-ASCII in a stylesheet becomes a CSS escape", () => {
  assert.equal(asciiCss('a::before{content:"⎯⎯"}'), 'a::before{content:"\\23AF \\23AF "}');
  assert.equal(asciiCss(".x{content:'\u{1F600}a'}"), ".x{content:'\\1F600 a'}");
  assert.equal(asciiCss(".plain{color:red}"), ".plain{color:red}");
});

test("a stylesheet that would request something is found out", () => {
  assert.deepEqual(externalCssUrls('a{background:url(data:image/png;base64,AAAA)}b{fill:url("#g")}'), []);
  assert.deepEqual(externalCssUrls("@font-face{src:url(../webfonts/fa.woff2)}"), ["../webfonts/fa.woff2"]);
  assert.deepEqual(externalCssUrls('a{background:url( "https://cdn.example/x.png" )}'), ["https://cdn.example/x.png"]);
  assert.equal(externalCssUrls('@import "other.css";').length, 1);
});

test("the web font of another host is dropped by name, the rest of the stylesheet stays", () => {
  const css =
    '@font-face{font-family:Inter;src:url(https://fonts.example/a.ttf)}' +
    '@font-face{font-family:"Inter";font-weight:700;src:url(https://fonts.example/b.ttf)}' +
    "@font-face{font-family:icons;src:url(data:font/woff;base64,AAAA)}.a{font-family:Inter,Arial}";
  const out = dropFontFaces(css, ["Inter"]);
  assert.equal(out, "@font-face{font-family:icons;src:url(data:font/woff;base64,AAAA)}.a{font-family:Inter,Arial}");
  assert.deepEqual(externalCssUrls(out), []);
  assert.throws(() => dropFontFaces(css, ["Roboto"], "x.css"), /x\.css: no @font-face rule of Roboto/);
});

test("the woff2 a stylesheet names beside itself goes into it, its other sources go", () => {
  const dir = mkdtempSync(join(tmpdir(), "inline-fonts-"));
  try {
    mkdirSync(join(dir, "fonts"));
    writeFileSync(join(dir, "fonts", "A.woff2"), Buffer.from([1, 2, 3]));
    const css =
      '@font-face{font-family:A;src:url(fonts/A.woff2) format("woff2"),url(fonts/A.woff) format("woff"),url(fonts/A.ttf) format("truetype")}' +
      "@font-face{font-family:B;src:local(B)}.x{font-family:A}";
    const out = inlineFonts(css, dir);
    assert.equal(
      out,
      '@font-face{font-family:A;src:url("data:font/woff2;base64,AQID") format("woff2")}@font-face{font-family:B;src:local(B)}.x{font-family:A}',
    );
    assert.deepEqual(externalCssUrls(out), []);
    assert.throws(() => inlineFonts("@font-face{font-family:C;src:url(fonts/C.woff)}", dir, "c.css"), /c\.css: an @font-face without a relative woff2/);
    assert.throws(() => inlineFonts(".x{color:red}", dir, "d.css"), /d\.css: inlineFonts, but no @font-face/);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

test("no shipped stylesheet requests anything, and every library is ASCII", () => {
  for (const lib of bundle.libs) {
    // eslint-disable-next-line no-control-regex
    assert.match(lib.text, /^[\x20-\x7e\n\t\r]*$/, `${lib.name} is not 7-bit ASCII`);
    assert.match(lib.name, /^lib\/[A-Za-z0-9_.]+\.(js|css)$/);
    assert.equal(lib.name.endsWith(".css"), lib.kind === "css", `${lib.name}: the ending is the Content-Type`);
    if (lib.kind === "css") assert.deepEqual(externalCssUrls(lib.text), [], lib.name);
    assert.ok(!lib.text.includes("sourceMappingURL"), lib.name);
  }
});

// ---------------------------------------------------------------------------
// the control modules
// ---------------------------------------------------------------------------

const ROOT_NAME = "z2ui5_cci";
const define = (dependencies, body = "") =>
  `sap.ui.define(${JSON.stringify(dependencies)}, () => { "use strict"; ${body} return {}; });`;

const SYNTHETIC = controlModules(
  {
    A: define(["sap/ui/core/Control", "z2ui5_cci/cc/B", "z2ui5_cci/cc/C"]),
    B: define(["z2ui5_cci/cc/C", "z2ui5_cci/cc/D"]),
    C: define([]),
    // a cycle, and a dependency that is only required later
    D: define(["z2ui5_cci/cc/B"], 'sap.ui.require(["z2ui5_cci/cc/E"], () => {});'),
    E: define([], 'sap.ui.require("z2ui5_cci/cc/Origin");'),
    F: define(["z2ui5_cci/cc/C"]),
  },
  ROOT_NAME,
);

test("the dependencies are read from sap.ui.define and from a later require", () => {
  const dependencies = Object.fromEntries(SYNTHETIC.map((module) => [module.name, module.dependencies]));
  assert.deepEqual(dependencies, { A: ["B", "C"], B: ["C", "D"], C: [], D: ["B", "E"], E: [], F: ["C"] });
});

test("a control list is answered with the closure of its dependencies, each module once", () => {
  assert.deepEqual(closure("A", SYNTHETIC), ["A", "B", "C", "D", "E"]);
  assert.deepEqual(closure("F,A", SYNTHETIC), ["F", "A", "C", "B", "D", "E"]);
  assert.deepEqual(closure("C", SYNTHETIC), ["C"]);
  assert.deepEqual(closure("C,C,F,C", SYNTHETIC), ["C", "F"]);
  // unknown names are skipped; names are case-sensitive and not trimmed
  assert.deepEqual(closure("Nope,C,a, F,", SYNTHETIC), ["C"]);
  assert.deepEqual(closure("", SYNTHETIC), []);
  assert.deepEqual(closure("Origin", SYNTHETIC), []);
  assert.deepEqual(closure("lib/chart.umd.js", SYNTHETIC), []);
});

test("the closure of the real controls", () => {
  assert.deepEqual(closure("ChartJs", bundle.modules), ["ChartJs", "Util", "LibUrls", "ChartTypes", "GeoCountries"]);
  assert.deepEqual(closure("ChartJs,Gauge", bundle.modules), ["ChartJs", "Gauge", "Util", "LibUrls", "ChartTypes", "GeoCountries"]);
  assert.deepEqual(closure("FillLevel", bundle.modules), ["FillLevel", "Util", "FillLevelMath", "Bands", "StateColors", "LibUrls"]);
  assert.deepEqual(closure("BarcodeScanner", bundle.modules), ["BarcodeScanner", "Util", "LibUrls", "BarcodeCollector"]);
  assert.deepEqual(closure("FloorPlanMath", bundle.modules), ["FloorPlanMath"]);
  // every module file is a module, and every dependency is one of them
  const files = readdirSync(join(ROOT, "app", "webapp", "cc")).map((file) => file.replace(/\.js$/, "")).sort();
  assert.deepEqual(bundle.modules.map((module) => module.name), files);
});

// Runs a served script the way a browser would and returns what it handed to
// sap.ui.require.preload. The entries keep the script's scope, so they see
// the same `sap` - which is where defined( ) listens.
const scope = new WeakMap();
function runScript(script, src) {
  const calls = [];
  const sap = { ui: { require: { preload: (entries) => calls.push(entries) } } };
  const document = { currentScript: src === null ? null : { src } };
  // eslint-disable-next-line no-new-func
  new Function("sap", "document", script)(sap, document);
  assert.equal(calls.length, 1, "exactly one preload call");
  scope.set(calls[0], sap);
  return calls[0];
}

// What a preload entry defines: the dependency array and the module factory.
function defined(entries, id) {
  let call;
  scope.get(entries).ui.define = (dependencies, factory) => (call = { dependencies, factory });
  entries[id]();
  return call;
}

test("the script of a control list: function-valued entries, Origin, nothing from a string", () => {
  const script = controlScript("ChartJs,Gauge", bundle.modules, bundle.root);

  assert.ok(
    script.startsWith(
      '(function(){var s=document.currentScript;var u=s&&s.src||"";sap.ui.require.preload({' +
        '"z2ui5_cci/cc/Origin.js":function(){sap.ui.define([],function(){return{url:u}})},' +
        '"z2ui5_cci/cc/ChartJs.js":function(){sap.ui.define([',
    ),
    script.slice(0, 300),
  );
  assert.ok(script.endsWith("}});})();"), script.slice(-40));
  parse(script, { ecmaVersion: "latest", sourceType: "script" });
  // eslint-disable-next-line no-control-regex
  assert.match(script, /^[\x20-\x7e\n\t\r]*$/);

  const src = "https://host.example/sap/bc/z2ui5?sap-client=100&z2ui5-bundle=cci&z2ui5-name=ChartJs%2CGauge";
  const entries = runScript(script, src);
  assert.deepEqual(Object.keys(entries), [
    "z2ui5_cci/cc/Origin.js",
    "z2ui5_cci/cc/ChartJs.js",
    "z2ui5_cci/cc/Gauge.js",
    "z2ui5_cci/cc/Util.js",
    "z2ui5_cci/cc/LibUrls.js",
    "z2ui5_cci/cc/ChartTypes.js",
    "z2ui5_cci/cc/GeoCountries.js",
  ]);
  for (const [id, entry] of Object.entries(entries)) assert.equal(typeof entry, "function", id);

  // Origin is the address the script was loaded from
  const origin = defined(entries, "z2ui5_cci/cc/Origin.js");
  assert.deepEqual(origin.dependencies, []);
  assert.deepEqual(origin.factory(), { url: src });

  // and every other entry is the module's own sap.ui.define call
  assert.deepEqual(defined(entries, "z2ui5_cci/cc/ChartJs.js").dependencies, [
    "sap/ui/core/Control",
    "z2ui5_cci/cc/Util",
    "z2ui5_cci/cc/LibUrls",
    "z2ui5_cci/cc/ChartTypes",
  ]);
  const libUrls = defined(entries, "z2ui5_cci/cc/LibUrls.js").factory();
  assert.equal(libUrls.chartJs, "lib/chart.umd.js");
});

test("a script that was not loaded by a script tag has an empty origin", () => {
  const entries = runScript(controlScript("Util", bundle.modules, bundle.root), null);
  assert.deepEqual(defined(entries, "z2ui5_cci/cc/Origin.js").factory(), { url: "" });
});

test("every control module is in a script that parses, alone and all together", () => {
  const all = bundle.modules.map((module) => module.name).join(",");
  const entries = runScript(controlScript(all, bundle.modules, bundle.root), "x");
  assert.equal(Object.keys(entries).length, bundle.modules.length + 1);
  for (const module of bundle.modules) {
    parse(controlScript(module.name, bundle.modules, bundle.root), { ecmaVersion: "latest", sourceType: "script" });
    assert.ok(Array.isArray(defined(entries, `z2ui5_cci/cc/${module.name}.js`).dependencies), module.name);
  }
});

test("a module that is not one sap.ui.define call, or is badly named, is refused", () => {
  assert.throws(() => controlModule("Two", `${define([])}\n${define([])}`, ROOT_NAME), /exactly one sap\.ui\.define/);
  assert.throws(() => controlModule("Plain", "window.x = 1;", ROOT_NAME), /exactly one sap\.ui\.define/);
  assert.throws(() => controlModule("my-control", define([]), ROOT_NAME), /letters and digits/);
  assert.throws(() => controlModule("Origin", define([]), ROOT_NAME), /defines itself/);
  assert.throws(
    () => controlModules({ A: define(["z2ui5_cci/cc/Missing"]) }, ROOT_NAME),
    /depends on z2ui5_cci\/cc\/Missing/,
  );
  // ABAP method names are not case-sensitive
  assert.throws(() => controlModules({ Chart: define([]), CHART: define([]) }, ROOT_NAME), /differ in case only/);
  assert.throws(() => controlModules({ ["A".repeat(28)]: define([]) }, ROOT_NAME), /more than 30 characters/);
});

// ---------------------------------------------------------------------------
// names and hashes
// ---------------------------------------------------------------------------

test("a name is answered with its text and its hash, an unknown one with nothing", () => {
  const chart = serve("lib/chart.umd.js", bundle);
  assert.equal(chart.hash, hashOf(chart.text));
  assert.match(chart.hash, /^[0-9a-f]{16}$/);
  assert.ok(chart.text.length > 100000);

  const controls = serve("ChartJs,Gauge", bundle);
  assert.equal(controls.text, controlScript("ChartJs,Gauge", bundle.modules, bundle.root));
  assert.equal(controls.hash, controlsHash(bundle.modules, bundle.root));
  assert.match(controls.hash, /^[0-9a-f]{16}$/);
  // ONE digest for every control list
  assert.equal(serve("Util", bundle).hash, controls.hash);
  assert.equal(serve("Nope,Util", bundle).hash, controls.hash);

  for (const unknown of ["", "Nope", "lib/nope.js", "lib/", "chart.umd.js", "LIB/CHART.UMD.JS", "chartjs", "Origin"]) {
    assert.deepEqual(serve(unknown, bundle), { hash: "", text: "" }, unknown);
  }
  // exactly one library file - a list is not a library
  assert.deepEqual(serve("lib/chart.umd.js,lib/purify.js", bundle), { hash: "", text: "" });
});

test("the controls hash changes with any module and with nothing else", () => {
  const before = controlsHash(SYNTHETIC, ROOT_NAME);
  assert.equal(controlsHash(SYNTHETIC.map((module) => ({ ...module })), ROOT_NAME), before);
  const changed = SYNTHETIC.map((module) => (module.name === "E" ? { ...module, text: `${module.text};` } : module));
  assert.notEqual(controlsHash(changed, ROOT_NAME), before);
});

test("LibUrls.js holds the name and the hash of every library, and no URL", () => {
  const libs = [
    { key: "chartJs", name: "lib/chart.umd.js", hash: "0123456789abcdef" },
    { key: "animateCss", name: "lib/animate.css", hash: "fedcba9876543210" },
  ];
  let module;
  const sap = { ui: { define: (dependencies, factory) => (module = factory()) } };
  // eslint-disable-next-line no-new-func
  new Function("sap", libUrlsSource(libs))(sap);
  assert.deepEqual(module, {
    chartJs: "lib/chart.umd.js",
    animateCss: "lib/animate.css",
    hashes: { "lib/chart.umd.js": "0123456789abcdef", "lib/animate.css": "fedcba9876543210" },
  });

  // the committed one: readBundle( ) has compared it with the libraries
  const committed = readFileSync(join(ROOT, "app", "webapp", "cc", "LibUrls.js"), "utf8");
  assert.equal(committed, libUrlsSource(bundle.libs), "LibUrls.js is stale - run npm run build");
  assert.ok(!/https?:\/\//.test(committed.replace(/^\s*\/\/.*$/gm, "")), "LibUrls.js names a URL");
  // a control finds a SunEditor language by its key
  assert.ok(bundle.libs.some((lib) => lib.key === "sunEditorLang_de"));
});

test("the licence texts are in the repository, one block per package", () => {
  assert.equal(readFileSync(LICENSES, "utf8"), licenseText(), "LICENSES-THIRD-PARTY.txt is stale - run npm run build");
  for (const name of new Set(bundle.libs.map((lib) => lib.package))) {
    const version = bundle.libs.find((lib) => lib.package === name).version;
    assert.ok(licenseText().includes(`\n${name} ${version}  -  `), name);
  }
});

// ---------------------------------------------------------------------------
// class names
// ---------------------------------------------------------------------------

const lib = (key, id, text = "x") => ({ key, id, text });

test("every library gets a class of its own, a large one several", () => {
  const big = "x".repeat(CLASS_PARTS * PART_LINES * CHUNK + 1);
  const classes = libraryClasses([lib("a", "one"), lib("b", "two", big)]);
  assert.deepEqual(classes.get("a").map((cls) => cls.name), ["z2ui5_cl_cci_lib_one"]);
  assert.deepEqual(classes.get("b").map((cls) => cls.name), ["z2ui5_cl_cci_lib_two", "z2ui5_cl_cci_lib_two_2"]);
});

test("a class name that is too long is refused", () => {
  assert.equal(MAX_CLASS_NAME, 25);
  libraryClasses([lib("a", "eightchr")]);
  assert.throws(() => libraryClasses([lib("a", "ninechars")]), /has 26 characters, at most 25/);
  // the second class of a split file needs two characters more
  const big = "x".repeat(CLASS_PARTS * PART_LINES * CHUNK + 1);
  libraryClasses([lib("a", "sixchr", big)]);
  assert.throws(() => libraryClasses([lib("a", "sevench", big)]), /z2ui5_cl_cci_lib_sevench_2 has 26 characters/);
});

test("a class name that is taken is refused", () => {
  assert.throws(() => libraryClasses([lib("a", "same"), lib("b", "same")]), /z2ui5_cl_cci_lib_same is taken by a/);
  // the second class of one file is the first of another
  const big = "x".repeat(CLASS_PARTS * PART_LINES * CHUNK + 1);
  assert.throws(() => libraryClasses([lib("a", "x", big), lib("b", "x_2")]), /z2ui5_cl_cci_lib_x_2 is taken by a/);
  // a class that exists outside src/01, whatever its case
  assert.throws(
    () => libraryClasses([lib("a", "old")], ["Z2UI5_CL_CCI_LIB_OLD"]),
    /z2ui5_cl_cci_lib_old is taken by an existing class/,
  );
  for (const id of [undefined, "", "Upper", "1abc", "a-b"]) {
    assert.throws(() => libraryClasses([lib("a", id)]), /needs an 'id'/);
  }
});

test("the real class names: within 25 characters, unique, none taken", () => {
  const names = [FACADE, CC_CLASS, ...[...plan.values()].flatMap((classes) => classes.map((cls) => cls.name))];
  assert.equal(new Set(names).size, names.length);
  for (const name of names) {
    assert.ok(name.length <= MAX_CLASS_NAME, name);
    assert.ok(!taken.includes(name), `${name} exists outside src/01`);
  }
});

test("a lookup of many entries is spread over methods abaplint accepts", () => {
  const entries = Array.from({ length: 45 }, (_, i) => ({ when: `n${i}`, value: `\`v${i}\`` }));
  const { definition, implementation } = abapLookup("find", entries);
  assert.deepEqual(definition.match(/CLASS-METHODS (\w+)/g), [
    "CLASS-METHODS find",
    "CLASS-METHODS find_01",
    "CLASS-METHODS find_02",
    "CLASS-METHODS find_03",
  ]);
  for (const method of implementation.split("  ENDMETHOD.")) {
    // statements end with a period at the end of a line
    assert.ok((method.match(/\.\n/g) ?? []).length <= 50);
  }
  for (const entry of entries) assert.ok(implementation.includes(`WHEN \`${entry.when}\`.\n        result = ${entry.value}.`));
});

// ---------------------------------------------------------------------------
// the committed classes
// ---------------------------------------------------------------------------

test("src/01 is what the generator writes", () => {
  const files = generate(bundle, taken);
  assert.deepEqual(readdirSync(SRC01).sort(), [...files.keys()].sort(), "src/01 is stale - run npm run build");
  for (const [name, content] of files) {
    assert.ok(readFileSync(join(SRC01, name), "utf8") === content, `src/01/${name} is stale - run npm run build`);
  }
  // no BSP, no ICF node
  assert.deepEqual(readdirSync(SRC01).filter((name) => /\.(wapa|sicf)\./.test(name)), []);
  assert.ok(!existsSync(join(ROOT, "app", "webapp", "lib")), "app/webapp/lib is not a source any more");
});

test("every library comes back from its ABAP class(es) as the text that went in", () => {
  for (const library of bundle.libs) {
    const text = plan
      .get(library.key)
      .map((cls) => abapMethodResult(abap(cls.name), "get"))
      .join("");
    // not assert.equal: a megabyte of diff helps nobody
    assert.ok(text === library.text, `${library.name}: the class hands back another text`);
    assert.equal(hashOf(text), library.hash);
  }
});

test("every control module comes back from its ABAP method", () => {
  const source = abap(CC_CLASS);
  for (const module of bundle.modules) {
    assert.ok(
      abapMethodResult(source, `cc_${module.name.toLowerCase()}`) === module.text,
      `${module.name}: the method hands back another text`,
    );
  }
});

// The entries of a generated lookup: WHEN `name`. result = <expression>.
function lookups(source, method) {
  const found = new Map();
  const pattern = new RegExp(`^  METHOD ${method}(?:_\\d\\d)?\\.\\n([\\s\\S]*?)^  ENDMETHOD\\.`, "gm");
  for (const body of source.matchAll(pattern)) {
    for (const entry of body[1].matchAll(/WHEN `([^`]*)`\.\n\s+result = ([\s\S]*?)\.\n/g)) {
      assert.ok(!found.has(entry[1]), `${method}: ${entry[1]} twice`);
      found.set(entry[1], entry[2]);
    }
  }
  return found;
}

test("the facade answers every name the way the reference does", () => {
  const facade = abap(FACADE);
  const modules = abap(CC_CLASS);

  // hash( ): a constant per library, one for all controls
  const hashes = lookups(facade, "library_hash");
  assert.deepEqual([...hashes.keys()], bundle.libs.map((library) => library.name));
  for (const library of bundle.libs) assert.equal(hashes.get(library.name), `\`${library.hash}\``);
  assert.match(facade, new RegExp(`c_controls_hash TYPE string VALUE \`${controlsHash(bundle.modules, bundle.root)}\`\\.`));

  // get( ): the classes of every library, joined in order
  const texts = lookups(facade, "library_text");
  for (const library of bundle.libs) {
    const classes = plan.get(library.key).map((cls) => `${cls.name}=>get( )`);
    assert.deepEqual(texts.get(library.name).split(/\s*&&\s*/), classes, library.name);
  }

  // the table of dependencies and the list of modules
  const dependencies = lookups(modules, "dependencies");
  for (const module of bundle.modules) {
    assert.equal(dependencies.get(module.name) ?? "``", `\`${module.dependencies.join(",")}\``, module.name);
  }
  const has = /METHOD has\.\n\n    CASE name\.\n      WHEN ([\s\S]*?)\.\n/.exec(modules)[1];
  assert.deepEqual(has.split(/\s+OR\s+/), bundle.modules.map((module) => `\`${module.name}\``));
  const methods = lookups(modules, "get");
  for (const module of bundle.modules) assert.equal(methods.get(module.name), `cc_${module.name.toLowerCase()}( )`);

  // control_script( ): the three pieces around the modules, as the reference
  // writes them
  const script = /METHOD control_script\.\n([\s\S]*?)ENDMETHOD/.exec(facade)[1];
  const literals = [...script.matchAll(/`((?:[^`]|``)*)`/g)].map((match) => match[1].replaceAll("``", "`"));
  const reference = controlScript("Util", bundle.modules, bundle.root);
  const util = bundle.modules.find((module) => module.name === "Util").text;
  const libUrls = bundle.modules.find((module) => module.name === "LibUrls").text;
  const [open, entryOpen, entryMid, entryClose, close] = literals;
  assert.equal(literals.length, 5);
  assert.equal(
    open + entryOpen + "Util" + entryMid + util + entryClose + entryOpen + "LibUrls" + entryMid + libUrls + entryClose + close,
    reference,
  );
});
