// Tests for the OrgChart control: app/webapp/cc/OrgChartMath.js - the tree
// of the rows (roots, unknown parents, cycles), the count of direct reports,
// what a collapsed subtree hides, which picture a node may show.
//
// What this cannot cover: the layout, the canvas and the clicks - those need
// a browser.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import test from "node:test";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

function amd(file, dependencies = {}) {
  const source = readFileSync(join(ROOT, "app", "webapp", "cc", file), "utf8");
  let result;
  const sap = {
    ui: {
      define(names, factory) {
        result = factory(...names.map((name) => dependencies[name]));
      },
    },
  };
  // eslint-disable-next-line no-new-func
  new Function("sap", source)(sap);
  return result;
}

const M = amd("OrgChartMath.js");

const ROWS = [
  { KEY: "CEO", NAME: "Anna Berg" },
  { KEY: "FIN", PARENT: "CEO", NAME: "Carl Dahl" },
  { KEY: "SAL", PARENT: "CEO", NAME: "Eva Falk" },
  { KEY: "AP", PARENT: "FIN" },
  { KEY: "AR", PARENT: "FIN" },
  { KEY: "EMEA", PARENT: "SAL" },
  { KEY: "ASS", PARENT: "CEO", ASSISTANT: true },
];

test("OrgChart: the tree from the parent keys, children in the order of the rows", () => {
  const t = M.tree(ROWS);
  assert.deepEqual(t.roots, ["CEO"]);
  assert.deepEqual(t.children.get("CEO"), ["FIN", "SAL", "ASS"]);
  assert.equal(M.reports(t, "CEO"), 3);
  assert.equal(M.reports(t, "AP"), 0);
  assert.equal(M.headcount(t, "CEO"), 6);
  assert.deepEqual(t.issues, []);
});

test("OrgChart: several roots, an unknown parent, a duplicate and a missing key", () => {
  const t = M.tree([{ KEY: "A" }, { KEY: "B", PARENT: "nobody" }, { KEY: "A", PARENT: "B" }, { NAME: "x" }, { KEY: "C", PARENT: "C" }]);
  assert.deepEqual(t.roots, ["A", "B", "C"]);
  assert.equal(t.issues.length, 4);
  assert.match(t.issues.join(" | "), /unknown 'nobody'/);
});

test("OrgChart: a cycle is cut at its first row, which becomes a root", () => {
  const t = M.tree([
    { KEY: "X", PARENT: "Z" },
    { KEY: "Y", PARENT: "X" },
    { KEY: "Z", PARENT: "Y" },
    { KEY: "W", PARENT: "Y" },
  ]);
  assert.deepEqual(t.roots, ["X"]);
  assert.equal(t.parent.get("X"), "");
  assert.deepEqual(M.visible(t, []), ["X", "Y", "Z", "W"]);
  assert.match(t.issues[0], /cycle/);
  // a node below a cycle that is cut later still ends up in the tree
  const below = M.tree([
    { KEY: "L", PARENT: "P" },
    { KEY: "P", PARENT: "Q" },
    { KEY: "Q", PARENT: "P" },
  ]);
  assert.deepEqual(below.roots, ["P"]);
  assert.deepEqual(M.visible(below, []), ["P", "L", "Q"]);
});

test("OrgChart: a collapsed key hides everybody below it", () => {
  const t = M.tree(ROWS);
  assert.deepEqual(M.visible(t, ["FIN"]), ["CEO", "FIN", "SAL", "EMEA", "ASS"]);
  assert.deepEqual(M.visible(t, ["CEO", "FIN"]), ["CEO"]);
  const out = M.elements(t, ["FIN"]);
  const fin = out.find((e) => e.data.id === "FIN").data;
  assert.deepEqual([fin.reports, fin.collapsed], [2, true]);
  assert.equal(out.find((e) => e.data.id === "AP"), undefined);
  assert.deepEqual(
    out.filter((e) => e.group === "edges").map((e) => `${e.data.source}>${e.data.target}${e.data.assistant ? "*" : ""}`),
    ["CEO>FIN", "CEO>SAL", "SAL>EMEA", "CEO>ASS*"],
  );
  // a leaf in the list is not collapsed
  assert.equal(M.elements(t, ["AP"]).find((e) => e.data.id === "AP").data.collapsed, false);
});

test("OrgChart: toggle and reveal change the list of collapsed keys", () => {
  const t = M.tree(ROWS);
  assert.deepEqual(M.toggle("FIN", t, "SAL"), ["FIN", "SAL"]);
  assert.deepEqual(M.toggle("FIN, SAL", t, "FIN"), ["SAL"]);
  assert.deepEqual(M.toggle("", t, "AP"), [], "nobody reports to AP");
  assert.deepEqual(M.reveal("CEO,FIN,SAL", t, "AP"), ["SAL"]);
  assert.deepEqual(M.reveal("FIN", t, "CEO"), ["FIN"]);
  assert.deepEqual(M.list(" a, ,b,a "), ["a", "b"]);
});

test("OrgChart: the label, vacancies and the initials", () => {
  assert.equal(M.label({ NAME: "Anna Berg", TITLE: "CEO", UNIT: "Board" }), "Anna Berg\nCEO\nBoard");
  assert.equal(M.label({ VACANT: "X", TITLE: "Controller" }), "Vacant\nController");
  assert.equal(M.initials("Anna Berg"), "AB");
  assert.equal(M.initials("anna-maria van berg"), "AB");
  assert.equal(M.initials("Ola"), "OL");
  assert.equal(M.initials(""), "");
  const t = M.tree([{ KEY: "V", VACANT: true }]);
  assert.equal(M.elements(t, [])[0].data.vacant, true);
});

test("OrgChart: a picture is a data:image URL or an address of the same origin", () => {
  const base = "https://sap.example.com/sap/bc/z2ui5?sap-client=100";
  assert.equal(M.photo("data:image/png;base64,iVBOR", base), "data:image/png;base64,iVBOR");
  assert.equal(M.photo("data:text/html,<b>", base), "");
  assert.equal(M.photo("/pics/anna.jpg", base), "https://sap.example.com/pics/anna.jpg");
  assert.equal(M.photo("https://sap.example.com/a.png", base), "https://sap.example.com/a.png");
  assert.equal(M.photo("https://cdn.example.org/a.png", base), "");
  assert.equal(M.photo("javascript:alert(1)", base), "");
  assert.equal(M.photo("", base), "");
});

test("OrgChart: the initials and the ring are SVG pictures with nothing injected", () => {
  const svg = decodeURIComponent(M.initialsImage("<A>", "red\"/><script>", "#fff").split(",")[1]);
  assert.match(svg, /&lt;A&gt;/);
  assert.doesNotMatch(svg, /<script>/);
  assert.match(svg, /fill="#888"/);
  assert.match(M.ringImage("#ffffff"), /^data:image\/svg\+xml;charset=utf-8,/);
  assert.deepEqual(M.elements(M.tree(undefined), []), []);
});
