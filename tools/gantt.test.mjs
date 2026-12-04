// Tests for the Gantt control: app/webapp/cc/GanttMath.js - the dates ABAP
// sends and gets back, the line a bar lands on, what is escaped.
//
// What this cannot cover: frappe-gantt's drawing and drag - those need a
// browser.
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

const M = amd("GanttMath.js");

test("Gantt: dates with and without a time, ISO and compact", () => {
  const day = M.parse("2026-12-04");
  assert.equal(day.time, false);
  assert.equal(day.compact, false);
  assert.equal(day.date.getTime(), new Date(2026, 11, 4).getTime());
  const at = M.parse("2026-12-04 06:30");
  assert.equal(at.time, true);
  assert.equal(at.date.getTime(), new Date(2026, 11, 4, 6, 30).getTime());
  assert.equal(M.parse("2026-12-04T06:30:15").date.getSeconds(), 15);
  const compact = M.parse("20261204063000");
  assert.equal(compact.compact, true);
  assert.equal(compact.time, true);
  assert.equal(M.parse("20261204").time, false);
});

test("Gantt: the initial date, an impossible date and other text are no date", () => {
  assert.equal(M.parse("00000000"), null);
  assert.equal(M.parse("2026-02-30"), null);
  assert.equal(M.parse("04.12.2026"), null);
  assert.equal(M.parse(""), null);
});

test("Gantt: a date is written back in the shape it came in", () => {
  const date = new Date(2026, 11, 4, 7, 5, 9);
  assert.equal(M.format(date, M.parse("2026-01-01")), "2026-12-04");
  assert.equal(M.format(date, M.parse("2026-01-01 00:00")), "2026-12-04 07:05");
  assert.equal(M.format(date, M.parse("20260101")), "20261204");
  assert.equal(M.format(date, M.parse("20260101000000")), "20261204070509");
});

test("Gantt: an end at midnight is a moment, not the whole day", () => {
  const midnight = M.parse("2026-12-05 00:00");
  assert.equal(M.endOf(midnight).getTime(), new Date(2026, 11, 5).getTime() - 1);
  const later = M.parse("2026-12-04 17:00");
  assert.equal(M.endOf(later).getTime(), later.date.getTime());
  const day = M.parse("2026-12-04");
  assert.equal(M.endOf(day), day.date);
  // what frappe reports after a drag: the last second
  assert.equal(M.endText(new Date(2026, 11, 4, 16, 59, 59), M.parse("2026-12-04 08:00")), "2026-12-04 17:00");
  assert.equal(M.endText(new Date(2026, 11, 4, 23, 59, 59), M.parse("2026-12-01")), "2026-12-04");
});

test("Gantt: tasks get ids of their own, a line and their dependencies", () => {
  const rows = [{ KEY: "WC1", TEXT: "Lathe" }, { KEY: "WC2" }];
  const { tasks, lines, skipped } = M.toTasks(
    [
      { KEY: "4711/10", ROW: "WC2", NAME: "<b>Turn</b>", START: "2026-12-04 06:00", END: "2026-12-04 08:00", PROGRESS: 150 },
      { KEY: "4711/20", ROW: "WC1", START: "2026-12-04 08:00", END: "2026-12-04 09:00", DEPENDS: "4711/10, nope,4711/20", STATE: "Error", CSS_CLASS: "a b:c d_e" },
      { KEY: "BAD", ROW: "WC1", START: "2026-12-04 08:00", END: "2026-12-03" },
      { KEY: "LOST", ROW: "WC9", START: "2026-12-04", END: "2026-12-04" },
      { KEY: "4711/10", ROW: "WC1", START: "2026-12-04", END: "2026-12-04" },
    ],
    rows,
    (row) => `c:${row.STATE}`,
  );
  assert.deepEqual(lines, [
    { key: "WC1", text: "Lathe", info: "" },
    { key: "WC2", text: "WC2", info: "" },
  ]);
  assert.deepEqual(skipped, ["BAD", "LOST", "4711/10"]);
  assert.deepEqual(
    tasks.map((t) => [t.id, t._key, t._row, t.name, t.progress, t.dependencies, t.color, t.custom_class]),
    [
      ["t1", "4711/10", 1, "&lt;b&gt;Turn&lt;/b&gt;", 100, "", undefined, ""],
      ["t2", "4711/20", 0, "4711/20", 0, "t1", "c:Error", "a d_e"],
    ],
  );
});

test("Gantt: without rows every task is a line of its own", () => {
  const { tasks } = M.toTasks([
    { KEY: "A", START: "2026-12-01", END: "2026-12-02" },
    { KEY: "B", START: "2026-12-02", END: "2026-12-03" },
  ]);
  assert.deepEqual(
    tasks.map((t) => t._row),
    [0, 1],
  );
});

test("Gantt: a moved task keeps the other fields and the shape of its dates", () => {
  const rows = [
    { KEY: "A", START: "2026-12-04 06:00", END: "2026-12-04 08:00", NAME: "x" },
    { KEY: "B", START: "20261204", END: "20261205" },
  ];
  const next = M.moved(rows, "A", new Date(2026, 11, 4, 9, 0), new Date(2026, 11, 4, 10, 59, 59));
  assert.deepEqual(next[0], { KEY: "A", START: "2026-12-04 09:00", END: "2026-12-04 11:00", NAME: "x" });
  assert.equal(next[1], rows[1]);
  const day = M.moved(rows, "B", new Date(2026, 11, 6), new Date(2026, 11, 7, 23, 59, 59));
  assert.deepEqual(day[1], { KEY: "B", START: "20261206", END: "20261207" });
  assert.equal(M.moved(rows, "Z", new Date(), new Date()), null);
  assert.equal(M.progressed(rows, "B", "42.6")[1].PROGRESS, 43);
  assert.equal(M.progressed(rows, "Z", 1), null);
});

test("Gantt: units, snap and view modes", () => {
  const a = new Date(2026, 11, 4, 6);
  const b = new Date(2026, 11, 4, 8, 30);
  assert.equal(M.units(a, b, "hour"), 2.5);
  assert.equal(M.units(a, b, "minute", 15), 10);
  assert.equal(M.units(a, b, "month"), null);
  assert.equal(M.units(b, a, "hour"), 0);
  assert.equal(M.snap("", "Hour"), "1h");
  assert.equal(M.snap("15min", "Quarter Day"), "1h");
  assert.equal(M.snap("6h", "Day"), "6h");
  assert.equal(M.snap("", "Day"), "1d");
  assert.equal(M.snap("", "Month"), "7d");
  assert.equal(M.viewMode("quarter_day"), "Quarter Day");
  assert.equal(M.viewMode("WEEK"), "Week");
  assert.equal(M.viewMode("fortnight"), "Day");
  assert.equal(M.escapeHtml(`<a href="x">'&'</a>`), "&lt;a href=&quot;x&quot;&gt;&#39;&amp;&#39;&lt;/a&gt;");
});
