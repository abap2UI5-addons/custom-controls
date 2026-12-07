// Tests for the Diagram control: app/webapp/cc/DiagramMath.js - the theme
// handed to mermaid, what of its SVG may stay, and the key of a pressed
// node.
//
// What this cannot cover: mermaid - tools/overlay-check draws diagrams in
// Chromium under a policy without requests and without inline styles.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("DiagramMath");
const ORIGIN = "https://erp.example.com";

test("Diagram: the theme from the UI5 theme parameters, resolved", () => {
  const asked = [];
  const vars = M.themeVariables((name, fallback) => {
    asked.push(name);
    return name === "--sapTextColor" ? "rgb(29, 45, 62)" : fallback;
  }, "72, Arial, sans-serif");
  assert.equal(vars.fontFamily, "72, Arial, sans-serif");
  assert.equal(vars.primaryTextColor, "rgb(29, 45, 62)");
  assert.equal(vars.primaryColor, "#f5faff");
  assert.equal(vars.pie1, "#5899da");
  assert.equal(vars.cScale9, "#ee6868");
  assert.equal(vars.pieStrokeColor, vars.background);
  assert.ok(asked.includes("--sapChart_OrderedColor_10"));
  assert.ok(Object.values(vars).every((v) => !/var\(/.test(v)));
});

test("Diagram: math in a label", () => {
  assert.equal(M.hasMath("flowchart LR\n A[\"$$x^2$$\"]"), true);
  assert.equal(M.hasMath("flowchart LR\n A[Price in $]"), false);
  assert.equal(M.hasMath(null), false);
});

test("Diagram: links and pictures of the SVG", () => {
  assert.equal(M.urlAllowed("#d1-gradient", ORIGIN, "picture"), true);
  assert.equal(M.urlAllowed("/sap/public/logo.png", ORIGIN, "picture"), true);
  assert.equal(M.urlAllowed("https://cdn.example/logo.png", ORIGIN, "picture"), false);
  assert.equal(M.urlAllowed("data:image/png;base64,AAAA", ORIGIN, "picture"), false);
  assert.equal(M.urlAllowed("https://wiki.example/process", ORIGIN, "link"), true);
  assert.equal(M.urlAllowed("mailto:qm@example.com", ORIGIN, "link"), true);
  assert.equal(M.urlAllowed("javascript:alert(1)", ORIGIN, "link"), false);
  assert.equal(M.urlAllowed("", ORIGIN, "link"), true);
});

test("Diagram: the CSS of the SVG loads nothing", () => {
  assert.equal(M.cleanCss("#d1 .a{fill:url(#d1-gradient)}"), "#d1 .a{fill:url(#d1-gradient)}");
  assert.equal(M.cleanCss("#d1 .a{background:url(https://x.example/a.png)}"), "#d1 .a{background:none}");
  assert.equal(M.cleanCss("#d1 .a{background:url('//x.example/a.png')}"), "#d1 .a{background:none}");
  assert.equal(M.cleanCss('@import url("https://fonts.example/f.css");#d1{fill:red}'), "#d1{fill:red}");
  assert.equal(M.cleanCss(null), "");
});

test("Diagram: the key of a pressed node", () => {
  assert.equal(M.nodeKey("d1-flowchart-A-0", "d1"), "A");
  assert.equal(M.nodeKey("d1-flowchart-credit-check-12", "d1"), "credit-check");
  assert.equal(M.nodeKey("d1-classId-Order-3", "d1"), "Order");
  assert.equal(M.nodeKey("d1-state-Shipped-2", "d1"), "Shipped");
  assert.equal(M.nodeKey("d1-state-Shipped-2", "d1", "node statediagram-state"), "Shipped");
  assert.equal(M.nodeKey("d1-state-root_start-0", "d1", "node default"), "");
  assert.equal(M.nodeKey("d2-flowchart-A-0", "d1"), "");
  assert.equal(M.nodeKey("d1-L_A_B_0", "d1"), "");
  assert.equal(M.nodeKey(undefined, "d1"), "");
});
