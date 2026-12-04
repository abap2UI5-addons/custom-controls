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

  // The texts of the calendar in the language of UI5, for the languages SAP
  // ships most. Today, day, week, month and year are taken from the
  // browser's Intl where it knows the language - "today" from
  // RelativeTimeFormat (day 0 with numeric: "auto"), the units from
  // DisplayNames (type dateTimeField) -, this table is what an older browser
  // gets for them, and the only source of the rest. {0} in `more` is the
  // number of entries left out. A language the table does not have gets
  // Intl's words and English for the rest.
  const TEXTS = {
    en: {
      today: "Today",
      day: "Day",
      week: "Week",
      month: "Month",
      year: "Year",
      list: "List",
      prev: "Previous",
      next: "Next",
      close: "Close",
      expand: "Expand",
      collapse: "Collapse",
      allDay: "All day",
      more: "+{0} more",
      noEvents: "No events",
    },
    de: {
      today: "Heute",
      day: "Tag",
      week: "Woche",
      month: "Monat",
      year: "Jahr",
      list: "Liste",
      prev: "Zur\u00fcck",
      next: "Weiter",
      close: "Schlie\u00dfen",
      expand: "Aufklappen",
      collapse: "Zuklappen",
      allDay: "Ganzt\u00e4gig",
      more: "+{0} weitere",
      noEvents: "Keine Termine",
    },
    fr: {
      today: "Aujourd\u2019hui",
      day: "Jour",
      week: "Semaine",
      month: "Mois",
      year: "Ann\u00e9e",
      list: "Liste",
      prev: "Pr\u00e9c\u00e9dent",
      next: "Suivant",
      close: "Fermer",
      expand: "D\u00e9velopper",
      collapse: "R\u00e9duire",
      allDay: "Toute la journ\u00e9e",
      more: "+{0} autres",
      noEvents: "Aucun \u00e9v\u00e9nement",
    },
    es: {
      today: "Hoy",
      day: "D\u00eda",
      week: "Semana",
      month: "Mes",
      year: "A\u00f1o",
      list: "Lista",
      prev: "Anterior",
      next: "Siguiente",
      close: "Cerrar",
      expand: "Expandir",
      collapse: "Contraer",
      allDay: "Todo el d\u00eda",
      more: "+{0} m\u00e1s",
      noEvents: "No hay eventos",
    },
    it: {
      today: "Oggi",
      day: "Giorno",
      week: "Settimana",
      month: "Mese",
      year: "Anno",
      list: "Elenco",
      prev: "Precedente",
      next: "Successivo",
      close: "Chiudi",
      expand: "Espandi",
      collapse: "Comprimi",
      allDay: "Tutto il giorno",
      more: "+{0} altri",
      noEvents: "Nessun evento",
    },
    nl: {
      today: "Vandaag",
      day: "Dag",
      week: "Week",
      month: "Maand",
      year: "Jaar",
      list: "Lijst",
      prev: "Vorige",
      next: "Volgende",
      close: "Sluiten",
      expand: "Uitvouwen",
      collapse: "Samenvouwen",
      allDay: "Hele dag",
      more: "+{0} meer",
      noEvents: "Geen afspraken",
    },
    pt: {
      today: "Hoje",
      day: "Dia",
      week: "Semana",
      month: "M\u00eas",
      year: "Ano",
      list: "Lista",
      prev: "Anterior",
      next: "Pr\u00f3ximo",
      close: "Fechar",
      expand: "Expandir",
      collapse: "Recolher",
      allDay: "Dia inteiro",
      more: "+{0} mais",
      noEvents: "Sem eventos",
    },
    pl: {
      today: "Dzisiaj",
      day: "Dzie\u0144",
      week: "Tydzie\u0144",
      month: "Miesi\u0105c",
      year: "Rok",
      list: "Lista",
      prev: "Poprzedni",
      next: "Nast\u0119pny",
      close: "Zamknij",
      expand: "Rozwi\u0144",
      collapse: "Zwi\u0144",
      allDay: "Ca\u0142y dzie\u0144",
      more: "+{0} wi\u0119cej",
      noEvents: "Brak wydarze\u0144",
    },
    cs: {
      today: "Dnes",
      day: "Den",
      week: "T\u00fdden",
      month: "M\u011bs\u00edc",
      year: "Rok",
      list: "Seznam",
      prev: "P\u0159edchoz\u00ed",
      next: "Dal\u0161\u00ed",
      close: "Zav\u0159\u00edt",
      expand: "Rozbalit",
      collapse: "Sbalit",
      allDay: "Cel\u00fd den",
      more: "+{0} dal\u0161\u00ed",
      noEvents: "\u017d\u00e1dn\u00e9 ud\u00e1losti",
    },
    sv: {
      today: "I dag",
      day: "Dag",
      week: "Vecka",
      month: "M\u00e5nad",
      year: "\u00c5r",
      list: "Lista",
      prev: "F\u00f6reg\u00e5ende",
      next: "N\u00e4sta",
      close: "St\u00e4ng",
      expand: "Expandera",
      collapse: "Komprimera",
      allDay: "Heldag",
      more: "+{0} till",
      noEvents: "Inga h\u00e4ndelser",
    },
    da: {
      today: "I dag",
      day: "Dag",
      week: "Uge",
      month: "M\u00e5ned",
      year: "\u00c5r",
      list: "Liste",
      prev: "Forrige",
      next: "N\u00e6ste",
      close: "Luk",
      expand: "Udvid",
      collapse: "Skjul",
      allDay: "Hele dagen",
      more: "+{0} flere",
      noEvents: "Ingen begivenheder",
    },
    fi: {
      today: "T\u00e4n\u00e4\u00e4n",
      day: "P\u00e4iv\u00e4",
      week: "Viikko",
      month: "Kuukausi",
      year: "Vuosi",
      list: "Luettelo",
      prev: "Edellinen",
      next: "Seuraava",
      close: "Sulje",
      expand: "Laajenna",
      collapse: "Supista",
      allDay: "Koko p\u00e4iv\u00e4",
      more: "+{0} lis\u00e4\u00e4",
      noEvents: "Ei tapahtumia",
    },
    nb: {
      today: "I dag",
      day: "Dag",
      week: "Uke",
      month: "M\u00e5ned",
      year: "\u00c5r",
      list: "Liste",
      prev: "Forrige",
      next: "Neste",
      close: "Lukk",
      expand: "Utvid",
      collapse: "Skjul",
      allDay: "Hele dagen",
      more: "+{0} til",
      noEvents: "Ingen hendelser",
    },
    ja: {
      today: "\u4eca\u65e5",
      day: "\u65e5",
      week: "\u9031",
      month: "\u6708",
      year: "\u5e74",
      list: "\u30ea\u30b9\u30c8",
      prev: "\u524d\u3078",
      next: "\u6b21\u3078",
      close: "\u9589\u3058\u308b",
      expand: "\u5c55\u958b",
      collapse: "\u6298\u308a\u305f\u305f\u3080",
      allDay: "\u7d42\u65e5",
      more: "\u4ed6 {0} \u4ef6",
      noEvents: "\u4e88\u5b9a\u306f\u3042\u308a\u307e\u305b\u3093",
    },
    zh: {
      today: "\u4eca\u5929",
      day: "\u65e5",
      week: "\u5468",
      month: "\u6708",
      year: "\u5e74",
      list: "\u5217\u8868",
      prev: "\u4e0a\u4e00\u4e2a",
      next: "\u4e0b\u4e00\u4e2a",
      close: "\u5173\u95ed",
      expand: "\u5c55\u5f00",
      collapse: "\u6298\u53e0",
      allDay: "\u5168\u5929",
      more: "\u53e6\u5916 {0} \u4e2a",
      noEvents: "\u6ca1\u6709\u4e8b\u4ef6",
    },
    "zh-hant": {
      today: "\u4eca\u5929",
      day: "\u65e5",
      week: "\u9031",
      month: "\u6708",
      year: "\u5e74",
      list: "\u5217\u8868",
      prev: "\u4e0a\u4e00\u500b",
      next: "\u4e0b\u4e00\u500b",
      close: "\u95dc\u9589",
      expand: "\u5c55\u958b",
      collapse: "\u6536\u5408",
      allDay: "\u5168\u5929",
      more: "\u53e6\u5916 {0} \u500b",
      noEvents: "\u6c92\u6709\u4e8b\u4ef6",
    },
    ko: {
      today: "\uc624\ub298",
      day: "\uc77c",
      week: "\uc8fc",
      month: "\uc6d4",
      year: "\ub144",
      list: "\ubaa9\ub85d",
      prev: "\uc774\uc804",
      next: "\ub2e4\uc74c",
      close: "\ub2eb\uae30",
      expand: "\ud3bc\uce58\uae30",
      collapse: "\uc811\uae30",
      allDay: "\uc885\uc77c",
      more: "+{0}\uac1c \ub354\ubcf4\uae30",
      noEvents: "\uc77c\uc815\uc774 \uc5c6\uc2b5\ub2c8\ub2e4",
    },
    ru: {
      today: "\u0421\u0435\u0433\u043e\u0434\u043d\u044f",
      day: "\u0414\u0435\u043d\u044c",
      week: "\u041d\u0435\u0434\u0435\u043b\u044f",
      month: "\u041c\u0435\u0441\u044f\u0446",
      year: "\u0413\u043e\u0434",
      list: "\u0421\u043f\u0438\u0441\u043e\u043a",
      prev: "\u041d\u0430\u0437\u0430\u0434",
      next: "\u0412\u043f\u0435\u0440\u0451\u0434",
      close: "\u0417\u0430\u043a\u0440\u044b\u0442\u044c",
      expand: "\u0420\u0430\u0437\u0432\u0435\u0440\u043d\u0443\u0442\u044c",
      collapse: "\u0421\u0432\u0435\u0440\u043d\u0443\u0442\u044c",
      allDay: "\u0412\u0435\u0441\u044c \u0434\u0435\u043d\u044c",
      more: "+ \u0435\u0449\u0451 {0}",
      noEvents: "\u041d\u0435\u0442 \u0441\u043e\u0431\u044b\u0442\u0438\u0439",
    },
    tr: {
      today: "Bug\u00fcn",
      day: "G\u00fcn",
      week: "Hafta",
      month: "Ay",
      year: "Y\u0131l",
      list: "Liste",
      prev: "\u00d6nceki",
      next: "Sonraki",
      close: "Kapat",
      expand: "Geni\u015flet",
      collapse: "Daralt",
      allDay: "T\u00fcm g\u00fcn",
      more: "+{0} daha",
      noEvents: "Etkinlik yok",
    },
  };

  /**
   * The entry of TEXTS for a language tag (de, de-DE, zh_TW, zh-Hant-HK
   * ...): Chinese of Taiwan, Hong Kong and Macao is the traditional one,
   * Norwegian (no, nn) Bokmal; "" for a language the table does not have.
   */
  function textKey(language) {
    const tag = text(language).toLowerCase().replace(/_/g, "-");
    const [base, ...rest] = tag.split("-");
    if (base === "zh") return rest.some((part) => ["hant", "tw", "hk", "mo"].includes(part)) ? "zh-hant" : "zh";
    if (base === "no" || base === "nn") return "nb";
    return Object.prototype.hasOwnProperty.call(TEXTS, base) ? base : "";
  }

  /** A text with its first letter in upper case, as the language writes it. */
  function capitalize(value, language) {
    const raw = String(value ?? "");
    if (!raw) return raw;
    let first;
    try {
      first = raw[0].toLocaleUpperCase(language || undefined);
    } catch (e) {
      first = raw[0].toUpperCase();
    }
    return first + raw.slice(1);
  }

  /**
   * Today, day, week, month and year from Intl, the first letter in upper
   * case - only where Intl supports the language itself, as it would answer
   * in another one otherwise; null where it cannot.
   */
  function intlUnits(language, intl = globalThis.Intl) {
    try {
      if (!intl || typeof intl.DisplayNames !== "function" || typeof intl.RelativeTimeFormat !== "function") return null;
      const tag = intl.getCanonicalLocales(text(language).replace(/_/g, "-"))[0];
      if (!tag) return null;
      if (!intl.DisplayNames.supportedLocalesOf([tag]).length || !intl.RelativeTimeFormat.supportedLocalesOf([tag]).length) return null;
      const names = new intl.DisplayNames([tag], { type: "dateTimeField" });
      const out = {
        today: new intl.RelativeTimeFormat([tag], { numeric: "auto" }).format(0, "day"),
        day: names.of("day"),
        week: names.of("weekOfYear"),
        month: names.of("month"),
        year: names.of("year"),
      };
      if (Object.values(out).some((value) => typeof value !== "string" || !value)) return null;
      Object.keys(out).forEach((key) => {
        out[key] = capitalize(out[key], tag);
      });
      return out;
    } catch (e) {
      // no Intl, no DisplayNames of type dateTimeField, a tag it refuses
      return null;
    }
  }

  /**
   * Every text of the calendar in a language (de, de-DE, en-US ...): today,
   * day, week, month, year, list, prev, next, close, expand, collapse,
   * allDay, more (a function of the number of entries) and noEvents.
   */
  function texts(language, intl = globalThis.Intl) {
    const table = TEXTS[textKey(language)] || TEXTS.en;
    const out = { ...table };
    const own = intlUnits(language, intl);
    if (own) Object.assign(out, own);
    out.more = (count) => table.more.replace("{0}", String(count));
    return out;
  }

  /**
   * The buttonText of EventCalendar in a language: a function of the texts
   * EventCalendar has, as a view adds its own to them - an object would have
   * to name every one.
   */
  function buttonText(language, intl = globalThis.Intl) {
    const t = texts(language, intl);
    const words = {
      today: t.today,
      dayGridDay: t.day,
      dayGridWeek: t.week,
      dayGridMonth: t.month,
      listDay: t.list,
      listWeek: t.list,
      listMonth: t.list,
      listYear: t.list,
      resourceTimeGridDay: t.day,
      resourceTimeGridWeek: t.week,
      resourceTimelineDay: t.day,
      resourceTimelineWeek: t.week,
      resourceTimelineMonth: t.month,
      resourceTimelineYear: t.year,
      timeGridDay: t.day,
      timeGridWeek: t.week,
      prev: t.prev,
      next: t.next,
      close: t.close,
      expand: t.expand,
      collapse: t.collapse,
    };
    return (defaults) => ({ ...(defaults || {}), ...words });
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
    TEXTS,
    VIEWS,
    buttonText,
    capitalize,
    intlUnits,
    textKey,
    texts,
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
