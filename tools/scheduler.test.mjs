// Tests for the Scheduler control: app/webapp/cc/SchedulerMath.js - the rows
// as EventCalendar's resources and events, and what a drag, a stretch or a
// selection hands back to ABAP, in the shape the dates came in.
//
// What this cannot cover: EventCalendar's drawing and drag - those need a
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
const M = amd("SchedulerMath.js", { "z2ui5_cci/cc/GanttMath": G });

test("Scheduler: views, durations and flags", () => {
  assert.equal(M.view("resourcetimelineday"), "resourceTimelineDay");
  assert.equal(M.view("LISTWEEK"), "listWeek");
  assert.equal(M.view("year"), "resourceTimelineWeek");
  assert.equal(M.view(""), "resourceTimelineWeek");
  assert.equal(M.duration("00:30"), "00:30:00");
  assert.equal(M.duration("06:00:00"), "06:00:00");
  assert.equal(M.duration("063000"), "06:30:00");
  assert.equal(M.duration("15"), "00:15:00");
  assert.equal(M.duration("90min"), "01:30:00");
  assert.equal(M.duration("2h"), "02:00:00");
  assert.equal(M.duration("24:00"), "24:00:00");
  assert.equal(M.duration("soon", "x"), "x");
  assert.equal(M.flag(true), true);
  assert.equal(M.flag("X"), true);
  assert.equal(M.flag("true"), true);
  assert.equal(M.flag(""), false);
  assert.equal(M.flag(0), false);
  assert.equal(M.flag(undefined), undefined);
  assert.equal(M.flagLike(true, false), true);
  assert.equal(M.flagLike(false, "X"), "");
  assert.equal(M.flagLike(true, ""), "X");
  assert.equal(M.flagLike(true, "false"), "true");
  assert.equal(M.flagLike(false, 1), 0);
});

test("Scheduler: resources as a tree - parents, groups, rings and doubles", () => {
  const { resources, keys, skipped } = M.resources(
    [
      { KEY: "T1", TITLE: "Anna", GROUP: "North" },
      { KEY: "T2", TITLE: "Ben", GROUP: "North", STATE: "Warning" },
      { KEY: "T3", TITLE: "Cem" },
      { KEY: "V1", TITLE: "Van", PARENT: "T3", GROUP: "ignored" },
      { KEY: "A", PARENT: "B" },
      { KEY: "B", PARENT: "A" },
      { KEY: "T1" },
      { TITLE: "no key" },
    ],
    (row) => `c:${row.STATE}`,
  );
  assert.deepEqual(skipped, ["T1", "#7"]);
  assert.deepEqual([...keys], ["T1", "T2", "T3", "V1", "A", "B"]);
  assert.equal(resources.length, 3);
  const [north, cem, a] = resources;
  assert.ok(M.isGroup(north.id));
  assert.equal(north.title, "North");
  assert.deepEqual(
    north.children.map((r) => [r.id, r.title, r.eventBackgroundColor]),
    [
      ["T1", "Anna", undefined],
      ["T2", "Ben", "c:Warning"],
    ],
  );
  assert.deepEqual(cem.children.map((r) => r.id), ["V1"]);
  // A under B under A is a ring: the second link is dropped
  assert.equal(a.id, "B");
  assert.deepEqual(a.children.map((r) => r.id), ["A"]);
  assert.equal(M.resourceKey(north), "");
  assert.equal(M.resourceKey({ id: "T2" }), "T2");
  assert.equal(M.resourceKey(null), "");
});

test("Scheduler: events - all day, times, resources, colours, locks", () => {
  const keys = new Set(["T1", "T2"]);
  const { events, skipped } = M.events(
    [
      { KEY: "SO1", RESOURCE: "T1", START: "2026-12-07 08:00", END: "2026-12-07 12:00", TITLE: "Boiler", TEXT: "Main St 1", STATE: "Success" },
      { KEY: "SO2", RESOURCE: "T2", START: "20261208", END: "20261209" },
      { KEY: "SO3", RESOURCE: "T2", START: "2026-12-07 00:00", END: "2026-12-08 00:00", ALL_DAY: true, READONLY: "X" },
      { KEY: "SO4", RESOURCE: "T9", START: "2026-12-07", END: "2026-12-07" },
      { KEY: "SO5", RESOURCE: "T1", START: "2026-12-07 10:00", END: "2026-12-07 09:00" },
      { KEY: "SO6", RESOURCE: "T1", START: "2026-12-07", END: "", EDITABLE: false },
      { KEY: "SO1", RESOURCE: "T1", START: "2026-12-07", END: "2026-12-07" },
      { KEY: "SO7", RESOURCE: "T1", START: "2026-12-07", END: "2026-12-07", EDITABLE: false, COLOR: "#123456" },
    ],
    keys,
    (row) => row.COLOR || `c:${row.STATE}`,
  );
  assert.deepEqual(skipped, ["SO4", "SO5", "SO6", "SO1"]);
  assert.deepEqual(
    events.map((e) => [e.id, e.extendedProps.key, e.resourceIds[0], e.allDay, e.editable, e.backgroundColor, e.title]),
    [
      ["e1", "SO1", "T1", false, undefined, "c:Success", "Boiler"],
      ["e2", "SO2", "T2", true, undefined, undefined, "SO2"],
      ["e3", "SO3", "T2", true, false, undefined, "SO3"],
      ["e4", "SO7", "T1", true, false, "#123456", "SO7"],
    ],
  );
  assert.equal(events[0].extendedProps.text, "Main St 1");
  assert.equal(events[0].end.getTime(), new Date(2026, 11, 7, 12).getTime());
  // a date-only END is the whole of that day: EventCalendar's end is the midnight after
  assert.equal(events[1].start.getTime(), new Date(2026, 11, 8).getTime());
  assert.equal(events[1].end.getTime(), new Date(2026, 11, 10).getTime());
  assert.equal(events[3].end.getTime(), new Date(2026, 11, 8).getTime());
  // an END without a time is the whole day: the day before the START ends before it
  const days = M.events([
    { KEY: "A", START: "2026-12-08 08:00", END: "2026-12-08" },
    { KEY: "B", START: "2026-12-08", END: "2026-12-07" },
  ]);
  assert.deepEqual(days.skipped, ["B"]);
  assert.equal(days.events[0].end.getTime(), new Date(2026, 11, 9).getTime());
  // without resources RESOURCE is not read
  const free = M.events([{ KEY: "X", RESOURCE: "nobody", START: "2026-12-07", END: "2026-12-07" }]);
  assert.equal(free.events.length, 1);
  assert.equal(free.events[0].resourceIds, undefined);
});

test("Scheduler: a moved event keeps the other fields and the shape of its dates", () => {
  const rows = [
    { KEY: "SO1", RESOURCE: "T1", START: "2026-12-07 08:00", END: "2026-12-07 12:00", TITLE: "Boiler" },
    { KEY: "SO2", RESOURCE: "T2", START: "20261208", END: "20261209", ALL_DAY: false },
    { KEY: "SO3", RESOURCE: "T2", START: "20261208080000", END: "20261208093000" },
  ];
  const moved = M.changed(rows, "SO1", new Date(2026, 11, 8, 9, 30), new Date(2026, 11, 8, 13, 30), false, "T2");
  assert.deepEqual(moved.row, { KEY: "SO1", RESOURCE: "T2", START: "2026-12-08 09:30", END: "2026-12-08 13:30", TITLE: "Boiler" });
  assert.equal(moved.rows[1], rows[1]);
  // an all-day event: the END is its last day again
  const day = M.changed(rows, "SO2", new Date(2026, 11, 9), new Date(2026, 11, 12), true);
  assert.deepEqual(day.row, { KEY: "SO2", RESOURCE: "T2", START: "20261209", END: "20261211", ALL_DAY: true });
  // dragged into the hours: the dates get a time, ALL_DAY keeps its shape
  const timed = M.changed(rows, "SO2", new Date(2026, 11, 9, 10), new Date(2026, 11, 9, 11), false);
  assert.equal(timed.row.START, "20261209100000");
  assert.equal(timed.row.END, "20261209110000");
  assert.equal("ALL_DAY" in timed.row, true);
  assert.equal(timed.row.ALL_DAY, false);
  // compact with a time stays compact, the resource stays without a new one
  const compact = M.changed(rows, "SO3", new Date(2026, 11, 8, 10), new Date(2026, 11, 8, 11, 15), false);
  assert.deepEqual(compact.row, { KEY: "SO3", RESOURCE: "T2", START: "20261208100000", END: "20261208111500" });
  // a group line is no resource
  assert.equal(M.changed(rows, "SO3", new Date(2026, 11, 8), new Date(2026, 11, 8, 1), false, `${M.GROUP}North`).row.RESOURCE, "T2");
  // no end from the calendar: an hour, or a day
  assert.equal(M.changed(rows, "SO1", new Date(2026, 11, 8, 9), null, false).row.END, "2026-12-08 10:00");
  assert.equal(M.changed(rows, "Z", new Date(), new Date(), false), null);
});

test("Scheduler: a selection and the toolbar", () => {
  assert.deepEqual(M.selection(new Date(2026, 11, 7, 8), new Date(2026, 11, 7, 10, 30), false), {
    start: "2026-12-07 08:00",
    end: "2026-12-07 10:30",
  });
  assert.deepEqual(M.selection(new Date(2026, 11, 7), new Date(2026, 11, 9), true), { start: "2026-12-07", end: "2026-12-08" });
  assert.deepEqual(M.toolbar(""), { start: "prev,next today", center: "title", end: "" });
  assert.equal(M.toolbar("resourcetimelineday, resourceTimelineWeek,resourceTimelineWeek").end, "resourceTimelineDay,resourceTimelineWeek");
  assert.equal(M.sameDay(new Date(2026, 11, 7, 1), new Date(2026, 11, 7, 23)), true);
  assert.equal(M.sameDay(new Date(2026, 11, 7), new Date(2026, 11, 8)), false);
});

const LANGUAGES = ["de", "en", "fr", "es", "it", "nl", "pt", "pl", "cs", "sv", "da", "fi", "nb", "ja", "zh", "ko", "ru", "tr"];

test("Scheduler: the texts of the languages SAP ships most", () => {
  const keys = Object.keys(M.TEXTS.en);
  [...LANGUAGES, "zh-hant"].forEach((language) => {
    assert.deepEqual(Object.keys(M.TEXTS[language]), keys, `${language}: every text`);
    Object.values(M.TEXTS[language]).forEach((value) => assert.ok(value.trim(), `${language}: no empty text`));
    assert.ok(M.TEXTS[language].more.includes("{0}"), `${language}: more names the number`);
  });
  assert.equal(M.textKey("de-DE"), "de");
  assert.equal(M.textKey("DE_ch"), "de");
  assert.equal(M.textKey("zh-CN"), "zh");
  assert.equal(M.textKey("zh_TW"), "zh-hant");
  assert.equal(M.textKey("zh-Hant-HK"), "zh-hant");
  assert.equal(M.textKey("no"), "nb");
  assert.equal(M.textKey("hu"), "");
  assert.equal(M.textKey(""), "");
});

test("Scheduler: today and the units from Intl, the same as the table", () => {
  // Node has full ICU: what a browser derives is what the table holds for
  // an older one
  [...LANGUAGES, "zh-TW"].forEach((language) => {
    const own = M.intlUnits(language);
    assert.ok(own, `${language}: Intl knows it`);
    const table = M.TEXTS[M.textKey(language)];
    ["today", "day", "week", "month", "year"].forEach((key) => assert.equal(own[key], table[key], `${language}: ${key}`));
  });
  assert.deepEqual(M.intlUnits("de-DE"), { today: "Heute", day: "Tag", week: "Woche", month: "Monat", year: "Jahr" });
  assert.equal(M.intlUnits("tr").today, "Bugün");
  assert.equal(M.capitalize("istanbul", "tr"), "İstanbul", "the casing of the language");
  assert.equal(M.capitalize("", "de"), "");
  // a language the table does not have: Intl's words, English for the rest
  const hu = M.texts("hu-HU");
  assert.equal(hu.today, "Ma");
  assert.equal(hu.list, "List");
  // no Intl, an Intl without DisplayNames, a tag Intl refuses: the table
  assert.equal(M.intlUnits("de", null), null);
  assert.equal(M.intlUnits("de", { RelativeTimeFormat: Intl.RelativeTimeFormat, getCanonicalLocales: Intl.getCanonicalLocales }), null);
  assert.equal(M.intlUnits("not a tag!"), null);
  const old = { getCanonicalLocales: Intl.getCanonicalLocales };
  assert.equal(M.texts("fr", old).today, "Aujourd’hui");
  assert.equal(M.texts("xx", old).today, "Today");
  assert.equal(M.texts("ru").more(3), "+ ещё 3");
  assert.equal(M.texts("de").more(2), "+2 weitere");
  assert.equal(M.texts("ja").allDay, "終日");
  assert.equal(M.texts("").noEvents, "No events");
});

test("Scheduler: buttonText is a function of EventCalendar's texts", () => {
  const defaults = { today: "today", resourceTimelineDay: "day", next: "Next day", prev: "Previous day", custom: "kept" };
  const de = M.buttonText("de-DE")(defaults);
  assert.equal(de.today, "Heute");
  assert.equal(de.resourceTimelineDay, "Tag");
  assert.equal(de.resourceTimelineWeek, "Woche");
  assert.equal(de.dayGridMonth, "Monat");
  assert.equal(de.listWeek, "Liste");
  assert.equal(de.next, "Weiter");
  assert.equal(de.close, "Schließen");
  assert.equal(de.custom, "kept", "a text the control does not know stays");
  const en = M.buttonText("en-US")(defaults);
  assert.equal(en.today, "Today");
  assert.equal(en.timeGridWeek, "Week");
  assert.equal(M.buttonText("fr")({}).today, "Aujourd’hui");
  assert.equal(M.buttonText("es")(undefined).resourceTimelineMonth, "Mes");
  assert.equal(M.buttonText("zh-TW")({}).timeGridWeek, "週");
  assert.equal(M.buttonText("zh-CN")({}).timeGridWeek, "周");
});
