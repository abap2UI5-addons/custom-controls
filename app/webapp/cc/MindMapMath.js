// z2ui5_cci.cc.MindMapMath - what the MindMap control decides around Mind
// Elixir: the tree of topics from the flat rows ABAP binds, and the rows ABAP
// gets back after a topic was added, renamed, moved or removed.
//
// Pure: rows in, plain objects out. tools/mind-map.test.mjs checks it in
// Node.
sap.ui.define([], () => {
  "use strict";

  const text = (value) => String(value ?? "").trim();
  const flag = (value) => value === true || value === "X" || value === "true";

  // the value states and the colour of their text
  const STATES = {
    success: "var(--sapPositiveTextColor,#107e3e)",
    warning: "var(--sapCriticalTextColor,#e9730c)",
    error: "var(--sapNegativeTextColor,#bb0000)",
    information: "var(--sapInformativeTextColor,#0a6ed1)",
  };

  /**
   * The tree Mind Elixir draws, from rows [{ KEY, PARENT, TOPIC, STATE,
   * TAGS, COLLAPSED }]: the first row without a parent (or whose parent is
   * not in the table) is the root; every other row hangs under its parent
   * in the order of the rows - under the root when its parent is missing or
   * it would close a circle. A key comes once (the first row wins). Only
   * what is text goes in: no picture, no link, no HTML.
   *
   * @returns {{ topic, id, children, ... } | null} null for no rows
   */
  function tree(rows) {
    const list = [];
    const byKey = new Map();
    (Array.isArray(rows) ? rows : []).forEach((row) => {
      const key = text(row?.KEY);
      if (!key || byKey.has(key)) return;
      const node = {
        id: key,
        topic: text(row.TOPIC) || key,
        expanded: !flag(row.COLLAPSED),
        children: [],
      };
      const state = STATES[text(row.STATE).toLowerCase()];
      if (state) node.style = { color: state };
      const tags = text(row.TAGS)
        .split(",")
        .map((tag) => tag.trim())
        .filter(Boolean);
      if (tags.length) node.tags = tags;
      byKey.set(key, node);
      list.push({ key, parent: text(row.PARENT), node });
    });
    if (!list.length) return null;
    const root = (list.find((entry) => !entry.parent || !byKey.has(entry.parent)) || list[0]).node;
    const parentOf = new Map();
    list.forEach((entry) => {
      if (entry.node === root) return;
      let parent = byKey.get(entry.parent) || root;
      // a circle: walking up from the parent reaches this node
      for (let up = parent; up && up !== root; up = parentOf.get(up)) {
        if (up === entry.node) {
          parent = root;
          break;
        }
      }
      parentOf.set(entry.node, parent);
    });
    list.forEach((entry) => {
      const parent = parentOf.get(entry.node);
      if (parent) parent.children.push(entry.node);
    });
    return root;
  }

  /**
   * The rows ABAP gets back from the tree Mind Elixir holds now: one per
   * topic, the root first, then depth first in the order shown - each the
   * row it was bound as (STATE and anything else kept) with KEY, PARENT,
   * TOPIC and COLLAPSED as they are now. A topic the user added is a new row
   * with the key Mind Elixir gave it.
   */
  function rowsOf(nodeData, boundRows) {
    const before = new Map();
    (Array.isArray(boundRows) ? boundRows : []).forEach((row) => {
      const key = text(row?.KEY);
      if (key && !before.has(key)) before.set(key, row);
    });
    const out = [];
    const walk = (node, parent) => {
      if (!node) return;
      const key = text(node.id);
      const row = before.get(key) || {};
      out.push({ ...row, KEY: key, PARENT: parent, TOPIC: text(node.topic), COLLAPSED: node.expanded === false });
      (node.children || []).forEach((child) => walk(child, key));
    };
    walk(nodeData, "");
    return out;
  }

  /** A string that changes when anything drawn changes - rows from the server compared with what is drawn. */
  function signature(rows) {
    return JSON.stringify(tree(rows));
  }

  /**
   * The key an operation of Mind Elixir is about: the topic added, renamed,
   * folded, or the first of those moved or removed ({ name, target } -
   * target is a topic or a list of them).
   */
  function keyOf(operation) {
    const target = operation?.target;
    if (!target) return "";
    return text(Array.isArray(target) ? target[0]?.id : target.id);
  }

  // what the operations of Mind Elixir are for ABAP; the others (arrows,
  // summaries, the start of an edit) change nothing it binds
  const KINDS = {
    addChild: "add",
    insertSibling: "add",
    insertParent: "add",
    copyNodes: "add",
    finishEdit: "rename",
    moveNodesIn: "move",
    moveNodesBefore: "move",
    moveNodesAfter: "move",
    removeNodes: "remove",
    expandNode: "fold",
    collapseNode: "fold",
  };

  /** The kind of change an operation is for ABAP, or "" for none. */
  function kindOf(operation) {
    return KINDS[operation?.name] || "";
  }

  return { STATES, keyOf, kindOf, rowsOf, signature, tree };
});
