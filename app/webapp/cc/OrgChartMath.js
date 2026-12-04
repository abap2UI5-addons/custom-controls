// z2ui5_cci.cc.OrgChartMath - the bound table of an OrgChart as a tree, the
// part of it that is shown while subtrees are collapsed, and the elements
// Cytoscape.js draws, and where the keyboard focus goes from node to node.
//
// Pure: rows in, plain objects out. tools/org-chart.test.mjs checks it
// without a browser - roots, cycles and unknown parents, the count of direct
// reports, what a collapse hides, which picture a node may show, which node
// an arrow key reaches and what a screen reader hears.
sap.ui.define([], () => {
  "use strict";

  const text = (value) => String(value ?? "").trim();

  // ABAP booleans arrive as true/false, as "X"/"" or not at all
  const flag = (value) => value === true || value === "X" || value === "true";

  /** A comma separated list of keys as a list, each once. */
  const list = (value) => [
    ...new Set(
      text(value)
        .split(",")
        .map((entry) => entry.trim())
        .filter(Boolean),
    ),
  ];

  /**
   * The tree of the rows: `nodes` (key -> row, the first row of a key wins),
   * `parent` (key -> the key of its parent, "" for a root), `children` (key
   * -> keys, in the order of the rows), `roots` and `issues` - what was
   * repaired, for the console.
   *
   * A row whose PARENT is empty is a root; so is one whose parent is not in
   * the table, or is itself. A cycle (A reports to B, B to A) is cut where it
   * is found first in the order of the rows: that row becomes a root.
   */
  function tree(rows) {
    const nodes = new Map();
    const issues = [];
    (Array.isArray(rows) ? rows : []).forEach((row, index) => {
      const key = text(row?.KEY);
      if (!key) issues.push(`row ${index + 1} without a key`);
      else if (nodes.has(key)) issues.push(`duplicate key '${key}'`);
      else nodes.set(key, row);
    });
    const parent = new Map();
    nodes.forEach((row, key) => {
      const up = text(row?.PARENT);
      if (up && (up === key || !nodes.has(up))) {
        issues.push(`'${key}' reports to unknown '${up}'`);
        parent.set(key, "");
      } else parent.set(key, up);
    });
    nodes.forEach((row, key) => {
      const seen = new Set([key]);
      let at = parent.get(key);
      while (at) {
        if (at === key) {
          issues.push(`'${key}' is its own manager through a cycle`);
          parent.set(key, "");
          break;
        }
        // a cycle above this node, not through it: cut when its own row
        // comes
        if (seen.has(at)) break;
        seen.add(at);
        at = parent.get(at);
      }
    });
    const children = new Map([...nodes.keys()].map((key) => [key, []]));
    const roots = [];
    nodes.forEach((row, key) => {
      const up = parent.get(key);
      if (up) children.get(up).push(key);
      else roots.push(key);
    });
    return { nodes, parent, children, roots, issues };
  }

  /** The number of direct reports of a key. */
  const reports = (t, key) => (t.children.get(key) || []).length;

  /** The number of everybody below a key. */
  function headcount(t, key) {
    return (t.children.get(key) || []).reduce((sum, child) => sum + 1 + headcount(t, child), 0);
  }

  /**
   * The keys that are shown, from the roots down, in the order of the rows:
   * below a collapsed key nobody.
   */
  function visible(t, collapsed) {
    const closed = new Set(collapsed);
    const out = [];
    const walk = (key) => {
      out.push(key);
      if (closed.has(key)) return;
      t.children.get(key).forEach(walk);
    };
    t.roots.forEach(walk);
    return out;
  }

  /** The collapsed keys with `key` turned over - only a key with reports. */
  function toggle(collapsed, t, key) {
    const keys = list(collapsed);
    if (keys.includes(key)) return keys.filter((entry) => entry !== key);
    return reports(t, key) ? [...keys, key] : keys;
  }

  /** The collapsed keys without the ones above `key`, so that it is shown. */
  function reveal(collapsed, t, key) {
    const above = new Set();
    let at = t.parent.get(key);
    while (at && !above.has(at)) {
      above.add(at);
      at = t.parent.get(at);
    }
    return list(collapsed).filter((entry) => !above.has(entry));
  }

  /** Up to two letters for a node without a picture: Anna Berg -> AB. */
  function initials(name) {
    const words = text(name)
      .split(/[\s\-.,]+/)
      .filter(Boolean);
    if (!words.length) return "";
    const first = Array.from(words[0])[0] || "";
    const last = words.length > 1 ? Array.from(words[words.length - 1])[0] || "" : Array.from(words[0])[1] || "";
    return (first + last).toUpperCase();
  }

  /**
   * The picture a node may show: a data:image URL, or an address of the
   * same origin as `base` (the page). Anything else - another host, a
   * javascript: URL - is "" and the node shows its initials: the
   * Content-Security-Policy of the system allows no other host, and a canvas
   * with a picture of another origin is tainted.
   */
  function photo(value, base) {
    const raw = text(value);
    if (!raw) return "";
    if (/^data:image\/(png|jpe?g|gif|webp|svg\+xml)[;,]/i.test(raw)) return raw;
    if (/^data:/i.test(raw)) return "";
    try {
      const url = new URL(raw, base);
      const page = new URL(base);
      if (!/^https?:$/.test(url.protocol) || url.origin !== page.origin) return "";
      return url.href;
    } catch (e) {
      return "";
    }
  }

  const escapeXml = (value) =>
    String(value ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");

  // An SVG as a data URL - a picture Cytoscape draws like any other
  const svgUrl = (svg) => `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}`;

  // colours in an SVG attribute: no quote, no bracket of a tag
  const svgColor = (value) => (/^[#\w\s(),.%-]*$/.test(text(value)) ? text(value) : "#888");

  /** A round badge with the initials, as a picture. */
  function initialsImage(letters, background, foreground) {
    return svgUrl(
      `<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">` +
        `<circle cx="32" cy="32" r="32" fill="${svgColor(background)}"/>` +
        `<text x="32" y="32" dy=".35em" text-anchor="middle" font-family="Arial, Helvetica, sans-serif" ` +
        `font-size="26" font-weight="bold" fill="${svgColor(foreground)}">${escapeXml(letters)}</text></svg>`,
    );
  }

  /**
   * A square in the colour of the node with a round hole: laid over a photo
   * it makes the photo round.
   */
  function ringImage(color) {
    return svgUrl(
      `<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">` +
        `<path fill="${svgColor(color)}" fill-rule="evenodd" d="M0 0H64V64H0Z M32 0A32 32 0 1 0 32 64A32 32 0 1 0 32 0Z"/></svg>`,
    );
  }

  /** The lines of a node: the name (or "Vacant"), the position, the unit. */
  function label(row) {
    const name = flag(row?.VACANT) ? ["Vacant", text(row?.NAME)].filter(Boolean).join(" - ") : text(row?.NAME);
    return [name, text(row?.TITLE), text(row?.UNIT)].filter(Boolean).join("\n");
  }

  /**
   * The elements of the graph for the shown part of the tree: a node per
   * shown key with its label, picture, colour and the count of its direct
   * reports, an edge from each shown node to its parent.
   *
   * `look` turns a row into { color, photo, initials } - the colours are
   * the theme's and the pictures depend on the page, so the control
   * supplies them.
   */
  function elements(t, collapsed, look = () => ({})) {
    const closed = new Set(collapsed);
    const shown = visible(t, collapsed);
    const out = [];
    shown.forEach((key) => {
      const row = t.nodes.get(key);
      const extra = look(row) || {};
      out.push({
        group: "nodes",
        data: {
          id: key,
          label: label(row),
          color: extra.color || "",
          image: extra.image || "",
          vacant: flag(row?.VACANT),
          assistant: flag(row?.ASSISTANT),
          reports: reports(t, key),
          collapsed: closed.has(key) && reports(t, key) > 0,
        },
      });
    });
    shown.forEach((key) => {
      const up = t.parent.get(key);
      if (!up) return;
      out.push({
        group: "edges",
        data: { id: `e-${key}`, source: up, target: key, assistant: flag(t.nodes.get(key)?.ASSISTANT) },
      });
    });
    return out;
  }

  /** A text that says the same graph - to skip a layout nothing changed. */
  const signature = (value) => JSON.stringify(value);

  /**
   * The key the keyboard focus may stay on: `key` while it is shown, else
   * the nearest manager above it that is (its team was folded away), else
   * the first top - "" for an empty chart.
   */
  function focusable(t, collapsed, key) {
    const shown = new Set(visible(t, collapsed));
    let at = text(key);
    const seen = new Set();
    while (at && !seen.has(at)) {
      if (shown.has(at)) return at;
      seen.add(at);
      at = t.parent.get(at);
    }
    return t.roots[0] || "";
  }

  /**
   * Where an arrow key takes the focus from `key` in the shown part of the
   * tree: "up" to the manager, "down" to the first (leftmost) direct
   * report (none while the team is folded), "left" and "right" to the
   * previous and next colleague with the same manager (the tops are
   * colleagues), "home" to the first top, "end" to the last node shown. ""
   * when there is nowhere to go.
   *
   * `x` - the key's horizontal place on the screen, when the control knows
   * it - orders the reports and the colleagues the way the layout drew
   * them; without it they keep the order of the rows.
   */
  function navigate(t, collapsed, key, direction, x) {
    const shown = visible(t, collapsed);
    const from = focusable(t, collapsed, key);
    if (!from) return "";
    if (direction === "home") return shown[0];
    if (direction === "end") return shown[shown.length - 1];
    // keys in the order of the screen when it is known, else of the rows
    const order = (keys) => {
      if (typeof x !== "function") return keys;
      const place = new Map(keys.map((entry, i) => [entry, [Number(x(entry)) || 0, i]]));
      return keys.slice().sort((a, b) => place.get(a)[0] - place.get(b)[0] || place.get(a)[1] - place.get(b)[1]);
    };
    if (direction === "up") return t.parent.get(from) || "";
    if (direction === "down") {
      if (new Set(collapsed).has(from)) return "";
      return order(t.children.get(from) || [])[0] || "";
    }
    if (direction !== "left" && direction !== "right") return "";
    const up = t.parent.get(from);
    const mates = order(up ? t.children.get(up) : t.roots);
    const at = mates.indexOf(from);
    return mates[at + (direction === "left" ? -1 : 1)] || "";
  }

  /**
   * What a screen reader says about a node: its name (or Vacant), title and
   * unit, how many report to it directly and whether that team is folded.
   */
  function describe(t, collapsed, key) {
    const row = t.nodes.get(text(key));
    if (!row) return "";
    const n = reports(t, text(key));
    const parts = label(row).split("\n");
    parts.push(n === 1 ? "1 direct report" : n ? `${n} direct reports` : "no direct reports");
    if (n) parts.push(new Set(collapsed).has(text(key)) ? "folded" : "open");
    return parts.join(", ");
  }

  return {
    describe,
    elements,
    flag,
    focusable,
    headcount,
    initials,
    initialsImage,
    label,
    list,
    navigate,
    photo,
    reports,
    reveal,
    ringImage,
    signature,
    toggle,
    tree,
    visible,
  };
});
