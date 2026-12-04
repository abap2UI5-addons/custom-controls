// z2ui5_cci.cc.KanbanMath - the bound tables of a Kanban as the board it
// draws, and a card that was moved as the rows ABAP gets back.
//
// Pure: rows in, plain objects out. tools/kanban.test.mjs checks it without a
// browser - which card lands in which column, where a moved row goes, what a
// column header counts and when it says the limit is reached.
sap.ui.define([], () => {
  "use strict";

  const text = (value) => String(value ?? "").trim();

  // ABAP booleans arrive as true/false, as "X"/"" or not at all
  const flag = (value) => value === true || value === "X" || value === "true";

  // a WIP limit: a positive whole number, anything else is no limit
  function limit(value) {
    const n = Math.floor(Number(value));
    return Number.isFinite(n) && n > 0 ? n : 0;
  }

  // A colour of the app goes into a style attribute: a name, #hex, rgb( ),
  // var( ) - nothing that could end the declaration and start another one
  const cssColor = (value) => (/^[#\w\s(),.%+-]*$/.test(text(value)) ? text(value) : "");

  /** The tags of a card: a comma separated text as a list. */
  const tags = (value) =>
    text(value)
      .split(",")
      .map((entry) => entry.trim())
      .filter(Boolean);

  /**
   * The columns as the board draws them: one per row with a key, the first
   * row of a key wins.
   */
  function columns(rows) {
    const seen = new Set();
    const out = [];
    (Array.isArray(rows) ? rows : []).forEach((row) => {
      const key = text(row?.KEY);
      if (!key || seen.has(key)) return;
      seen.add(key);
      out.push({
        key,
        title: text(row?.TITLE) || key,
        info: text(row?.INFO),
        state: text(row?.STATE),
        color: cssColor(row?.COLOR),
        limit: limit(row?.LIMIT),
        collapsed: flag(row?.COLLAPSED),
      });
    });
    return out;
  }

  /**
   * The cards the board shows, in the order of the rows: a card with a key
   * (the first row of a key wins) in a column that exists. `rows` positions
   * the row of each card in the bound table, which is what move( ) changes.
   */
  function cards(rows, columnKeys) {
    const known = new Set(columnKeys);
    const seen = new Set();
    const out = [];
    (Array.isArray(rows) ? rows : []).forEach((row, index) => {
      const key = text(row?.KEY);
      const column = text(row?.COLUMN);
      if (!key || seen.has(key) || !known.has(column)) return;
      seen.add(key);
      out.push({
        key,
        column,
        row: index,
        title: text(row?.TITLE),
        subtitle: text(row?.SUBTITLE),
        text: text(row?.TEXT),
        info: text(row?.INFO),
        state: text(row?.STATE),
        color: cssColor(row?.COLOR),
        tags: tags(row?.TAGS),
        disabled: flag(row?.DISABLED),
      });
    });
    return out;
  }

  /**
   * The board: the columns, each with its cards in the order of the rows,
   * their count and how that count stands to the limit.
   */
  function board(columnRows, cardRows) {
    const cols = columns(columnRows);
    const list = cards(
      cardRows,
      cols.map((col) => col.key),
    );
    return cols.map((col) => {
      const own = list.filter((card) => card.column === col.key);
      return { ...col, cards: own, count: own.length, load: load(own.length, col.limit) };
    });
  }

  /**
   * How a count stands to a WIP limit: "" below it or without one,
   * "reached" at it, "exceeded" above it.
   */
  function load(count, max) {
    const n = limit(max);
    if (!n || count < n) return "";
    return count === n ? "reached" : "exceeded";
  }

  /** The count of a header: 3, or 3 / 4 with a limit. */
  const countText = (count, max) => (limit(max) ? `${count} / ${limit(max)}` : String(count));

  /**
   * The rows after the card `key` was dropped into column `to` at position
   * `index` among the cards that column shows (counted from 0, after the
   * move). The row is taken out and put in front of the card that is now at
   * that position - behind the last card of the column when there is none,
   * at the end of the table when the column was empty - with its COLUMN set.
   * Every other row stays as it is, in its order; the moved row is a copy.
   *
   * Returns { rows, from, to, index } or null when the card is unknown, the
   * column does not exist or nothing changed.
   */
  function move(cardRows, columnKeys, key, to, index) {
    const rows = Array.isArray(cardRows) ? cardRows : [];
    const target = text(to);
    if (!columnKeys.includes(target)) return null;
    const shown = cards(rows, columnKeys);
    const card = shown.find((entry) => entry.key === text(key));
    if (!card) return null;

    const before = shown.filter((entry) => entry.column === target && entry.key !== card.key);
    const at = Math.min(Math.max(Math.floor(Number(index)) || 0, 0), before.length);
    const oldAt = shown.filter((entry) => entry.column === card.column).findIndex((entry) => entry.key === card.key);
    if (card.column === target && oldAt === at) return null;

    const moved = { ...rows[card.row], COLUMN: target };
    const rest = rows.filter((row, i) => i !== card.row);
    // the position in `rest` of the row the card goes in front of / behind
    let insert;
    if (at < before.length) {
      const anchor = rows[before[at].row];
      insert = rest.indexOf(anchor);
    } else if (before.length) {
      insert = rest.indexOf(rows[before[before.length - 1].row]) + 1;
    } else {
      insert = rest.length;
    }
    rest.splice(insert, 0, moved);
    return { rows: rest, from: card.column, to: target, index: at };
  }

  /**
   * The column rows with COLLAPSED of `key` turned over, written the way the
   * row had it ("X"/"" for a text, true/false otherwise). null for an unknown
   * key.
   */
  function toggle(columnRows, key) {
    const rows = Array.isArray(columnRows) ? columnRows : [];
    const at = rows.findIndex((row) => text(row?.KEY) === text(key));
    if (at < 0) return null;
    const old = rows[at].COLLAPSED;
    const next = !flag(old);
    const value = typeof old === "string" ? (next ? "X" : "") : next;
    return rows.map((row, i) => (i === at ? { ...row, COLLAPSED: value } : row));
  }

  /**
   * Where a card goes with the keyboard: one step up or down in its column,
   * or into the column on the left or right (collapsed ones are skipped) at
   * the same position, at most behind the last card. null at an edge.
   */
  function step(boardColumns, key, direction) {
    const open = boardColumns.filter((col) => !col.collapsed);
    const c = open.findIndex((col) => col.cards.some((card) => card.key === key));
    if (c < 0) return null;
    const at = open[c].cards.findIndex((card) => card.key === key);
    if (direction === "up") return at > 0 ? { to: open[c].key, index: at - 1 } : null;
    if (direction === "down") return at < open[c].cards.length - 1 ? { to: open[c].key, index: at + 1 } : null;
    const next = open[c + (direction === "left" ? -1 : 1)];
    if (!next) return null;
    return { to: next.key, index: Math.min(at, next.cards.length) };
  }

  /** A text that says the same board - to skip a rendering nothing changed. */
  const signature = (columnRows, cardRows) => JSON.stringify(board(columnRows, cardRows));

  return { board, cards, columns, countText, cssColor, load, move, signature, step, tags, toggle };
});
