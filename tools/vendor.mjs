// The third-party libraries the controls load, as the texts the system serves.
//
// Every library in tools/libs.json is read out of node_modules and turned
// into the exact text an ABAP class under src/01 hands back
// (tools/app2abap.mjs writes those classes) and the abap2UI5 core serves as
//
//   <endpoint>?z2ui5-bundle=cci&z2ui5-name=lib/<target>&z2ui5-version=<hash>
//
// Nothing is loaded from a CDN: a browser that reaches the abap2UI5 endpoint
// has every library.
//
//   npm run vendor    writes the two files that follow from the libraries
//                     and are not ABAP:
//                       app/webapp/cc/LibUrls.js   the name lib/<target> of
//                                                  every library and the hash
//                                                  of its text
//                       LICENSES-THIRD-PARTY.txt   the licence texts
//   npm run build     this, then npm run app2abap
//
// What happens to a file on its way:
//
//   .js    a terser print (tools/print.mjs): comments and layout go, every
//          character outside 7-bit ASCII becomes an escape, nothing else
//          changes - proven by a second parse. The source-map pointer goes
//          with the comments; the .map is not shipped.
//   .css   the source-map comment is removed and a character outside 7-bit
//          ASCII becomes a CSS escape; the rest is the published file. Font
//          Awesome's stylesheet carries its webfonts inline (below).
//   wasm   a WebAssembly module, shipped as a script that holds it as base64
//          (tools/embed-wasm.mjs) - an ABAP class holds text.
//
// A stylesheet that would request anything - a relative url( ), an @import -
// is refused: served by the endpoint, a relative URL would resolve against
// the endpoint.
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { basename, dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { embedWasm } from "./embed-wasm.mjs";
import { firstUnsupported } from "./abap-text.mjs";
import { asciiCss, externalCssUrls, hashOf, printJs } from "./print.mjs";

export const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const NODE_MODULES = join(ROOT, "node_modules");
export const LIB_URLS = join(ROOT, "app", "webapp", "cc", "LibUrls.js");
export const LICENSES = join(ROOT, "LICENSES-THIRD-PARTY.txt");

// the directory part of the name a library is served under
export const LIB_PREFIX = "lib/";

export const loadConfig = () =>
  JSON.parse(readFileSync(join(ROOT, "tools", "libs.json"), "utf8"));

const packageJson = (name) =>
  JSON.parse(readFileSync(join(NODE_MODULES, name, "package.json"), "utf8"));

// Removes the trailing source-map pointer of a stylesheet - the .map file is
// not shipped, and with the comment left in any browser with devtools open
// would request it from the endpoint.
const stripSourceMap = (text) =>
  text.replace(/^[ \t]*\/\*# sourceMappingURL=.*\*\/[ \t]*$/gm, "").replace(/\n{2,}$/, "\n");

// ---------------------------------------------------------------------------
// Font Awesome
// ---------------------------------------------------------------------------

// Rewrites Font Awesome's stylesheet so it carries its webfonts inline.
//
// Upstream every @font-face points at ../webfonts/<family>.woff2, a binary
// file next to the CSS. The core serves text, so the font travels as a base64
// data URI inside the stylesheet instead - which is also why the v4/v5 alias
// families are dropped: each of them would repeat the whole font, and nothing
// in this repository uses those class names.
function inlineFontAwesome(source, pkg, families, log) {
  const keep = new Set(families);
  const inlined = new Map();

  const dataUri = (file) => {
    if (!inlined.has(file)) {
      const bytes = readFileSync(join(NODE_MODULES, pkg, "webfonts", file));
      inlined.set(file, `data:font/woff2;base64,${bytes.toString("base64")}`);
    }
    return inlined.get(file);
  };

  let dropped = 0;
  const out = source.replace(/@font-face\{[^}]*\}/g, (block) => {
    const family = /font-family:"([^"]+)"/.exec(block)?.[1];
    if (!family || !keep.has(family)) {
      dropped += 1;
      return "";
    }
    const woff2 = /url\(\.\.\/webfonts\/([^)]+\.woff2)\)/.exec(block)?.[1];
    if (!woff2) throw new Error(`no woff2 source in @font-face for ${family}`);

    // The whole src list is replaced: the truetype fallback would be
    // requested from the endpoint, and every browser that runs UI5 reads
    // woff2.
    return block.replace(/src:[^};]*/, `src:url("${dataUri(woff2)}") format("woff2")`);
  });

  log(`  fontawesome: inlined ${inlined.size} webfont(s), dropped ${dropped} alias @font-face rule(s)`);
  return out;
}

// ---------------------------------------------------------------------------
// the libraries
// ---------------------------------------------------------------------------

function vendor(entry, config, log) {
  const meta = packageJson(entry.package);
  const origin = `${entry.package}@${meta.version} ${entry.file}`;
  const kinds = { js: ".js", wasm: ".js", css: ".css" };
  if (!kinds[entry.kind]) throw new Error(`${entry.key}: unknown kind '${entry.kind}'`);
  if (!/^[A-Za-z0-9_.]+$/.test(entry.target) || !entry.target.endsWith(kinds[entry.kind])) {
    throw new Error(
      `${entry.key}: target '${entry.target}' must be letters, digits, '_' and '.' and end in ${kinds[entry.kind]} - the core picks the Content-Type from the ending`,
    );
  }

  let text;
  if (entry.kind === "wasm") {
    const bytes = readFileSync(join(NODE_MODULES, entry.package, entry.file));
    text = `${printJs(embedWasm(bytes, basename(entry.file), origin), origin)}\n`;
  } else {
    let content = readFileSync(join(NODE_MODULES, entry.package, entry.file), "utf8");
    if (entry.kind === "css") {
      if (entry.generator === "fontawesome") {
        content = inlineFontAwesome(content, entry.package, config.fontAwesome.families, log);
      }
      text = asciiCss(stripSourceMap(content).replace(/\r\n?/g, "\n"));
      const external = externalCssUrls(text);
      if (external.length) {
        throw new Error(
          `${entry.target}: the stylesheet would request ${external.join(", ")} - served by the abap2UI5 endpoint that resolves against the endpoint; inline it or drop the rule in tools/vendor.mjs`,
        );
      }
    } else {
      text = `${printJs(content, origin)}\n`;
    }
  }

  if (text.includes("sourceMappingURL")) {
    throw new Error(`${entry.target}: still carries a sourceMappingURL comment`);
  }
  const bad = firstUnsupported(text);
  if (bad) {
    throw new Error(
      `${entry.target}: character ${JSON.stringify(bad.char)} (code ${bad.code}) in line ${bad.line} is not 7-bit ASCII text - extend tools/print.mjs`,
    );
  }

  log(`  ${origin} -> ${LIB_PREFIX}${entry.target} (${(text.length / 1024).toFixed(0)} kB)`);
  return {
    key: entry.key,
    id: entry.id,
    kind: entry.kind,
    name: `${LIB_PREFIX}${entry.target}`,
    package: entry.package,
    version: meta.version,
    license: meta.license ?? "see LICENSES-THIRD-PARTY.txt",
    file: entry.file,
    text,
    hash: hashOf(text),
  };
}

/**
 * Every library of tools/libs.json as the text the system serves.
 *
 * @param {{ log?: (line: string) => void }} [options]
 * @returns {{ key: string, id: string, kind: string, name: string,
 *   package: string, version: string, license: string, file: string,
 *   text: string, hash: string }[]}
 */
export function vendorLibraries({ log = () => {} } = {}) {
  const config = loadConfig();
  const names = new Set();
  const keys = new Set();
  return config.entries.map((entry) => {
    const lib = vendor(entry, config, log);
    if (names.has(lib.name)) throw new Error(`${lib.key}: ${lib.name} is the target of two entries`);
    if (keys.has(lib.key)) throw new Error(`${lib.key}: two entries have this key`);
    names.add(lib.name);
    keys.add(lib.key);
    return lib;
  });
}

// ---------------------------------------------------------------------------
// the licence texts
// ---------------------------------------------------------------------------

/**
 * The licence texts of every package a library comes from. They stay in the
 * repository as a plain file and are not served: the classes under src/01 are
 * distributed with this repository, and so is this file; the header of every
 * library class names its package, version and licence and points here.
 *
 * @returns {string}
 */
export function licenseText() {
  const config = loadConfig();
  const blocks = [
    "Third-party libraries shipped with abap2UI5 custom-controls.",
    "",
    "Each of them is generated into an ABAP class under src/01",
    "(z2ui5_cl_cci_lib_*) by tools/vendor.mjs and tools/app2abap.mjs. The",
    "JavaScript is a reprint of the published file without comments and",
    "layout, the stylesheets are the published files; neither is changed in",
    "what it does. The licence banners removed with the comments are replaced",
    "by this file.",
    "",
  ];

  const seen = new Set();
  for (const entry of config.entries) {
    if (seen.has(entry.package)) continue;
    seen.add(entry.package);

    const dir = join(NODE_MODULES, entry.package);
    const file = readdirSync(dir).sort().find((name) => /^licen[cs]e/i.test(name));
    const meta = packageJson(entry.package);
    // what the package's own licence file does not say - code it bundles
    // under another licence, for instance
    const notices = config.entries
      .filter((other) => other.package === entry.package && other.notice)
      .map((other) => other.notice);

    blocks.push(
      "=".repeat(76),
      `${entry.package} ${meta.version}  -  ${meta.license ?? "see below"}`,
      `${meta.homepage ?? ""}`.trim(),
      "=".repeat(76),
      "",
      file
        ? readFileSync(join(dir, file), "utf8").replace(/\r\n?/g, "\n").replace(/[ \t]+$/gm, "").trimEnd()
        : "(no licence file in the package)",
      "",
      ...notices.flatMap((notice) => [notice, ""]),
    );
  }
  return `${blocks.join("\n")}\n`;
}

// ---------------------------------------------------------------------------
// the generated module
// ---------------------------------------------------------------------------

/**
 * The source of app/webapp/cc/LibUrls.js.
 *
 * @param {{ key: string, name: string, hash: string }[]} libs
 * @returns {string}
 */
export function libUrlsSource(libs) {
  return [
    "// GENERATED FILE - do not edit.",
    "//",
    "// Written by tools/vendor.mjs from tools/libs.json and the packages in",
    "// node_modules. Every third-party library ships with this repository as an",
    "// ABAP class and is served by the abap2UI5 core, so an entry is not a URL",
    "// but the NAME the core serves the file under. Util.loadScript/loadStyle",
    "// turn a name into the URL: the address this library's own script was",
    "// loaded from (z2ui5_cci/cc/Origin) with z2ui5-bundle=cci, z2ui5-name=<name>",
    "// and z2ui5-version=<hash>. Anything that is not a name listed in `hashes`",
    "// - a liburl/cssurl an app overrides from ABAP - is loaded as the URL it is.",
    "sap.ui.define([], () => {",
    '  "use strict";',
    "",
    "  return {",
    ...libs.map((lib) => `    ${lib.key}: ${JSON.stringify(lib.name)},`),
    "",
    "    // Directory holding <family>.woff2 and the metadata JSON the UI5",
    "    // IconPool needs. Empty: the IconPool registration is off until an app",
    "    // passes its own - see the fontAwesome comment in tools/libs.json.",
    '    fontAwesomeFontUri: "",',
    "",
    "    // name -> the hash of the text the system serves under it. It travels",
    "    // as z2ui5-version, which lets the core answer with",
    "    // Cache-Control: immutable - a new version of a library is a new URL.",
    "    hashes: {",
    ...libs.map((lib) => `      ${JSON.stringify(lib.name)}: ${JSON.stringify(lib.hash)},`),
    "    },",
    "  };",
    "});",
    "",
  ].join("\n");
}

// ---------------------------------------------------------------------------

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  console.log("vendor: reading the libraries from node_modules");
  const libs = vendorLibraries({ log: console.log });
  writeFileSync(LIB_URLS, libUrlsSource(libs), "utf8");
  writeFileSync(LICENSES, licenseText(), "utf8");
  const size = libs.reduce((sum, lib) => sum + lib.text.length, 0);
  console.log(
    `vendor: ${libs.length} libraries, ${(size / 1024).toFixed(0)} kB - wrote app/webapp/cc/LibUrls.js and LICENSES-THIRD-PARTY.txt`,
  );
  console.log("vendor: run 'npm run app2abap' to regenerate src/01");
}
