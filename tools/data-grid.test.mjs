// Tests for the DataGrid control: app/webapp/cc/DataGridMath.js - the
// column table, numbers with a decimal comma or point, the text Excel puts
// on the clipboard, which cells changed and what goes back into the rows.
//
// What this cannot cover: Tabulator's drawing, the keyboard and a real paste
// - tools/overlay-check.html drives those in a browser.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("DataGridMath");
const DE = { decimal: ",", group: "." };
const EN = { decimal: ".", group: "," };

test("DataGrid: the column table becomes column specs", () => {
  const specs = M.columns([
    { FIELD: "KOSTL", TITLE: "Cost centre", TYPE: "text", FROZEN: true, WIDTH: "8rem" },
    { FIELD: "M01", TITLE: "Jan", TYPE: "number", EDITABLE: "X", DECIMALS: 0, CALC: "SUM", HEADER_FILTER: true },
    { FIELD: "TOTAL", TITLE: "Total", SUM_OF: "M01,M02,TOTAL", EDITABLE: true },
    { FIELD: "OK", TYPE: "boolean", EDITABLE: true },
    { FIELD: "PRIO", TYPE: "select", OPTIONS: "A, B,,C", EDITABLE: true },
    { FIELD: "M01", TITLE: "twice" },
    { TITLE: "no field" },
    { FIELD: "X", TYPE: "chart", ALIGN: "middle", WIDTH: "wide", CALC: "median" },
  ]);
  assert.deepEqual(
    specs.map((spec) => spec.field),
    ["KOSTL", "M01", "TOTAL", "OK", "PRIO", "X"],
  );
  const [kostl, m01, total, ok, prio, x] = specs;
  assert.equal(kostl.width, 128);
  assert.equal(kostl.frozen, true);
  assert.equal(kostl.editable, false);
  assert.equal(kostl.align, "left");
  assert.equal(m01.editable, true);
  assert.equal(m01.decimals, 0);
  assert.equal(m01.calc, "sum");
  assert.equal(m01.align, "right");
  assert.equal(m01.headerFilter, true);
  assert.equal(total.type, "number", "a sum is a number");
  assert.equal(total.editable, false, "a sum is never edited");
  assert.deepEqual(total.sumOf, ["M01", "M02"], "not the sum of itself");
  assert.equal(total.decimals, 2);
  assert.equal(ok.align, "center");
  assert.deepEqual(prio.options, ["A", "B", "C"]);
  assert.equal(x.type, "text");
  assert.equal(x.align, "left");
  assert.equal(x.width, undefined);
  assert.equal(x.calc, "");
  assert.equal(x.title, "X", "the field is the title when there is none");
});

test("DataGrid: widths in pixels, rem and percent", () => {
  assert.equal(M.width("120"), 120);
  assert.equal(M.width("120px"), 120);
  assert.equal(M.width("6rem"), 96);
  assert.equal(M.width("20%"), "20%");
  assert.equal(M.width(""), undefined);
  assert.equal(M.width("0"), undefined);
  assert.equal(M.width("auto"), undefined);
});

test("DataGrid: a number with a decimal comma or a decimal point", () => {
  assert.equal(M.parseNumber("1.234,56", DE), 1234.56);
  assert.equal(M.parseNumber("1,234.56", DE), 1234.56, "both separators: the last one is the decimal");
  assert.equal(M.parseNumber("1.234,56", EN), 1234.56);
  assert.equal(M.parseNumber("12,5", DE), 12.5);
  assert.equal(M.parseNumber("12,5", EN), 12.5, "a German value pasted into an English page");
  assert.equal(M.parseNumber("1,234", EN), 1234, "a group before three digits in English");
  assert.equal(M.parseNumber("1.234", DE), 1234, "a group before three digits in German");
  assert.equal(M.parseNumber("1.234", EN), 1.234, "the decimal point of the locale");
  assert.equal(M.parseNumber("1.234.567", DE), 1234567);
  assert.equal(M.parseNumber("1,234,567.5", EN), 1234567.5);
  assert.equal(M.parseNumber("1 234,5", DE), 1234.5, "a blank groups");
  assert.equal(M.parseNumber("1 234,5", DE), 1234.5, "a no-break space groups");
  assert.equal(M.parseNumber("1'234.50", EN), 1234.5, "an apostrophe groups (Switzerland)");
  assert.equal(M.parseNumber("1.234,56-", DE), -1234.56, "SAP's minus at the end");
  assert.equal(M.parseNumber("-12", DE), -12);
  assert.equal(M.parseNumber("(12)", DE), -12);
  assert.equal(M.parseNumber("+7", DE), 7);
  assert.equal(M.parseNumber(",5", DE), 0.5);
  assert.equal(M.parseNumber(42, DE), 42);
  assert.equal(M.parseNumber("", DE), null);
  assert.equal(M.parseNumber("   ", DE), null);
  assert.equal(M.parseNumber("abc", DE), undefined);
  assert.equal(M.parseNumber("12a", DE), undefined);
  assert.equal(M.parseNumber("1,2,3.4", EN), undefined);
  assert.equal(M.parseNumber("1.2,3,4", DE), undefined);
  assert.equal(M.parseNumber("12.34.5", DE), undefined);
  assert.equal(M.parseNumber("-", DE), undefined);
});

test("DataGrid: the separators of a locale, numbers for the eye and for the editor", () => {
  assert.deepEqual(M.separators("de-DE"), { decimal: ",", group: "." });
  assert.deepEqual(M.separators("en-US"), { decimal: ".", group: "," });
  assert.equal(M.formatNumber(1234.5, 2, "de-DE"), "1.234,50");
  assert.equal(M.formatNumber("1234.5", 0, "en-US"), "1,235");
  assert.equal(M.formatNumber("", 2, "de-DE"), "");
  assert.equal(M.editText(1234.5, DE), "1234,5");
  assert.equal(M.editText(-3, DE), "-3");
  assert.equal(M.editText(null, DE), "");
  assert.equal(M.round(0.1 + 0.2, 2), 0.3);
  assert.equal(M.round(1.005, 2), 1.01);
  assert.equal(M.dayFirst("de-DE"), true);
  assert.equal(M.dayFirst("en-US"), false);
});

test("DataGrid: dates from ABAP, typed and pasted, written back in their shape", () => {
  assert.deepEqual(M.parseDate("2026-12-04"), { y: 2026, m: 12, d: 4 });
  assert.deepEqual(M.parseDate("20261204"), { y: 2026, m: 12, d: 4 });
  assert.deepEqual(M.parseDate("4.12.2026"), { y: 2026, m: 12, d: 4 });
  assert.deepEqual(M.parseDate("04.12.26"), { y: 2026, m: 12, d: 4 });
  assert.deepEqual(M.parseDate("12/4/2026"), { y: 2026, m: 12, d: 4 });
  assert.deepEqual(M.parseDate("4/12/2026", true), { y: 2026, m: 12, d: 4 });
  assert.equal(M.parseDate("00000000"), null);
  assert.equal(M.parseDate("2026-02-30"), null);
  assert.equal(M.parseDate("tomorrow"), null);
  const date = { y: 2026, m: 1, d: 9 };
  assert.equal(M.formatDate(date, "2025-05-05"), "2026-01-09");
  assert.equal(M.formatDate(date, "20250505"), "20260109");
  assert.equal(M.formatDate(date, "00000000"), "20260109");
  assert.equal(M.formatDate(null, "20250505"), "00000000");
  assert.equal(M.formatDate(null, "2025-05-05"), "");
});

test("DataGrid: a value in the shape of the row, or no value", () => {
  const num = { type: "number", decimals: 2, options: [] };
  const int = { type: "integer", decimals: 0, options: [] };
  const bool = { type: "boolean", options: [] };
  const date = { type: "date", options: [] };
  const sel = { type: "select", options: ["Open", "Done"] };
  const txt = { type: "text", options: [] };
  assert.deepEqual(M.toValue(num, "1.234,567", 0, DE), { ok: true, value: 1234.57 });
  assert.deepEqual(M.toValue(num, "", 5, DE), { ok: true, value: 0 }, "an emptied number is 0, as in ABAP");
  assert.deepEqual(M.toValue(num, "n/a", 5, DE), { ok: false });
  assert.deepEqual(M.toValue(int, "7,6", 0, DE), { ok: true, value: 8 });
  assert.deepEqual(M.toValue(bool, "x", "", DE), { ok: true, value: "X" }, "a character flag stays one");
  assert.deepEqual(M.toValue(bool, "ja", false, DE), { ok: true, value: true });
  assert.deepEqual(M.toValue(bool, "", true, DE), { ok: true, value: false });
  assert.deepEqual(M.toValue(bool, "maybe", true, DE), { ok: false });
  assert.deepEqual(M.toValue(date, "4.12.2026", "20250101", DE), { ok: true, value: "20261204" });
  assert.deepEqual(M.toValue(date, "", "2025-01-01", DE), { ok: true, value: "" });
  assert.deepEqual(M.toValue(date, "31.02.2026", "2025-01-01", DE), { ok: false });
  assert.deepEqual(M.toValue(sel, "done", "Open", DE), { ok: true, value: "Done" });
  assert.deepEqual(M.toValue(sel, "Later", "Open", DE), { ok: false });
  assert.deepEqual(M.toValue(txt, 12, "", DE), { ok: true, value: "12" });
});

test("DataGrid: the text Excel copies, with quotes, CRLF and the last line break", () => {
  assert.deepEqual(M.clipboardCells("1\t2\r\n3\t4\r\n"), [
    ["1", "2"],
    ["3", "4"],
  ]);
  assert.deepEqual(M.clipboardCells("a"), [["a"]]);
  assert.deepEqual(M.clipboardCells('"line\none"\t"say ""hi"""\n'), [["line\none", 'say "hi"']]);
  assert.deepEqual(M.clipboardCells("1\t\t3\n"), [["1", "", "3"]], "an empty cell stays a cell");
  assert.deepEqual(M.clipboardCells("\n"), [[""]]);
  assert.deepEqual(M.clipboardCells(""), []);
});

test("DataGrid: a paste writes only the editable columns and only what fits", () => {
  const specs = M.columns([
    { FIELD: "KOSTL" },
    { FIELD: "M01", TYPE: "number", EDITABLE: true },
    { FIELD: "M02", TYPE: "number", EDITABLE: true },
  ]);
  const cells = [
    ["4711", "1.000,5", "x"],
    ["4712", "2000", "3,25"],
  ];
  const patches = M.pastePatches(cells, specs, [{ M01: 1 }, { M01: 2 }], DE, true);
  assert.deepEqual(patches, [{ M01: 1000.5 }, { M01: 2000, M02: 3.25 }]);
  // starting in the second column: a null is a column the grid does not know
  assert.deepEqual(M.pastePatches([["7", "8"]], [null, specs[1]], [{}], DE), [{ M01: 8 }]);
});

test("DataGrid: the cells that changed, and the rows with them and their sums", () => {
  const specs = M.columns([
    { FIELD: "KOSTL" },
    { FIELD: "M01", TYPE: "number", EDITABLE: true },
    { FIELD: "M02", TYPE: "number", EDITABLE: true },
    { FIELD: "TOTAL", SUM_OF: "M01,M02" },
  ]);
  const before = [
    { KOSTL: "1000", M01: 1, M02: 2, TOTAL: 3 },
    { KOSTL: "2000", M01: 5, M02: 5, TOTAL: 10 },
  ];
  const changes = M.diff(
    before,
    [
      { index: 1, values: { M01: 5, M02: 7.5 } },
      { index: 0, values: { M01: 1, M02: 2 } },
      { index: 9, values: { M01: 1 } },
    ],
    ["M01", "M02"],
  );
  assert.deepEqual(changes, [{ ROW: 2, FIELD: "M02", OLD: "5", NEW: "7.5", value: 7.5 }]);
  const rows = M.apply(before, changes, specs);
  assert.notEqual(rows, before);
  assert.equal(rows[0], before[0], "a row that did not change is the same object");
  assert.deepEqual(rows[1], { KOSTL: "2000", M01: 5, M02: 7.5, TOTAL: 12.5 });
  assert.equal(before[1].M02, 5, "the bound rows are not changed in place");
  assert.deepEqual(M.withSums([{ M01: "1.5", M02: 2 }], specs), [{ M01: "1.5", M02: 2, TOTAL: 3.5 }]);
  assert.equal(M.rowSum({ A: 0.1, B: 0.2, C: "x" }, ["A", "B", "C"]), 0.3);
});

test("DataGrid: the selection as a flag of the rows", () => {
  const rows = [{ SELECTED: false }, { SELECTED: true }, { SELECTED: "" }];
  assert.equal(M.selected(rows, "SELECTED"), "2");
  const multi = M.toggled(rows, 0, "SELECTED", false);
  assert.equal(M.selected(multi, "SELECTED"), "1,2");
  assert.equal(multi[2], rows[2]);
  const single = M.toggled(rows, 2, "SELECTED", true);
  assert.deepEqual(single, [{ SELECTED: false }, { SELECTED: false }, { SELECTED: "X" }], "X and blank stay X and blank");
  assert.equal(M.toggled(rows, 7, "SELECTED", false), null);
  assert.equal(M.selected(rows, ""), "");
});

test("DataGrid: what Tabulator would read as HTML is escaped", () => {
  assert.equal(M.escapeHtml(`<img src=x onerror="a">&'`), "&lt;img src=x onerror=&quot;a&quot;&gt;&amp;&#39;");
  assert.equal(M.flag("X"), true);
  assert.equal(M.flag(" "), false);
  assert.equal(M.flag("true"), true);
  assert.equal(M.flag(false), false);
});

test("DataGrid: what the grid holds that differs from the bound row", () => {
  const specs = M.columns([
    { FIELD: "M01", TYPE: "number", EDITABLE: true },
    { FIELD: "M02", TYPE: "number", EDITABLE: true },
    { FIELD: "D", TYPE: "date", EDITABLE: true },
    { FIELD: "OK", TYPE: "boolean", EDITABLE: true },
  ]);
  const row = { M01: "1.500", M02: "42000.00", D: "20261204", OK: "X" };
  assert.deepEqual(M.changedValues(specs, { ...row }, row, DE, true), {}, "untouched cells are what ABAP sent");
  assert.deepEqual(M.changedValues(specs, { ...row, M02: 42000 }, row, DE, true), {}, "42000 is the 42000.00 ABAP sent as text");
  assert.deepEqual(M.changedValues(specs, { ...row, M01: 2, OK: false, D: "2026-12-05" }, row, DE, true), { M01: 2, OK: "", D: "20261205" });
});

test("DataGrid: a new row has the shape of the last one, every value initial", () => {
  const specs = M.columns([
    { FIELD: "KOSTL", EDITABLE: true },
    { FIELD: "M01", TYPE: "number", EDITABLE: true },
    { FIELD: "NEW", TYPE: "boolean" },
  ]);
  const blank = M.blankRow(
    [{ KOSTL: "1000", M01: 5, D: "20261204", ISO: "2026-12-04", OK: "X", ON: true, T: [1], S: { A: 1, B: "x" }, N: null }],
    specs,
    "SELECTED",
  );
  assert.deepEqual(blank, {
    KOSTL: "",
    M01: 0,
    D: "00000000",
    ISO: "",
    OK: "",
    ON: false,
    T: [],
    S: { A: 0, B: "" },
    N: null,
    NEW: false,
    SELECTED: false,
  });
  assert.deepEqual(M.blankRow([], specs, ""), { KOSTL: "", M01: 0, NEW: false }, "no rows: the columns give the shape");
});

const PLAN = M.columns([
  { FIELD: "KOSTL", EDITABLE: true },
  { FIELD: "DEPT" },
  { FIELD: "M01", TYPE: "number", EDITABLE: true },
  { FIELD: "M02", TYPE: "number", EDITABLE: true },
  { FIELD: "TOTAL", SUM_OF: "M01,M02" },
]);
const planRows = () => [
  { KOSTL: "1000", DEPT: "Sales", M01: 1, M02: 2, TOTAL: 3 },
  { KOSTL: "2000", DEPT: "Sales", M01: 5, M02: "5.00", TOTAL: 10 },
];

test("DataGrid: a paste longer than the rows below appends rows", () => {
  const rows = planRows();
  const blank = M.blankRow(rows, PLAN, "");
  // from M01 of the second row: three lines, the columns M01, M02, TOTAL
  const columns = [PLAN[2], PLAN[3], PLAN[4]];
  const cells = [
    ["5", "5", "99"],
    ["7,5", "x", "99"],
    ["", "3", "99"],
  ];
  const action = M.pasteAction(rows, [1, 2, 3], columns, cells, blank, DE, true);
  assert.equal(action.at, 2);
  assert.equal(action.added.length, 2);
  assert.deepEqual(action.added[0], { KOSTL: "", DEPT: "", M01: 0, M02: 0, TOTAL: 0 });
  assert.deepEqual(
    action.cells,
    [
      { index: 2, field: "M01", before: 0, after: 7.5 },
      { index: 3, field: "M02", before: 0, after: 3 },
    ],
    "5 and 5.00 are the values ABAP sent; x is no number; an empty number is the 0 the new row has",
  );
  const done = M.applyAction(rows, action, PLAN);
  assert.equal(done.added, 2);
  assert.equal(done.rows.length, 4);
  assert.equal(done.rows[0], rows[0], "an untouched row is the same object");
  assert.deepEqual(done.rows[2], { KOSTL: "", DEPT: "", M01: 7.5, M02: 0, TOTAL: 7.5 }, "a new row with its sum, initial elsewhere");
  assert.deepEqual(done.rows[3], { KOSTL: "", DEPT: "", M01: 0, M02: 3, TOTAL: 3 });
  assert.deepEqual(
    done.changes.map(({ ROW, FIELD, OLD, NEW }) => [ROW, FIELD, OLD, NEW]),
    [
      [3, "M01", "", "7.5"],
      [4, "M02", "", "3"],
    ],
    "a new row's old values are empty",
  );
  assert.equal(rows.length, 2, "the bound rows are not changed in place");

  const undone = M.applyAction(done.rows, action, PLAN, true);
  assert.equal(undone.added, -2);
  assert.deepEqual(undone.rows, rows, "undo drops the rows again");
  assert.deepEqual(undone.changes, [], "no change is named in a row that is gone");
  const redone = M.applyAction(undone.rows, action, PLAN);
  assert.deepEqual(redone.rows, done.rows, "redo is the paste again");
  // rows that are not the ones the action saw: nothing happens
  assert.equal(M.applyAction(rows, action, PLAN, true).added, 0);
});

test("DataGrid: without new rows the paste stops at the last row", () => {
  const rows = planRows();
  const action = M.pasteAction(rows, [1], [PLAN[2]], [["8"], ["9"]], M.blankRow(rows, PLAN, ""), DE, true);
  assert.deepEqual(action, { at: 2, added: [], cells: [{ index: 1, field: "M01", before: 5, after: 8 }] });
  const twice = M.pasteAction(rows, [0, 1], [PLAN[2]], [["4"]], {}, DE, true);
  assert.deepEqual(
    twice.cells.map((cell) => cell.after),
    [4, 4],
    "a range larger than the clipboard repeats it",
  );
  assert.deepEqual(M.pasteAction(rows, [0], [PLAN[2]], [], {}, DE).cells, []);
});

test("DataGrid: an edit or a Delete of a range is one action, undone and done again", () => {
  const rows = planRows();
  const changes = M.diff(
    rows,
    [
      { index: 0, values: { M01: 0, M02: 0 } },
      { index: 1, values: { M01: 0 } },
    ],
    ["M01", "M02"],
  );
  const action = M.changeAction(rows, changes);
  assert.deepEqual(action.cells, [
    { index: 0, field: "M01", before: 1, after: 0 },
    { index: 0, field: "M02", before: 2, after: 0 },
    { index: 1, field: "M01", before: 5, after: 0 },
  ]);
  const done = M.applyAction(rows, action, PLAN);
  assert.equal(done.rows[0].TOTAL, 0);
  assert.equal(done.rows[1].TOTAL, 5, "the sum of a touched row is worked out again");
  const undone = M.applyAction(done.rows, action, PLAN, true);
  assert.deepEqual(
    undone.changes.map(({ ROW, FIELD, OLD, NEW }) => [ROW, FIELD, OLD, NEW]),
    [
      [1, "M01", "0", "1"],
      [1, "M02", "0", "2"],
      [2, "M01", "0", "5"],
    ],
    "an undo names the cells it wrote back, OLD is what it undid",
  );
  assert.deepEqual(undone.rows[0], rows[0]);
  assert.equal(undone.rows[1].M02, "5.00", "the value ABAP sent comes back as it was");
  assert.equal(undone.added, 0);
  assert.deepEqual(M.applyAction(rows, { at: 2, added: [], cells: [] }, PLAN), { rows, changes: [], added: 0 });
});

test("DataGrid: the history of actions, and the keys that walk it", () => {
  const history = M.actionHistory(2);
  const a = { at: 0, added: [], cells: [{ index: 0, field: "A", before: 1, after: 2 }] };
  const b = { ...a };
  const c = { ...a };
  assert.equal(history.undo(), null);
  history.push({ at: 0, added: [], cells: [] });
  assert.equal(history.canUndo, false, "an action that changes nothing is not kept");
  history.push(a);
  history.push(b);
  history.push(c);
  assert.equal(history.undo(), c);
  assert.equal(history.undo(), b);
  assert.equal(history.undo(), null, "at most limit actions");
  assert.equal(history.redo(), b);
  history.push(a);
  assert.equal(history.canRedo, false, "a new action forgets what was undone");
  assert.equal(history.redo(), null);
  history.clear();
  assert.equal(history.canUndo, false);
  assert.equal(M.historyKey({ key: "z", ctrlKey: true }), "undo");
  assert.equal(M.historyKey({ key: "z", metaKey: true }), "undo");
  assert.equal(M.historyKey({ key: "Z", ctrlKey: true, shiftKey: true }), "redo");
  assert.equal(M.historyKey({ key: "y", ctrlKey: true }), "redo");
  assert.equal(M.historyKey({ key: "z" }), "");
  assert.equal(M.historyKey({ key: "z", ctrlKey: true, altKey: true }), "");
  assert.equal(M.historyKey({ key: "c", ctrlKey: true }), "");
});
