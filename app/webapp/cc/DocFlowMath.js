// z2ui5_cci.cc.DocFlowMath - the bound tables of a DocFlow as the elements
// Cytoscape.js draws.
//
// Pure: rows in, plain objects out. tools/doc-flow.test.mjs checks it without
// a browser - which node is kept, which edge is dropped, what a label says.
sap.ui.define([], () => {
  "use strict";

  const text = (value) => String(value ?? "").trim();

  /**
   * The three lines of a node: the type (with its icon text in front), the
   * title, the subtitle. Empty lines are left out.
   */
  function label(row) {
    const head = [text(row?.ICON), text(row?.TYPE)].filter(Boolean).join("  ");
    return [head, text(row?.TITLE), text(row?.SUBTITLE)].filter(Boolean).join("\n");
  }

  /**
   * The elements of the graph: one node per row with a key (the first row of
   * a key wins), one edge per row whose two ends are nodes. An edge to
   * nowhere is left out rather than failing the whole graph - Cytoscape
   * throws on it.
   *
   * `color` turns a row into the colour of its stripe (ThemeColor.ofRow).
   */
  function elements(nodes, edges, color = () => "") {
    const keys = new Set();
    const out = [];
    (Array.isArray(nodes) ? nodes : []).forEach((row) => {
      const key = text(row?.KEY);
      if (!key || keys.has(key)) return;
      keys.add(key);
      out.push({
        group: "nodes",
        data: {
          id: key,
          label: label(row),
          color: color(row),
          disabled: row?.DISABLED === true || row?.DISABLED === "X",
        },
      });
    });
    let count = 0;
    (Array.isArray(edges) ? edges : []).forEach((row) => {
      const from = text(row?.FROM);
      const to = text(row?.TO);
      if (!keys.has(from) || !keys.has(to) || from === to) return;
      count += 1;
      out.push({
        group: "edges",
        data: {
          // an id of its own, so that two edges between the same nodes are two
          id: `e${count}`,
          source: from,
          target: to,
          label: text(row?.LABEL),
          color: text(row?.COLOR) || (text(row?.STATE) ? color({ STATE: row.STATE }) : ""),
          dashed: row?.DASHED === true || row?.DASHED === "X",
        },
      });
    });
    return out;
  }

  /** dagre's rankDir from the control's direction: LR (default) or TB. */
  function rankDir(direction) {
    const value = text(direction).toUpperCase();
    return ["LR", "RL", "TB", "BT"].includes(value) ? value : "LR";
  }

  /** A text that says the same graph - to skip a layout nothing changed. */
  const signature = (list) => JSON.stringify(list);

  return { elements, label, rankDir, signature };
});
