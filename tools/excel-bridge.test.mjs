// Tests for z2ui5_cci.cc.ExcelBridge: the bridge between an app in an Excel
// add-in's task pane and the workbook, through the Office.js the add-in's
// host page loads. Ported with the control from the abap2UI5 framework
// (node/tests/excelBridge.spec.js), the real module through the AMD shim of
// cc-module.mjs, the real Util with the frontend's roundtrip state standing
// in (util-module.mjs, frontend), and Office.js stubbed below.
// The contract under test:
//   - "delegate, never decide": write( ) puts what the bindings hold into
//     the sheet and fires OnWritten, read( ) puts the selection into
//     `selection` and fires OnRead; every failure - no Excel, too many cells,
//     an invalid target, a protected sheet - is OnError with a message and a
//     code, never thrown, no UI.
//   - types: strings are written as text (number format @), numbers as
//     numbers, ISO dates as Excel dates; a read gives date cells back as ISO.
//   - outside Excel the control is an invisible placeholder and never
//     touches Office.
//   - selectionChange subscribes only while on, debounced, and unsubscribes.
//
// What this cannot cover: Excel itself - the stub answers as the Office.js
// API documents it; abap2UI5-addons/embed-excel runs the add-in.
//
// Run: npm test
import assert from "node:assert/strict";
import test from "node:test";
import { isDeepStrictEqual } from "node:util";
import { loadModule } from "./cc-module.mjs";
import { frontend, loadUtil } from "./util-module.mjs";

// ---- a stubbed Office.js -------------------------------------------------

function colName(n) {
  let s = "";
  let i = n + 1;
  while (i) {
    const m = (i - 1) % 26;
    s = String.fromCharCode(65 + m) + s;
    i = Math.floor((i - 1) / 26);
  }
  return s;
}

function parseCell(a) {
  const m = /^\$?([A-Z]+)\$?(\d+)$/i.exec(a);
  if (!m) throw new Error(`bad address ${a}`);
  let c = 0;
  for (const ch of m[1].toUpperCase()) c = c * 26 + (ch.charCodeAt(0) - 64);
  return { row: Number(m[2]) - 1, col: c - 1 };
}

function fakeOffice({
  host = "Excel",
  selection = { sheet: "Sheet1", row: 0, col: 0, rows: 1, cols: 1 },
  used,
  syncError,
  sheets = ["Sheet1"],
} = {}) {
  const log = [];
  const handlers = [];
  let removed = 0;
  let runs = 0;

  function makeSheet(name) {
    const sheet = {
      name,
      getRange: (addr) => {
        const { row, col } = parseCell(addr);
        return makeRange({ sheet: name, row, col, rows: 1, cols: 1 });
      },
      tables: {
        add: (range, hasHeaders) =>
          log.push(["table", range.address, hasHeaders]),
      },
      activate: () => log.push(["activate", name]),
    };
    return sheet;
  }

  function makeRange(spec) {
    const r = {
      ...spec,
      get address() {
        const end =
          r.rows === 1 && r.cols === 1
            ? ""
            : `:${colName(r.col + r.cols - 1)}${r.row + r.rows}`;
        return `${r.sheet}!${colName(r.col)}${r.row + 1}${end}`;
      },
      get rowCount() {
        return r.rows;
      },
      get columnCount() {
        return r.cols;
      },
      get worksheet() {
        return makeSheet(r.sheet);
      },
      isNullObject: false,
      load: (what) => log.push(["load", what]),
      getCell: (dr, dc) =>
        makeRange({
          sheet: r.sheet,
          row: r.row + dr,
          col: r.col + dc,
          rows: 1,
          cols: 1,
        }),
      getResizedRange: (dr, dc) =>
        makeRange({ ...spec, rows: r.rows + dr, cols: r.cols + dc }),
      getUsedRangeOrNullObject: (valuesOnly) => {
        log.push(["usedRange", valuesOnly]);
        if (!used) return { isNullObject: true, load: () => {} };
        return makeRange(used);
      },
      format: { autofitColumns: () => log.push(["autofit", r.address]) },
      set values(v) {
        log.push(["values", r.address, v]);
      },
      get values() {
        return spec.values;
      },
      set numberFormat(v) {
        log.push(["numberFormat", r.address, v]);
      },
      get numberFormat() {
        return spec.numberFormat;
      },
      get text() {
        return spec.text;
      },
    };
    return r;
  }

  const context = {
    workbook: {
      worksheets: {
        getActiveWorksheet: () => makeSheet("Sheet1"),
        getItem: (name) => {
          log.push(["getItem", name]);
          return makeSheet(name);
        },
        add: (name) => {
          log.push(["addSheet", name]);
          return makeSheet(name || "Sheet2");
        },
      },
      getSelectedRange: () => makeRange(selection),
      onSelectionChanged: {
        add: (fn) => {
          handlers.push(fn);
          return { context, remove: () => removed++ };
        },
      },
    },
    sync: () => (syncError ? Promise.reject(syncError) : Promise.resolve()),
  };

  const Excel = {
    run: (a, b) => {
      runs++;
      const fn = typeof a === "function" ? a : b;
      return Promise.resolve().then(() => fn(context));
    },
  };
  const Office = {
    HostType: { Excel: "Excel", Word: "Word" },
    context: { host },
    onReady: () => Promise.resolve({ host, platform: "PC" }),
  };
  return {
    Office,
    Excel,
    log,
    handlers,
    sheets,
    get removed() {
      return removed;
    },
    get runs() {
      return runs;
    },
  };
}

// ---- the control in a sandbox --------------------------------------------

function load({ office } = {}) {
  const errors = [];
  const app = frontend();
  const Util = loadUtil({ logError: (m) => errors.push(m) }, { require: app.require });

  // a hand-driven clock for the selection debounce
  const timers = new Map();
  let nextTimer = 1;
  const win = office ? { Office: office.Office, Excel: office.Excel } : {};

  const ExcelBridge = loadModule(
    "ExcelBridge",
    {
      "sap/ui/core/Control": {
        extend(_name, def) {
          function Ctrl() {}
          Object.assign(Ctrl.prototype, def);
          Ctrl.renderer = def.renderer;
          Ctrl.metadata = def.metadata;
          return Ctrl;
        },
      },
      "z2ui5_cci/cc/Util": Util,
    },
    {
      window: win,
      setTimeout: (fn) => {
        const id = nextTimer++;
        timers.set(id, fn);
        return id;
      },
      clearTimeout: (id) => timers.delete(id),
    },
  );

  function tick() {
    const due = [...timers.values()];
    timers.clear();
    due.forEach((fn) => fn());
  }

  function makeInstance(props = {}) {
    const inst = new ExcelBridge();
    const defaults = {};
    for (const [k, v] of Object.entries(ExcelBridge.metadata.properties)) {
      defaults[k] = v.defaultValue;
    }
    inst._props = { ...defaults, ...props };
    inst.getProperty = (k) => inst._props[k];
    inst.setProperty = (k, v) => (inst._props[k] = v);
    inst.events = [];
    for (const name of [
      "OnWritten",
      "OnRead",
      "OnSelectionChange",
      "OnError",
    ]) {
      inst[`fire${name}`] = (p) => inst.events.push([name, p]);
    }
    inst._destroyed = false;
    inst.isDestroyed = () => inst._destroyed;
    inst.init();
    return inst;
  }

  function render(inst) {
    const out = [];
    const rm = {
      openStart: (tag) => out.push(`open:${tag}`),
      style: () => {},
      openEnd: () => {},
      close: (tag) => out.push(`close:${tag}`),
    };
    ExcelBridge.renderer.render(rm, inst);
    return out;
  }

  return { ExcelBridge, makeInstance, render, errors, tick, timers, win, app };
}

// lets the promise chains of the control settle
async function flush() {
  for (let i = 0; i < 20; i++) await new Promise((r) => setImmediate(r));
}

const ROWS = [
  { MATNR: "000123", MAKTX: "Bolt", MENGE: 12.5, ERDAT: "2024-01-15" },
  { MATNR: "000456", MAKTX: "=HYPERLINK(1)", MENGE: 3, ERDAT: "" },
];

function written(office) {
  return office.log.filter((l) => l[0] === "values" || l[0] === "numberFormat");
}

// ---- write ---------------------------------------------------------------

test("ExcelBridge: write puts the rows as an Excel table at A1 and fires OnWritten", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({ rows: ROWS });

  await inst.write();

  const [formats, values] = written(office);
  assert.equal(formats[0], "numberFormat");
  assert.equal(values[0], "values");
  assert.equal(values[1], "Sheet1!A1:D3");
  assert.deepEqual(values[2], [
    ["MATNR", "MAKTX", "MENGE", "ERDAT"],
    ["000123", "Bolt", 12.5, 45306],
    ["000456", "=HYPERLINK(1)", 3, ""],
  ]);
  assert.ok(office.log.some((entry) => isDeepStrictEqual(entry, ["table", "Sheet1!A1:D3", true])));
  assert.deepEqual(inst.events, [
    ["OnWritten", { address: "Sheet1!A1:D3", rowCount: 3, columnCount: 4 }],
  ]);
});

test("ExcelBridge: strings are written as text, numbers as numbers, ISO dates as dates", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({ rows: ROWS });

  await inst.write();

  const formats = written(office)[0][2];
  // header row text, then: leading zeros and the formula stay text (@)
  assert.deepEqual(formats[0], ["@", "@", "@", "@"]);
  assert.deepEqual(formats[1], ["@", "@", "General", "yyyy-mm-dd"]);
  assert.deepEqual(formats[2], ["@", "@", "General", "@"]);
});

test("ExcelBridge: columns pick, order and label the fields; numberFormats apply", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({
    rows: ROWS,
    columns: [
      { KEY: "menge", HEADER: "Quantity", NUMBER_FORMAT: "#,##0.00" },
      { KEY: "MATNR", HEADER: "Material" },
    ],
    asTable: false,
  });

  await inst.write();

  const [formats, values] = written(office);
  assert.deepEqual(values[2], [
    ["Quantity", "Material"],
    [12.5, "000123"],
    [3, "000456"],
  ]);
  assert.deepEqual(formats[2][1], ["#,##0.00", "@"]);
  // a plain range: no table
  assert.equal(office.log.some((l) => l[0] === "table"), false);
});

test("ExcelBridge: columns as a comma-separated string, numberFormats as an object", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({
    rows: ROWS,
    columns: "ERDAT, MATNR",
    numberFormats: { ERDAT: "dd.mm.yyyy" },
  });

  await inst.write();

  const [formats, values] = written(office);
  assert.deepEqual(values[2][0], ["ERDAT", "MATNR"]);
  assert.deepEqual(formats[2][1], ["dd.mm.yyyy", "@"]);
});

test("ExcelBridge: a plain range without header writes the rows only", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({
    rows: [{ A: 1 }, { A: 2 }],
    asTable: false,
    header: false,
    target: "C5",
  });

  await inst.write();

  const values = written(office)[1];
  assert.equal(values[1], "Sheet1!C5:C6");
  assert.deepEqual(values[2], [[1], [2]]);
});

test("ExcelBridge: target selection anchors at the selection's top-left cell", async () => {
  const office = fakeOffice({
    selection: { sheet: "Data", row: 4, col: 2, rows: 9, cols: 9 },
  });
  const { makeInstance } = load({ office });
  const inst = makeInstance({ rows: [{ A: 1 }], target: "selection" });

  await inst.write();

  assert.equal(written(office)[1][1], "Data!C5:C6");
});

test("ExcelBridge: target newSheet adds and activates a sheet with the given name", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({
    rows: [{ A: 1 }],
    target: "newSheet",
    sheetName: "Export",
  });

  await inst.write();

  assert.ok(office.log.some((entry) => isDeepStrictEqual(entry, ["addSheet", "Export"])));
  assert.ok(office.log.some((entry) => isDeepStrictEqual(entry, ["activate", "Export"])));
  assert.equal(written(office)[1][1], "Export!A1:A2");
});

test("ExcelBridge: an address with a sheetName goes to that sheet", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({
    rows: [{ A: 1 }],
    target: "$B$2",
    sheetName: "Plan",
  });

  await inst.write();

  assert.ok(office.log.some((entry) => isDeepStrictEqual(entry, ["getItem", "Plan"])));
  assert.equal(written(office)[1][1], "Plan!B2:B3");
});

test("ExcelBridge: too many cells are refused before anything reaches Excel", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const rows = Array.from({ length: 100 }, (_v, i) => ({ A: i, B: i }));
  const inst = makeInstance({ rows, maxCells: 50 });

  await inst.write();

  assert.equal(office.runs, 0);
  assert.deepEqual(inst.events, [
    [
      "OnError",
      { message: "202 cells exceed the limit of 50", code: "TooLarge" },
    ],
  ]);
});

test("ExcelBridge: maxCells cannot lift the hard ceiling", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const rows = Array.from({ length: 60000 }, (_v, i) => ({ A: i, B: i }));
  const inst = makeInstance({
    rows,
    maxCells: 10000000,
    asTable: false,
    header: false,
  });

  await inst.write();

  assert.equal(office.runs, 0);
  assert.equal(inst.events[0][1].code, "TooLarge");
  assert.ok(inst.events[0][1].message.includes("limit of 100000"));
});

test("ExcelBridge: an invalid target is refused", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  for (const target of ["A1:B2", "Sheet1!A1", "A0", "=A1", "selectionx"]) {
    const inst = makeInstance({ rows: [{ A: 1 }], target });
    await inst.write();
    assert.deepEqual(inst.events, [
      [
        "OnError",
        { message: `invalid target '${target}'`, code: "InvalidTarget" },
      ],
    ]);
  }
  assert.equal(office.runs, 0);
});

test("ExcelBridge: nothing to write is an error, not an empty write", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({ rows: [] });

  await inst.write();

  assert.deepEqual(inst.events, [
    ["OnError", { message: "nothing to write", code: "NoData" }],
  ]);
});

test("ExcelBridge: a protected sheet fails as OnError with Excel's code - logged, never thrown", async () => {
  const office = fakeOffice({
    syncError: { code: "AccessDenied", message: "The sheet is protected." },
  });
  const { makeInstance, errors } = load({ office });
  const inst = makeInstance({ rows: [{ A: 1 }] });

  await inst.write();

  assert.deepEqual(inst.events, [
    ["OnError", { message: "The sheet is protected.", code: "AccessDenied" }],
  ]);
  assert.equal(errors.some((m) => m.includes("protected")), true);
});

test("ExcelBridge: operations run one after the other, each with the bindings of its call", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({ rows: [{ A: 1 }] });

  const first = inst.write();
  inst._props.rows = [{ A: 2 }, { A: 3 }];
  const second = inst.write();
  await Promise.all([first, second]);

  const values = office.log.filter((l) => l[0] === "values").map((l) => l[2]);
  assert.deepEqual(values, [
    [["A"], [1]],
    [["A"], [2], [3]],
  ]);
  assert.deepEqual(inst.events.map((e) => e[1].rowCount), [2, 3]);
});

test("ExcelBridge: a write settling after teardown fires nothing", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({ rows: [{ A: 1 }] });

  const done = inst.write();
  inst._destroyed = true;
  await done;

  assert.deepEqual(inst.events, []);
});

// ---- read ----------------------------------------------------------------

test("ExcelBridge: read puts the selection into selection as COL rows and fires OnRead", async () => {
  const office = fakeOffice({
    selection: {
      sheet: "Sheet1",
      row: 1,
      col: 0,
      rows: 2,
      cols: 3,
      values: [
        ["000123", 4711, 45306],
        ["000456", "", 45306.5],
      ],
      numberFormat: [
        ["@", "General", "dd.mm.yyyy"],
        ["@", "General", "yyyy-mm-dd hh:mm"],
      ],
    },
  });
  const { makeInstance } = load({ office });
  const inst = makeInstance();

  await inst.read();

  assert.deepEqual(inst._props.selection, [
    { COL1: "000123", COL2: 4711, COL3: "2024-01-15" },
    { COL1: "000456", COL2: "", COL3: "2024-01-15T12:00:00" },
  ]);
  assert.equal(inst._props.selectionAddress, "Sheet1!A2:C3");
  assert.deepEqual(inst.events, [
    ["OnRead", { address: "Sheet1!A2:C3", rowCount: 2, columnCount: 3 }],
  ]);
});

test("ExcelBridge: readText reads what the cells show", async () => {
  const office = fakeOffice({
    selection: {
      sheet: "Sheet1",
      row: 0,
      col: 0,
      rows: 1,
      cols: 1,
      text: [["15.01.2024"]],
    },
  });
  const { makeInstance } = load({ office });
  const inst = makeInstance({ readText: true });

  await inst.read();

  assert.deepEqual(inst._props.selection, [{ COL1: "15.01.2024" }]);
  assert.ok(office.log.some((entry) => isDeepStrictEqual(entry, ["load", "text"])));
});

test("ExcelBridge: a whole column selected is read as its used part", async () => {
  const office = fakeOffice({
    selection: { sheet: "Sheet1", row: 0, col: 0, rows: 1048576, cols: 1 },
    used: {
      sheet: "Sheet1",
      row: 0,
      col: 0,
      rows: 2,
      cols: 1,
      values: [["A"], ["B"]],
      numberFormat: [["General"], ["General"]],
    },
  });
  const { makeInstance } = load({ office });
  const inst = makeInstance();

  await inst.read();

  assert.ok(office.log.some((entry) => isDeepStrictEqual(entry, ["usedRange", true])));
  assert.deepEqual(inst._props.selection, [{ COL1: "A" }, { COL1: "B" }]);
  assert.equal(inst.events[0][1].address, "Sheet1!A1:A2");
});

test("ExcelBridge: an empty selection reads as no rows", async () => {
  const office = fakeOffice({
    selection: { sheet: "Sheet1", row: 0, col: 0, rows: 1048576, cols: 1 },
  });
  const { makeInstance } = load({ office });
  const inst = makeInstance({ selection: [{ COL1: "old" }] });

  await inst.read();

  assert.deepEqual(inst._props.selection, []);
  assert.deepEqual(inst.events, [
    ["OnRead", { address: "", rowCount: 0, columnCount: 0 }],
  ]);
});

test("ExcelBridge: a selection over the limit is refused, nothing read", async () => {
  const big = { sheet: "Sheet1", row: 0, col: 0, rows: 300, cols: 100 };
  const office = fakeOffice({ selection: big, used: big });
  const { makeInstance } = load({ office });
  const inst = makeInstance({ selection: [{ COL1: "old" }] });

  await inst.read();

  assert.deepEqual(inst.events, [
    [
      "OnError",
      { message: "30000 cells exceed the limit of 20000", code: "TooLarge" },
    ],
  ]);
  assert.deepEqual(inst._props.selection, [{ COL1: "old" }]);
  assert.equal(
    office.log.some((l) => l[0] === "load" && l[1].includes("values")),
    false,
  );
});

// ---- outside Excel -------------------------------------------------------

test("ExcelBridge: without Office.js the control is an invisible no-op and write/read fire OnError", async () => {
  const { makeInstance, render } = load();
  const inst = makeInstance({ rows: [{ A: 1 }], selectionChange: true });

  assert.deepEqual(render(inst), ["open:span", "close:span"]);
  inst.onAfterRendering();
  await inst.write();
  await inst.read();
  await flush();

  assert.equal(inst._props.available, false);
  assert.deepEqual(inst.events, [
    ["OnError", { message: "Excel not available", code: "NotAvailable" }],
    ["OnError", { message: "Excel not available", code: "NotAvailable" }],
  ]);
});

test("ExcelBridge: Office.js in another host (Word) is not Excel", async () => {
  const office = fakeOffice({ host: "Word" });
  const { makeInstance } = load({ office });
  const inst = makeInstance({ rows: [{ A: 1 }] });

  inst.onAfterRendering();
  await inst.write();

  assert.equal(office.runs, 0);
  assert.equal(inst._props.available, false);
  assert.equal(inst.events[0][1].code, "NotAvailable");
});

test("ExcelBridge: inside Excel available turns true after the first render", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance();

  inst.onAfterRendering();
  await flush();

  assert.equal(inst._props.available, true);
  assert.deepEqual(inst.events, []);
});

test("ExcelBridge: Office.js loaded after the first render is found on a later one", async () => {
  const office = fakeOffice();
  const { makeInstance, win } = load();
  const inst = makeInstance();

  inst.onAfterRendering();
  await flush();
  assert.equal(inst._props.available, false);

  // the host page loads Office.js late
  win.Office = office.Office;
  win.Excel = office.Excel;
  inst.onAfterRendering();
  await flush();
  assert.equal(inst._props.available, true);
});

test("ExcelBridge: the setters write without invalidating", () => {
  const { makeInstance } = load();
  const inst = makeInstance();
  const calls = [];
  inst.setProperty = (k, v, quiet) => calls.push([k, v, quiet]);

  assert.equal(inst.setRows([{ A: 1 }]), inst);
  assert.equal(inst.setTarget("B2"), inst);
  assert.deepEqual(calls, [
    ["rows", [{ A: 1 }], true],
    ["target", "B2", true],
  ]);
});

// ---- selectionChange -----------------------------------------------------

test("ExcelBridge: selectionChange is off by default - no subscription", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance();

  inst.onAfterRendering();
  await flush();

  assert.equal(office.handlers.length, 0);
});

test("ExcelBridge: selectionChange subscribes, reports the settled address once, and unsubscribes", async () => {
  const office = fakeOffice({
    selection: { sheet: "Sheet1", row: 2, col: 1, rows: 3, cols: 1 },
  });
  const { makeInstance, tick } = load({ office });
  const inst = makeInstance({ selectionChange: true });

  inst.onAfterRendering();
  inst.onAfterRendering();
  await flush();
  assert.equal(office.handlers.length, 1);

  // a drag: three changes, one report
  office.handlers[0]();
  office.handlers[0]();
  office.handlers[0]();
  tick();
  await flush();
  // the same address again is no news
  office.handlers[0]();
  tick();
  await flush();
  assert.deepEqual(inst.events, [
    ["OnSelectionChange", { address: "Sheet1!B3:B5" }],
  ]);

  inst.setSelectionChange(false);
  await flush();
  assert.equal(office.removed, 1);
});

// The user selects A (its event starts a roundtrip), then B while that one
// is in flight: eB dropped B's event on its busy guard, and with the last
// address already at B a later re-select of B was no news either - the app
// believed A was selected. B waits for the roundtrip now, and the address
// is in selectionAddress at once.
test("ExcelBridge: a selection change during a roundtrip is reported once it landed", async () => {
  const selection = { sheet: "Sheet1", row: 0, col: 0, rows: 1, cols: 1 };
  const office = fakeOffice({ selection });
  const { makeInstance, tick, app } = load({ office });
  const inst = makeInstance({ selectionChange: true });
  inst.onAfterRendering();
  await flush();

  office.handlers[0]();
  tick();
  await flush();
  assert.deepEqual(inst.events, [["OnSelectionChange", { address: "Sheet1!A1" }]]);

  // that event's roundtrip is in flight; the user selects B
  app.state.isBusy = true;
  selection.row = 1;
  office.handlers[0]();
  tick();
  await flush();
  assert.equal(inst.events.length, 1);
  assert.equal(inst._props.selectionAddress, "Sheet1!A2");

  // the roundtrip lands: hooks first, then the busy flag clears
  await app.land();
  assert.deepEqual(inst.events, [
    ["OnSelectionChange", { address: "Sheet1!A1" }],
    ["OnSelectionChange", { address: "Sheet1!A2" }],
  ]);
});

// A control destroyed while Office.onReady( ) was still settling must not
// subscribe at all - it used to add the handler and take it off again.
test("ExcelBridge: a control destroyed while subscribing never subscribes", async () => {
  const office = fakeOffice();
  const { makeInstance } = load({ office });
  const inst = makeInstance({ selectionChange: true });

  inst.onAfterRendering();
  inst._destroyed = true;
  await flush();

  assert.equal(office.handlers.length, 0);
  assert.equal(office.removed, 0);
});

test("ExcelBridge: exit removes the subscription and the pending report", async () => {
  const office = fakeOffice();
  const { makeInstance, timers } = load({ office });
  const inst = makeInstance({ selectionChange: true });

  inst.onAfterRendering();
  await flush();
  office.handlers[0]();
  assert.equal(timers.size, 1);

  inst.exit();
  await flush();
  assert.equal(timers.size, 0);
  assert.equal(office.removed, 1);
});

// OnWritten, OnRead and OnError arrive whenever Excel answered. A roundtrip
// that started meanwhile (a push, a timer tick, the press that queued the
// write) met them with its busy guard and eB dropped them.
test("ExcelBridge: OnWritten, OnRead and OnError during a roundtrip are all fired once it landed, in order", async () => {
  const selection = {
    sheet: "Sheet1",
    row: 0,
    col: 0,
    rows: 1,
    cols: 1,
    values: [["x"]],
    formats: [["General"]],
  };
  const office = fakeOffice({ selection });
  const { makeInstance, app } = load({ office });
  const inst = makeInstance({ rows: [{ A: 1 }] });

  app.state.isBusy = true;
  await inst.write();
  await inst.read();
  inst._props.rows = [];
  await inst.write();
  await flush();
  assert.deepEqual(inst.events, []);
  // the bindings are written at once - only the events wait
  assert.equal(inst._props.selectionAddress, "Sheet1!A1");

  // the roundtrip lands: hooks first, then the busy flag clears
  await app.land();
  assert.deepEqual(inst.events.map((e) => e[0]), [
    "OnWritten",
    "OnRead",
    "OnError",
  ]);
  assert.equal(inst.events[2][1].code, "NoData");
  assert.equal(inst._pendingFires.size, 0);
});

test("ExcelBridge: exit drops the events still waiting for a roundtrip", async () => {
  const office = fakeOffice();
  const { makeInstance, app } = load({ office });
  const inst = makeInstance({ rows: [{ A: 1 }] });

  app.state.isBusy = true;
  await inst.write();
  await flush();
  assert.equal(inst._pendingFires.size, 1);
  inst.exit();
  assert.equal(inst._pendingFires.size, 0);

  await app.land();
  assert.deepEqual(inst.events, []);
});

// `available` is bound - a model value that came in true (an earlier run,
// an app's optimistic default) kept the Excel buttons visible in Word.
test("ExcelBridge: an Office host that is not Excel writes available false over a bound true", async () => {
  const office = fakeOffice({ host: "Word" });
  const { makeInstance } = load({ office });
  const inst = makeInstance({ available: true });

  inst.onAfterRendering();
  await flush();
  assert.equal(inst._props.available, false);
});

// ---- the pure helpers ----------------------------------------------------

test("ExcelBridge: rows as arrays are written by position", () => {
  const { ExcelBridge } = load();
  const m = ExcelBridge._buildMatrix({
    rows: [
      ["a", 1],
      ["b", 2],
    ],
    columns: null,
    numberFormats: null,
    header: false,
  });
  assert.deepEqual(m.values, [
    ["a", 1],
    ["b", 2],
  ]);
  assert.equal(m.columns, 2);
});

test("ExcelBridge: an empty HEADER is labelled by the key, array rows by COLn", () => {
  const { ExcelBridge } = load();
  const byKey = ExcelBridge._buildMatrix({
    rows: [{ MATNR: "1" }],
    columns: [{ KEY: "MATNR", HEADER: "", NUMBER_FORMAT: "" }],
    numberFormats: null,
    header: true,
  });
  assert.deepEqual(byKey.values[0], ["MATNR"]);
  const byPosition = ExcelBridge._buildMatrix({
    rows: [["a", 1]],
    columns: null,
    numberFormats: null,
    header: true,
  });
  assert.deepEqual(byPosition.values[0], ["COL1", "COL2"]);
});

test("ExcelBridge: text that only BEGINS with an ISO date stays text", () => {
  const { ExcelBridge } = load();
  const texts = [
    "2024-01-15 delivery",
    "2024-01-15-0001",
    "2024-01-15T10:00:00abc",
  ];
  const m = ExcelBridge._buildMatrix({
    rows: texts.map((D) => ({ D })),
    columns: null,
    numberFormats: null,
    header: false,
  });
  assert.deepEqual(m.values, texts.map((t) => [t]));
  assert.deepEqual(m.formats, texts.map(() => ["@"]));
  // a fraction or an offset is still a timestamp
  const t = ExcelBridge._buildMatrix({
    rows: [
      { D: "2024-01-15T12:30:00.123Z" },
      { D: "2024-01-15T12:30:00+02:00" },
    ],
    columns: null,
    numberFormats: null,
    header: false,
  });
  assert.deepEqual(t.formats, [["yyyy-mm-dd hh:mm:ss"], ["yyyy-mm-dd hh:mm:ss"]]);
});

test("ExcelBridge: an impossible ISO date and the ABAP initial date stay text", () => {
  const { ExcelBridge } = load();
  const m = ExcelBridge._buildMatrix({
    rows: [
      { D: "2024-02-31" },
      { D: "0000-00-00" },
      { D: "2024-01-15T12:30:00Z" },
    ],
    columns: null,
    numberFormats: null,
    header: false,
  });
  assert.deepEqual(m.values[0], ["2024-02-31"]);
  assert.deepEqual(m.values[1], ["0000-00-00"]);
  assert.ok(Math.abs(m.values[2][0] - 45306.520833) < 10 ** -5 / 2);
  assert.deepEqual(m.formats[2], ["yyyy-mm-dd hh:mm:ss"]);
});

test("ExcelBridge: a month, hour or minute out of range stays text too", () => {
  const { ExcelBridge } = load();
  // Date.UTC rolls each over and the day-of-month check alone let them through
  const bad = [
    "2024-13-01",
    "2024-00-15",
    "2024-01-15T10:75:00",
    "2024-01-15T25:00:00",
  ];
  const m = ExcelBridge._buildMatrix({
    rows: bad.map((D) => ({ D })),
    columns: null,
    numberFormats: null,
    header: false,
  });
  assert.deepEqual(m.values, bad.map((D) => [D]));
});

test("ExcelBridge: a time format with a locale or color section reads as a time", () => {
  const { ExcelBridge } = load();
  // [$-x-systime]h:mm:ss AM/PM is Excel's own Time format: the "y" of
  // "systime" must not make the cell a date-time
  const rows = ExcelBridge._toRows(
    [[0.6041666666666666, 0.6041666666666666, 45306.5]],
    [["[$-x-systime]h:mm:ss AM/PM", "[Red]h:mm", "[$-de-DE]dd.mm.yyyy hh:mm"]],
  );
  assert.deepEqual(rows, [
    { COL1: "14:30:00", COL2: "14:30:00", COL3: "2024-01-15T12:00:00" },
  ]);
});

// An elapsed-time section ([h], [mm]) is a bracket section too, and mm:ss has
// no "h": both came back as the bare serial. They read as times now - an
// elapsed one as a duration whose hours run past 24, mm:ss as the time of day.
test("ExcelBridge: elapsed-time and minutes:seconds formats read as times", () => {
  const { ExcelBridge } = load();
  const rows = ExcelBridge._toRows(
    [[1.5, 0.0104166666666667, 0.0104166666666667, 0.0104166666666667, 42]],
    [["[h]:mm:ss", "[h]:mm", "mm:ss", "[mm]:ss", "0.00"]],
  );
  assert.deepEqual(rows, [
    {
      COL1: "36:00:00",
      COL2: "00:15:00",
      COL3: "00:15:00",
      COL4: "00:15:00",
      COL5: 42,
    },
  ]);
  // a quoted "[h]" is text, not an elapsed section
  const plain = ExcelBridge._toRows([[3, 3]], [['0 "[h]"', "General"]]);
  assert.deepEqual(plain, [{ COL1: 3, COL2: 3 }]);
});

// resolveKey asked `key in row`, and member( ) read obj[name]: both answer for
// what every object inherits. A column called "constructor" wrote the source
// text of Object( ), a numberFormats map without the column read the
// inherited toString as the format.
test("ExcelBridge: a column named like an inherited member reads only own values", () => {
  const { ExcelBridge } = load();
  const m = ExcelBridge._buildMatrix({
    rows: [{ CONSTRUCTOR: "x", A: 1 }, { A: 2 }],
    columns: [{ KEY: "constructor" }, { KEY: "toString" }],
    numberFormats: { A: "0.00" },
    header: false,
  });
  assert.deepEqual(m.values, [
    ["x", ""],
    ["", ""],
  ]);
  assert.deepEqual(m.formats, [
    ["@", "@"],
    ["@", "@"],
  ]);
});
