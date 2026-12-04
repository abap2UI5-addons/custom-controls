// What a JavaScript or CSS text looks like when it is generated into an ABAP
// class: 7-bit ASCII, and for JavaScript without comments and layout.
//
// The ABAP copy is a delivery artefact - the readable source is app/webapp/cc
// for a control and the npm package for a library, and nobody patches
// src/01. abaplint's 7bit_ascii rule covers src/, and a class that is plain
// ASCII survives every code page an abapGit installation may meet.
import { createHash } from "node:crypto";
import { minify_sync as minify } from "terser";

// The version of a served text: what the core sends as ETag and what a URL
// carries as z2ui5-version. Lower-case hex, the first 16 characters of the
// sha256 of the text as UTF-8.
export const hashOf = (text) => createHash("sha256").update(text, "utf8").digest("hex").slice(0, 16);

// The program without its formatting: two texts that collapse to the same
// string are the same program. `evaluate` folds constant expressions
// identically on both sides, so the two prints are comparable.
function collapse(code, label) {
  const result = minify(code, {
    ecma: 2020,
    compress: { defaults: false, evaluate: true },
    mangle: false,
    format: { ascii_only: true, comments: false },
  });
  if (result.error) throw new Error(`${label} does not parse - ${result.error}`);
  return result.code;
}

/**
 * A terser PRINT of the source: comments and whitespace go, every character
 * outside 7-bit ASCII becomes an escape, and nothing else changes - no
 * compress, no mangle, so a browser stack trace still shows the real
 * identifiers. terser parses the print once more to prove the program did not
 * change (ported from abap2UI5's tools/app2abap/trans2abap.js, minifyJs).
 *
 * Licence banners go with the other comments: the print is not what carries
 * the notice. tools/vendor.mjs puts one in front of the served file (the
 * package, its licence, its copyright lines), and the header of the first
 * generated class of a library and LICENSES-THIRD-PARTY.txt carry the texts.
 *
 * @param {string} source
 * @param {string} label names the file in an error
 * @returns {string} one line, without a trailing line break
 */
export function printJs(source, label) {
  let result;
  try {
    result = minify(source, {
      // printed as written (optional chaining, class fields), not spelled out
      // for an older engine
      ecma: 2020,
      compress: false,
      mangle: false,
      format: { ascii_only: true, comments: false },
    });
  } catch (e) {
    throw new Error(`${label}: does not parse - ${e.message}`, { cause: e });
  }
  if (result.error) throw new Error(`${label}: does not parse - ${result.error}`);
  const code = result.code;
  if (collapse(source, `${label}: the source`) !== collapse(code, `${label}: the print`)) {
    throw new Error(`${label}: printing changed the program`);
  }
  return code;
}

/**
 * A stylesheet with every character outside 7-bit ASCII written as a CSS
 * escape (`\23AF ` - the code point in hex and one space that ends it). An
 * escape is read back as the character in a string, an identifier and a
 * url( ); inside a comment it is ignored with the comment.
 *
 * @param {string} source
 * @returns {string}
 */
export function asciiCss(source) {
  return source.replace(/[^\x00-\x7f]/gu, (ch) => `\\${ch.codePointAt(0).toString(16).toUpperCase()} `);
}

// The targets of every url( ) and @import of a stylesheet that would be
// requested from somewhere: anything but a data: URI and a #fragment. Served
// by the core's endpoint a relative one would resolve against that endpoint,
// and an absolute one would leave the system.
export function externalCssUrls(css) {
  const found = [];
  for (const match of css.matchAll(/url\(\s*(["']?)([^"')]*)/gi)) {
    const target = match[2].trim();
    if (!/^(data:|#)/i.test(target)) found.push(target.slice(0, 80));
  }
  for (const match of css.matchAll(/@import\s+[^;]{0,80}/gi)) found.push(match[0]);
  return found;
}
