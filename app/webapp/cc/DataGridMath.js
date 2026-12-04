// z2ui5_cci.cc.DataGridMath - the columns of a DataGrid as Tabulator reads
// them, and what the user typed or pasted as the values ABAP sent.
//
// Pure: rows and texts in, plain objects out. tools/data-grid.test.mjs checks
// it without a browser - the column table, numbers with a decimal comma or a
// decimal point, the text Excel puts on the clipboard, which cells changed.
sap.ui.define([], () => {
  "use strict";

  const text = (value) => String(value ?? "").trim();

  // Tabulator writes a column title, a group header and what a formatter
  // returns as HTML
  const escapeHtml = (value) =>
    String(value ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");

  /**
   * An ABAP flag as it arrives: abap_bool as true or false, a character
   * field as X or blank, a text as true or false.
   */
  function flag(value) {
    if (value === true || value === 1) return true;
    const raw = text(value).toLowerCase();
    return raw === "x" || raw === "true" || raw === "1";
  }

  const TYPES = ["text", "number", "integer", "date", "boolean", "select"];
  const CALCS = ["sum", "avg", "count", "min", "max"];
  const ALIGNS = ["left", "center", "right"];

  /**
   * A width as Tabulator takes it: a number of pixels or a percentage. A
   * bare number and px are pixels, rem and em are 16 pixels each; anything
   * else is no width.
   */
  function width(value) {
    const raw = text(value).toLowerCase();
    const match = /^(\d+(?:\.\d+)?)(px|rem|em|%)?$/.exec(raw);
    if (!match) return undefined;
    const n = Number(match[1]);
    if (!(n > 0)) return undefined;
    if (match[2] === "%") return `${n}%`;
    if (match[2] === "rem" || match[2] === "em") return Math.round(n * 16);
    return Math.round(n);
  }

  /** A comma separated list: trimmed, empty entries dropped. */
  const list = (value) =>
    String(value ?? "")
      .split(",")
      .map((entry) => entry.trim())
      .filter(Boolean);

  /**
   * The column table of the app ([{ FIELD, TITLE, TYPE, EDITABLE, WIDTH,
   * MIN_WIDTH, FROZEN, ALIGN, DECIMALS, OPTIONS, CALC, HEADER_FILTER,
   * SUM_OF }]) as plain column specs. A row without a FIELD, and a second
   * row of the same FIELD, are left out. A column that is the sum of others
   * (SUM_OF) is a number and is never edited.
   */
  function columns(rows) {
    const seen = new Set();
    const out = [];
    (Array.isArray(rows) ? rows : []).forEach((row) => {
      const field = text(row?.FIELD);
      if (!field || seen.has(field)) return;
      seen.add(field);
      const sumOf = list(row?.SUM_OF).filter((name) => name !== field);
      let type = text(row?.TYPE).toLowerCase();
      if (!TYPES.includes(type)) type = "text";
      if (sumOf.length && type !== "integer") type = "number";
      const numeric = type === "number" || type === "integer";
      const decimals = Number.parseInt(row?.DECIMALS, 10);
      const calc = text(row?.CALC).toLowerCase();
      const align = text(row?.ALIGN).toLowerCase();
      out.push({
        field,
        title: text(row?.TITLE) || field,
        type,
        editable: flag(row?.EDITABLE) && !sumOf.length,
        width: width(row?.WIDTH),
        minWidth: width(row?.MIN_WIDTH),
        frozen: flag(row?.FROZEN),
        align: ALIGNS.includes(align) ? align : numeric ? "right" : type === "boolean" ? "center" : "left",
        decimals: type === "integer" ? 0 : Number.isFinite(decimals) && decimals >= 0 ? Math.min(decimals, 10) : numeric ? 2 : 0,
        options: list(row?.OPTIONS),
        calc: CALCS.includes(calc) ? calc : "",
        headerFilter: flag(row?.HEADER_FILTER),
        sumOf,
      });
    });
    return out;
  }

  /**
   * The decimal and the group separator of a locale (de: `,` and `.`),
   * through Intl; `.` and `,` where Intl does not know the locale.
   */
  function separators(locale) {
    const out = { decimal: ".", group: "," };
    try {
      new Intl.NumberFormat(locale || undefined).formatToParts(12345.6).forEach((part) => {
        if (part.type === "decimal") out.decimal = part.value;
        if (part.type === "group") out.group = part.value;
      });
    } catch (e) {
      // an unknown locale keeps the defaults
    }
    return out;
  }

  /**
   * A number as the user typed or pasted it, null for an empty text and
   * undefined for a text that is no number.
   *
   * Both separators in one text: the last one is the decimal separator
   * (1.234,56 and 1,234.56). One of them more than once: groups (1.234.567).
   * One of them once: the decimal separator of the locale is one; the group
   * separator of the locale before exactly three digits is a group, before
   * anything else a decimal separator - Excel of a German colleague pasted
   * into an English page still reads 12,5 as twelve and a half. Blanks, a
   * narrow no-break space and ' (Switzerland) group digits; a minus at the
   * end is SAP's way of writing a negative number.
   */
  function parseNumber(value, seps = { decimal: ".", group: "," }) {
    if (typeof value === "number") return Number.isFinite(value) ? value : undefined;
    let raw = text(value).replace(/[\s\u00a0\u202f'\u2019]/g, "");
    if (!raw) return null;
    let negative = false;
    if (/^\(.*\)$/.test(raw)) {
      negative = true;
      raw = raw.slice(1, -1);
    }
    if (raw.endsWith("-")) {
      negative = !negative;
      raw = raw.slice(0, -1);
    }
    if (raw.startsWith("-")) {
      negative = !negative;
      raw = raw.slice(1);
    } else if (raw.startsWith("+")) {
      raw = raw.slice(1);
    }
    if (!/^[\d.,]+$/.test(raw) || !/\d/.test(raw)) return undefined;
    const dots = (raw.match(/\./g) || []).length;
    const commas = (raw.match(/,/g) || []).length;
    let decimal = "";
    let group = "";
    if (dots && commas) {
      decimal = raw.lastIndexOf(".") > raw.lastIndexOf(",") ? "." : ",";
      group = decimal === "." ? "," : ".";
    } else if (dots + commas > 1) {
      group = dots ? "." : ",";
    } else if (dots + commas === 1) {
      const sep = dots ? "." : ",";
      if (sep !== seps.decimal && sep === seps.group && /^\d{1,3}[.,]\d{3}$/.test(raw)) group = sep;
      else decimal = sep;
    }
    const [whole, fraction, more] = decimal ? raw.split(decimal) : [raw];
    if (more !== undefined) return undefined;
    if (group && !(group === "." ? /^\d{1,3}(\.\d{3})*$/ : /^\d{1,3}(,\d{3})*$/).test(whole)) return undefined;
    if (fraction !== undefined && !/^\d*$/.test(fraction)) return undefined;
    const plain = `${group ? whole.split(group).join("") : whole}${fraction !== undefined ? `.${fraction}` : ""}`;
    const n = Number(plain);
    if (!Number.isFinite(n)) return undefined;
    return negative ? -n : n;
  }

  /** A number rounded to `decimals` places. */
  function round(value, decimals) {
    const factor = 10 ** Math.max(0, Math.min(decimals || 0, 10));
    return Math.round((value + Number.EPSILON * Math.sign(value)) * factor) / factor;
  }

  /** A number for the eye: grouped, with `decimals` places, in the locale. */
  function formatNumber(value, decimals, locale) {
    const n = typeof value === "number" ? value : parseNumber(value);
    if (n === null || n === undefined) return "";
    try {
      return new Intl.NumberFormat(locale || undefined, {
        minimumFractionDigits: decimals,
        maximumFractionDigits: decimals,
      }).format(n);
    } catch (e) {
      return n.toFixed(decimals);
    }
  }

  /**
   * A number as the editor and the clipboard show it: not grouped, with the
   * decimal separator of the locale - what Excel of the same locale reads.
   */
  function editText(value, seps = { decimal: "." }) {
    const n = typeof value === "number" ? value : parseNumber(value);
    if (n === null || n === undefined) return "";
    return String(n).replace(".", seps.decimal);
  }

  // The shapes a date arrives in from ABAP: 2026-12-04, or a DATS 20261204
  const ISO = /^(\d{4})-(\d{2})-(\d{2})$/;
  const DATS = /^(\d{4})(\d{2})(\d{2})$/;
  // and what a user types or Excel pastes: 4.12.2026, 04.12.26, 12/4/2026
  const DOTTED = /^(\d{1,2})\.(\d{1,2})\.(\d{2}|\d{4})$/;
  const SLASHED = /^(\d{1,2})\/(\d{1,2})\/(\d{2}|\d{4})$/;

  /**
   * Whether a locale writes the day before the month (de: 4.12.2026) - every
   * one but a few, among them en-US (12/4/2026).
   */
  function dayFirst(locale) {
    try {
      const parts = new Intl.DateTimeFormat(locale || undefined).formatToParts(new Date(2026, 11, 4));
      const day = parts.findIndex((part) => part.type === "day");
      const month = parts.findIndex((part) => part.type === "month");
      return day >= 0 && month >= 0 ? day < month : true;
    } catch (e) {
      return true;
    }
  }

  const pad = (n, size = 2) => String(n).padStart(size, "0");

  function valid(y, m, d) {
    const date = new Date(Date.UTC(y, m - 1, d));
    return y > 0 && date.getUTCMonth() === m - 1 && date.getUTCDate() === d;
  }

  const year = (y) => (y.length === 2 ? 2000 + Number(y) : Number(y));

  /**
   * A date as { y, m, d }, from the shapes ABAP sends and the ones a user
   * types: ISO, a DATS, day.month.year, and month/day/year - day/month/year
   * where `dayFirst` (any locale but the US one writes the day first). null
   * for an empty text, the initial DATS and anything that is no date.
   */
  function parseDate(value, dayFirst = false) {
    const raw = text(value);
    let match = ISO.exec(raw) || DATS.exec(raw);
    let y;
    let m;
    let d;
    if (match) [y, m, d] = [Number(match[1]), Number(match[2]), Number(match[3])];
    else if ((match = DOTTED.exec(raw))) [d, m, y] = [Number(match[1]), Number(match[2]), year(match[3])];
    else if ((match = SLASHED.exec(raw))) {
      y = year(match[3]);
      [m, d] = dayFirst ? [Number(match[2]), Number(match[1])] : [Number(match[1]), Number(match[2])];
    } else return null;
    return valid(y, m, d) ? { y, m, d } : null;
  }

  /** A date in the shape `like` has: a DATS stays compact, else ISO. */
  function formatDate(date, like) {
    if (!date) return DATS.test(text(like)) || text(like) === "00000000" ? "00000000" : "";
    const ymd = [pad(date.y, 4), pad(date.m), pad(date.d)];
    return DATS.test(text(like)) || text(like) === "00000000" ? ymd.join("") : ymd.join("-");
  }

  /** A date for the eye, in the locale. */
  function showDate(value, locale) {
    const date = parseDate(value);
    if (!date) return "";
    try {
      return new Date(date.y, date.m - 1, date.d).toLocaleDateString(locale || undefined, {
        year: "numeric",
        month: "2-digit",
        day: "2-digit",
      });
    } catch (e) {
      return formatDate(date, "");
    }
  }

  const TRUE = ["x", "true", "1", "yes", "y", "ja", "j", "wahr", "oui", "si", "\u2713", "\u2714"];
  const FALSE = ["", "false", "0", "no", "n", "nein", "falsch", "non", "-"];

  /** A flag a user typed or pasted; undefined for anything else. */
  function parseBoolean(value) {
    if (typeof value === "boolean") return value;
    const raw = text(value).toLowerCase();
    if (TRUE.includes(raw)) return true;
    if (FALSE.includes(raw)) return false;
    return undefined;
  }

  /**
   * A value of a column as the row holds it, in the shape the row had
   * (`like`): a number as a number, an integer rounded, a flag as true and
   * false or as X and blank, a date as ISO or as a DATS. { ok: false } for a
   * value that does not fit - the cell keeps what it had.
   */
  function toValue(column, value, like, seps, dayFirst) {
    switch (column.type) {
      case "number":
      case "integer": {
        const n = parseNumber(value, seps);
        if (n === undefined) return { ok: false };
        return { ok: true, value: n === null ? 0 : round(n, column.decimals) };
      }
      case "boolean": {
        const b = parseBoolean(value);
        if (b === undefined) return { ok: false };
        if (typeof like === "string") return { ok: true, value: b ? "X" : "" };
        return { ok: true, value: b };
      }
      case "date": {
        if (text(value) === "") return { ok: true, value: formatDate(null, like) };
        const date = parseDate(value, dayFirst);
        if (!date) return { ok: false };
        return { ok: true, value: formatDate(date, like) };
      }
      case "select": {
        const raw = text(value);
        if (!column.options.length || raw === "") return { ok: true, value: raw };
        const hit = column.options.find((option) => option.toLowerCase() === raw.toLowerCase());
        return hit === undefined ? { ok: false } : { ok: true, value: hit };
      }
      default:
        return { ok: true, value: value === null || value === undefined ? "" : String(value) };
    }
  }

  /**
   * The cells of a text on the clipboard: rows split at a line break, cells
   * at a tab, as Excel and LibreOffice copy a range. A cell in double quotes
   * may hold a tab, a line break and "" for a quote. The line break Excel
   * puts after the last row does not make an empty row.
   */
  function clipboardCells(value) {
    const raw = String(value ?? "").replace(/\r\n?/g, "\n");
    const rows = [];
    let row = [];
    let cell = "";
    let quoted = false;
    let start = true;
    for (let i = 0; i < raw.length; i += 1) {
      const char = raw[i];
      if (quoted) {
        if (char === '"' && raw[i + 1] === '"') {
          cell += '"';
          i += 1;
        } else if (char === '"') quoted = false;
        else cell += char;
        continue;
      }
      if (char === '"' && start) {
        quoted = true;
        start = false;
      } else if (char === "\t") {
        row.push(cell);
        cell = "";
        start = true;
      } else if (char === "\n") {
        row.push(cell);
        rows.push(row);
        row = [];
        cell = "";
        start = true;
      } else {
        cell += char;
        start = false;
      }
    }
    if (cell !== "" || row.length) {
      row.push(cell);
      rows.push(row);
    }
    return rows;
  }

  /**
   * What a paste writes: the cells of the clipboard laid onto the columns
   * from the one the selection starts in, one object per pasted row with a
   * value per editable column. A column that is not editable takes its cell
   * of the clipboard and keeps its value; a cell that does not fit its column
   * is left out. `columns` are the visible columns from the first one of the
   * selection on, `rows` the rows the paste reaches (their values give the
   * shape).
   */
  function pastePatches(cells, columns, likes, seps, dayFirst) {
    return cells.map((cellsOfRow, r) => {
      const patch = {};
      const like = likes[r % Math.max(likes.length, 1)] || {};
      columns.forEach((column, c) => {
        if (!column || !column.editable || c >= cellsOfRow.length) return;
        const result = toValue(column, cellsOfRow[c], like[column.field], seps, dayFirst);
        if (result.ok) patch[column.field] = result.value;
      });
      return patch;
    });
  }

  /** The sum of the numbers of `fields` in a row. */
  function rowSum(row, fields, decimals = 2) {
    const sum = fields.reduce((total, field) => {
      const n = parseNumber(row?.[field]);
      return total + (typeof n === "number" ? n : 0);
    }, 0);
    return round(sum, decimals);
  }

  const same = (a, b) => a === b || (a !== null && b !== null && typeof a === typeof b && JSON.stringify(a) === JSON.stringify(b));

  /**
   * The cells that differ between the bound rows and the rows of the grid:
   * [{ ROW, FIELD, OLD, NEW, value }], ROW counted from 1 like sy-tabix, OLD
   * and NEW as text, value the new value as the row holds it. `after` is a list of { index, values } - the index into
   * `before`, counted from 0. Only the fields of `fields` are compared.
   */
  function diff(before, after, fields) {
    const changes = [];
    after.forEach(({ index, values }) => {
      const row = before[index];
      if (!row) return;
      fields.forEach((field) => {
        if (!(field in values)) return;
        if (same(row[field], values[field])) return;
        changes.push({
          ROW: index + 1,
          FIELD: field,
          OLD: row[field] === undefined || row[field] === null ? "" : String(row[field]),
          NEW: values[field] === undefined || values[field] === null ? "" : String(values[field]),
          value: values[field],
        });
      });
    });
    return changes;
  }

  // how ABAP writes a number into JSON, when it writes one as text
  const ABAP_NUMBER = { decimal: ".", group: "" };

  /**
   * The values of the editable columns (`specs`) the grid holds for a row
   * (`data`) that differ from the bound row (`row`), in the row's shape. A
   * cell the grid did not touch is the value ABAP sent and is passed over,
   * and so is one that only looks different - 42000 for the "42000.00" of a
   * packed number sent as text.
   */
  function changedValues(specs, data, row, seps, dayFirst) {
    const values = {};
    specs.forEach((spec) => {
      const raw = data?.[spec.field];
      const was = row?.[spec.field];
      if (same(raw, was)) return;
      const result = toValue(spec, raw, was, seps, dayFirst);
      if (!result.ok) return;
      const prior = toValue(spec, was, was, ABAP_NUMBER, false);
      if (prior.ok && same(prior.value, result.value)) return;
      values[spec.field] = result.value;
    });
    return values;
  }

  /**
   * The bound rows with the changes applied, and every column that sums
   * others (SUM_OF) worked out again in a row that changed. A row that did
   * not change is the same object; the list is a new one.
   */
  function apply(rows, changes, columnSpecs) {
    const out = rows.slice();
    const touched = new Set();
    changes.forEach((change) => {
      const index = change.ROW - 1;
      if (!out[index]) return;
      if (!touched.has(index)) out[index] = { ...out[index] };
      touched.add(index);
      out[index][change.FIELD] = change.value;
    });
    const sums = columnSpecs.filter((column) => column.sumOf.length);
    touched.forEach((index) => {
      sums.forEach((column) => {
        out[index][column.field] = rowSum(out[index], column.sumOf, column.decimals);
      });
    });
    return out;
  }

  /**
   * The rows with every column that sums others worked out - what the grid
   * shows before the user changed anything.
   */
  function withSums(rows, columnSpecs) {
    const sums = columnSpecs.filter((column) => column.sumOf.length);
    if (!sums.length) return rows;
    return rows.map((row) => {
      const next = { ...row };
      sums.forEach((column) => {
        next[column.field] = rowSum(row, column.sumOf, column.decimals);
      });
      return next;
    });
  }

  /** The positions (from 1) of the rows whose `field` is set, comma separated. */
  function selected(rows, field) {
    if (!field) return "";
    return (Array.isArray(rows) ? rows : [])
      .map((row, i) => (flag(row?.[field]) ? i + 1 : 0))
      .filter(Boolean)
      .join(",");
  }

  /**
   * The rows with the selection of one row toggled, `field` in the shape it
   * has (true/false or X/blank). `single`: every other row is deselected.
   */
  function toggled(rows, index, field, single) {
    const list = Array.isArray(rows) ? rows : [];
    if (!list[index] || !field) return null;
    const value = (row, on) => (typeof row[field] === "string" ? (on ? "X" : "") : on);
    const on = !flag(list[index][field]);
    return list.map((row, i) => {
      if (i === index) return { ...row, [field]: value(row, on) };
      if (single && on && flag(row[field])) return { ...row, [field]: value(row, false) };
      return row;
    });
  }

  // --- rows added by a paste, and the history of what the user did ---------
  //
  // Tabulator's own history knows single cell edits only - a paste or a
  // Delete of a range, and rows added below the last one, are not in it, and
  // undoing them cell by cell would raise one change per cell. So the grid
  // keeps its own: every user action is one entry { at, added, cells } -
  // `at` the number of rows before it, `added` the rows it appended (as
  // they were appended, before its cells were written), `cells` the cells it
  // changed as { index, field, before, after } with the values the row
  // holds. Undo writes `before` back and drops the added rows; redo appends
  // them again and writes `after`.

  const DATS_LIKE = /^\d{8}$/;

  /** The initial value of a value in the shape it has. */
  function initial(value) {
    if (typeof value === "number") return 0;
    if (typeof value === "boolean") return false;
    if (Array.isArray(value)) return [];
    if (value === null || value === undefined) return value;
    if (typeof value === "object") {
      const out = {};
      Object.keys(value).forEach((key) => {
        out[key] = initial(value[key]);
      });
      return out;
    }
    // a DATS stays a DATS, as ABAP writes an initial one
    return DATS_LIKE.test(String(value)) ? "00000000" : "";
  }

  /**
   * A new row of the bound table: every component of the last row (the
   * shape of the table) with its initial value - 0, false, "", 00000000 for
   * a DATS -, a column the rows do not have yet by its type, and the field
   * of the check boxes unselected.
   */
  function blankRow(rows, specs, selectedField) {
    const list = Array.isArray(rows) ? rows : [];
    const like = list[list.length - 1];
    const row = like && typeof like === "object" ? initial(like) : {};
    (specs || []).forEach((spec) => {
      const numeric = spec.type === "number" || spec.type === "integer";
      // a packed number ABAP sent as text is 0 in a new row
      if (numeric && typeof row[spec.field] !== "number") row[spec.field] = 0;
      if (spec.field in row) return;
      row[spec.field] = spec.type === "boolean" ? false : "";
    });
    if (selectedField && !(selectedField in row)) row[selectedField] = false;
    return row;
  }

  /**
   * Whether a typed value differs from what the row holds - not 42000 from
   * the "42000.00" of a packed number ABAP sent as text.
   */
  function differs(spec, was, value) {
    if (same(was, value)) return false;
    const prior = toValue(spec, was, was, ABAP_NUMBER, false);
    return !(prior.ok && same(prior.value, value));
  }

  /**
   * The action of a paste: `targets` are the positions (from 0) in the
   * bound rows the clipboard is laid onto, top down - a position at or
   * after the end is a row to append (they follow the last row in order).
   * `columns` are the specs of the columns from the first one of the
   * selection on (null for one the grid does not know). The clipboard is
   * repeated over a range larger than it. A new row takes the pasted values
   * of its editable columns and keeps the initial value elsewhere.
   */
  function pasteAction(rows, targets, columns, cells, blank, seps, dayFirst) {
    const list = Array.isArray(rows) ? rows : [];
    const at = list.length;
    const action = { at, added: [], cells: [] };
    if (!cells.length) return action;
    const added = targets.filter((index) => index >= at).length;
    for (let i = 0; i < added; i += 1) action.added.push({ ...blank });
    const rowAt = (index) => (index < at ? list[index] : action.added[index - at]) || {};
    const repeated = targets.map((index, r) => {
      const source = cells[r % cells.length];
      return columns.map((column, c) => source[c % source.length]);
    });
    const patches = pastePatches(
      repeated,
      columns,
      targets.map((index) => rowAt(index)),
      seps,
      dayFirst,
    );
    targets.forEach((index, r) => {
      const row = rowAt(index);
      columns.forEach((spec) => {
        if (!spec || !(spec.field in patches[r])) return;
        const value = patches[r][spec.field];
        if (!differs(spec, row[spec.field], value)) return;
        action.cells.push({ index, field: spec.field, before: row[spec.field], after: value });
      });
    });
    return action;
  }

  /**
   * The action of the cells `diff` found ([{ ROW, FIELD, value }]) - an
   * edit, a Delete, a flag.
   */
  function changeAction(rows, changes) {
    const list = Array.isArray(rows) ? rows : [];
    return {
      at: list.length,
      added: [],
      cells: changes
        .filter((change) => list[change.ROW - 1])
        .map((change) => ({
          index: change.ROW - 1,
          field: change.FIELD,
          before: list[change.ROW - 1][change.FIELD],
          after: change.value,
        })),
    };
  }

  /** Whether an action changes anything. */
  const empty = (action) => !action || (!action.cells.length && !action.added.length);

  const asText = (value) => (value === undefined || value === null ? "" : String(value));

  /**
   * The bound rows after an action, or after undoing it (`undo`): { rows,
   * changes, added }. `changes` are the cells as `diff` names them ([{ ROW,
   * FIELD, OLD, NEW, value }]) - the cell of a new row with OLD empty, none
   * of a row the undo drops; `added` the rows appended, negative for rows
   * an undo dropped from the end. Columns that sum others are worked out
   * again in every row the action touched. The rows passed in are not
   * changed; a row the action did not touch is the same object.
   */
  function applyAction(rows, action, specs, undo = false) {
    const out = (Array.isArray(rows) ? rows : []).slice();
    const changes = [];
    const touched = new Set();
    if (empty(action)) return { rows: out, changes, added: 0 };
    const at = action.at;
    // rows that are not the ones the action saw: nothing is done
    if (out.length !== (undo ? at + action.added.length : at)) return { rows: out, changes, added: 0 };
    if (!undo) {
      action.added.forEach((row, i) => {
        out[at + i] = { ...row };
        touched.add(at + i);
      });
    }
    action.cells.forEach((cell) => {
      if (undo && cell.index >= at) return;
      if (!out[cell.index]) return;
      if (!touched.has(cell.index)) out[cell.index] = { ...out[cell.index] };
      touched.add(cell.index);
      const [from, to] = undo ? [cell.after, cell.before] : [cell.before, cell.after];
      out[cell.index][cell.field] = to;
      changes.push({
        ROW: cell.index + 1,
        FIELD: cell.field,
        OLD: cell.index >= at ? "" : asText(from),
        NEW: asText(to),
        value: to,
      });
    });
    if (undo && action.added.length) out.splice(at, action.added.length);
    const sums = (specs || []).filter((column) => column.sumOf.length);
    touched.forEach((index) => {
      if (!out[index]) return;
      sums.forEach((column) => {
        out[index][column.field] = rowSum(out[index], column.sumOf, column.decimals);
      });
    });
    return { rows: out, changes, added: undo ? 0 - action.added.length || 0 : action.added.length };
  }

  /**
   * The undo and redo stacks of a grid: `push` records a user action and
   * forgets what was undone, `undo` hands the last action back to be undone,
   * `redo` the last undone one to be done again; null when there is none.
   * At most `limit` actions are kept.
   */
  function actionHistory(limit = 100) {
    let done = [];
    let undone = [];
    return {
      push(action) {
        if (empty(action)) return;
        done.push(action);
        if (done.length > limit) done.shift();
        undone = [];
      },
      undo() {
        const action = done.pop();
        if (!action) return null;
        undone.push(action);
        return action;
      },
      redo() {
        const action = undone.pop();
        if (!action) return null;
        done.push(action);
        return action;
      },
      clear() {
        done = [];
        undone = [];
      },
      get canUndo() {
        return done.length > 0;
      },
      get canRedo() {
        return undone.length > 0;
      },
    };
  }

  /**
   * What a key does to the history: "undo" for Ctrl+Z (Cmd+Z), "redo" for
   * Ctrl+Y and Ctrl+Shift+Z, "" for any other key.
   */
  function historyKey(e) {
    if (!e || !(e.ctrlKey || e.metaKey) || e.altKey) return "";
    const key = String(e.key || "").toLowerCase();
    if (key === "z") return e.shiftKey ? "redo" : "undo";
    if (key === "y" && !e.shiftKey) return "redo";
    return "";
  }

  return {
    actionHistory,
    apply,
    applyAction,
    blankRow,
    changeAction,
    historyKey,
    pasteAction,
    changedValues,
    clipboardCells,
    columns,
    dayFirst,
    diff,
    editText,
    escapeHtml,
    flag,
    formatDate,
    formatNumber,
    list,
    parseBoolean,
    parseDate,
    parseNumber,
    pastePatches,
    round,
    rowSum,
    selected,
    separators,
    showDate,
    toValue,
    toggled,
    width,
    withSums,
    TYPES,
    CALCS,
  };
});
