// z2ui5_cci.cc.GanttMath - the rows of a Gantt as the tasks frappe-gantt
// draws, and the dates it hands back as the text ABAP sent.
//
// Pure: rows in, plain objects out. tools/gantt.test.mjs checks it without a
// browser - the date formats, the row a task lands on, what is escaped.
sap.ui.define([], () => {
  "use strict";

  const text = (value) => String(value ?? "").trim();
  const pad = (n, width = 2) => String(n).padStart(width, "0");

  // frappe-gantt writes a task's name and the texts of its popup as HTML
  const escapeHtml = (value) =>
    String(value ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");

  // A CSS class name the app gives a task: letters, digits, - and _ only.
  const cssClass = (value) =>
    text(value)
      .split(/\s+/)
      .filter((name) => /^[A-Za-z_][\w-]*$/.test(name))
      .join(" ");

  // The shapes a date arrives in from ABAP:
  //   2026-12-04            2026-12-04 06:30         2026-12-04T06:30:00
  //   20261204              20261204063000 (a TIMESTAMP, a DATS and a TIMS joined)
  const ISO = /^(\d{4})-(\d{2})-(\d{2})(?:[ T](\d{2}):(\d{2})(?::(\d{2}))?)?$/;
  const COMPACT = /^(\d{4})(\d{2})(\d{2})(?:(\d{2})(\d{2})(\d{2})?)?$/;

  /**
   * A date of ABAP's as { date, time, compact }: `date` in local time,
   * `time` whether it carries a time of day, `compact` whether it was
   * written without separators. null for anything else - and for 00000000,
   * the initial DATS.
   */
  function parse(value) {
    const raw = text(value);
    const match = ISO.exec(raw) || COMPACT.exec(raw);
    if (!match) return null;
    const [, y, m, d, hh, mm, ss] = match;
    if (Number(y) === 0) return null;
    const date = new Date(Number(y), Number(m) - 1, Number(d), Number(hh || 0), Number(mm || 0), Number(ss || 0));
    if (Number.isNaN(date.getTime()) || date.getMonth() !== Number(m) - 1) return null;
    return { date, time: hh !== undefined, compact: !raw.includes("-") };
  }

  /** A Date as text in the shape `like` (a result of parse) was written in. */
  function format(date, like) {
    const ymd = [date.getFullYear(), pad(date.getMonth() + 1), pad(date.getDate())];
    const hm = [pad(date.getHours()), pad(date.getMinutes())];
    if (like?.compact) return like.time ? `${ymd.join("")}${hm.join("")}${pad(date.getSeconds())}` : ymd.join("");
    return like?.time ? `${ymd.join("-")} ${hm.join(":")}` : ymd.join("-");
  }

  /**
   * The end of a task as frappe-gantt understands it. An end without a time
   * is the whole of that day - frappe does the same. An end WITH a time is
   * the moment the task ends; frappe would read a midnight end as "the whole
   * day" and add 24 hours, so a millisecond less is handed over.
   */
  function endOf(parsed) {
    if (!parsed.time) return parsed.date;
    const at = parsed.date;
    if (at.getHours() || at.getMinutes() || at.getSeconds()) return at;
    return new Date(at.getTime() - 1);
  }

  /**
   * The end frappe-gantt reports after a drag (the last second of the task)
   * as the text of the row: a date-only end is that day, an end with a time
   * is the minute after - the moment the task ends.
   */
  function endText(lastSecond, like) {
    if (!like?.time) return format(lastSecond, like);
    // to the nearest minute: a midnight end was handed over a millisecond
    // early (endOf)
    const end = new Date(Math.round((lastSecond.getTime() + 1000) / 60000) * 60000);
    return format(end, like);
  }

  /** 0 to 100 from a number or a text; anything else 0. */
  function progress(value) {
    const n = Number(value);
    if (!Number.isFinite(n)) return 0;
    return Math.min(Math.max(n, 0), 100);
  }

  /**
   * The rows of the bound tables as frappe-gantt's tasks.
   *
   * With `rows` every task carries `_row`, the position of the row its ROW
   * names - so that several tasks share one line, the orders of a work
   * centre. Without rows every task is a line of its own, as frappe draws
   * it. A task without a key, without a valid start and end, with an end
   * before its start or naming a row that does not exist is left out, and
   * listed in `skipped`.
   *
   * `color` turns a row into the fill of its bar - only called for a row
   * with a STATE or a COLOR.
   */
  function toTasks(tasks, rows, color = () => "") {
    const lines = axis(rows);
    const lineOf = new Map(lines.map((line, i) => [line.key, i]));
    const keys = new Set();
    // frappe-gantt puts the id of a task into CSS selectors: a key such as
    // 4711/0010 would break them, so a task has an id of its own and keeps
    // its key in _key
    const idOf = new Map();
    const out = [];
    const skipped = [];
    (Array.isArray(tasks) ? tasks : []).forEach((row, index) => {
      const key = text(row?.KEY);
      const start = parse(row?.START);
      const end = parse(row?.END);
      const line = lines.length ? lineOf.get(text(row?.ROW)) : index;
      if (!key || keys.has(key) || !start || !end || line === undefined || endOf(end) < start.date) {
        skipped.push(key || `#${index}`);
        return;
      }
      keys.add(key);
      idOf.set(key, `t${out.length + 1}`);
      const fill = text(row?.COLOR) || text(row?.STATE) ? color(row) : "";
      out.push({
        id: idOf.get(key),
        _key: key,
        _name: text(row?.NAME) || key,
        name: escapeHtml(text(row?.NAME) || key),
        start: start.date,
        end: endOf(end),
        progress: progress(row?.PROGRESS),
        dependencies: text(row?.DEPENDS)
          .split(",")
          .map((dep) => dep.trim())
          .filter((dep) => dep && dep !== key)
          .join(","),
        custom_class: cssClass(row?.CSS_CLASS),
        color: fill || undefined,
        _row: line,
        _source: index,
      });
    });
    // a dependency on a task that is not drawn would throw in frappe
    out.forEach((task) => {
      task.dependencies = task.dependencies
        .split(",")
        .filter((dep) => dep && keys.has(dep))
        .map((dep) => idOf.get(dep))
        .join(",");
    });
    return { tasks: out, lines, skipped };
  }

  /** The lines of the chart: [{ key, text, info }] in the order bound. */
  function axis(rows) {
    const seen = new Set();
    const out = [];
    (Array.isArray(rows) ? rows : []).forEach((row) => {
      const key = text(row?.KEY);
      if (!key || seen.has(key)) return;
      seen.add(key);
      out.push({ key, text: text(row?.TEXT) || key, info: text(row?.INFO) });
    });
    return out;
  }

  /**
   * The rows of `tasks` (the bound table) with the new START and END of the
   * task `key`, in the shape each of the two was written in. The other
   * fields of the row stay as they are; null when the key is not a row.
   */
  function moved(tasks, key, start, lastSecond) {
    const list = Array.isArray(tasks) ? tasks : [];
    const index = list.findIndex((row) => text(row?.KEY) === key);
    if (index < 0) return null;
    const row = list[index];
    const next = {
      ...row,
      START: format(start, parse(row.START)),
      END: endText(lastSecond, parse(row.END)),
    };
    return list.map((entry, i) => (i === index ? next : entry));
  }

  /** The rows with a new PROGRESS of the task `key`; null when it is none. */
  function progressed(tasks, key, value) {
    const list = Array.isArray(tasks) ? tasks : [];
    const index = list.findIndex((row) => text(row?.KEY) === key);
    if (index < 0) return null;
    return list.map((entry, i) => (i === index ? { ...entry, PROGRESS: Math.round(progress(value)) } : entry));
  }

  // the units of frappe-gantt's axis that have a fixed length
  const UNIT_MS = { millisecond: 1, second: 1000, minute: 60000, hour: 3600000, day: 86400000 };

  /**
   * How many steps of the axis lie between two dates - the length of a bar
   * in columns. null for a unit without a fixed length (month, year).
   */
  function units(start, end, unit, step = 1) {
    const size = UNIT_MS[unit];
    if (!size || !(step > 0)) return null;
    return Math.max(end.getTime() - start.getTime(), 0) / size / step;
  }

  // frappe-gantt's names of the view modes
  const MODES = ["Hour", "Quarter Day", "Half Day", "Day", "Week", "Month", "Year"];

  /**
   * The step a drag snaps to, as frappe-gantt writes it (1h, 7d). The app's
   * when it is one frappe reads right - a whole number and h, d or s;
   * frappe reads 15min as 15 months. Else an hour in the views of hours and
   * a day in the others.
   */
  function snap(value, mode) {
    const own = text(value);
    if (/^\d+(h|d|s)$/.test(own)) return own;
    return ["Hour", "Quarter Day", "Half Day"].includes(mode) ? "1h" : mode === "Month" || mode === "Year" ? "7d" : "1d";
  }

  /** A view mode as frappe-gantt names it; case and blanks do not matter. */
  function viewMode(value) {
    const want = text(value).toLowerCase().replace(/[\s_-]+/g, "");
    return MODES.find((mode) => mode.toLowerCase().replace(/\s+/g, "") === want) || "Day";
  }

  return { axis, endOf, snap, units, endText, escapeHtml, format, moved, parse, progress, progressed, toTasks, viewMode, MODES };
});
