// z2ui5_cci.cc.ProjectGanttMath - the rows of a ProjectGantt as the tasks
// and links dhtmlxGantt draws, and what the user dragged as the text ABAP
// sent.
//
// The dates are the Gantt's (GanttMath): 2026-12-04, 2026-12-04 06:30 or
// compact 20261204 / 20261204063000, written back in the shape they came in.
// An END without a time is the whole of that day, an END with a time the
// moment the task ends; a task can give a DURATION in days instead of an END.
//
// Pure: rows in, plain objects out. tools/project-gantt.test.mjs checks it
// without a browser.
sap.ui.define(["z2ui5_cci/cc/GanttMath"], (GanttMath) => {
  "use strict";

  const text = (value) => String(value ?? "").trim();
  const DAY = 86400000;
  const has = (row, field) => row !== null && typeof row === "object" && Object.prototype.hasOwnProperty.call(row, field);

  /**
   * A flag of ABAP's as true or false: true, X, "true" and 1 are true; false,
   * blank, "false" and 0 are false. undefined when the field is not there.
   */
  function flag(value) {
    if (value === undefined || value === null) return undefined;
    if (typeof value === "boolean") return value;
    if (typeof value === "number") return value !== 0;
    const raw = text(value).toLowerCase();
    return raw === "x" || raw === "true" || raw === "1";
  }

  /** A flag in the shape `like` had: a boolean, X / blank, true / false, 1 / 0. */
  function flagLike(value, like) {
    if (typeof like === "boolean" || like === undefined || like === null) return value;
    if (typeof like === "number") return value ? 1 : 0;
    const raw = text(like).toLowerCase();
    if (raw === "true" || raw === "false") return value ? "true" : "false";
    if (raw === "1" || raw === "0") return value ? "1" : "0";
    return value ? "X" : "";
  }

  // dhtmlxGantt's codes of the four kinds of link
  const LINK_TYPES = { FS: "0", SS: "1", FF: "2", SF: "3" };
  const LINK_NAMES = { 0: "FS", 1: "SS", 2: "FF", 3: "SF" };
  const LONG = { finish_to_start: "FS", start_to_start: "SS", finish_to_finish: "FF", start_to_finish: "SF" };

  /** A link type - FS, SS, FF, SF, 0 to 3 or finish_to_start ... - as dhtmlxGantt's code; FS for anything else. */
  function linkType(value) {
    const raw = text(value);
    if (/^[0-3]$/.test(raw)) return raw;
    const name = LONG[raw.toLowerCase()] || raw.toUpperCase();
    return LINK_TYPES[name] || "0";
  }

  /** dhtmlxGantt's code of a link type as text in the shape `like` had: FS or 0. */
  function linkTypeText(code, like) {
    const raw = text(code);
    if (typeof like === "number") return Number(raw);
    if (/^[0-3]$/.test(text(like))) return raw;
    return LINK_NAMES[raw] || "FS";
  }

  /** task, project or milestone; task for anything else. */
  function type(value) {
    const raw = text(value).toLowerCase();
    return raw === "project" || raw === "milestone" ? raw : "task";
  }

  /** A progress of the row as 0 to 1: PROGRESS / scale (100 for percent, 1 for a share). */
  function progress(value, scale = 100) {
    const n = Number(value);
    if (!Number.isFinite(n) || !(scale > 0)) return 0;
    return Math.min(Math.max(n / scale, 0), 1);
  }

  /** The end dhtmlxGantt takes: an END without a time is the day after, 00:00. */
  function endOf(parsed) {
    if (parsed.time) return parsed.date;
    const next = new Date(parsed.date.getTime());
    next.setDate(next.getDate() + 1);
    return next;
  }

  // the midnight that starts the day of a date
  const dayOf = (date) => new Date(date.getFullYear(), date.getMonth(), date.getDate());

  const addDays = (date, days) => {
    const next = new Date(date.getTime());
    next.setDate(next.getDate() + days);
    return next;
  };

  /** Whether the row is open: OPEN when it has one, else not CLOSED, else open. */
  function isOpen(row) {
    if (has(row, "OPEN")) return flag(row.OPEN) === true;
    if (has(row, "CLOSED")) return flag(row.CLOSED) !== true;
    return true;
  }

  /**
   * The rows of the bound tables as dhtmlxGantt's data: { data, links }.
   *
   * A task has an id of its own (1, 2, ...) and keeps its ID in `_key`; a
   * PARENT that is a task puts it below that one (a ring is broken). A task
   * without an ID, with an ID that was there before, without a valid START,
   * without an END or a DURATION (but a milestone) or ending before it
   * starts is left out and listed in `skipped`; so is a link whose ends are
   * not both tasks.
   *
   * `color` turns a row with a STATE or a COLOR into the colour of its bar.
   */
  function toData(tasks, links, { scale = 100, color = () => "" } = {}) {
    const rows = Array.isArray(tasks) ? tasks : [];
    const idOf = new Map();
    const out = [];
    const skipped = [];
    const spanOf = spans(rows);
    rows.forEach((row, index) => {
      const key = text(row?.ID);
      const kind = type(row?.TYPE);
      let start = GanttMath.parse(row?.START);
      let end = GanttMath.parse(row?.END);
      const days = Number(text(row?.DURATION) || NaN);
      // a summary task without dates spans the tasks below it
      if (kind === "project" && !start && spanOf(key)) {
        start = { date: spanOf(key).start, time: false };
        end = { date: spanOf(key).end, time: true };
      }
      if (!key || idOf.has(key) || !start) {
        skipped.push(key || `#${index}`);
        return;
      }
      let until = null;
      if (kind === "milestone") until = start.date;
      else if (end) until = endOf(end);
      else if (Number.isFinite(days) && days >= 0) until = addDays(start.date, days);
      if (!until || until < start.date || (end && !end.time && end.date < dayOf(start.date))) {
        skipped.push(key);
        return;
      }
      idOf.set(key, out.length + 1);
      const task = {
        id: out.length + 1,
        _key: key,
        text: text(row?.TEXT) || key,
        start_date: start.date,
        end_date: until,
        progress: progress(row?.PROGRESS, scale),
        type: kind,
        open: isOpen(row),
        _parentKey: text(row?.PARENT),
      };
      if (kind === "milestone") task.duration = 0;
      if (flag(row?.READONLY) === true) task.readonly = true;
      if (text(row?.COLOR) || text(row?.STATE)) task.color = color(row);
      out.push(task);
    });

    // the parent of a task, unless that would make a ring
    const parentKey = new Map();
    out.forEach((task) => {
      const parent = task._parentKey;
      delete task._parentKey;
      if (!parent || parent === task._key || !idOf.has(parent)) return;
      let up = parent;
      while (up) {
        if (up === task._key) return;
        up = parentKey.get(up);
      }
      parentKey.set(task._key, parent);
    });
    out.forEach((task) => {
      task.parent = parentKey.has(task._key) ? idOf.get(parentKey.get(task._key)) : 0;
    });

    const linkOut = [];
    const linkKeys = new Set();
    (Array.isArray(links) ? links : []).forEach((row, index) => {
      const source = text(row?.SOURCE);
      const target = text(row?.TARGET);
      const key = text(row?.ID) || `${source}-${target}`;
      if (!idOf.has(source) || !idOf.has(target) || source === target || linkKeys.has(key)) {
        skipped.push(`link ${key || `#${index}`}`);
        return;
      }
      linkKeys.add(key);
      linkOut.push({ id: linkOut.length + 1, _key: key, source: idOf.get(source), target: idOf.get(target), type: linkType(row?.TYPE) });
    });
    return { data: out, links: linkOut, skipped };
  }

  /**
   * For the rows: a function from an ID to the span { start, end } of the
   * tasks below it, at any depth - where a summary task without dates is
   * drawn. null for an ID with nothing dated below it.
   */
  function spans(rows) {
    const below = new Map();
    rows.forEach((row) => {
      const parent = text(row?.PARENT);
      if (!parent) return;
      if (!below.has(parent)) below.set(parent, []);
      below.get(parent).push(row);
    });
    const done = new Map();
    const spanOf = (key, path = new Set()) => {
      if (done.has(key)) return done.get(key);
      if (path.has(key)) return null;
      path.add(key);
      let span = null;
      (below.get(key) || []).forEach((row) => {
        const start = GanttMath.parse(row?.START);
        const end = GanttMath.parse(row?.END);
        const days = Number(text(row?.DURATION) || NaN);
        let own = null;
        if (start) {
          let until = start.date;
          if (type(row?.TYPE) !== "milestone" && end) until = endOf(end);
          else if (type(row?.TYPE) !== "milestone" && Number.isFinite(days) && days >= 0) until = addDays(start.date, days);
          own = { start: start.date, end: until };
        } else {
          own = spanOf(text(row?.ID), path);
        }
        if (!own) return;
        span = span
          ? { start: own.start < span.start ? own.start : span.start, end: own.end > span.end ? own.end : span.end }
          : { ...own };
      });
      path.delete(key);
      done.set(key, span);
      return span;
    };
    return (key) => (key ? spanOf(key) : null);
  }

  // the shape of a date to write: the one it came in, compact or not, with
  // or without a time
  const shapeOf = (value) => GanttMath.parse(value) || { time: false, compact: false };

  // the last day of an end that is the midnight after it; never before the start
  function lastDay(start, end) {
    const last = new Date(end.getTime() - 1);
    return last < start ? start : last;
  }

  /** A number of days in the shape `like` had - a number or a text. */
  const daysLike = (days, like) => (typeof like === "number" ? days : String(days));

  /**
   * The row with the dates and the progress dhtmlxGantt now has for its task
   * ({ start, end, progress } - Dates and 0 to 1), each field in the shape it
   * came in: START and END as dates (an END without a time is the last day),
   * DURATION in whole days when the row has a DURATION and no END, PROGRESS
   * in the row's scale (whole percent, or a share to two places). A milestone
   * has a START only. The row itself when nothing changed.
   */
  function taskRow(row, task, scale = 100) {
    const next = { ...row };
    const start = task.start;
    const end = task.end instanceof Date ? task.end : start;
    if (start instanceof Date) {
      next.START = GanttMath.format(start, shapeOf(row.START));
      if (type(row.TYPE) !== "milestone") {
        if (text(row.END)) {
          const shape = shapeOf(row.END);
          next.END = shape.time ? GanttMath.format(end, shape) : GanttMath.format(lastDay(start, end), shape);
        } else if (has(row, "DURATION")) {
          next.DURATION = daysLike(Math.max(Math.round((end.getTime() - start.getTime()) / DAY), 0), row.DURATION);
        }
      }
    }
    if (typeof task.progress === "number" && Number.isFinite(task.progress)) {
      const share = Math.min(Math.max(task.progress, 0), 1);
      // a progress dhtmlxGantt did not change keeps the value the row had
      if (Math.abs(share - progress(row.PROGRESS, scale)) > 0.0005) {
        const value = scale === 1 ? Math.round(share * 100) / 100 : Math.round(share * scale);
        next.PROGRESS = typeof row.PROGRESS === "string" ? String(value) : value;
      }
    }
    const same = ["START", "END", "DURATION", "PROGRESS"].every((field) => next[field] === row[field]);
    return same ? row : next;
  }

  /**
   * The task rows after a gesture: `states` maps an ID to what dhtmlxGantt
   * now has for it ({ start, end, progress }) - the task dragged and the
   * projects above it, whose dates follow (a project row without a START of
   * its own is left so). Returns the rows and the IDs of the rows that
   * changed; null when none did.
   */
  function applyTasks(rows, states, scale = 100) {
    const list = Array.isArray(rows) ? rows : [];
    const changed = [];
    const next = list.map((row) => {
      const key = text(row?.ID);
      const state = states.get(key);
      // a summary task without dates of its own stays without
      if (!state || (type(row?.TYPE) === "project" && !GanttMath.parse(row?.START))) return row;
      const updated = taskRow(row, state, scale);
      if (updated !== row) changed.push(key);
      return updated;
    });
    return changed.length ? { rows: next, changed } : null;
  }

  /** The rows with OPEN (or CLOSED) of the task `key` set to `open`; null when there is nothing to write. */
  function opened(rows, key, open) {
    const list = Array.isArray(rows) ? rows : [];
    const index = list.findIndex((row) => text(row?.ID) === key);
    if (index < 0) return null;
    const row = list[index];
    let next;
    if (has(row, "OPEN")) next = { ...row, OPEN: flagLike(open, row.OPEN) };
    else if (has(row, "CLOSED")) next = { ...row, CLOSED: flagLike(!open, row.CLOSED) };
    else return null;
    return list.map((entry, i) => (i === index ? next : entry));
  }

  /**
   * The link rows with one more: from `source` to `target` (IDs of tasks)
   * with dhtmlxGantt's `code` of its type. Its ID is SOURCE-TARGET, with a
   * number when that is taken; the fields are those of the rows already
   * there, blank. Returns { rows, row }.
   */
  function addLink(rows, source, target, code) {
    const list = Array.isArray(rows) ? rows : [];
    const taken = new Set(list.map((row) => text(row?.ID)));
    let id = `${source}-${target}`;
    for (let n = 2; taken.has(id); n += 1) id = `${source}-${target}-${n}`;
    const like = list[0] || {};
    const blank = Object.fromEntries(Object.keys(like).map((field) => [field, typeof like[field] === "number" ? 0 : ""]));
    const row = { ...blank, ID: id, SOURCE: source, TARGET: target, TYPE: linkTypeText(code, like.TYPE) };
    return { rows: [...list, row], row };
  }

  /** The link rows without the one with ID `key`; null when it is none. */
  function removeLink(rows, key) {
    const list = Array.isArray(rows) ? rows : [];
    const index = list.findIndex((row) => (text(row?.ID) || `${text(row?.SOURCE)}-${text(row?.TARGET)}`) === key);
    if (index < 0) return null;
    return list.filter((_, i) => i !== index);
  }

  /**
   * The scales of the timeline: day, week, month or quarter (the unit of a
   * column), each with the larger unit above it. dhtmlxGantt's format
   * strings; the quarter is written by the function.
   */
  function scales(value) {
    const name = text(value).toLowerCase();
    if (name === "week") {
      return { unit: "week", columnWidth: 70, scales: [{ unit: "month", step: 1, format: "%F %Y" }, { unit: "week", step: 1, format: "%d.%m." }] };
    }
    if (name === "month") {
      return { unit: "month", columnWidth: 80, scales: [{ unit: "year", step: 1, format: "%Y" }, { unit: "month", step: 1, format: "%M" }] };
    }
    if (name === "quarter") {
      return {
        unit: "quarter",
        columnWidth: 90,
        scales: [
          { unit: "year", step: 1, format: "%Y" },
          { unit: "quarter", step: 1, format: (date) => `Q${Math.floor(date.getMonth() / 3) + 1}` },
        ],
      };
    }
    return { unit: "day", columnWidth: 36, scales: [{ unit: "month", step: 1, format: "%F %Y" }, { unit: "day", step: 1, format: "%j" }] };
  }

  // the grid columns the control knows: the name dhtmlxGantt reads, the
  // label of its locale and a width
  const COLUMNS = {
    text: { name: "text", label: "column_text", width: 200, tree: true, align: "left" },
    start: { name: "start_date", label: "column_start_date", width: 90, align: "center" },
    end: { name: "end_date", label: "column_end_date", width: 90, align: "center" },
    duration: { name: "duration", label: "column_duration", width: 60, align: "center" },
    progress: { name: "progress", label: "", width: 60, align: "center" },
  };

  /**
   * The grid columns from the column rows ({ NAME, TITLE, WIDTH, ALIGN }):
   * NAME is text, start, end, duration or progress. Without rows text,
   * start and duration. `labels` are the column titles of dhtmlxGantt's
   * locale; a TITLE overrides. An unknown NAME is left out.
   */
  function columns(rows, labels = {}) {
    const list = Array.isArray(rows) && rows.length ? rows : [{ NAME: "text" }, { NAME: "start" }, { NAME: "duration" }];
    const out = [];
    const seen = new Set();
    list.forEach((row) => {
      const name = text(row?.NAME).toLowerCase();
      const known = COLUMNS[name];
      if (!known || seen.has(name)) return;
      seen.add(name);
      const width = Number(text(row?.WIDTH));
      const align = text(row?.ALIGN).toLowerCase();
      const column = {
        name: known.name,
        label: text(row?.TITLE) || labels[known.label] || (name === "progress" ? "%" : name),
        width: Number.isFinite(width) && width > 0 ? width : known.width,
        align: ["left", "center", "right"].includes(align) ? align : known.align,
        resize: true,
      };
      if (known.tree) column.tree = true;
      out.push(column);
    });
    if (!out.some((column) => column.tree) && out.length) out[0].tree = true;
    return out;
  }

  // the languages dhtmlxGantt names other than UI5 does
  const LOCALE_NAMES = { zh: "cn", zh_cn: "cn", ja: "jp", ko: "kr", uk: "ua", iw: "he" };

  /** The names of dhtmlxGantt's locales a language tag of UI5 may have, best first: de-AT -> de_at, de. */
  function localeCandidates(tag) {
    const raw = text(tag).toLowerCase().replace(/-/g, "_");
    const base = raw.split("_")[0];
    return [...new Set([LOCALE_NAMES[raw], raw, LOCALE_NAMES[base], base].filter(Boolean))];
  }

  /** The first of the candidates of a language tag that dhtmlxGantt has (`available`); en without one. */
  function locale(tag, available = []) {
    return localeCandidates(tag).find((code) => available.includes(code)) || "en";
  }

  return {
    LINK_TYPES,
    addLink,
    applyTasks,
    columns,
    endOf,
    flag,
    flagLike,
    isOpen,
    lastDay,
    linkType,
    linkTypeText,
    locale,
    localeCandidates,
    opened,
    progress,
    removeLink,
    scales,
    taskRow,
    toData,
    type,
  };
});
