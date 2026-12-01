// What ships inside a library and is under a licence of its own has to be
// named in LICENSES-THIRD-PARTY.txt - a font carried as data has no licence
// file a generator could find, and no banner a minifier keeps.
//
// pdfme carries its default font, Roboto, as a data URI in @pdfme/common.
// This test reads the font's own name table, so a font pdfme changes to, or
// a new version of it, fails here until the notice says the same.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import test from "node:test";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const licences = readFileSync(join(ROOT, "LICENSES-THIRD-PARTY.txt"), "utf8");

test("licences: the font pdfme carries is named with its copyright and its licence", () => {
  const source = readFileSync(join(ROOT, "node_modules", "@pdfme", "common", "dist", "index.js"), "utf8");
  const fonts = [...source.matchAll(/"data:font\/ttf;base64,([A-Za-z0-9+/=]+)"/g)].map((hit) => Buffer.from(hit[1], "base64"));
  assert.equal(fonts.length, 1, "pdfme carries one font as data");
  // the name table holds its strings as UTF-16BE
  const names = new TextDecoder("utf-16be").decode(fonts[0]);
  const copyright = /Copyright \d{4} [^.]+\. All Rights Reserved\./.exec(names);
  const version = /Version (\d+\.\d+)/.exec(names);
  assert.ok(copyright && version, "the font says whose it is and which version");
  assert.match(names, /RobotoRegular/);
  assert.match(names, /apache\.org\/licenses\/LICENSE-2\.0/);

  assert.ok(licences.includes("Roboto Regular"), "the font is named");
  const owner = copyright[0].replace(/\.$/, "");
  assert.ok(licences.includes(owner), `its copyright is given: ${owner}`);
  assert.ok(licences.includes(`version ${version[1]}`), `in its version ${version[1]}`);
  assert.ok(licences.includes("Apache License 2.0"), "with its licence");
  // and the text of that licence is in the file
  assert.match(licences, /TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION/);
});
