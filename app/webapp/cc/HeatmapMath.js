// z2ui5_cci.cc.HeatmapMath - the arithmetic behind the Heatmap control.
//
// Pure functions of plain rows: which cell sits where, how strong its colour
// is, what the scale runs from and to. tools/heatmap.test.mjs checks them
// without a browser.
//
// (The test lives under tools/ rather than next to this file because
// everything under app/webapp/cc/ is generated into ABAP by app2abap.)
sap.ui.define([], () => {
  "use strict";

  // ABAP sends numbers, but a packed number may arrive as a string and an
  // initial value does not arrive at all (omit_initial drops it).
  const num = (value, fallback = 0) => {
    const parsed = typeof value === "number" ? value : Number.parseFloat(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  };

  // A limit travels as text, so that 0 survives: empty means "from the data".
  const limitOf = (value) => {
    if (value === undefined || value === null || String(value).trim() === "") return undefined;
    const n = Number(value);
    return Number.isFinite(n) ? n : undefined;
  };

  /** An axis entry: a row of the bound table, or a plain string. */
  const axisEntry = (entry) => {
    if (entry !== null && typeof entry === "object") {
      const key = String(entry.KEY ?? "");
      const text = String(entry.TEXT ?? "");
      return { key, text: text === "" ? key : text };
    }
    return { key: String(entry ?? ""), text: String(entry ?? "") };
  };

  /** The axes as [{ key, text }]; entries without a key are left out. */
  const axis = (entries) =>
    (entries || []).map(axisEntry).filter((entry) => entry.key !== "");

  /**
   * What the scale runs from and to: the limits the app gave, else the
   * smallest and the largest value of the cells. A scale of no width (one
   * value everywhere) still has to divide.
   */
  function range(cells, min, max) {
    const values = (cells || []).map((cell) => num(cell?.VALUE, NaN)).filter(Number.isFinite);
    const low = limitOf(min) ?? (values.length ? Math.min(...values) : 0);
    const high = limitOf(max) ?? (values.length ? Math.max(...values) : 0);
    return { min: low, max: high > low ? high : low };
  }

  /** The share of the scale a value stands for, 0 to 1. */
  function share(value, scale) {
    const width = scale.max - scale.min;
    if (!(width > 0)) return num(value, NaN) >= scale.max && Number.isFinite(num(value, NaN)) ? 1 : 0;
    return Math.min(Math.max((num(value) - scale.min) / width, 0), 1);
  }

  /**
   * The grid as the renderer draws it: one entry per row and column, with
   * the cell the app sent for it or none. A cell that names an unknown row or
   * column is dropped; of two cells for the same place the last one wins.
   *
   * @returns {{rows, columns, scale, grid: Array<Array<object|null>>}}
   */
  function layout(rows, columns, cells, min, max) {
    const rowAxis = axis(rows);
    const columnAxis = axis(columns);
    const scale = range(cells, min, max);

    const rowAt = new Map(rowAxis.map((entry, index) => [entry.key, index]));
    const columnAt = new Map(columnAxis.map((entry, index) => [entry.key, index]));
    const grid = rowAxis.map(() => columnAxis.map(() => null));

    (cells || []).forEach((cell, index) => {
      const r = rowAt.get(String(cell?.ROW ?? ""));
      const c = columnAt.get(String(cell?.COLUMN ?? ""));
      if (r === undefined || c === undefined) return;
      const value = num(cell.VALUE, NaN);
      grid[r][c] = {
        index,
        row: rowAxis[r].key,
        column: columnAxis[c].key,
        value: Number.isFinite(value) ? value : null,
        share: Number.isFinite(value) ? share(value, scale) : 0,
        text: String(cell.TEXT ?? ""),
        color: String(cell.COLOR ?? "").trim(),
      };
    });

    return { rows: rowAxis, columns: columnAxis, scale, grid };
  }

  /**
   * What a cell shows: its own TEXT, else its value - a whole number as it
   * is, a fraction with one decimal.
   */
  function label(cell) {
    if (!cell) return "";
    if (cell.text) return cell.text;
    if (cell.value === null) return "";
    return Number.isInteger(cell.value) ? String(cell.value) : cell.value.toFixed(1);
  }

  return { axis, label, layout, num, range, share };
});
