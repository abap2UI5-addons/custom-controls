// Generates src/01: everything the browser needs of this repository, as ABAP
// classes.
//
// There is no BSP, no ICF node and no CDN. The abap2UI5 core answers
//
//   GET <endpoint>?z2ui5-bundle=cci&z2ui5-name=<name>
//
// by calling z2ui5_cl_cci_bundle=>hash( name ) and =>get( name ) dynamically,
// and that class - generated here - knows two kinds of name:
//
//   a list of controls    `ChartJs,Gauge` - module names under
//                         app/webapp/cc, comma separated, case-sensitive.
//                         get( ) answers ONE script that preloads the named
//                         modules and everything of z2ui5_cci/cc they depend
//                         on, each once, as function-valued preload entries
//                         (nothing is evaluated from a string - a CSP without
//                         unsafe-eval runs it). Unknown names are skipped;
//                         with no known name hash( ) and get( ) are initial.
//                         hash( ) is ONE digest over all control modules.
//   a library file        `lib/chart.umd.js` - exactly one file of
//                         tools/libs.json. get( ) answers its text, hash( )
//                         the digest of exactly that text.
//
// The script of a control list also defines z2ui5_cci/cc/Origin, a module
// that exists nowhere else: the URL the script was loaded from, i.e. the
// core's endpoint with its query parameters. Util.js builds the URL of a
// library from it.
//
// What is written:
//
//   z2ui5_cl_cci_bundle        the facade: hash, get, the closure of the
//                              dependencies, the name of every library
//   z2ui5_cl_cci_bundle_cc     the control modules, one private method each,
//                              and the table of their dependencies
//   z2ui5_cl_cci_lib_<id>      one class per library file - and
//   z2ui5_cl_cci_lib_<id>_<n>  further ones for a file too large for one
//                              (tools/abap-text.mjs, CLASS_PARTS)
//
// Run: npm run app2abap (npm run build runs npm run vendor first) - and
// commit what it writes. CI regenerates and fails on a diff.
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
import { parse } from "acorn";
import {
  abapClassXml,
  abapHeader,
  abapMethodBody,
  abapTextClass,
  abapTextParts,
  assertLineLength,
} from "./abap-text.mjs";
import { hashOf, printJs } from "./print.mjs";
import {
  FONT_AWESOME_ICONS,
  LIB_PREFIX,
  LIB_URLS,
  ROOT,
  fontAwesomeIconsSource,
  libUrlsSource,
  loadConfig,
  vendorLibraries,
} from "./vendor.mjs";

const CC_DIR = join(ROOT, "app", "webapp", "cc");
const SRC = join(ROOT, "src");
const TARGET = join(SRC, "01");

export const FACADE = "z2ui5_cl_cci_bundle";
export const CC_CLASS = "z2ui5_cl_cci_bundle_cc";
export const LIB_CLASS_PREFIX = "z2ui5_cl_cci_lib_";

// A class name has at most 25 characters: 30, minus the 5 a 10-character
// namespace adds to `z2ui5` (AGENTS.md, "Namespace rename").
export const MAX_CLASS_NAME = 25;
const MAX_METHOD_NAME = 30;

// The module that exists only in the answer to a control list.
export const ORIGIN = "Origin";

// The script a control list is answered with, around its modules. The address
// is read while the script runs - document.currentScript is null afterwards.
const moduleId = (root, name) => `${root}/cc/${name}`;
export const scriptOpen = (root) =>
  `(function(){var s=document.currentScript;var u=s&&s.src||"";sap.ui.require.preload({` +
  `"${moduleId(root, ORIGIN)}.js":function(){sap.ui.define([],function(){return{url:u}})}`;
export const entryOpen = (root, name) => `,"${moduleId(root, name)}.js":function(){`;
export const ENTRY_CLOSE = "}";
export const SCRIPT_CLOSE = "});})();";

// ---------------------------------------------------------------------------
// the control modules
// ---------------------------------------------------------------------------

// Every string literal of a program.
function stringLiterals(node, out = []) {
  if (!node || typeof node !== "object") return out;
  if (Array.isArray(node)) {
    for (const child of node) stringLiterals(child, out);
    return out;
  }
  if (node.type === "Literal" && typeof node.value === "string") out.push(node.value);
  if (node.type === "TemplateElement") out.push(node.value.cooked ?? "");
  for (const key of Object.keys(node)) {
    if (key !== "type" && key !== "start" && key !== "end") stringLiterals(node[key], out);
  }
  return out;
}

/**
 * One module of app/webapp/cc as it is generated: its print and the modules
 * of this library it depends on.
 *
 * The dependencies are every string in the source that names a module of
 * this library - the sap.ui.define array, and a sap.ui.require a module may
 * call later. A module that is asked for later still has to be in the answer.
 *
 * @param {string} name the file name without .js
 * @param {string} source
 * @param {string} root the resource root, `z2ui5_cci`
 * @returns {{ name: string, text: string, dependencies: string[] }}
 */
export function controlModule(name, source, root) {
  if (!/^[A-Za-z][A-Za-z0-9]*$/.test(name)) {
    throw new Error(`cc/${name}.js: a module name is letters and digits - it travels in a comma-separated list`);
  }
  if (name === ORIGIN) throw new Error(`cc/${name}.js: ${ORIGIN} is the module the served script defines itself`);

  const ast = parse(source, { ecmaVersion: "latest", sourceType: "script" });
  const statements = ast.body.filter((node) => !node.directive);
  const call = statements.length === 1 && statements[0].type === "ExpressionStatement" && statements[0].expression;
  const callee = call && call.type === "CallExpression" ? source.slice(call.callee.start, call.callee.end) : "";
  if (callee !== "sap.ui.define" || call.arguments[0]?.type !== "ArrayExpression") {
    throw new Error(`cc/${name}.js: a module is exactly one sap.ui.define([...], ...) call`);
  }

  const prefix = `${root}/cc/`;
  const dependencies = [];
  for (const literal of stringLiterals(ast)) {
    if (!literal.startsWith(prefix)) continue;
    const dependency = literal.slice(prefix.length);
    if (dependency === ORIGIN || dependency === name || dependencies.includes(dependency)) continue;
    dependencies.push(dependency);
  }

  const text = printJs(source, `cc/${name}.js`);
  // the print becomes the body of a function
  parse(`(function(){${text}})`, { ecmaVersion: "latest", sourceType: "script" });
  return { name, text, dependencies };
}

/**
 * Every module under app/webapp/cc, sorted by name.
 *
 * @param {Record<string, string>} [sources] name -> source; default: the files
 * @param {string} [root]
 * @returns {{ name: string, text: string, dependencies: string[] }[]}
 */
export function controlModules(sources, root = loadConfig().resourceRoot) {
  const files =
    sources ??
    Object.fromEntries(
      readdirSync(CC_DIR)
        .filter((file) => file.endsWith(".js"))
        .map((file) => [file.slice(0, -3), readFileSync(join(CC_DIR, file), "utf8")]),
    );
  const modules = Object.keys(files)
    .sort()
    .map((name) => controlModule(name, files[name], root));

  const names = new Set(modules.map((module) => module.name));
  const methods = new Map();
  for (const module of modules) {
    for (const dependency of module.dependencies) {
      if (!names.has(dependency)) {
        throw new Error(`cc/${module.name}.js: depends on ${root}/cc/${dependency}, which is not a module of cc/`);
      }
    }
    // ABAP is not case-sensitive: two modules whose names differ in case only
    // would be the same method
    const method = methodOf(module.name);
    if (methods.has(method)) {
      throw new Error(`cc/${module.name}.js and cc/${methods.get(method)}.js differ in case only`);
    }
    if (method.length > MAX_METHOD_NAME) {
      throw new Error(`cc/${module.name}.js: the method name ${method} has more than ${MAX_METHOD_NAME} characters`);
    }
    methods.set(method, module.name);
  }
  return modules;
}

const methodOf = (name) => `cc_${name.toLowerCase()}`;

// ONE digest over all control modules: the answer to any control list changes
// when any module changes. That costs a revalidation, never a wrong script.
export function controlsHash(modules, root) {
  return hashOf(
    [scriptOpen(root), ...modules.flatMap((module) => [entryOpen(root, module.name), module.text]), SCRIPT_CLOSE].join(
      "\n",
    ),
  );
}

/**
 * The modules a control list is answered with - the named ones and the
 * transitive closure of their dependencies, each once, in the order they are
 * met. The reference for z2ui5_cl_cci_bundle=>controls( ).
 *
 * @param {string} name `ChartJs,Gauge`
 * @param {{ name: string, dependencies: string[] }[]} modules
 * @returns {string[]}
 */
export function closure(name, modules) {
  const known = new Map(modules.map((module) => [module.name, module]));
  const todo = name.split(",");
  const result = [];
  for (let i = 0; i < todo.length; i += 1) {
    const module = known.get(todo[i]);
    if (!module || result.includes(module.name)) continue;
    result.push(module.name);
    todo.push(...module.dependencies);
  }
  return result;
}

// The script a control list is answered with, "" when it names no module.
export function controlScript(name, modules, root) {
  const names = closure(name, modules);
  if (!names.length) return "";
  const text = new Map(modules.map((module) => [module.name, module.text]));
  return (
    scriptOpen(root) +
    names.map((module) => entryOpen(root, module) + text.get(module) + ENTRY_CLOSE).join("") +
    SCRIPT_CLOSE
  );
}

/**
 * What the generated facade answers - the reference the tests compare the
 * generated ABAP with.
 *
 * @param {string} name
 * @param {{ modules: object[], libs: object[], root: string }} bundle
 * @returns {{ hash: string, text: string }} both "" for an unknown name
 */
export function serve(name, { modules, libs, root }) {
  const lib = libs.find((candidate) => candidate.name === name);
  if (lib) return { hash: lib.hash, text: lib.text };
  const text = controlScript(name, modules, root);
  return text ? { hash: controlsHash(modules, root), text } : { hash: "", text: "" };
}

// ---------------------------------------------------------------------------
// the classes
// ---------------------------------------------------------------------------

/**
 * The classes every library is generated into.
 *
 * A name is `z2ui5_cl_cci_lib_<id>` for the first class of a file and
 * `..._<id>_<n>` for the n-th. It is refused when it is longer than
 * MAX_CLASS_NAME, when two libraries would share it, and when a class of
 * that name exists already.
 *
 * @param {{ key: string, id: string, text: string }[]} libs
 * @param {Iterable<string>} [taken] class names in use, lower case
 * @returns {Map<string, { name: string, bodies: string[] }[]>} key -> classes
 */
export function libraryClasses(libs, taken = []) {
  const owner = new Map([...taken].map((name) => [name.toLowerCase(), "an existing class"]));
  const plan = new Map();
  for (const lib of libs) {
    if (!/^[a-z][a-z0-9_]*$/.test(lib.id ?? "")) {
      throw new Error(`${lib.key}: tools/libs.json needs an 'id' of lower-case letters, digits and '_' - it names the ABAP class`);
    }
    const classes = abapTextParts(lib.text).map((bodies, i) => ({
      name: `${LIB_CLASS_PREFIX}${lib.id}${i ? `_${i + 1}` : ""}`,
      bodies,
    }));
    for (const { name } of classes) {
      if (name.length > MAX_CLASS_NAME) {
        throw new Error(
          `${lib.key}: the class name ${name} has ${name.length} characters, at most ${MAX_CLASS_NAME} - shorten the 'id' in tools/libs.json`,
        );
      }
      if (owner.has(name)) {
        throw new Error(`${lib.key}: the class name ${name} is taken by ${owner.get(name)} - change the 'id' in tools/libs.json`);
      }
      owner.set(name, lib.key);
    }
    plan.set(lib.key, classes);
  }
  return plan;
}

const literal = (text) => `\`${text.replaceAll("`", "``")}\``;

// abaplint's method_length allows 50 statements, and a WHEN with its
// assignment is two: a lookup of more entries than this is spread over
// numbered methods the named one asks in turn.
const LOOKUP_ENTRIES = 20;

/**
 * A static method `name TYPE string -> result TYPE string` that answers by a
 * CASE over literals; initial for a name that is not among them.
 *
 * @param {string} method
 * @param {{ when: string, value: string }[]} entries `value` is an ABAP expression
 * @returns {{ definition: string, implementation: string }}
 */
export function abapLookup(method, entries) {
  const definition = (name) => `    CLASS-METHODS ${name}
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.
`;
  const lookup = (name, chunk) => `  METHOD ${name}.

    CASE name.
${chunk.map((entry) => `      WHEN ${literal(entry.when)}.\n        result = ${entry.value}.`).join("\n")}
      WHEN OTHERS.
        result = \`\`.
    ENDCASE.

  ENDMETHOD.
`;
  if (entries.length <= LOOKUP_ENTRIES) {
    return { definition: definition(method), implementation: lookup(method, entries) };
  }

  const chunks = [];
  for (let i = 0; i < entries.length; i += LOOKUP_ENTRIES) chunks.push(entries.slice(i, i + LOOKUP_ENTRIES));
  const names = chunks.map((_, i) => `${method}_${String(i + 1).padStart(2, "0")}`);
  const chain = `  METHOD ${method}.

    result = ${names[0]}( name ).
${names
  .slice(1)
  .map((name) => `    IF result IS INITIAL.\n      result = ${name}( name ).\n    ENDIF.`)
  .join("\n")}

  ENDMETHOD.
`;
  return {
    definition: [method, ...names].map(definition).join("\n"),
    implementation: [chain, ...chunks.map((chunk, i) => lookup(names[i], chunk))].join("\n"),
  };
}

function facadeClass({ modules, libs, root }, plan) {
  const joined = (lib) =>
    plan
      .get(lib.key)
      .map((cls) => `${cls.name}=>get( )`)
      .join(" &&\n                 ");
  const hashes = abapLookup(
    "library_hash",
    libs.map((lib) => ({ when: lib.name, value: literal(lib.hash) })),
  );
  const texts = abapLookup(
    "library_text",
    libs.map((lib) => ({ when: lib.name, value: joined(lib) })),
  );

  return assertLineLength(
    FACADE,
    `${abapHeader([
      "What the abap2UI5 core serves of this repository: it answers",
      "GET <endpoint>?z2ui5-bundle=cci&z2ui5-name=<name> by calling hash( )",
      "and get( ) of this class dynamically.",
      `${modules.length} control modules (app/webapp/cc), ${libs.length} library files (tools/libs.json).`,
    ])}
CLASS ${FACADE} DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! The version of what get( name ) answers - constants only, the text
    "! is not built.
    "!
    "! @parameter name   | a comma-separated list of control modules
    "!                     (ChartJs,Gauge) or one library file (lib/x.js)
    "! @parameter result | lower-case hex; initial when the name is unknown
    CLASS-METHODS hash
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The text served under a name: for a list of control modules ONE
    "! script that preloads them and the modules of this library they depend
    "! on, for a library file its text.
    "!
    "! @parameter name   | as for hash( )
    "! @parameter result | initial when the name is unknown
    CLASS-METHODS get
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CONSTANTS c_controls_hash TYPE string VALUE ${literal(controlsHash(modules, root))}.

    CLASS-METHODS controls
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS control_script
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

${hashes.definition}
${texts.definition}
ENDCLASS.


CLASS ${FACADE} IMPLEMENTATION.

  METHOD hash.

    result = library_hash( name ).
    IF result IS INITIAL AND controls( name ) IS NOT INITIAL.
      result = c_controls_hash.
    ENDIF.

  ENDMETHOD.

  METHOD get.

    result = library_text( name ).
    IF result IS INITIAL.
      result = control_script( name ).
    ENDIF.

  ENDMETHOD.

  METHOD controls.

    " the named modules and the closure of their dependencies, each once;
    " a row appended behind the current one is read by a later pass
    SPLIT name AT \`,\` INTO TABLE DATA(todo).
    LOOP AT todo INTO DATA(module).
      IF ${CC_CLASS}=>has( module ) = abap_false OR line_exists( result[ table_line = module ] ).
        CONTINUE.
      ENDIF.
      INSERT module INTO TABLE result.
      SPLIT ${CC_CLASS}=>dependencies( module ) AT \`,\` INTO TABLE DATA(dependencies).
      INSERT LINES OF dependencies INTO TABLE todo.
    ENDLOOP.

  ENDMETHOD.

  METHOD control_script.

    DATA(modules) = controls( name ).
    IF modules IS INITIAL.
      RETURN.
    ENDIF.

    result = ${abapOperands(scriptOpen(root))}.
    LOOP AT modules INTO DATA(module).
      result = result && ${literal(`,"${root}/cc/`)} && module && ${literal(`.js":function(){`)} &&
               ${CC_CLASS}=>get( module ) && ${literal(ENTRY_CLOSE)}.
    ENDLOOP.
    result = result && ${literal(SCRIPT_CLOSE)}.

  ENDMETHOD.

${hashes.implementation}
${texts.implementation}
ENDCLASS.
`,
  );
}

// a short text as backtick literals joined over several lines
function abapOperands(text) {
  const chunks = text.match(/.{1,200}/gs);
  return chunks.map(literal).join(" &&\n             ");
}

function ccClass({ modules, root }) {
  const bodies = modules.map((module) => {
    const body = abapMethodBody(module.text);
    if (body === null) {
      throw new Error(`cc/${module.name}.js: the module is too large for one ABAP method - split the module`);
    }
    return body;
  });
  const names = modules.map((module) => literal(module.name));
  const dependencies = abapLookup(
    "dependencies",
    modules
      .filter((module) => module.dependencies.length)
      .map((module) => ({ when: module.name, value: literal(module.dependencies.join(",")) })),
  );
  const texts = abapLookup(
    "get",
    modules.map((module) => ({ when: module.name, value: `${methodOf(module.name)}( )` })),
  );
  // the first method of each lookup is public and documented below
  const rest = (lookup) => lookup.definition.split("\n\n").slice(1).join("\n\n");

  return assertLineLength(
    CC_CLASS,
    `${abapHeader([
      "The control modules of app/webapp/cc - a terser print of each, without",
      "comments and layout - and the modules of this library each depends",
      `on. ${FACADE} puts the answer to a request together.`,
      `${modules.length} modules, resource root ${root}.`,
    ])}
CLASS ${CC_CLASS} DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! @parameter name   | a module of app/webapp/cc, without .js
    "! @parameter result | abap_true when there is such a module
    CLASS-METHODS has
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! @parameter name   | a module of app/webapp/cc, without .js
    "! @parameter result | the modules of this library it depends on, comma
    "!                     separated
    CLASS-METHODS dependencies
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! @parameter name   | a module of app/webapp/cc, without .js
    "! @parameter result | its sap.ui.define call; initial for an unknown name
    CLASS-METHODS get
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

${[rest(dependencies), rest(texts)].filter(Boolean).join("\n")}
${modules
  .map(
    (module) => `    CLASS-METHODS ${methodOf(module.name)}
      RETURNING
        VALUE(result) TYPE string.
`,
  )
  .join("\n")}
ENDCLASS.


CLASS ${CC_CLASS} IMPLEMENTATION.

  METHOD has.

    CASE name.
      WHEN ${names.join("\n        OR ")}.
        result = abap_true.
      WHEN OTHERS.
        result = abap_false.
    ENDCASE.

  ENDMETHOD.

${dependencies.implementation}
${texts.implementation}
${modules
  .map(
    (module, i) => `  METHOD ${methodOf(module.name)}.

${bodies[i]}

  ENDMETHOD.
`,
  )
  .join("\n")}
ENDCLASS.
`,
  );
}

// A sentence of a class header, broken at blanks: a file of ten classes names
// ten classes, and a line of ABAP has 255 characters.
const HEADER_WIDTH = 100;
export function headerLines(text, width = HEADER_WIDTH) {
  const lines = [];
  let line = "";
  for (const word of text.split(" ")) {
    if (line && line.length + 1 + word.length > width) {
      lines.push(line);
      line = word;
    } else {
      line = line ? `${line} ${word}` : word;
    }
  }
  if (line) lines.push(line);
  return lines;
}

// The licence texts as lines of a class header: 7-bit ASCII (the copyright
// sign as "(c)", anything else as \uXXXX) and broken at blanks where a line of
// the text is longer than a header line may be.
export function licenceHeader(lines = []) {
  return lines.flatMap((line) => {
    const ascii = line
      .replace(/\u00a9/g, "(c)")
      .replace(/\t/g, "  ")
      .replace(/[^\x20-\x7e]/gu, (ch) => `\\u${ch.codePointAt(0).toString(16).padStart(4, "0")}`)
      .trimEnd();
    if (ascii.length <= HEADER_WIDTH) return [ascii];
    const indent = /^ */.exec(ascii)[0];
    return headerLines(ascii.trim(), HEADER_WIDTH - indent.length).map((part) => indent + part);
  });
}

const PACKAGE_XML = `﻿<?xml version="1.0" encoding="utf-8"?>
<abapGit version="v1.0.0" serializer="LCL_OBJECT_DEVC" serializer_version="v1.0.0">
 <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">
  <asx:values>
   <DEVC>
    <CTEXT>abap2UI5 custom controls - frontend (generated)</CTEXT>
   </DEVC>
  </asx:values>
 </asx:abap>
</abapGit>
`;

/**
 * Every file of src/01.
 *
 * @param {{ modules: object[], libs: object[], root: string }} bundle
 * @param {Iterable<string>} [taken] class names in use outside src/01
 * @returns {Map<string, string>} file name -> content
 */
export function generate(bundle, taken = []) {
  const files = new Map([["package.devc.xml", PACKAGE_XML]]);
  const add = (name, abap, description) => {
    files.set(`${name}.clas.abap`, abap);
    files.set(`${name}.clas.xml`, abapClassXml(name, description));
  };

  const plan = libraryClasses(bundle.libs, [...taken, FACADE, CC_CLASS]);
  add(FACADE, facadeClass(bundle, plan), "abap2UI5 custom controls - what the core serves");
  add(CC_CLASS, ccClass(bundle), "abap2UI5 custom controls - the control modules");

  for (const lib of bundle.libs) {
    const classes = plan.get(lib.key);
    classes.forEach((cls, i) => {
      const of = classes.length > 1 ? ` ${i + 1}/${classes.length}` : "";
      add(
        cls.name,
        abapTextClass(cls.name, cls.bodies, [
          `${lib.name} - ${lib.package}@${lib.version} ${lib.file}`,
          `Licence: ${lib.license} - the text is in LICENSES-THIRD-PARTY.txt of`,
          "abap2UI5-addons/custom-controls.",
          lib.kind === "css"
            ? "The published stylesheet, non-ASCII characters as CSS escapes."
            : lib.kind === "bundle"
              ? "An esbuild bundle of that file and what it imports, as a terser print."
              : lib.kind === "json"
                ? "The data file as a script that registers it, as a terser print."
                : "A terser print of the published file, without comments and layout.",
          ...(classes.length > 1
            ? headerLines(`Part ${i + 1} of ${classes.length}: ${FACADE} joins ${classes.map((c) => c.name).join(", ")}.`)
            : []),
          `Served as z2ui5-name=${lib.name}, hash ${lib.hash}.`,
          // the copyright notices and licence texts travel with the code:
          // abapGit installs src/ only, LICENSES-THIRD-PARTY.txt never
          // reaches the system
          ...(i === 0 ? ["", "The copyright notices and licence texts of what this file carries:", "", ...licenceHeader(lib.licence)] : []),
        ]),
        `abap2UI5 cci - ${lib.name}${of}`,
      );
    });
  }
  return files;
}

// The names of the classes under src/ that are not generated here.
function classesOutside(dir, out = []) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) {
      if (path !== TARGET) classesOutside(path, out);
    } else {
      const match = /^([^.]+)\.(clas|intf)\.xml$/.exec(entry.name);
      if (match) out.push(match[1]);
    }
  }
  return out;
}

/**
 * Everything the generator reads, put together: the libraries from
 * node_modules and the modules of app/webapp/cc.
 *
 * @param {{ log?: (line: string) => void }} [options]
 */
export function readBundle({ log = () => {} } = {}) {
  const root = loadConfig().resourceRoot;
  const libs = vendorLibraries({ log });
  // LibUrls.js is a module of cc/ AND follows from the libraries: a stale one
  // would send the browser for a version the system does not serve as such
  if (readFileSync(LIB_URLS, "utf8") !== libUrlsSource(libs)) {
    throw new Error("app/webapp/cc/LibUrls.js is stale - run 'npm run vendor' (or 'npm run build')");
  }
  // ...and so does the table of Font Awesome's icons, of the package's metadata
  if (readFileSync(FONT_AWESOME_ICONS, "utf8") !== fontAwesomeIconsSource()) {
    throw new Error("app/webapp/cc/FontAwesomeIcons.js is stale - run 'npm run vendor' (or 'npm run build')");
  }
  return { modules: controlModules(undefined, root), libs, root };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const bundle = readBundle();
  const files = generate(bundle, classesOutside(SRC));

  if (existsSync(TARGET)) rmSync(TARGET, { recursive: true });
  mkdirSync(TARGET, { recursive: true });
  let size = 0;
  for (const [name, content] of files) {
    writeFileSync(join(TARGET, name), content, "utf8");
    size += content.length;
  }
  const classes = [...files.keys()].filter((name) => name.endsWith(".clas.abap")).length;
  console.log(
    `app2abap: ${bundle.modules.length} control modules, ${bundle.libs.length} library files -> ` +
      `${classes} classes in src/01 (${(size / 1024).toFixed(0)} kB)`,
  );
}

export { LIB_PREFIX };
