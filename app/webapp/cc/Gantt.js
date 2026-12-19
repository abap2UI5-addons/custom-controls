// z2ui5_cci.cc.Gantt - bars on a time axis, moved and stretched with the
// mouse, with frappe-gantt.
//
// Two ABAP tables: `tasks`, one row per bar with a start, an end, a progress,
// a state or a colour and the keys it depends on, and optionally `rows`, the
// lines of the chart - work centres, dock doors, resources. With rows, every
// task names the line it is drawn on (ROW) and the names of the lines stand
// in a column on the left; several tasks share a line - the production
// orders of a work centre, the slots of a door. Without rows every task is a
// line of its own, as frappe-gantt draws it.
//
// A date is the text ABAP writes: 2026-12-04, 2026-12-04 06:30, or compact
// as a DATS (20261204) or a TIMESTAMP (20261204063000). The view mode is
// Hour, Quarter Day, Half Day, Day, Week or Month.
//
// The user can
//   * click a bar - `taskPress` with its key;
//   * drag or stretch a bar (`editable`) - the new START and END are written
//     into the bound row, in the shape the row had, and `dateChange` is
//     raised with key, start and end;
//   * drag the progress handle (`progressEditable`) - PROGRESS of the row,
//     and `progressChange` with key and progress.
// Bind `tasks` with client->_bind( ) - always two-way - to read what the user
// changed.
//
// What frappe-gantt draws as HTML - the name on a bar, the popup - comes
// escaped from here; the popup is the control's own and writes text only.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/GanttMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, GanttMath, ThemeColor) => {
    "use strict";

    // frappe-gantt with lines that hold several tasks: a task is drawn on
    // the line of its _row instead of a line of its own, and the grid has as
    // many lines as the chart has rows. Made once, from the class the
    // library script defines.
    let RowGantt = null;
    function rowGantt() {
      if (RowGantt) return RowGantt;
      const Base = window.Gantt;
      RowGantt = class extends Base {
        setup_tasks(tasks) {
          super.setup_tasks(tasks);
          this.tasks.forEach((task) => {
            if (Number.isInteger(task._row)) task._index = task._row;
          });
        }

        _withLines(draw) {
          const lines = this.options.z2ui5_lines;
          if (!lines) return draw();
          const tasks = this.tasks;
          // the two methods below read the number of lines off the tasks
          this.tasks = { length: lines };
          try {
            return draw();
          } finally {
            this.tasks = tasks;
          }
        }

        make_grid_background() {
          return this._withLines(() => super.make_grid_background());
        }

        make_grid_highlights() {
          return this._withLines(() => super.make_grid_highlights());
        }

        make_bars() {
          super.make_bars();
          // frappe-gantt 1.2 counts the length of a bar in whole days: a task
          // of two hours is drawn 24 hours long in the views of hours. The
          // bars are measured again, to the millisecond, by the class of the
          // bars, once for the page
          const proto = this.bars.length ? Object.getPrototypeOf(this.bars[0]) : null;
          if (proto && !proto.z2ui5CciExact) {
            const daily = proto.compute_duration;
            proto.compute_duration = function () {
              const config = this.gantt.config;
              const units = GanttMath.units(this.task._start, this.task._end, config.unit, config.step);
              // months and years, and days left out of the axis, stay frappe's
              if (units === null || config.ignored_function || config.ignored_dates.length) {
                daily.call(this);
                return;
              }
              this.duration = units;
              this.actual_duration_raw = units;
              this.ignored_duration_raw = 0;
              this.task.actual_duration = GanttMath.units(this.task._start, this.task._end, "day", 1);
              this.task.ignored_duration = 0;
            };
            proto.z2ui5CciExact = true;
            // made anew rather than refreshed: frappe animates a bar that is
            // drawn a second time with a synthetic click on it
            this.layers.bar.textContent = "";
            super.make_bars();
          }
          if (typeof this.options.z2ui5_bars === "function") this.options.z2ui5_bars(this.bars);
        }
      };
      return RowGantt;
    }

    const human = (date, language, withTime) => {
      try {
        return date.toLocaleString(language || undefined, {
          day: "numeric",
          month: "short",
          ...(withTime ? { hour: "2-digit", minute: "2-digit" } : { year: "numeric" }),
        });
      } catch (e) {
        return date.toISOString();
      }
    };

    return Control.extend("z2ui5_cci.cc.Gantt", {
      metadata: {
        properties: {
          // [{ KEY, ROW, NAME, START, END, PROGRESS, STATE, COLOR,
          //    CSS_CLASS, DEPENDS }] - bind two-way to read moves back
          tasks: { type: "object[]", defaultValue: [] },
          // [{ KEY, TEXT, INFO }] - the lines; empty: one line per task
          rows: { type: "object[]", defaultValue: [] },
          // Hour | Quarter Day | Half Day | Day | Week | Month
          viewMode: { type: "string", defaultValue: "Day" },
          // bars can be moved and stretched
          editable: { type: "boolean", defaultValue: true },
          // the progress handle can be dragged
          progressEditable: { type: "boolean", defaultValue: false },
          // a click on a bar opens a short popup with its dates
          popup: { type: "boolean", defaultValue: true },
          // where the chart is scrolled to when it is drawn: start (the
          // first task, default), today, or a date (2026-12-04 06:00)
          scrollTo: { type: "string", defaultValue: "start" },
          // the step a drag snaps to: 1h, 6h, 1d, 7d - empty: an hour in the
          // views of hours, a day in the others
          snapAt: { type: "string", defaultValue: "" },
          // the height of a bar in pixels
          barHeight: { type: "int", defaultValue: 26 },
          // the width of a column in pixels; 0 = the view mode's own
          columnWidth: { type: "int", defaultValue: 0 },
          // the width of the column with the names of the lines
          rowHeaderWidth: { type: "string", defaultValue: "12rem" },
          // the language of the axis (de, en, fr ...); empty: the page's
          language: { type: "string", defaultValue: "" },
          width: { type: "string", defaultValue: "100%" },
          libUrl: { type: "string", defaultValue: LibUrls.frappeGantt },
          cssUrl: { type: "string", defaultValue: LibUrls.frappeGanttCss },
        },
        events: {
          taskPress: { parameters: { key: { type: "string" } } },
          // a bar was moved or stretched
          dateChange: {
            parameters: { key: { type: "string" }, start: { type: "string" }, end: { type: "string" } },
          },
          progressChange: {
            parameters: { key: { type: "string" }, progress: { type: "int" } },
          },
        },
      },

      _language() {
        const own = String(this.getLanguage() || "").trim();
        if (own) return own;
        return (document.documentElement.getAttribute("lang") || "en").split("-")[0];
      },

      _model() {
        const dom = this.getDomRef();
        return GanttMath.toTasks(this.getTasks(), this.getRows(), (row) =>
          ThemeColor.resolve(ThemeColor.ofRow(row), dom),
        );
      },

      _options(model) {
        const options = {
          view_mode: GanttMath.viewMode(this.getViewMode()),
          bar_height: Math.max(this.getBarHeight(), 12),
          padding: 14,
          readonly_dates: !this.getEditable(),
          readonly_progress: !this.getProgressEditable(),
          readonly: !this.getEditable() && !this.getProgressEditable(),
          move_dependencies: false,
          today_button: false,
          view_mode_select: false,
          infinite_padding: false,
          scroll_to: this._scrollTarget(model),
          language: this._language(),
          container_height: "auto",
          popup_on: "click",
          popup: (ctx) => this._popup(ctx),
          on_click: (task) => this._onClick(task),
          on_date_change: (task, start, end) => this._onDateChange(task, start, end),
          on_progress_change: (task, progress) => this._onProgressChange(task, progress),
          z2ui5_lines: model.lines.length,
          z2ui5_bars: (bars) => this._styleBars(bars),
        };
        if (this.getColumnWidth() > 0) options.column_width = this.getColumnWidth();
        options.snap_at = GanttMath.snap(this.getSnapAt(), options.view_mode);
        return options;
      },

      // today, a date of the app's, or the start of the first task - frappe's
      // own "start" is the beginning of its axis, a week before it
      _scrollTarget(model) {
        const want = String(this.getScrollTo() || "").trim();
        if (want.toLowerCase() === "today") return "today";
        const date = GanttMath.parse(want);
        if (date) return date.date;
        const first = model.tasks.reduce((min, task) => (!min || task.start < min ? task.start : min), null);
        return first || "today";
      },

      // a bar in the colour of its state: the whole bar light, the part that
      // is done in full
      _styleBars(bars) {
        bars.forEach((bar) => {
          if (!bar.task.color) return;
          if (bar.$bar) bar.$bar.style.fillOpacity = "0.45";
          if (bar.$bar_progress) bar.$bar_progress.style.fill = bar.task.color;
        });
      },

      // what the popup says, as text: nothing in it is read as HTML
      _popup(ctx) {
        if (!this.getPopup()) return false;
        const task = ctx.task;
        const line = this._lines ? this._lines[task._row] : null;
        // the views of hours say the time, the others the day
        const withTime = ["Hour", "Quarter Day", "Half Day"].includes(GanttMath.viewMode(this.getViewMode()));
        const lang = this._language();
        ctx.get_title().textContent = task._name;
        ctx.get_subtitle().textContent = line ? line.text : "";
        const end = new Date(task._end.getTime() - 1);
        ctx.get_details().textContent =
          `${human(task._start, lang, withTime)} - ${human(withTime ? task._end : end, lang, withTime)}` +
          (task.progress ? ` · ${Math.round(task.progress)} %` : "");
        return undefined;
      },

      _onClick(task) {
        // the click that ends a drag is not a press
        if (Date.now() - (this._movedAt || 0) < 400) return;
        this.fireTaskPress({ key: task._key });
      },

      // frappe-gantt reports a new date on every step of a drag: the last one
      // is kept, and the rows and the event follow when the mouse is let go
      _onDateChange(task, start, end) {
        this._movedAt = Date.now();
        const first = !this._pending;
        this._pending = { task, start, end };
        if (!first) return;
        const flush = () => setTimeout(() => this._flushMove(), 0);
        document.addEventListener("mouseup", flush, { once: true });
      },

      _flushMove() {
        const pending = this._pending;
        this._pending = null;
        this._movedAt = Date.now();
        if (!pending || Util.isDestroyed(this)) return;
        const { task, start, end } = pending;
        const rows = GanttMath.moved(this.getTasks(), task._key, start, end);
        if (!rows) return;
        const row = rows.find((entry) => String(entry.KEY ?? "").trim() === task._key);
        this.setProperty("tasks", rows, true);
        this._signature = JSON.stringify(rows);
        this.fireDateChange({ key: task._key, start: row.START, end: row.END });
      },

      _onProgressChange(task, progress) {
        this._movedAt = Date.now();
        const rows = GanttMath.progressed(this.getTasks(), task._key, progress);
        if (!rows) return;
        this.setProperty("tasks", rows, true);
        this._signature = JSON.stringify(rows);
        this.fireProgressChange({ key: task._key, progress: Math.round(GanttMath.progress(progress)) });
      },

      // the names of the lines, beside the lines of the chart
      _drawLines() {
        const column = document.getElementById(`${this.getId()}-lines`);
        if (!column || !this._gantt) return;
        column.textContent = "";
        if (!this._lines.length) {
          column.style.display = "none";
          return;
        }
        column.style.display = "";
        const gantt = this._gantt;
        const header = document.createElement("div");
        header.style.height = `${gantt.config.header_height}px`;
        header.style.borderBottom = `1px solid ${ThemeColor.base("border")}`;
        header.style.boxSizing = "border-box";
        column.appendChild(header);
        const height = gantt.options.bar_height + gantt.options.padding;
        this._lines.forEach((line) => {
          const cell = document.createElement("div");
          cell.style.height = `${height}px`;
          cell.style.boxSizing = "border-box";
          cell.style.padding = "0 0.5rem";
          cell.style.display = "flex";
          cell.style.flexDirection = "column";
          cell.style.justifyContent = "center";
          cell.style.overflow = "hidden";
          cell.style.whiteSpace = "nowrap";
          cell.style.borderBottom = `1px solid ${ThemeColor.base("background")}`;
          const title = document.createElement("span");
          title.textContent = line.text;
          title.style.fontWeight = "bold";
          title.style.overflow = "hidden";
          title.style.textOverflow = "ellipsis";
          cell.appendChild(title);
          if (line.info) {
            const info = document.createElement("span");
            info.textContent = line.info;
            info.style.fontSize = "0.75rem";
            info.style.color = ThemeColor.base("label");
            info.style.overflow = "hidden";
            info.style.textOverflow = "ellipsis";
            cell.appendChild(info);
          }
          cell.title = line.info ? `${line.text} - ${line.info}` : line.text;
          column.appendChild(cell);
        });
      },

      _create(stage) {
        stage.textContent = "";
        const model = this._model();
        this._lines = model.lines;
        this._signature = JSON.stringify(this.getTasks());
        if (model.skipped.length) {
          Util.logError(`Gantt: tasks left out (no key, no valid dates or an unknown row): ${model.skipped.join(", ")}`);
        }
        try {
          const Gantt = rowGantt();
          this._gantt = new Gantt(stage, model.tasks, this._options(model));
        } catch (e) {
          this._gantt = null;
          Util.logError("Gantt: could not draw the chart", e);
          return;
        }
        this._drawLines();
      },

      // a table or an option changed: draw again, where the user scrolled to
      _refresh() {
        if (!this._gantt) return;
        const signature = JSON.stringify([this.getTasks(), this.getRows(), this.getViewMode()]);
        if (signature === this._fullSignature) return;
        this._fullSignature = signature;
        const stage = document.getElementById(`${this.getId()}-stage`);
        if (!stage) return;
        const scroller = stage.querySelector(".gantt-container");
        const left = scroller ? scroller.scrollLeft : 0;
        const sameMode = this._mode === GanttMath.viewMode(this.getViewMode());
        this._gantt = null;
        this._create(stage);
        this._mode = GanttMath.viewMode(this.getViewMode());
        const next = stage.querySelector(".gantt-container");
        if (next && sameMode) next.scrollLeft = left;
      },

      setTasks(value) {
        this.setProperty("tasks", value, true);
        // what the control itself just wrote back comes in again
        if (JSON.stringify(value) === this._signature) return this;
        this._refresh();
        return this;
      },

      setRows(value) {
        this.setProperty("rows", value, true);
        this._refresh();
        return this;
      },

      setViewMode(value) {
        this.setProperty("viewMode", value, true);
        this._refresh();
        return this;
      },

      onBeforeRendering() {
        this._gantt = null;
      },

      onAfterRendering() {
        Util.loadStyle(this.getCssUrl()).catch((e) => Util.logError("Gantt: stylesheet not available", e));
        Util.loadScript(this.getLibUrl(), () => typeof window.Gantt === "function")
          .then(() => {
            if (Util.isDestroyed(this) || this._gantt) return;
            const stage = document.getElementById(`${this.getId()}-stage`);
            if (!stage) return;
            this._create(stage);
            this._mode = GanttMath.viewMode(this.getViewMode());
            this._fullSignature = JSON.stringify([this.getTasks(), this.getRows(), this.getViewMode()]);
          })
          .catch((e) => Util.logError("Gantt: library not available", e));
      },

      exit() {
        this._gantt = null;
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.class("z2ui5CciGantt");
          rm.attr("role", "group");
          rm.attr("aria-label", "Gantt chart");
          rm.style("display", "flex");
          rm.style("align-items", "flex-start");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("box-sizing", "border-box");
          rm.style("border", `1px solid ${ThemeColor.base("border")}`);
          rm.style("border-radius", "0.25rem");
          rm.style("background", ThemeColor.base("surface"));
          rm.style("color", ThemeColor.base("text"));
          rm.style("font-size", "0.875rem");
          rm.openEnd();

          rm.openStart("div", `${control.getId()}-lines`);
          rm.style("flex", "none");
          rm.style("width", Util.toCssSize(control.getRowHeaderWidth()));
          rm.style("border-right", `1px solid ${ThemeColor.base("border")}`);
          rm.openEnd();
          rm.close("div");

          rm.openStart("div", `${control.getId()}-stage`);
          rm.style("flex", "1 1 auto");
          rm.style("min-width", "0");
          rm.openEnd();
          rm.close("div");

          rm.close("div");
        },
      },
    });
  },
);
