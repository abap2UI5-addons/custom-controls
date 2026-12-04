// z2ui5_cci.cc.Scheduler - events on resources over time, moved, stretched
// and created with the mouse, with EventCalendar (vkurko).
//
// Two ABAP tables: `resources`, the lines - technicians, rooms, machines -
// optionally under a PARENT or in a GROUP, and `events`, one row per entry
// with a RESOURCE, a START, an END, a TITLE, a TEXT and a STATE or a COLOR.
// The views are EventCalendar's: a timeline of the resources by day, week
// or month, a time grid per resource, a week, a month and a list.
//
// A date is the text ABAP writes, the same as the Gantt's: 2026-12-04,
// 2026-12-04 06:30, or compact as a DATS (20261204) or a TIMESTAMP
// (20261204063000). An END without a time is the whole of that day, an END
// with a time the moment the event ends; an event without times is drawn
// all day.
//
// The user can
//   * click an event - `eventPress` with its key;
//   * drag an event to another time or resource, or stretch it (`editable`)
//     - the new START, END and RESOURCE are written into the bound row, in
//     the shape the row had, and `eventChange` is raised once, with key,
//     start, end and resource;
//   * select a free range (`selectable`) - `select` with start, end and
//     resource, for ABAP to create an entry;
//   * go back, forward, to today or to another view - `view` and `date` are
//     written back and `datesChange` is raised with the range shown.
// Bind `events`, `view` and `date` two-way to read what the user changed.
//
// Titles and texts are text: EventCalendar writes them as text nodes.
//
// The buttons, "all day", "+2 more" and "no events" follow the language of
// UI5 (or `locale`): today and the units from the browser's Intl, the rest
// from the table of SchedulerMath.
sap.ui.define(
  [
    "sap/ui/core/Control",
    "z2ui5_cci/cc/Util",
    "z2ui5_cci/cc/LibUrls",
    "z2ui5_cci/cc/SchedulerMath",
    "z2ui5_cci/cc/GanttMath",
    "z2ui5_cci/cc/ThemeColor",
  ],
  (Control, Util, LibUrls, SchedulerMath, GanttMath, ThemeColor) => {
    "use strict";

    // EventCalendar in the colours and the font of the UI5 theme; written
    // once for the page
    const STYLE_ID = "z2ui5CciSchedulerStyle";
    const STYLE = `
.z2ui5CciScheduler .ec{
  --ec-bg-color:${ThemeColor.base("surface")};
  --ec-text-color:${ThemeColor.base("text")};
  --ec-border-color:var(--sapList_BorderColor,#e5e5e5);
  --ec-button-bg-color:${ThemeColor.base("button")};
  --ec-button-border-color:${ThemeColor.base("buttonBorder")};
  --ec-button-text-color:${ThemeColor.base("buttonText")};
  --ec-button-active-bg-color:var(--sapButton_Active_Background,#0854a0);
  --ec-button-active-border-color:var(--sapButton_Active_BorderColor,#0854a0);
  --ec-button-active-text-color:var(--sapButton_Active_TextColor,#ffffff);
  --ec-today-bg-color:var(--sapList_SelectionBackgroundColor,#e5f0fa);
  --ec-highlight-color:var(--sapList_Hover_Background,#f5f5f5);
  --ec-event-bg-color:${ThemeColor.state("information")};
  --ec-now-indicator-color:${ThemeColor.state("error")};
  --ec-popup-bg-color:${ThemeColor.base("surface")};
  font-family:var(--sapFontFamily,"72","72full",Arial,Helvetica,sans-serif);
  font-size:var(--sapFontSize,0.875rem);
}
.z2ui5CciScheduler .ec-event-body{flex-direction:column;align-items:stretch;text-align:start;min-width:0}
.z2ui5CciScheduler .ec-event-text{font-size:0.75rem;opacity:0.9;overflow:hidden;text-overflow:ellipsis}
.z2ui5CciScheduler .ec-event-title{font-weight:bold;overflow:hidden;text-overflow:ellipsis}
`;

    function addStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = STYLE;
      document.head.appendChild(tag);
    }

    return Control.extend("z2ui5_cci.cc.Scheduler", {
      metadata: {
        properties: {
          // [{ KEY, RESOURCE, START, END, TITLE, TEXT, STATE, COLOR,
          //    ALL_DAY, READONLY }] - bind two-way to read moves back
          events: { type: "object[]", defaultValue: [] },
          // [{ KEY, TITLE, PARENT, GROUP, STATE, COLOR }]
          resources: { type: "object[]", defaultValue: [] },
          // resourceTimelineDay | resourceTimelineWeek | resourceTimelineMonth
          // | resourceTimeGridDay | resourceTimeGridWeek | timeGridDay |
          // timeGridWeek | dayGridMonth | listWeek - written back
          view: { type: "string", defaultValue: "resourceTimelineWeek" },
          // the date shown, as a Gantt date; empty: today - written back
          date: { type: "string", defaultValue: "" },
          // the views the toolbar offers, comma separated; empty: none
          viewButtons: { type: "string", defaultValue: "" },
          // the length of a slot: 00:30, 30 (minutes), 1h; empty: the view's
          slotDuration: { type: "string", defaultValue: "" },
          // the width of a slot of a timeline in pixels; 0: the library's (32)
          slotWidth: { type: "int", defaultValue: 0 },
          // the first and the last hour of a day: 06:00, 20:00
          minTime: { type: "string", defaultValue: "" },
          maxTime: { type: "string", defaultValue: "" },
          // 0 Sunday, 1 Monday ...
          firstDay: { type: "int", defaultValue: 1 },
          // de, en-US ...; empty: the language of UI5
          locale: { type: "string", defaultValue: "" },
          // events can be moved and stretched
          editable: { type: "boolean", defaultValue: true },
          // a free range can be selected
          selectable: { type: "boolean", defaultValue: true },
          // a line at the time it is now
          nowIndicator: { type: "boolean", defaultValue: true },
          // CSS height of the calendar; empty: as high as its content
          height: { type: "string", defaultValue: "" },
          width: { type: "string", defaultValue: "100%" },
          libUrl: { type: "string", defaultValue: LibUrls.eventCalendar },
          cssUrl: { type: "string", defaultValue: LibUrls.eventCalendarCss },
        },
        events: {
          eventPress: { parameters: { key: { type: "string" } } },
          // an event was moved or stretched
          eventChange: {
            parameters: {
              key: { type: "string" },
              start: { type: "string" },
              end: { type: "string" },
              resource: { type: "string" },
            },
          },
          // a free range was selected
          select: {
            parameters: {
              start: { type: "string" },
              end: { type: "string" },
              resource: { type: "string" },
              allDay: { type: "boolean" },
            },
          },
          // the user went to other dates or another view
          datesChange: {
            parameters: {
              start: { type: "string" },
              end: { type: "string" },
              view: { type: "string" },
              date: { type: "string" },
            },
          },
        },
      },

      _language() {
        const own = String(this.getLocale() || "").trim();
        if (own) return own;
        try {
          const tag = sap.ui.getCore().getConfiguration().getLanguageTag();
          if (tag) return String(tag);
        } catch (e) {
          // not in UI5 (the browser check): the page's language
        }
        return document.documentElement.getAttribute("lang") || "en";
      },

      _model() {
        const dom = this.getDomRef();
        const color = (row) => ThemeColor.ofRow(row);
        const res = SchedulerMath.resources(this.getResources(), color);
        const evs = SchedulerMath.events(this.getEvents(), res.keys, color);
        if (dom && (res.skipped.length || evs.skipped.length)) {
          Util.logError(
            `Scheduler: rows left out (no key, a key twice, no valid dates or an unknown resource): ${[...res.skipped, ...evs.skipped].join(", ")}`,
          );
        }
        return { resources: res.resources, events: evs.events };
      },

      _options(model) {
        const language = this._language();
        const date = GanttMath.parse(this.getDate());
        const options = {
          view: SchedulerMath.view(this.getView()),
          date: date ? date.date : new Date(),
          resources: model.resources,
          events: model.events,
          editable: this.getEditable(),
          // both true by default, and read before editable
          eventStartEditable: this.getEditable(),
          eventDurationEditable: this.getEditable(),
          selectable: this.getSelectable(),
          unselectAuto: true,
          firstDay: this.getFirstDay(),
          locale: language,
          nowIndicator: this.getNowIndicator(),
          headerToolbar: SchedulerMath.toolbar(this.getViewButtons()),
          eventContent: (info) => this._content(info),
          eventClick: (info) => this._onPress(info),
          eventDrop: (info) => this._onChange(info, info.newResource),
          eventResize: (info) => this._onChange(info),
          select: (info) => this._onSelect(info),
          datesSet: (info) => this._onDates(info),
        };
        // the buttons and the other texts in the language: as text nodes,
        // since EventCalendar reads a string of allDayContent as HTML
        const texts = SchedulerMath.texts(language);
        const node = (value) => ({ domNodes: [document.createTextNode(value)] });
        options.buttonText = SchedulerMath.buttonText(language);
        options.allDayContent = () => node(texts.allDay);
        options.moreLinkContent = ({ num }) => node(texts.more(num));
        options.noEventsContent = () => node(texts.noEvents);
        const slot = SchedulerMath.duration(this.getSlotDuration());
        if (slot) options.slotDuration = slot;
        const min = SchedulerMath.duration(this.getMinTime());
        if (min) options.slotMinTime = min;
        const max = SchedulerMath.duration(this.getMaxTime());
        if (max) options.slotMaxTime = max;
        if (this.getSlotWidth() > 0) options.slotWidth = this.getSlotWidth();
        if (String(this.getHeight() || "").trim()) options.height = Util.toCssSize(this.getHeight());
        return options;
      },

      // the time, the title and the text of an event, as text nodes - on a
      // timeline without the time, which the bar shows by where it is
      _content(info) {
        const nodes = [];
        const timeline = String(info.view && info.view.type).startsWith("resourceTimeline");
        if (info.timeText && !timeline) {
          const time = document.createElement("div");
          time.className = "ec-event-time";
          time.textContent = info.timeText;
          nodes.push(time);
        }
        const title = document.createElement("div");
        title.className = "ec-event-title";
        title.textContent = info.event.title;
        nodes.push(title);
        const more = info.event.extendedProps && info.event.extendedProps.text;
        if (more) {
          const line = document.createElement("div");
          line.className = "ec-event-text";
          line.textContent = more;
          nodes.push(line);
        }
        return { domNodes: nodes };
      },

      _onPress(info) {
        const key = info.event.extendedProps && info.event.extendedProps.key;
        if (key) this.fireEventPress({ key });
      },

      // EventCalendar reports a drag or a stretch once, when the mouse is let go
      _onChange(info, newResource) {
        if (Util.isDestroyed(this)) return;
        const key = info.event.extendedProps && info.event.extendedProps.key;
        // the line of a group is no resource: the event goes back
        if (newResource && SchedulerMath.isGroup(newResource.id)) {
          this._pushEvents();
          return;
        }
        const resource = newResource ? SchedulerMath.resourceKey(newResource) : undefined;
        const result = SchedulerMath.changed(
          this.getEvents(),
          key,
          info.event.start,
          info.event.end,
          info.event.allDay,
          resource,
        );
        if (!result) return;
        this.setProperty("events", result.rows, true);
        this._signature = JSON.stringify(result.rows);
        this.fireEventChange({
          key,
          start: result.row.START,
          end: result.row.END,
          resource: String(result.row.RESOURCE ?? ""),
        });
      },

      _onSelect(info) {
        if (Util.isDestroyed(this)) return;
        const range = SchedulerMath.selection(info.start, info.end, info.allDay);
        this.fireSelect({
          start: range.start,
          end: range.end,
          resource: SchedulerMath.resourceKey(info.resource),
          allDay: Boolean(info.allDay),
        });
        if (this._ec) this._ec.unselect();
      },

      // the view and the date go back into the bound fields - not when the
      // calendar is first drawn
      _onDates(info) {
        if (Util.isDestroyed(this) || !this._ec) return;
        const first = !this._datesSeen;
        this._datesSeen = true;
        if (first) return;
        const view = info.view.type;
        const shown = this._ec.getOption("date");
        if (view !== SchedulerMath.view(this.getView())) this.setProperty("view", view, true);
        const bound = GanttMath.parse(this.getDate());
        const date = shown instanceof Date ? GanttMath.format(shown, bound || {}) : this.getDate();
        if (shown instanceof Date && (!bound || !SchedulerMath.sameDay(bound.date, shown))) {
          this.setProperty("date", date, true);
        }
        const range = SchedulerMath.selection(info.start, info.end, true);
        this.fireDatesChange({ start: range.start, end: range.end, view, date });
      },

      // the bound events as they are, again - after a drop the app's rows
      // did not take
      _pushEvents() {
        if (!this._ec) return;
        this._ec.setOption("events", this._model().events);
      },

      _create(stage) {
        stage.textContent = "";
        this._signature = JSON.stringify(this.getEvents());
        this._datesSeen = false;
        try {
          this._ec = window.EventCalendar.create(stage, this._options(this._model()));
        } catch (e) {
          this._ec = null;
          Util.logError("Scheduler: could not draw the calendar", e);
        }
      },

      _destroy() {
        const ec = this._ec;
        this._ec = null;
        if (!ec) return;
        try {
          window.EventCalendar.destroy(ec);
        } catch (e) {
          // the DOM went first: nothing left to take down
        }
      },

      setEvents(value) {
        this.setProperty("events", value, true);
        // what the control itself just wrote back comes in again
        if (JSON.stringify(value) === this._signature) return this;
        this._signature = JSON.stringify(value);
        this._pushEvents();
        return this;
      },

      setResources(value) {
        this.setProperty("resources", value, true);
        if (!this._ec) return this;
        const model = this._model();
        this._ec.setOption("resources", model.resources);
        this._ec.setOption("events", model.events);
        return this;
      },

      setView(value) {
        this.setProperty("view", value, true);
        if (!this._ec) return this;
        const view = SchedulerMath.view(value);
        if (this._ec.getView().type !== view) this._ec.setOption("view", view);
        return this;
      },

      setDate(value) {
        this.setProperty("date", value, true);
        if (!this._ec) return this;
        const date = GanttMath.parse(value);
        if (date && !SchedulerMath.sameDay(this._ec.getOption("date"), date.date)) this._ec.setOption("date", date.date);
        return this;
      },

      onBeforeRendering() {
        this._destroy();
      },

      onAfterRendering() {
        addStyle();
        Util.loadStyle(this.getCssUrl()).catch((e) => Util.logError("Scheduler: stylesheet not available", e));
        Util.loadScript(this.getLibUrl(), () => typeof window.EventCalendar?.create === "function")
          .then(() => {
            if (Util.isDestroyed(this) || this._ec) return;
            const stage = document.getElementById(`${this.getId()}-stage`);
            if (stage) this._create(stage);
          })
          .catch((e) => Util.logError("Scheduler: library not available", e));
      },

      exit() {
        this._destroy();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.class("z2ui5CciScheduler");
          rm.attr("role", "group");
          rm.attr("aria-label", "Scheduler");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("box-sizing", "border-box");
          rm.style("color", ThemeColor.base("text"));
          rm.openEnd();

          rm.openStart("div", `${control.getId()}-stage`);
          rm.openEnd();
          rm.close("div");

          rm.close("div");
        },
      },
    });
  },
);
