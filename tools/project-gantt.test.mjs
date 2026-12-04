// Tests for the ProjectGantt control: app/webapp/cc/ProjectGanttMath.js - the
// rows as dhtmlxGantt's tasks and links, link types, scales, columns, and
// what a drag or a new link hands back to ABAP, in the shape the rows had.
//
// What this cannot cover: dhtmlxGantt's drawing and drag - those need a
// browser (tools/overlay-check.html loads the library from src/01).
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import test from "node:test";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

function amd(file, dependencies = {}) {
  const source = readFileSync(join(ROOT, "app", "webapp", "cc", file), "utf8");
  let result;
  const sap = {
    ui: {
      define(names, factory) {
        result = factory(...names.map((name) => dependencies[name]));
      },
    },
  };
  // eslint-disable-next-line no-new-func
  new Function("sap", source)(sap);
  return result;
}

const G = amd("GanttMath.js");
const M = amd("ProjectGanttMath.js", { "z2ui5_cci/cc/GanttMath": G });

const PLAN = [
  { ID: "P1", TEXT: "Preparation", TYPE: "project", START: "2026-12-07", END: "2026-12-11", OPEN: true },
  { ID: "T1", PARENT: "P1", TEXT: "Inventory", START: "2026-12-07", END: "2026-12-08", PROGRESS: 100, STATE: "Success" },
  { ID: "T2", PARENT: "P1", TEXT: "Images", START: "20261209", DURATION: 3, PROGRESS: 40 },
  { ID: "M1", PARENT: "P1", TEXT: "Go", TYPE: "Milestone", START: "2026-12-14" },
  { ID: "T3", TEXT: "Training", START: "2026-12-14 09:00", END: "2026-12-14 17:00", READONLY: "X" },
  { ID: "T4", TEXT: "no end", START: "2026-12-14" },
  { ID: "T5", TEXT: "backwards", START: "2026-12-14", END: "2026-12-13" },
  { ID: "T1", TEXT: "again", START: "2026-12-14", END: "2026-12-14" },
  { ID: "R1", PARENT: "R2", START: "2026-12-14", END: "2026-12-14" },
  { ID: "R2", PARENT: "R1", START: "2026-12-14", END: "2026-12-14", OPEN: false },
];
const LINKS = [
  { ID: "L1", SOURCE: "T1", TARGET: "T2", TYPE: "FS" },
  { ID: "L2", SOURCE: "T2", TARGET: "M1", TYPE: "ss" },
  { SOURCE: "M1", TARGET: "T3", TYPE: "3" },
  { ID: "L4", SOURCE: "T1", TARGET: "T4" },
  { ID: "L5", SOURCE: "T3", TARGET: "T3" },
];

test("ProjectGantt: rows as tasks - ids, parents, types, dates, progress", () => {
  const { data, links, skipped } = M.toData(PLAN, LINKS, { color: (row) => `c:${row.STATE}` });
  assert.deepEqual(skipped, ["T4", "T5", "T1", "link L4", "link L5"]);
  assert.deepEqual(
    data.map((t) => [t.id, t._key, t.parent, t.type, t.open, t.progress, t.readonly, t.color]),
    [
      [1, "P1", 0, "project", true, 0, undefined, undefined],
      [2, "T1", 1, "task", true, 1, undefined, "c:Success"],
      [3, "T2", 1, "task", true, 0.4, undefined, undefined],
      [4, "M1", 1, "milestone", true, 0, undefined, undefined],
      [5, "T3", 0, "task", true, 0, true, undefined],
      [6, "R1", 7, "task", true, 0, undefined, undefined],
      [7, "R2", 0, "task", false, 0, undefined, undefined],
    ],
  );
  const byKey = Object.fromEntries(data.map((t) => [t._key, t]));
  // an END without a time is the whole day: dhtmlxGantt's end is the midnight after
  assert.equal(byKey.T1.end_date.getTime(), new Date(2026, 11, 9).getTime());
  // a DURATION in days
  assert.equal(byKey.T2.end_date.getTime(), new Date(2026, 11, 12).getTime());
  assert.equal(byKey.M1.end_date.getTime(), byKey.M1.start_date.getTime());
  assert.equal(byKey.M1.duration, 0);
  assert.equal(byKey.T3.end_date.getTime(), new Date(2026, 11, 14, 17).getTime());
  assert.deepEqual(
    links.map((l) => [l.id, l._key, l.source, l.target, l.type]),
    [
      [1, "L1", 2, 3, "0"],
      [2, "L2", 3, 4, "1"],
      [3, "M1-T3", 4, 5, "3"],
    ],
  );
  // a share instead of percent
  assert.equal(M.toData([{ ID: "A", START: "2026-12-07", END: "2026-12-07", PROGRESS: "0.25" }], [], { scale: 1 }).data[0].progress, 0.25);
});

test("ProjectGantt: a summary task without dates spans the tasks below it, at any depth", () => {
  // as an ABAP table sends it: every field there, DURATION 0, CLOSED blank
  const rows = [
    { ID: "P", TYPE: "project", START: "", END: "", DURATION: 0, CLOSED: "" },
    { ID: "Q", PARENT: "P", TYPE: "project", START: "", END: "", DURATION: 0, CLOSED: "X" },
    { ID: "A", PARENT: "Q", START: "2026-12-07", END: "2026-12-09", DURATION: 0, CLOSED: "" },
    { ID: "B", PARENT: "P", START: "2026-12-10 08:00", END: "2026-12-11 12:00", DURATION: 0, CLOSED: "" },
    { ID: "E", TYPE: "project", START: "", END: "", DURATION: 0 },
  ];
  const { data, skipped } = M.toData(rows, []);
  assert.deepEqual(skipped, ["E"]);
  const [p, q] = data;
  assert.equal(p.start_date.getTime(), new Date(2026, 11, 7).getTime());
  assert.equal(p.end_date.getTime(), new Date(2026, 11, 11, 12).getTime());
  assert.equal(q.end_date.getTime(), new Date(2026, 11, 10).getTime());
  assert.deepEqual(data.map((t) => t.open), [true, false, true, true]);
  // dragged: the summary tasks keep their blank dates, the task its END
  const states = new Map([
    ["A", { start: new Date(2026, 11, 8), end: new Date(2026, 11, 11), progress: 0 }],
    ["Q", { start: new Date(2026, 11, 8), end: new Date(2026, 11, 11), progress: 0 }],
  ]);
  const { rows: next, changed } = M.applyTasks(rows, states);
  assert.deepEqual(changed, ["A"]);
  assert.equal(next[1], rows[1]);
  assert.deepEqual(next[2], { ...rows[2], START: "2026-12-08", END: "2026-12-10" });
});

test("ProjectGantt: link types, task types, open and flags", () => {
  assert.equal(M.linkType("FS"), "0");
  assert.equal(M.linkType("ss"), "1");
  assert.equal(M.linkType("finish_to_finish"), "2");
  assert.equal(M.linkType(3), "3");
  assert.equal(M.linkType("XX"), "0");
  assert.equal(M.linkTypeText("2", "FS"), "FF");
  assert.equal(M.linkTypeText("2", "0"), "2");
  assert.equal(M.linkTypeText("1", 0), 1);
  assert.equal(M.linkTypeText("1", undefined), "SS");
  assert.equal(M.type("PROJECT"), "project");
  assert.equal(M.type("phase"), "task");
  assert.equal(M.isOpen({}), true);
  assert.equal(M.isOpen({ OPEN: "" }), false);
  assert.equal(M.isOpen({ CLOSED: "X" }), false);
  assert.equal(M.isOpen({ CLOSED: false }), true);
  assert.equal(M.progress(150), 1);
  assert.equal(M.progress("x"), 0);
});

test("ProjectGantt: a dragged task keeps the shape of its row - END, DURATION, PROGRESS", () => {
  const rows = PLAN.slice(0, 5);
  const states = new Map([
    ["T1", { start: new Date(2026, 11, 8), end: new Date(2026, 11, 11), progress: 1 }],
    ["T2", { start: new Date(2026, 11, 10), end: new Date(2026, 11, 15), progress: 0.555 }],
    ["M1", { start: new Date(2026, 11, 16), end: new Date(2026, 11, 16), progress: 0 }],
    ["T3", { start: new Date(2026, 11, 15, 8, 0), end: new Date(2026, 11, 15, 12, 30), progress: 0 }],
    ["P1", { start: new Date(2026, 11, 7), end: new Date(2026, 11, 12), progress: 0 }],
  ]);
  const { rows: next, changed } = M.applyTasks(rows, states);
  assert.deepEqual(changed, ["T1", "T2", "M1", "T3"]);
  assert.equal(next[0], rows[0], "the project ends on the 11th as before");
  assert.deepEqual(next[1], { ...rows[1], START: "2026-12-08", END: "2026-12-10" });
  assert.deepEqual(next[2], { ...rows[2], START: "20261210", DURATION: 5, PROGRESS: 56 });
  assert.deepEqual(next[3], { ...rows[3], START: "2026-12-16" });
  assert.deepEqual(next[4], { ...rows[4], START: "2026-12-15 08:00", END: "2026-12-15 12:30" });
  // nothing moved: nothing to write
  assert.equal(M.applyTasks(rows, new Map([["T1", { start: new Date(2026, 11, 7), end: new Date(2026, 11, 9), progress: 1 }]])), null);
  // a share stays a share, a text stays a text
  const share = M.taskRow({ ID: "A", START: "2026-12-07", DURATION: "2", PROGRESS: "0.2" }, { start: new Date(2026, 11, 7), end: new Date(2026, 11, 10), progress: 0.456 }, 1);
  assert.deepEqual(share, { ID: "A", START: "2026-12-07", DURATION: "3", PROGRESS: "0.46" });
});

test("ProjectGantt: links added and deleted, OPEN written back", () => {
  const added = M.addLink(LINKS.slice(0, 2), "T2", "T3", "1");
  assert.deepEqual(added.row, { ID: "T2-T3", SOURCE: "T2", TARGET: "T3", TYPE: "SS" });
  assert.equal(added.rows.length, 3);
  const twice = M.addLink(added.rows, "T2", "T3", "0");
  assert.equal(twice.row.ID, "T2-T3-2");
  const numeric = M.addLink([{ ID: "1", SOURCE: "A", TARGET: "B", TYPE: "0", LAG: 0 }], "B", "C", "2");
  assert.deepEqual(numeric.row, { ID: "B-C", SOURCE: "B", TARGET: "C", TYPE: "2", LAG: 0 });
  assert.deepEqual(M.addLink([], "A", "B", "0").row, { ID: "A-B", SOURCE: "A", TARGET: "B", TYPE: "FS" });
  assert.deepEqual(M.removeLink(LINKS, "L2").map((l) => l.ID ?? "-"), ["L1", "-", "L4", "L5"]);
  assert.equal(M.removeLink(LINKS, "M1-T3").length, 4);
  assert.equal(M.removeLink(LINKS, "nope"), null);
  assert.equal(M.opened(PLAN, "P1", false)[0].OPEN, false);
  assert.equal(M.opened([{ ID: "A", OPEN: "X" }], "A", false)[0].OPEN, "");
  assert.equal(M.opened([{ ID: "A", CLOSED: "" }], "A", false)[0].CLOSED, "X");
  assert.equal(M.opened([{ ID: "A" }], "A", false), null);
});

test("ProjectGantt: scales, columns and locales", () => {
  assert.equal(M.scales("day").unit, "day");
  assert.equal(M.scales("WEEK").unit, "week");
  assert.equal(M.scales("month").scales[1].unit, "month");
  const quarter = M.scales("quarter");
  assert.equal(quarter.scales[1].format(new Date(2026, 7, 1)), "Q3");
  assert.equal(M.scales("fortnight").unit, "day");
  const labels = { column_text: "Vorgangsname", column_start_date: "Anfangszeit", column_duration: "Dauer" };
  assert.deepEqual(
    M.columns([], labels).map((c) => [c.name, c.label, c.width, c.tree === true]),
    [
      ["text", "Vorgangsname", 200, true],
      ["start_date", "Anfangszeit", 90, false],
      ["duration", "Dauer", 60, false],
    ],
  );
  assert.deepEqual(
    M.columns([{ NAME: "start", TITLE: "From", WIDTH: "110", ALIGN: "Right" }, { NAME: "progress" }, { NAME: "bogus" }, { NAME: "start" }], labels).map((c) => [
      c.name,
      c.label,
      c.width,
      c.align,
      c.tree === true,
    ]),
    [
      ["start_date", "From", 110, "right", true],
      ["progress", "%", 60, "center", false],
    ],
  );
  assert.deepEqual(M.localeCandidates("de-AT"), ["de_at", "de"]);
  assert.deepEqual(M.localeCandidates("zh-CN"), ["cn", "zh_cn", "zh"]);
  assert.equal(M.locale("de-DE", ["de"]), "de");
  assert.equal(M.locale("ja", ["jp"]), "jp");
  assert.equal(M.locale("xx", []), "en");
  assert.equal(M.lastDay(new Date(2026, 11, 7), new Date(2026, 11, 9)).getDate(), 8);
});
