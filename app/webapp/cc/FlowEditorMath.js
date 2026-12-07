// z2ui5_cci.cc.FlowEditorMath - what the FlowEditor control decides around
// Drawflow: the steps and links ABAP binds as rows, the document Drawflow
// imports, and the rows ABAP gets back after a step was moved, linked,
// unlinked or removed.
//
// Pure: rows in, plain objects out. tools/flow-editor.test.mjs checks it in
// Node, against the Drawflow of node_modules too.
sap.ui.define([], () => {
  "use strict";

  const MAX_PORTS = 8;
  const MODULE = "Home";

  const text = (value) => String(value ?? "").trim();
  const int = (value, fallback) => {
    const n = Math.round(Number(value));
    return Number.isFinite(n) ? n : fallback;
  };
  // 1 to 8; 0 or nothing is 1
  const ports = (value) => Math.min(MAX_PORTS, Math.max(1, int(value, 1) || 1));
  const flag = (value) => value === true || value === "X" || value === "true";

  /**
   * The steps: [{ KEY, TITLE, TEXT, STATE, X, Y, INPUTS, OUTPUTS, START,
   * FINISH }] with a key (the first row of a key wins), whole positions, 1 to
   * 8 inputs and outputs (0 or nothing: 1) - none at all for a START (no
   * input) and a FINISH (no output). `row` is the index of the row.
   */
  function nodes(rows) {
    const seen = new Set();
    const out = [];
    (Array.isArray(rows) ? rows : []).forEach((row, index) => {
      const key = text(row?.KEY);
      if (!key || seen.has(key)) return;
      seen.add(key);
      out.push({
        key,
        title: text(row.TITLE) || key,
        text: text(row.TEXT),
        state: text(row.STATE),
        x: int(row.X, 40 + (out.length % 4) * 240),
        y: int(row.Y, 40 + Math.floor(out.length / 4) * 160),
        inputs: flag(row.START) ? 0 : ports(row.INPUTS),
        outputs: flag(row.FINISH) ? 0 : ports(row.OUTPUTS),
        row: index,
      });
    });
    return out;
  }

  /**
   * The links: [{ FROM, OUTPUT, TO, INPUT }] between steps that exist, from
   * an output to an input they have (counted from 1, 1 when not given), each
   * once, never from a step to itself.
   */
  function links(rows, steps) {
    const byKey = new Map(steps.map((step) => [step.key, step]));
    const seen = new Set();
    const out = [];
    (Array.isArray(rows) ? rows : []).forEach((row) => {
      const from = byKey.get(text(row?.FROM));
      const to = byKey.get(text(row?.TO));
      if (!from || !to || from === to) return;
      const output = int(row.OUTPUT, 1) || 1;
      const input = int(row.INPUT, 1) || 1;
      if (output < 1 || output > from.outputs || input < 1 || input > to.inputs) return;
      const id = `${from.key}\u0000${output}\u0000${to.key}\u0000${input}`;
      if (seen.has(id)) return;
      seen.add(id);
      out.push({ from: from.key, output, to: to.key, input });
    });
    return out;
  }

  /**
   * The document Drawflow imports: a node per step, numbered from 1 in the
   * order of the rows, with the HTML `html(step)` gives, and the links as
   * its connections. Returns { doc, ids } - ids: Drawflow id -> key.
   */
  function flowDocument(steps, edges, html) {
    const idOf = new Map(steps.map((step, i) => [step.key, String(i + 1)]));
    const ids = {};
    const data = {};
    steps.forEach((step) => {
      const id = idOf.get(step.key);
      ids[id] = step.key;
      const inputs = {};
      const outputs = {};
      for (let i = 1; i <= step.inputs; i += 1) inputs[`input_${i}`] = { connections: [] };
      for (let i = 1; i <= step.outputs; i += 1) outputs[`output_${i}`] = { connections: [] };
      data[id] = {
        id: Number(id),
        name: "step",
        data: { key: step.key },
        class: classOf(step),
        html: html(step),
        typenode: false,
        inputs,
        outputs,
        pos_x: step.x,
        pos_y: step.y,
      };
    });
    edges.forEach((edge) => {
      const from = idOf.get(edge.from);
      const to = idOf.get(edge.to);
      data[from].outputs[`output_${edge.output}`].connections.push({ node: to, output: `input_${edge.input}` });
      data[to].inputs[`input_${edge.input}`].connections.push({ node: from, input: `output_${edge.output}` });
    });
    return { doc: { drawflow: { [MODULE]: { data } } }, ids };
  }

  // the class of a node: one of the value states, for its colour
  const STATES = ["success", "warning", "error", "information"];
  function classOf(step) {
    const state = step.state.toLowerCase();
    return `z2ui5CciFlowStep${STATES.includes(state) ? ` z2ui5CciFlowState-${state}` : ""}`;
  }

  /**
   * The rows ABAP gets back from what Drawflow exports: the step rows as
   * they were bound - each with X and Y where the step is now, without the
   * steps that were removed - and the links as they are now, in the order
   * of their steps.
   */
  function rowsOf(exported, ids, stepRows) {
    const data = exported?.drawflow?.[MODULE]?.data || {};
    const at = new Map();
    Object.values(data).forEach((node) => {
      const key = ids[String(node.id)] ?? text(node.data?.key);
      if (key) at.set(key, node);
    });
    const kept = new Set();
    const nodeRows = [];
    (Array.isArray(stepRows) ? stepRows : []).forEach((row) => {
      const key = text(row?.KEY);
      const node = at.get(key);
      if (!node || kept.has(key)) return;
      kept.add(key);
      nodeRows.push({ ...row, X: Math.round(Number(node.pos_x) || 0), Y: Math.round(Number(node.pos_y) || 0) });
    });
    const linkRows = [];
    nodeRows.forEach((row) => {
      const node = at.get(text(row.KEY));
      Object.entries(node.outputs || {}).forEach(([port, { connections = [] } = {}]) => {
        connections.forEach((connection) => {
          const to = ids[String(connection.node)];
          if (!to || !kept.has(to)) return;
          linkRows.push({
            FROM: text(row.KEY),
            OUTPUT: int(port.replace("output_", ""), 1),
            TO: to,
            INPUT: int(String(connection.output).replace("input_", ""), 1),
          });
        });
      });
    });
    return { nodes: nodeRows, links: linkRows };
  }

  /** A string that changes when anything drawn changes - rows from the server compared with what is drawn. */
  function signature(stepRows, linkRows) {
    const steps = nodes(stepRows);
    return JSON.stringify([steps.map(({ row, ...step }) => step), links(linkRows, steps)]);
  }

  /** The port name Drawflow uses ("output_2") as its number. */
  function portOf(name) {
    return int(String(name ?? "").replace(/^(input|output)_/, ""), 0);
  }

  return { MAX_PORTS, MODULE, classOf, flowDocument, links, nodes, portOf, rowsOf, signature };
});
