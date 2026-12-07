// Tests for the Formula control: app/webapp/cc/FormulaMath.js - the options
// KaTeX renders with (trust off, errors thrown, expansion bounded), the
// macros of the bound table and the message of an error - and the KaTeX of
// node_modules run with those options in Node: what the TeX of an app can
// reach and what it cannot.
//
// What this cannot cover: the drawing, the fonts and DOMPurify over KaTeX's
// nodes - tools/overlay-check.html does that in Chromium.
import { createRequire } from "node:module";
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const require = createRequire(import.meta.url);
const katex = require("katex");
const M = loadModule("FormulaMath");

test("Formula: the options keep trust off and throw on an error", () => {
  const options = M.options({ display: false, fleqn: true });
  assert.equal(options.trust, false);
  assert.equal(options.throwOnError, true);
  assert.equal(options.displayMode, false);
  assert.equal(options.fleqn, true);
  assert.equal(options.maxExpand, M.MAX_EXPAND);
  assert.equal(M.options().displayMode, true);
});

test("Formula: macros from the table - backslash added, invalid names and repeats left out", () => {
  assert.deepEqual(
    M.macros([
      { NAME: "\\EUR", DEFINITION: "\\text{EUR}" },
      { NAME: "pcs", DEFINITION: "\\,\\text{pcs}" },
      { NAME: "\\EUR", DEFINITION: "second" },
      { NAME: "\\a b", DEFINITION: "x" },
      { NAME: "", DEFINITION: "y" },
      { name: "\\%", definition: "\\text{pct}" },
      null,
    ]),
    { "\\EUR": "\\text{EUR}", "\\pcs": "\\,\\text{pcs}", "\\%": "\\text{pct}" },
  );
  assert.deepEqual(M.macros("not a table"), {});
});

test("Formula: a TeX that is too long is an error, not a render", () => {
  assert.equal(M.source("x^2").tex, "x^2");
  assert.equal(M.source(null).tex, "");
  const long = M.source("x".repeat(M.MAX_LENGTH + 1));
  assert.equal(long.tex, "");
  assert.match(long.error, /at most 20000/);
});

test("Formula: the message of a KaTeX error without its prefix, and its position", () => {
  let error;
  try {
    katex.renderToString("\\frac{1}{", M.options());
  } catch (e) {
    error = M.error(e);
  }
  assert.ok(error && !/^KaTeX parse error/.test(error.message), error && error.message);
  assert.ok(error.position >= 0 || error.position === -1);
  assert.deepEqual(M.error(new Error("plain")), { message: "plain", position: -1 });
});

test("Formula: with these options KaTeX draws a formula and macros from the table", () => {
  const html = katex.renderToString("Q^* = \\sqrt{\\frac{2DS}{H}} = 697\\pcs", M.options({ macros: [{ NAME: "pcs", DEFINITION: "\\,\\text{pcs}" }] }));
  assert.match(html, /class="katex-display"/);
  assert.match(html, /pcs/);
});

test("Formula: no link, picture or HTML attribute reaches the page - trust is off", () => {
  for (const tex of [
    "\\href{javascript:alert(1)}{x}",
    "\\url{https://example.com}",
    "\\includegraphics{https://example.com/a.png}",
    "\\htmlClass{x}{y}",
    "\\htmlData{onclick=alert(1)}{y}",
    "\\htmlStyle{background:url(https://example.com)}{y}",
  ]) {
    // an untrusted command is drawn as its own name in the error colour
    // (or, without throwOnError, as KaTeX's error text) - never as markup
    for (const options of [M.options(), { ...M.options(), throwOnError: false }]) {
      let shown = "";
      try {
        shown = katex.renderToString(tex, options);
      } catch (e) {
        shown = String(e.message);
      }
      assert.doesNotMatch(shown, /<a |<img |href=|src=|data-onclick|style="background/, tex);
    }
  }
});

test("Formula: text in the TeX is escaped, and a macro that calls itself stops", () => {
  const html = katex.renderToString("\\text{<img src=x onerror=alert(1)>}", M.options());
  assert.doesNotMatch(html, /<img/);
  assert.match(html, /&lt;img/);
  assert.throws(
    () => katex.renderToString("\\loop", M.options({ macros: [{ NAME: "loop", DEFINITION: "\\loop\\loop" }] })),
    /Too many expansions/,
  );
});
