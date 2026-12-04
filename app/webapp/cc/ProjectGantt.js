// z2ui5_cci.cc.ProjectGantt - a project plan: a tree of tasks in a grid, their
// bars on a time axis and the links between them, with dhtmlxGantt
// (Community Edition, MIT).
//
// Two ABAP tables: `tasks`, one row per task with a PARENT (summary tasks -
// TYPE project - hold the tasks below them and take their dates from them),
// a START, an END or a DURATION in days, a PROGRESS, a TYPE (task, project,
// milestone), OPEN, a STATE or a COLOR and READONLY; and `links`, the
// dependencies, from SOURCE to TARGET with a TYPE: FS, SS, FF or SF.
//
// A date is the text ABAP writes, the same as the Gantt's: 2026-12-04,
// 2026-12-04 06:30, or compact as a DATS (20261204) or a TIMESTAMP
// (20261204063000). An END without a time is the whole of that day.
//
// The user can (`editable`)
//   * drag a bar, stretch it or drag its progress - the new START, END (or
//     DURATION) and PROGRESS are written into the bound row in the shape the
//     row had, the summary tasks above it too, and `taskChange` is raised
//     once, when the mouse is let go, with id, start, end and progress;
//   * draw a link from the end or the start of a bar to another - a row is
//     added to the bound links and `linkAdd` raised; double-click a link to
//     delete it (dhtmlxGantt asks first) - the row goes and `linkDelete` is
//     raised;
//   * click a task - `taskPress` with its id; open and close a summary task
//     - OPEN is written back.
// Bind `tasks` and `links` two-way to read what the user changed. There is
// no editor dialog: what a task is called and what it holds is edited in
// ABAP.
//
// Every control has a chart of its own (Gantt.getGanttInstance( ) - multiple
// instances are part of the Community Edition from 10.0 on). The critical
// path, auto-scheduling, resources, baselines and the today marker of
// dhtmlxGantt are PRO: the column of today is tinted by the control itself.
//
// The texts of tasks are escaped here: dhtmlxGantt writes what its
// templates return as HTML.
sap.ui.define(
  [
    "sap/ui/core/Control",
    "z2ui5_cci/cc/Util",
    "z2ui5_cci/cc/LibUrls",
    "z2ui5_cci/cc/ProjectGanttMath",
    "z2ui5_cci/cc/GanttMath",
    "z2ui5_cci/cc/ThemeColor",
  ],
  (Control, Util, LibUrls, ProjectGanttMath, GanttMath, ThemeColor) => {
    "use strict";

    // dhtmlxGantt in the colours and the font of the UI5 theme; written once
    // for the page
    const STYLE_ID = "z2ui5CciProjectGanttStyle";
    const STYLE = `
.z2ui5CciProjectGantt{
  --dhx-gantt-font-family:var(--sapFontFamily,"72","72full",Arial,Helvetica,sans-serif);
  --dhx-gantt-font-size:var(--sapFontSize,14px);
  --dhx-gantt-container-background:${ThemeColor.base("surface")};
  --dhx-gantt-container-color:${ThemeColor.base("text")};
  --dhx-gantt-task-background:${ThemeColor.state("information")};
  --dhx-gantt-project-background:var(--sapChart_OrderedColor_5,#945ecf);
  --dhx-gantt-milestone-background:${ThemeColor.state("warning")};
}
.z2ui5CciProjectGantt .gantt_container{font-family:var(--dhx-gantt-font-family)}
.z2ui5CciProjectGantt .z2ui5CciPgToday{background:var(--sapList_SelectionBackgroundColor,#e5f0fa)}
`;

    function addStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = STYLE;
      document.head.appendChild(tag);
    }

    return Control.extend("z2ui5_cci.cc.ProjectGantt", {
      metadata: {
        properties: {
          // [{ ID, PARENT, TEXT, START, END, DURATION, PROGRESS, TYPE, OPEN,
          //    STATE, COLOR, READONLY }] - bind two-way to read changes back
          tasks: { type: "object[]", defaultValue: [] },
          // [{ ID, SOURCE, TARGET, TYPE }] - bind two-way for new and
          // deleted links
          links: { type: "object[]", defaultValue: [] },
          // [{ NAME, TITLE, WIDTH, ALIGN }] - NAME text, start, end,
          // duration or progress; empty: text, start and duration
          columns: { type: "object[]", defaultValue: [] },
          // day | week | month | quarter - the unit of a column
          scale: { type: "string", defaultValue: "day" },
          // 100: PROGRESS in percent; 1: a share from 0 to 1
          progressScale: { type: "int", defaultValue: 100 },
          // bars can be dragged, stretched and linked
          editable: { type: "boolean", defaultValue: true },
          // the column of today tinted
          todayMarker: { type: "boolean", defaultValue: true },
          // de, en ...; empty: the language of UI5
          locale: { type: "string", defaultValue: "" },
          // the width of the grid in pixels; 0: the sum of its columns
          gridWidth: { type: "int", defaultValue: 0 },
          // CSS height; empty: as high as its rows
          height: { type: "string", defaultValue: "" },
          width: { type: "string", defaultValue: "100%" },
          libUrl: { type: "string", defaultValue: LibUrls.dhtmlxGantt },
          cssUrl: { type: "string", defaultValue: LibUrls.dhtmlxGanttCss },
        },
        events: {
          taskPress: { parameters: { id: { type: "string" } } },
          // a bar was dragged, stretched or its progress dragged
          taskChange: {
            parameters: {
              id: { type: "string" },
              start: { type: "string" },
              end: { type: "string" },
              progress: { type: "string" },
            },
          },
          linkAdd: {
            parameters: {
              id: { type: "string" },
              source: { type: "string" },
              target: { type: "string" },
              type: { type: "string" },
            },
          },
          linkDelete: { parameters: { id: { type: "string" } } },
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
        const scale = this.getProgressScale() === 1 ? 1 : 100;
        const model = ProjectGanttMath.toData(this.getTasks(), this.getLinks(), {
          scale,
          color: (row) => ThemeColor.ofRow(row),
        });
        if (model.skipped.length) {
          Util.logError(
            `ProjectGantt: rows left out (no id, an id twice, no valid dates or an unknown task): ${model.skipped.join(", ")}`,
          );
        }
        return model;
      },

      // the locale, the grid, the scale and what the user may do
      _configure(gantt) {
        const tag = this._language();
        const available = ProjectGanttMath.localeCandidates(tag).filter((name) => {
          try {
            return Boolean(gantt.i18n.getLocale(name));
          } catch (e) {
            return false;
          }
        });
        gantt.i18n.setLocale(ProjectGanttMath.locale(tag, available));

        const editable = this.getEditable();
        const config = gantt.config;
        config.readonly = !editable;
        config.drag_move = editable;
        config.drag_resize = editable;
        config.drag_progress = editable;
        config.drag_links = editable;
        config.details_on_dblclick = false;
        config.details_on_create = false;
        config.show_links = true;
        config.open_tree_initially = false;
        const height = String(this.getHeight() || "").trim();
        config.autosize = height ? false : "y";

        const scale = ProjectGanttMath.scales(this.getScale());
        this._unit = scale.unit;
        config.scales = scale.scales;
        config.min_column_width = scale.columnWidth;

        const columns = ProjectGanttMath.columns(this.getColumns(), gantt.locale.labels);
        columns.forEach((column) => {
          if (column.name === "text") column.template = (task) => GanttMath.escapeHtml(task.text);
          if (column.name === "progress") column.template = (task) => `${Math.round((task.progress || 0) * 100)} %`;
          // an end without a time is the day before dhtmlxGantt's end
          if (column.name === "end_date") {
            column.template = (task) => gantt.templates.date_grid(ProjectGanttMath.lastDay(task.start_date, task.end_date), task, "end_date");
          }
        });
        config.columns = columns;
        if (this.getGridWidth() > 0) config.grid_width = this.getGridWidth();
        else config.grid_width = columns.reduce((sum, column) => sum + column.width, 0);

        // the name on a bar is text
        gantt.templates.task_text = (start, end, task) => GanttMath.escapeHtml(task.text);
        gantt.templates.timeline_cell_class = (task, date) => (this._isToday(gantt, date) ? "z2ui5CciPgToday" : "");
      },

      // whether the column that starts at `date` holds today
      _isToday(gantt, date) {
        if (!this.getTodayMarker()) return false;
        const now = new Date();
        return date <= now && now < gantt.date.add(date, 1, this._unit || "day");
      },

      _attach(gantt) {
        gantt.attachEvent("onBeforeLightbox", () => false);
        gantt.attachEvent("onTaskDblClick", () => false);
        gantt.attachEvent("onTaskClick", (id) => {
          const key = this._keyOf(gantt, id);
          if (key) this.fireTaskPress({ id: key });
          return true;
        });
        gantt.attachEvent("onAfterTaskDrag", (id) => {
          // the summary tasks above take their dates after the drag
          setTimeout(() => this._onTaskDrag(gantt, id), 0);
        });
        gantt.attachEvent("onAfterLinkAdd", (id, link) => this._onLinkAdd(gantt, id, link));
        gantt.attachEvent("onAfterLinkDelete", (id, link) => this._onLinkDelete(link));
        gantt.attachEvent("onTaskOpened", (id) => this._onOpen(gantt, id, true));
        gantt.attachEvent("onTaskClosed", (id) => this._onOpen(gantt, id, false));
      },

      _keyOf(gantt, id) {
        try {
          return gantt.isTaskExists(id) ? gantt.getTask(id)._key : "";
        } catch (e) {
          return "";
        }
      },

      _onTaskDrag(gantt, id) {
        if (Util.isDestroyed(this) || gantt !== this._gantt || !gantt.isTaskExists(id)) return;
        const states = new Map();
        const take = (task) => states.set(task._key, { start: task.start_date, end: task.end_date, progress: task.progress });
        const task = gantt.getTask(id);
        take(task);
        gantt.eachParent(take, id);
        const scale = this.getProgressScale() === 1 ? 1 : 100;
        const result = ProjectGanttMath.applyTasks(this.getTasks(), states, scale);
        if (!result) return;
        this._write("tasks", result.rows);
        const row = result.rows.find((entry) => String(entry.ID ?? "").trim() === task._key);
        // the end of a task given by its DURATION, as a date like its START
        const end = String(row.END ?? "").trim()
          ? row.END
          : GanttMath.format(ProjectGanttMath.lastDay(task.start_date, task.end_date), GanttMath.parse(row.START) || {});
        this.fireTaskChange({ id: task._key, start: row.START, end, progress: String(row.PROGRESS ?? "") });
      },

      _onLinkAdd(gantt, id, link) {
        if (this._parsing || Util.isDestroyed(this) || gantt !== this._gantt) return;
        const source = this._keyOf(gantt, link.source);
        const target = this._keyOf(gantt, link.target);
        if (!source || !target) return;
        const result = ProjectGanttMath.addLink(this.getLinks(), source, target, link.type);
        link._key = result.row.ID;
        this._write("links", result.rows);
        this.fireLinkAdd({ id: result.row.ID, source, target, type: String(result.row.TYPE) });
      },

      _onLinkDelete(link) {
        if (this._parsing || Util.isDestroyed(this) || !link || !link._key) return;
        const rows = ProjectGanttMath.removeLink(this.getLinks(), link._key);
        if (!rows) return;
        this._write("links", rows);
        this.fireLinkDelete({ id: link._key });
      },

      _onOpen(gantt, id, open) {
        if (this._parsing || Util.isDestroyed(this) || gantt !== this._gantt) return;
        const rows = ProjectGanttMath.opened(this.getTasks(), this._keyOf(gantt, id), open);
        if (rows) this._write("tasks", rows);
      },

      // a table the control changed, into the binding - and remembered, so
      // that the same table coming back does not draw the chart again
      _write(name, rows) {
        this.setProperty(name, rows, true);
        this._signature = this._sign();
      },

      _sign() {
        return JSON.stringify([this.getTasks(), this.getLinks()]);
      },

      _parse(gantt) {
        const model = this._model();
        this._parsing = true;
        try {
          gantt.clearAll();
          gantt.parse({ data: model.data, links: model.links });
        } finally {
          this._parsing = false;
        }
        this._signature = this._sign();
      },

      _create(stage) {
        stage.textContent = "";
        try {
          this._gantt = window.Gantt.getGanttInstance();
          this._configure(this._gantt);
          this._attach(this._gantt);
          this._gantt.init(stage);
          this._parse(this._gantt);
        } catch (e) {
          this._destroy();
          Util.logError("ProjectGantt: could not draw the chart", e);
        }
      },

      _destroy() {
        const gantt = this._gantt;
        this._gantt = null;
        if (!gantt) return;
        try {
          gantt.destructor();
        } catch (e) {
          // the DOM went first: nothing left to take down
        }
      },

      // a table changed from ABAP: the data again, where the user scrolled to
      _refresh() {
        const gantt = this._gantt;
        if (!gantt || this._sign() === this._signature) return;
        const scroll = gantt.getScrollState();
        this._parse(gantt);
        gantt.scrollTo(scroll.x, scroll.y);
      },

      setTasks(value) {
        this.setProperty("tasks", value, true);
        this._refresh();
        return this;
      },

      setLinks(value) {
        this.setProperty("links", value, true);
        this._refresh();
        return this;
      },

      setScale(value) {
        this.setProperty("scale", value, true);
        const gantt = this._gantt;
        if (!gantt) return this;
        const scale = ProjectGanttMath.scales(value);
        this._unit = scale.unit;
        gantt.config.scales = scale.scales;
        gantt.config.min_column_width = scale.columnWidth;
        gantt.render();
        return this;
      },

      onBeforeRendering() {
        this._destroy();
      },

      onAfterRendering() {
        addStyle();
        Util.loadStyle(this.getCssUrl()).catch((e) => Util.logError("ProjectGantt: stylesheet not available", e));
        Util.loadScript(this.getLibUrl(), () => typeof window.Gantt?.getGanttInstance === "function")
          .then(() => {
            if (Util.isDestroyed(this) || this._gantt) return;
            const stage = document.getElementById(`${this.getId()}-stage`);
            if (stage) this._create(stage);
          })
          .catch((e) => Util.logError("ProjectGantt: library not available", e));
      },

      exit() {
        this._destroy();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.class("z2ui5CciProjectGantt");
          rm.attr("role", "group");
          rm.attr("aria-label", "Project Gantt chart");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("box-sizing", "border-box");
          rm.openEnd();

          rm.openStart("div", `${control.getId()}-stage`);
          rm.style("width", "100%");
          const height = String(control.getHeight() || "").trim();
          if (height) rm.style("height", Util.toCssSize(height));
          rm.openEnd();
          rm.close("div");

          rm.close("div");
        },
      },
    });
  },
);
