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
//   binary any other binary file a library reads (the gzipped language data
//          of tesseract.js), shipped the same way on a global of its own.
//   json   a data file a library reads, shipped as a script that registers
//          it (tools/embed-json.mjs) - the core serves scripts and
//          stylesheets.
//   bundle a library that is published as ES modules with a tree of
//          dependencies and not as one file a script tag can load: esbuild
//          makes one script of an entry file of this repository ('entry'),
//          which sets one global ('global'), and that script is printed like
//          every other .js. The licence texts of every package esbuild put
//          into it go into LICENSES-THIRD-PARTY.txt. 'alias' replaces a
//          package by a file of this repository (mermaid's KaTeX).
//
// A stylesheet that would request anything - a relative url( ), an @import -
// is refused: served by the endpoint, a relative URL would resolve against
// the endpoint. A web font from another host is dropped by name
// ('dropFontFaces', dhtmlx-gantt's Inter); data URIs the published file
// carries stay. Fonts a stylesheet loads from files beside it are put into
// it as data URIs ('inlineFonts', KaTeX's).
import { existsSync, readFileSync, readdirSync, writeFileSync } from "node:fs";
import { basename, dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { buildSync } from "esbuild";
import { embedJson } from "./embed-json.mjs";
import { BINARY_GLOBAL, embedWasm } from "./embed-wasm.mjs";
import { firstUnsupported } from "./abap-text.mjs";
import { asciiCss, externalCssUrls, hashOf, printJs } from "./print.mjs";

export const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const NODE_MODULES = join(ROOT, "node_modules");
export const LIB_URLS = join(ROOT, "app", "webapp", "cc", "LibUrls.js");
export const FONT_AWESOME_ICONS = join(ROOT, "app", "webapp", "cc", "FontAwesomeIcons.js");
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
//
// Behind them the same fonts once more, each under a family of its own named
// after its file (fa-solid-900, fa-regular-400, fa-brands-400): what the UI5
// IconPool draws an icon with. UI5 renders an icon by font-family alone, at
// the normal weight, and Font Awesome keeps solid and regular in ONE family
// told apart by weight - so `sap-icon://fa-solid/heart` would be drawn with
// the regular font, which does not have most of the glyphs. A family per
// collection, declared at the normal weight, is what FontAwesome.js names in
// IconPool.addIcon. The price is the base64 fonts twice in one stylesheet,
// which the browser keeps for good.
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

  const collections = [...inlined.keys()].sort().map((file) => {
    const family = file.replace(/\.woff2$/, "");
    if (!FONT_AWESOME_FAMILIES.includes(family)) {
      throw new Error(`fontawesome: no IconPool collection for the webfont ${file} - see FONT_AWESOME_COLLECTIONS`);
    }
    return `@font-face{font-family:"${family}";font-style:normal;font-weight:400;font-display:block;src:url("${inlined.get(file)}") format("woff2")}`;
  });

  log(
    `  fontawesome: inlined ${inlined.size} webfont(s), dropped ${dropped} alias @font-face rule(s), added ${collections.length} IconPool famil(ies)`,
  );
  return out + collections.join("");
}

// Removes the @font-face rules of the named families from a stylesheet
// ('dropFontFaces' of an entry in tools/libs.json).
//
// For a stylesheet that declares a web font it loads from a third-party host
// (dhtmlx-gantt: Inter from fonts.gstatic.com). The page could not load it -
// the Content-Security-Policy allows no such host, and nothing here is
// fetched from one - and the rule would make the stylesheet one that
// requests something. Without the rule the font stack of the stylesheet
// falls through to its next family; the control sets the theme's font
// anyway. Every family named has to be found, so a version that drops or
// renames one fails here instead of shipping a rule nobody looked at.
export function dropFontFaces(source, families, target = "", log = () => {}) {
  const drop = new Set(families);
  const found = new Set();
  let dropped = 0;
  const out = source.replace(/@font-face\s*\{[^}]*\}/g, (block) => {
    const family = /font-family:\s*(["']?)([^;"'}]+)\1/.exec(block)?.[2].trim();
    if (!family || !drop.has(family)) return block;
    found.add(family);
    dropped += 1;
    return "";
  });
  const missing = families.filter((family) => !found.has(family));
  if (missing.length) throw new Error(`${target}: no @font-face rule of ${missing.join(", ")} to drop`);
  log(`  ${target}: dropped ${dropped} @font-face rule(s) of ${families.join(", ")}`);
  return out;
}

// Puts the woff2 files a stylesheet names next to itself into it as data URIs
// ('inlineFonts' of an entry in tools/libs.json: the folder, relative to the
// package, that the stylesheet's relative url( )s point into).
//
// For a stylesheet that ships its web fonts as files beside it (KaTeX's
// fonts/*.woff2). Served by the abap2UI5 endpoint a relative URL would
// resolve against the endpoint, and the core serves text - so the font
// travels as base64 inside the stylesheet, as Font Awesome's does. Every
// @font-face has to have a woff2 source; its other sources (woff, truetype)
// go, every browser that runs UI5 reads woff2. The bytes are the published
// ones, not converted or subset.
export function inlineFonts(source, dir, target = "", log = () => {}) {
  let count = 0;
  let bytes = 0;
  const out = source.replace(/@font-face\s*\{[^}]*\}/g, (block) => {
    if (!/url\(/.test(block)) return block;
    const woff2 = /url\((["']?)([^)"']+\.woff2)\1\)/.exec(block)?.[2];
    if (!woff2 || /^(?:[a-z]+:|\/)/i.test(woff2)) throw new Error(`${target}: an @font-face without a relative woff2 source - ${block.slice(0, 120)}`);
    const file = join(dir, woff2);
    const data = readFileSync(file);
    count += 1;
    bytes += data.length;
    return block.replace(/src:[^};]*/, `src:url("data:font/woff2;base64,${data.toString("base64")}") format("woff2")`);
  });
  if (!count) throw new Error(`${target}: inlineFonts, but no @font-face with a url( ) to inline`);
  log(`  ${target}: inlined ${count} woff2 font(s), ${(bytes / 1024).toFixed(0)} kB`);
  return out;
}

// The IconPool collections this repository can fill from the free package:
// collection name -> the style Font Awesome's metadata calls it by and the
// font family the stylesheet declares for it (above). The collections of
// Font Awesome Pro (fa-light, fa-thin, fa-duotone, fa-sharp-*) have no font
// here; an app that owns them passes its own `fonturi`.
export const FONT_AWESOME_COLLECTIONS = {
  "fa-solid": { style: "solid", family: "fa-solid-900" },
  "fa-regular": { style: "regular", family: "fa-regular-400" },
  "fa-brands": { style: "brands", family: "fa-brands-400" },
};
const FONT_AWESOME_FAMILIES = Object.values(FONT_AWESOME_COLLECTIONS).map((c) => c.family);

// app/webapp/cc/FontAwesomeIcons.js: which icons each collection has and the
// code point of each - what the IconPool needs besides the font, and what it
// used to fetch as a JSON file next to the font. Read from the package's own
// metadata, so the table and the fonts are of the same version. An icon is
// listed under its name and under every alias the package knows (`home` for
// `house`). One string per collection, `name:hex,name:hex` - two thousand
// icons as an object literal would be half as much again.
export function fontAwesomeIcons(pkg = "@fortawesome/fontawesome-free") {
  const metadata = JSON.parse(readFileSync(join(NODE_MODULES, pkg, "metadata", "icon-families.json"), "utf8"));
  const byStyle = Object.fromEntries(Object.entries(FONT_AWESOME_COLLECTIONS).map(([name, c]) => [c.style, name]));
  const table = Object.fromEntries(Object.keys(FONT_AWESOME_COLLECTIONS).map((name) => [name, new Map()]));
  for (const [icon, entry] of Object.entries(metadata)) {
    const unicode = String(entry.unicode || "").toLowerCase();
    if (!/^[0-9a-f]{1,6}$/.test(unicode)) throw new Error(`fontawesome: icon '${icon}' has no usable code point`);
    const names = [icon, ...(entry.aliases?.names ?? [])];
    for (const { family, style } of entry.familyStylesByLicense?.free ?? []) {
      const collection = family === "classic" ? byStyle[style] : undefined;
      if (!collection) continue;
      for (const name of names) {
        if (!/^[a-z0-9-]+$/.test(name)) throw new Error(`fontawesome: icon name '${name}' is not [a-z0-9-]`);
        // the icon's own name wins over another icon's alias
        if (name === icon || !table[collection].has(name)) table[collection].set(name, unicode);
      }
    }
  }
  return Object.fromEntries(
    Object.entries(table).map(([name, icons]) => [
      name,
      [...icons.entries()]
        .sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0))
        .map(([icon, unicode]) => `${icon}:${unicode}`)
        .join(","),
    ]),
  );
}

export function fontAwesomeIconsSource(icons = fontAwesomeIcons()) {
  return [
    "// GENERATED FILE - do not edit.",
    "//",
    "// Written by tools/vendor.mjs from the metadata of @fortawesome/fontawesome-free",
    "// in node_modules: the icons of each IconPool collection FontAwesome.js can",
    "// fill, as `name:code point` pairs - aliases included. The fonts they are",
    "// drawn with travel in the stylesheet (lib/fontawesome.css), under one",
    "// family per collection.",
    "sap.ui.define([], () => {",
    '  "use strict";',
    "",
    "  return {",
    ...Object.entries(FONT_AWESOME_COLLECTIONS).flatMap(([name, c]) => [
      `    ${JSON.stringify(name)}: {`,
      `      family: ${JSON.stringify(c.family)},`,
      `      icons: ${JSON.stringify(icons[name])},`,
      "    },",
    ]),
    "  };",
    "});",
    "",
  ].join("\n");
}

// ---------------------------------------------------------------------------
// a bundle
// ---------------------------------------------------------------------------

// The packages a bundle is made of, read off the files esbuild put into it:
// `node_modules/<name>/...`, the innermost one of a nested path. Sorted by
// name; `dir` is where the package lies.
function bundledPackages(inputs) {
  const found = new Map();
  for (const path of inputs) {
    const at = path.lastIndexOf("node_modules/");
    if (at < 0) continue;
    const parts = path.slice(at + "node_modules/".length).split("/");
    const name = parts[0].startsWith("@") ? `${parts[0]}/${parts[1]}` : parts[0];
    const dir = join(ROOT, path.slice(0, at), "node_modules", name);
    if (!found.has(dir)) found.set(dir, { name, dir });
  }
  return [...found.values()].sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : a.dir < b.dir ? -1 : 1));
}

// One script of the entry file and everything it imports. Run once per
// process: the libraries and the licence texts both follow from it.
const bundles = new Map();
function bundleOf(entry) {
  if (bundles.has(entry.key)) return bundles.get(entry.key);
  if (!/^[A-Za-z_$][\w$]*$/.test(entry.global ?? "")) {
    throw new Error(`${entry.key}: a bundle needs a 'global', the name of the variable its script sets`);
  }
  if (!entry.entry || !existsSync(join(ROOT, entry.entry))) {
    throw new Error(`${entry.key}: a bundle needs an 'entry', a file of this repository`);
  }
  let result;
  try {
    result = buildSync({
      absWorkingDir: ROOT,
      entryPoints: [entry.entry],
      bundle: true,
      format: "iife",
      globalName: entry.global,
      // the names are esbuild's from here on: a bundle of this size is not
      // read, and unminified it would be twice as many classes
      minify: true,
      write: false,
      outfile: "bundle.js",
      metafile: true,
      // the notices the sources carry, for the licence file
      legalComments: "external",
      charset: "ascii",
      // Node's own modules are named by code paths a browser never takes
      external: ["node:*"],
      define: entry.define ?? {},
      // a package replaced by a file of this repository (a smaller
      // stand-in), as package name -> path relative to the repository
      alias: entry.alias ?? {},
      logLevel: "silent",
    });
  } catch (e) {
    throw new Error(`${entry.key}: esbuild could not bundle ${entry.entry} - ${e.message}`, { cause: e });
  }
  const output = (suffix) => {
    const file = result.outputFiles.find((candidate) => candidate.path.endsWith(suffix));
    return file ? new TextDecoder().decode(file.contents) : "";
  };
  const made = {
    code: output("bundle.js"),
    notices: output(".LEGAL.txt"),
    packages: bundledPackages(Object.keys(result.metafile.inputs)),
  };
  if (!made.code) throw new Error(`${entry.key}: esbuild wrote no script for ${entry.entry}`);
  bundles.set(entry.key, made);
  return made;
}

// ---------------------------------------------------------------------------
// the libraries
// ---------------------------------------------------------------------------

function vendor(entry, config, log) {
  const meta = packageJson(entry.package);
  const file = entry.kind === "bundle" ? entry.entry : entry.file;
  const origin = `${entry.package}@${meta.version} ${file}`;
  const kinds = { js: ".js", wasm: ".js", binary: ".js", json: ".js", css: ".css", bundle: ".js" };
  if (!kinds[entry.kind]) throw new Error(`${entry.key}: unknown kind '${entry.kind}'`);
  if (!/^[A-Za-z0-9_.]+$/.test(entry.target) || !entry.target.endsWith(kinds[entry.kind])) {
    throw new Error(
      `${entry.key}: target '${entry.target}' must be letters, digits, '_' and '.' and end in ${kinds[entry.kind]} - the core picks the Content-Type from the ending`,
    );
  }

  let text;
  if (entry.kind === "bundle") {
    text = `${printJs(bundleOf(entry).code, origin)}\n`;
  } else if (entry.kind === "wasm") {
    const bytes = readFileSync(join(NODE_MODULES, entry.package, entry.file));
    text = `${printJs(embedWasm(bytes, basename(entry.file), origin), origin)}\n`;
  } else if (entry.kind === "binary") {
    const bytes = readFileSync(join(NODE_MODULES, entry.package, entry.file));
    text = `${printJs(embedWasm(bytes, basename(entry.file), origin, BINARY_GLOBAL), origin)}\n`;
  } else if (entry.kind === "json") {
    const json = readFileSync(join(NODE_MODULES, entry.package, entry.file), "utf8");
    text = `${printJs(embedJson(json, basename(entry.file), origin), origin)}\n`;
  } else {
    let content = readFileSync(join(NODE_MODULES, entry.package, entry.file), "utf8");
    if (entry.kind === "css") {
      if (entry.generator === "fontawesome") {
        content = inlineFontAwesome(content, entry.package, config.fontAwesome.families, log);
      }
      if (entry.dropFontFaces) content = dropFontFaces(content, entry.dropFontFaces, entry.target, log);
      if (entry.inlineFonts) content = inlineFonts(content, join(NODE_MODULES, entry.package, entry.inlineFonts), entry.target, log);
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

  // the licence texts go into the header of the class; the served file
  // names its authors and where the texts are
  const licence = licenseLines(entry, config);
  const license = entry.license ?? meta.license ?? "see LICENSES-THIRD-PARTY.txt";
  text = `${servedNotice(licence, { package: entry.package, version: meta.version, license })}${text}`;

  log(`  ${origin} -> ${LIB_PREFIX}${entry.target} (${(text.length / 1024).toFixed(0)} kB)`);
  return {
    key: entry.key,
    id: entry.id,
    kind: entry.kind,
    name: `${LIB_PREFIX}${entry.target}`,
    package: entry.package,
    version: meta.version,
    license,
    licence,
    file,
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
    "by this file, by the header of the first class of every library - which",
    "carries the texts of that library, so they reach every system the classes",
    "are installed in - and by a short notice in front of the served file.",
    "",
  ];
  const seen = new Set();
  for (const entry of config.entries) blocks.push(...licenseLines(entry, config, seen));
  return `${blocks.join("\n")}\n`;
}

/**
 * The licence texts of one library: the package it comes from, every
 * package esbuild put into it, the notices its sources carry and the
 * notice of tools/libs.json - what the file holds under a licence of its
 * own. A package in `seen` is left out, so that LICENSES-THIRD-PARTY.txt
 * prints each once.
 *
 * @param {object} entry an entry of tools/libs.json
 * @param {object} config tools/libs.json
 * @param {Set<string>} [seen] name@version of the packages printed before
 * @returns {string[]} lines
 */
export function licenseLines(entry, config, seen = new Set()) {
  const blocks = [];
  // One package: its name, version and licence, and the licence file it
  // ships. A package of another version is another package.
  const block = (name, dir, notices = [], licenseOverride = undefined) => {
    const meta = JSON.parse(readFileSync(join(dir, "package.json"), "utf8"));
    const id = `${name}@${meta.version}`;
    if (seen.has(id)) return;
    seen.add(id);
    const file = readdirSync(dir).sort().find((candidate) => /^licen[cs]e/i.test(candidate));
    const license = licenseOverride ?? (typeof meta.license === "string" ? meta.license : "see below");
    const homepage = typeof meta.homepage === "string" ? meta.homepage : "";
    blocks.push(
      "=".repeat(76),
      `${name} ${meta.version}  -  ${license}`,
      homepage.trim(),
      "=".repeat(76),
      "",
      file
        ? readFileSync(join(dir, file), "utf8").replace(/\r\n?/g, "\n").replace(/[ \t]+$/gm, "").trimEnd()
        : "(no licence file in the package)",
      "",
      ...notices.flatMap((notice) => [notice, ""]),
    );
  };

  // what the package's own licence file does not say - code it bundles
  // under another licence, for instance
  const sameNotice = (a, b) => JSON.stringify([a.notice, a.noticeFiles]) === JSON.stringify([b.notice, b.noticeFiles]);
  const notices = config.entries
    .filter((other) => other.package === entry.package)
    .filter((other, index, all) => all.findIndex((first) => sameNotice(first, other)) === index)
    .flatMap((other) => [...(other.notice ? [other.notice] : []), ...noticeFileTexts(other)]);
  block(entry.package, join(NODE_MODULES, entry.package), notices, entry.license);

  if (entry.kind === "bundle") {
    // a bundle is every package esbuild put into it, and what was bundled
    // into one of those before it was published says so in a comment only
    const { packages, notices: carried } = bundleOf(entry);
    for (const pkg of packages) block(pkg.name, pkg.dir);
    const key = `${entry.key}#carried`;
    if (carried.trim() && !seen.has(key)) {
      seen.add(key);
      blocks.push(
        "-".repeat(76),
        `The notices the sources bundled into ${LIB_PREFIX}${entry.target} carry`,
        "-".repeat(76),
        "",
        carried.replace(/\r\n?/g, "\n").replace(/[ \t]+$/gm, "").trimEnd(),
        "",
      );
    }
  }
  return blocks.join("\n").split("\n");
}

/**
 * The texts an entry's `noticeFiles` name: licence texts of what a published
 * file has built in, kept under tools/notices/ as their authors wrote them,
 * each after a title that says what it is, where it is from and whose it is.
 *
 * @param {object} entry an entry of tools/libs.json
 * @returns {string[]} one text per file
 */
function noticeFileTexts(entry) {
  return (entry.noticeFiles ?? []).map(({ title, file }) => {
    if (!title || !file || !existsSync(join(ROOT, file))) {
      throw new Error(`${entry.key}: every noticeFiles item needs a 'title' and a 'file' of this repository`);
    }
    const text = readFileSync(join(ROOT, file), "utf8").replace(/\r\n?/g, "\n").replace(/[ \t]+$/gm, "").trimEnd();
    return [title.trimEnd(), "-".repeat(76), "", text].join("\n");
  });
}

// Lines of a licence text that begin with "copyright" or "(c)" but name
// nobody: the definitions of the Apache License 2.0 and the template of its
// appendix ({yyyy} or [yyyy]), the SIL Open Font License's "copyright
// statement(s)", the disclaimer of the MIT License broken before "COPYRIGHT
// HOLDERS BE LIABLE", and headings such as "COPYRIGHT NOTICE, DISCLAIMER, ...".
const LICENCE_TEMPLATE_LINE = /^(?:copyright (?:notice|license|statement|holders\b)|\(c\) you must retain\b|copyright [[{]yyyy[\]}])/i;

/**
 * The comment in front of a served file: whose it is, under which licence,
 * and where the texts are - the copyright lines of the licence texts
 * themselves, so that the file a browser gets names its authors.
 *
 * @param {string[]} lines the licence texts of the library (licenseLines)
 * @param {{ package: string, version: string, license: string }} lib
 * @returns {string} one comment and a line break
 */
export function servedNotice(lines, lib) {
  const owners = [...new Set(lines.map((line) => line.trim()).filter((line) => /^(?:\(c\)\s|copyright\b)/i.test(line) && !LICENCE_TEMPLATE_LINE.test(line)))];
  const text = [
    `${lib.package} ${lib.version} - ${lib.license}`,
    ...owners,
    "The licence texts: the header of the ABAP class that serves this file, and",
    "LICENSES-THIRD-PARTY.txt of https://github.com/abap2UI5-addons/custom-controls",
  ]
    .join("\n")
    // 7-bit ASCII, and nothing that ends the comment early
    .replace(/\u00a9/g, "(c)")
    .replace(/[^\x00-\x7f]/gu, (ch) => `\\u${ch.codePointAt(0).toString(16).padStart(4, "0")}`)
    .replace(/\*\//g, "* /");
  return `/*! ${text.split("\n").join("\n * ")} */\n`;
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
  writeFileSync(FONT_AWESOME_ICONS, fontAwesomeIconsSource(), "utf8");
  writeFileSync(LICENSES, licenseText(), "utf8");
  const size = libs.reduce((sum, lib) => sum + lib.text.length, 0);
  console.log(
    `vendor: ${libs.length} libraries, ${(size / 1024).toFixed(0)} kB - wrote app/webapp/cc/LibUrls.js, FontAwesomeIcons.js and LICENSES-THIRD-PARTY.txt`,
  );
  console.log("vendor: run 'npm run app2abap' to regenerate src/01");
}
