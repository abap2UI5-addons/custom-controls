// z2ui5_cci.cc.SchedulerMath - the rows of a Scheduler as the resources and
// events EventCalendar draws, and what the user dragged as the text ABAP
// sent.
//
// The dates are the Gantt's (GanttMath): 2026-12-04, 2026-12-04 06:30 or
// compact 20261204 / 20261204063000, written back in the shape they came in.
// An END without a time is the whole of that day, an END with a time the
// moment the event ends.
//
// Pure: rows in, plain objects out. tools/scheduler.test.mjs checks it
// without a browser.
sap.ui.define(["z2ui5_cci/cc/GanttMath"], (GanttMath) => {
  "use strict";

  const text = (value) => String(value ?? "").trim();
  const DAY = 86400000;
  const HOUR = 3600000;

  // the views of EventCalendar the control offers
  const VIEWS = [
    "resourceTimelineDay",
    "resourceTimelineWeek",
    "resourceTimelineMonth",
    "resourceTimeGridDay",
    "resourceTimeGridWeek",
    "timeGridDay",
    "timeGridWeek",
    "dayGridMonth",
    "listWeek",
  ];

  /** A view as EventCalendar names it; case does not matter. */
  function view(value) {
    const want = text(value).toLowerCase();
    return VIEWS.find((name) => name.toLowerCase() === want) || "resourceTimelineWeek";
  }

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

  /**
   * A length of time as EventCalendar reads it, HH:MM:SS - from 00:30,
   * 00:30:00, a TIMS 003000, 30 (minutes), 30m or 2h. `fallback` for anything
   * else.
   */
  function duration(value, fallback = "") {
    const raw = text(value).toLowerCase();
    let minutes = null;
    let match;
    if ((match = /^(\d{1,2}):(\d{2})(?::(\d{2}))?$/.exec(raw))) {
      minutes = Number(match[1]) * 60 + Number(match[2]) + Number(match[3] || 0) / 60;
    } else if ((match = /^(\d{2})(\d{2})(\d{2})$/.exec(raw))) {
      minutes = Number(match[1]) * 60 + Number(match[2]) + Number(match[3]) / 60;
    } else if ((match = /^(\d+)\s*(m|min)?$/.exec(raw))) {
      minutes = Number(match[1]);
    } else if ((match = /^(\d+)\s*h$/.exec(raw))) {
      minutes = Number(match[1]) * 60;
    }
    if (minutes === null || !Number.isFinite(minutes)) return fallback;
    const seconds = Math.round(minutes * 60);
    const pad = (n) => String(n).padStart(2, "0");
    return `${pad(Math.floor(seconds / 3600))}:${pad(Math.floor((seconds % 3600) / 60))}:${pad(seconds % 60)}`;
  }

  // the id of the line a GROUP of resources is drawn under - not a key of
  // the app's, so a selection on it names no resource
  const GROUP = "⁣group:";
  const isGroup = (id) => String(id ?? "").startsWith(GROUP);

  /**
   * The rows of the resource table as EventCalendar's resources, a tree:
   * a row with a PARENT that is a row is drawn under it, a row with a GROUP
   * (and no PARENT) under a line of that name. A row without a key, or with
   * a key that was there before, is left out and listed in `skipped`.
   *
   * `color` turns a row with a COLOR or a STATE into the colour of the
   * events on it that have none of their own.
   */
  function resources(rows, color = () => "") {
    const nodes = new Map();
    const order = [];
    const skipped = [];
    (Array.isArray(rows) ? rows : []).forEach((row, index) => {
      const key = text(row?.KEY);
      if (!key || nodes.has(key)) {
        skipped.push(key || `#${index}`);
        return;
      }
      const node = { id: key, title: text(row?.TITLE) || key };
      if (text(row?.COLOR) || text(row?.STATE)) node.eventBackgroundColor = color(row);
      nodes.set(key, node);
      order.push({ key, parent: text(row?.PARENT), group: text(row?.GROUP) });
    });

    // the parent of a row, unless that would make a ring
    const parentOf = new Map();
    order.forEach(({ key, parent }) => {
      if (!parent || parent === key || !nodes.has(parent)) return;
      let up = parent;
      while (up) {
        if (up === key) return;
        up = parentOf.get(up);
      }
      parentOf.set(key, parent);
    });

    const tree = [];
    const groups = new Map();
    order.forEach(({ key, group }) => {
      const node = nodes.get(key);
      const parent = parentOf.get(key);
      if (parent) {
        const above = nodes.get(parent);
        (above.children = above.children || []).push(node);
      } else if (group) {
        if (!groups.has(group)) {
          const line = { id: `${GROUP}${group}`, title: group, children: [] };
          groups.set(group, line);
          tree.push(line);
        }
        groups.get(group).children.push(node);
      } else {
        tree.push(node);
      }
    });
    return { resources: tree, keys: new Set(nodes.keys()), skipped };
  }

  /** The end of an event as EventCalendar takes it: an END without a time is the day after, 00:00. */
  function endOf(parsed) {
    if (parsed.time) return parsed.date;
    const next = new Date(parsed.date.getTime());
    next.setDate(next.getDate() + 1);
    return next;
  }

  /**
   * The rows of the event table as EventCalendar's events. With resources
   * every event names one in RESOURCE; without, RESOURCE is not read. An
   * event without a key, with a key that was there before, without a valid
   * START and END, ending before it starts or naming a resource that is not
   * there is left out and listed in `skipped`.
   *
   * An event is all-day when ALL_DAY is set or neither START nor END has a
   * time. READONLY set (or EDITABLE there and not set) holds it in place.
   */
  function events(rows, keys = new Set(), color = () => "") {
    const seen = new Set();
    const out = [];
    const skipped = [];
    (Array.isArray(rows) ? rows : []).forEach((row, index) => {
      const key = text(row?.KEY);
      const start = GanttMath.parse(row?.START);
      const end = GanttMath.parse(row?.END);
      const resource = text(row?.RESOURCE);
      const bad = !key || seen.has(key) || !start || !end || (keys.size > 0 && !keys.has(resource));
      // an END without a time before the day of the START ends before it, too
      const day = bad ? null : new Date(start.date.getFullYear(), start.date.getMonth(), start.date.getDate());
      if (bad || endOf(end) < start.date || (!end.time && end.date < day)) {
        skipped.push(key || `#${index}`);
        return;
      }
      seen.add(key);
      const locked = flag(row?.READONLY) === true || flag(row?.EDITABLE) === false;
      const event = {
        id: `e${out.length + 1}`,
        start: start.date,
        end: endOf(end),
        allDay: flag(row?.ALL_DAY) === true || (!start.time && !end.time),
        title: text(row?.TITLE) || key,
        extendedProps: { key, text: text(row?.TEXT) },
      };
      if (keys.size > 0) event.resourceIds = [resource];
      // EventCalendar reads startEditable before the option eventStartEditable,
      // and that before editable
      if (locked) Object.assign(event, { editable: false, startEditable: false, durationEditable: false });
      if (text(row?.COLOR) || text(row?.STATE)) event.backgroundColor = color(row);
      out.push(event);
    });
    return { events: out, skipped };
  }

  // the shape a date is written in: the one it came in, with a time when the
  // event now has one and the shape had none - a drag from the all-day line
  // into the hours must not lose the hour
  const shapeOf = (value, timed) => {
    const like = GanttMath.parse(value) || { time: false, compact: false };
    return timed && !like.time ? { ...like, time: true } : like;
  };

  /**
   * The rows of the event table with the new START, END (and RESOURCE) of
   * the event `key` after a drag or a stretch - each in the shape it came
   * in. An all-day END is the last day, inclusive. ALL_DAY is written only
   * when the row has it and it changed. The other fields of the row stay as
   * they are; null when `key` is no row.
   */
  function changed(rows, key, start, end, allDay, resource) {
    const list = Array.isArray(rows) ? rows : [];
    const index = list.findIndex((row) => text(row?.KEY) === key);
    if (index < 0 || !(start instanceof Date)) return null;
    const row = list[index];
    const until = end instanceof Date ? end : new Date(start.getTime() + (allDay ? DAY : HOUR));
    const startShape = shapeOf(row.START, !allDay);
    const endShape = shapeOf(row.END, !allDay);
    const next = {
      ...row,
      START: GanttMath.format(start, startShape),
      END: endShape.time ? GanttMath.format(until, endShape) : GanttMath.format(lastDay(start, until), endShape),
    };
    if (resource !== undefined && resource !== null && !isGroup(resource)) next.RESOURCE = String(resource);
    if (Object.prototype.hasOwnProperty.call(row, "ALL_DAY") && flag(row.ALL_DAY) !== Boolean(allDay)) {
      next.ALL_DAY = flagLike(Boolean(allDay), row.ALL_DAY);
    }
    return { rows: list.map((entry, i) => (i === index ? next : entry)), row: next };
  }

  // the last day of an end that is the midnight after it; never before the start
  function lastDay(start, end) {
    const last = new Date(end.getTime() - 1);
    return last < start ? start : last;
  }

  /**
   * A range the user selected, as text: the days of an all-day range
   * (2026-12-04 to 2026-12-05, the end inclusive), a range of hours with
   * times (2026-12-04 08:00 to 2026-12-04 10:00).
   */
  function selection(start, end, allDay) {
    if (allDay) return { start: GanttMath.format(start, {}), end: GanttMath.format(lastDay(start, end), {}) };
    return { start: GanttMath.format(start, { time: true }), end: GanttMath.format(end, { time: true }) };
  }

  /** The key of a resource EventCalendar hands over; blank for a group line or none. */
  function resourceKey(resource) {
    const id = resource && typeof resource === "object" ? resource.id : resource;
    if (id === undefined || id === null || isGroup(id)) return "";
    return String(id);
  }

  /** Two dates on the same day. */
  const sameDay = (a, b) =>
    a instanceof Date &&
    b instanceof Date &&
    a.getFullYear() === b.getFullYear() &&
    a.getMonth() === b.getMonth() &&
    a.getDate() === b.getDate();

  // the texts of the buttons, by language; EventCalendar's own are English
  const LABELS = {
    de: {
      today: "Heute",
      resourceTimelineDay: "Tag",
      resourceTimelineWeek: "Woche",
      resourceTimelineMonth: "Monat",
      resourceTimeGridDay: "Tag",
      resourceTimeGridWeek: "Woche",
      timeGridDay: "Tag",
      timeGridWeek: "Woche",
      dayGridMonth: "Monat",
      listWeek: "Liste",
    },
  };

  /** The texts of the buttons in a language (de, de-DE ...); null for English. */
  function buttonText(language) {
    return LABELS[text(language).toLowerCase().split(/[-_]/)[0]] || null;
  }

  /** The toolbar: back, forward, today, the title and the views offered. */
  function toolbar(views) {
    const offered = text(views)
      .split(",")
      .map((name) => text(name))
      .filter(Boolean)
      .map(view);
    return { start: "prev,next today", center: "title", end: [...new Set(offered)].join(",") };
  }

  return {
    GROUP,
    VIEWS,
    buttonText,
    changed,
    duration,
    endOf,
    events,
    flag,
    flagLike,
    isGroup,
    resourceKey,
    resources,
    sameDay,
    selection,
    toolbar,
    view,
  };
});
