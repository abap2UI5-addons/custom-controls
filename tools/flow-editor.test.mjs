// Tests for the FlowEditor control: app/webapp/cc/FlowEditorMath.js - the
// steps and links ABAP binds, the document Drawflow imports, and the rows
// ABAP gets back from what Drawflow exports after a step was moved, linked,
// unlinked or removed.
//
// What this cannot cover: Drawflow itself - tools/overlay-check draws a
// flow in Chromium, moves and links steps with the keyboard and the mouse.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("FlowEditorMath");

const NODES = [
  { KEY: "REQ", TITLE: "Purchase requisition", TEXT: "Requester", X: 40, Y: 120, START: true },
  { KEY: "CHK", TITLE: "Check budget", TEXT: "Controlling", STATE: "Information", X: 300, Y: 120, OUTPUTS: 2 },
  { KEY: "APP", TITLE: "Approve", TEXT: "Head of department", STATE: "Warning", X: 560, Y: 40 },
  { KEY: "REJ", TITLE: "Reject", STATE: "Error", X: 560, Y: 220, FINISH: "X" },
  { KEY: "CHK", TITLE: "duplicate" },
  { TITLE: "no key" },
];
const LINKS = [
  { FROM: "REQ", OUTPUT: 1, TO: "CHK", INPUT: 1 },
  { FROM: "CHK", OUTPUT: 1, TO: "APP", INPUT: 1 },
  { FROM: "CHK", OUTPUT: 2, TO: "REJ", INPUT: 1 },
  { FROM: "CHK", OUTPUT: 2, TO: "REJ", INPUT: 1 },
  { FROM: "CHK", OUTPUT: 3, TO: "APP" },
  { FROM: "APP", TO: "REQ" },
  { FROM: "APP", TO: "APP" },
  { FROM: "APP", TO: "NONE" },
];

test("FlowEditor: steps with a key, once, ports 1 to 8, none for a start and an end", () => {
  const steps = M.nodes(NODES);
  assert.deepEqual(steps.map((s) => s.key), ["REQ", "CHK", "APP", "REJ"]);
  assert.equal(steps[0].inputs, 0);
  assert.equal(steps[1].outputs, 2);
  assert.equal(steps[2].inputs, 1);
  assert.equal(steps[3].outputs, 0);
  assert.equal(M.nodes([{ KEY: "A", INPUTS: 99 }])[0].inputs, 8);
  assert.equal(M.nodes([{ KEY: "A", OUTPUTS: -1 }])[0].outputs, 1);
  assert.equal(M.nodes([{ KEY: "A", INPUTS: 0, OUTPUTS: 0, START: false, FINISH: "" }])[0].inputs, 1, "0 from ABAP is one");
  // without a position the steps stand in a grid
  const placed = M.nodes([{ KEY: "A" }, { KEY: "B" }]);
  assert.ok(placed[1].x > placed[0].x);
  assert.equal(M.nodes(null).length, 0);
});

test("FlowEditor: links between ports that exist, once, never to the step itself", () => {
  const edges = M.links(LINKS, M.nodes(NODES));
  assert.deepEqual(edges, [
    { from: "REQ", output: 1, to: "CHK", input: 1 },
    { from: "CHK", output: 1, to: "APP", input: 1 },
    { from: "CHK", output: 2, to: "REJ", input: 1 },
  ]);
  // APP -> REQ: REQ has no input
});

test("FlowEditor: the document Drawflow imports, and the class of a state", () => {
  const steps = M.nodes(NODES);
  const { doc, ids } = M.flowDocument(steps, M.links(LINKS, steps), (s) => `<b>${s.key}</b>`);
  assert.deepEqual(ids, { 1: "REQ", 2: "CHK", 3: "APP", 4: "REJ" });
  const data = doc.drawflow.Home.data;
  assert.equal(data[2].html, "<b>CHK</b>");
  assert.equal(data[2].class, "z2ui5CciFlowStep z2ui5CciFlowState-information");
  assert.equal(data[1].class, "z2ui5CciFlowStep");
  assert.deepEqual(Object.keys(data[1].inputs), []);
  assert.deepEqual(data[2].outputs.output_2.connections, [{ node: "4", output: "input_1" }]);
  assert.deepEqual(data[4].inputs.input_1.connections, [{ node: "2", input: "output_2" }]);
  assert.equal(data[3].pos_x, 560);
});

test("FlowEditor: the rows back - moved, a link added, a step removed", () => {
  const steps = M.nodes(NODES);
  const { doc, ids } = M.flowDocument(steps, M.links(LINKS, steps), () => "");
  const data = doc.drawflow.Home.data;
  // CHK moved
  data[2].pos_x = 320.4;
  data[2].pos_y = 100;
  // REJ removed, with its connection
  delete data[4];
  data[2].outputs.output_2.connections = [];
  // APP -> REQ? REQ has no input; APP linked back to CHK instead
  data[3].outputs.output_1.connections.push({ node: "2", output: "input_1" });
  const rows = M.rowsOf(doc, ids, NODES);
  assert.deepEqual(rows.nodes.map((r) => r.KEY), ["REQ", "CHK", "APP"]);
  assert.equal(rows.nodes[1].X, 320);
  assert.equal(rows.nodes[1].Y, 100);
  assert.equal(rows.nodes[1].TEXT, "Controlling", "the other fields of a row stay");
  assert.equal(rows.nodes[1].TITLE, "Check budget", "the first row of a key wins");
  assert.deepEqual(rows.links, [
    { FROM: "REQ", OUTPUT: 1, TO: "CHK", INPUT: 1 },
    { FROM: "CHK", OUTPUT: 1, TO: "APP", INPUT: 1 },
    { FROM: "APP", OUTPUT: 1, TO: "CHK", INPUT: 1 },
  ]);
});

test("FlowEditor: the signature changes with what is drawn, not with the order of fields", () => {
  const a = M.signature(NODES, LINKS);
  assert.equal(M.signature(NODES.map((r) => ({ ...r })), LINKS), a);
  assert.notEqual(M.signature(NODES.map((r) => (r.KEY === "APP" ? { ...r, X: 600 } : r)), LINKS), a);
  assert.notEqual(M.signature(NODES, LINKS.slice(1)), a);
  assert.equal(M.portOf("output_2"), 2);
  assert.equal(M.portOf("input_10"), 10);
});
