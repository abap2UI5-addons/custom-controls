// z2ui5_cci.cc.DataGrid - a grid of cells to type into and paste into, like
// a spreadsheet, with Tabulator.
//
// For mass data entry where sap.ui.table is too rigid: planning values per
// month, a price list, quantities per plant. Two ABAP tables: `columns`, one
// row per column with its FIELD, TITLE, TYPE (text, number, integer, date,
// boolean, select), whether it is EDITABLE, its WIDTH, FROZEN, ALIGN,
// DECIMALS, the OPTIONS of a select, a CALC under it (sum, avg, count, min,
// max), a HEADER_FILTER and SUM_OF - a column that adds up others in its row;
// and `rows`, the bound table itself, a component per FIELD. abap2UI5 sends
// the components under their upper-case names, so FIELD is written that way.
//
// The user
//   * moves between cells with the arrow keys, Tab and Enter, and selects a
//     range with the mouse or Shift and the arrows;
//   * edits a cell: Enter, a double click or simply typing starts, Enter or
//     Tab ends and moves on, Escape cancels; Delete empties the editable cells
//     of the range; a click flips a flag;
//   * copies a range (Ctrl+C) and pastes one from Excel (Ctrl+V) into the
//     editable cells from the selected one on - a value that does not fit its
//     column keeps the old one, a number takes a decimal comma or point;
//     with `addRows` a paste longer than the rows below appends rows;
//   * undoes the last action - an edit, a paste, a Delete, the rows a paste
//     added - with Ctrl+Z as one step, and does it again with Ctrl+Y or
//     Ctrl+Shift+Z.
// Every edit, paste, deletion, undo and redo is written into the bound rows
// - numbers as numbers, flags and dates in the shape they came in - and
// raises `change` once, with the changed cells in `changes` ([{ ROW, FIELD,
// OLD, NEW }], ROW counted from 1 like sy-tabix). Bind `rows` two-way to read
// them back.
//
// The history is the control's own (DataGridMath.actionHistory): Tabulator's
// knows single cell edits only, not a paste or a Delete of a range, nor rows
// it did not add itself. Rows from ABAP that differ from what the control
// wrote clear it.
//
// With `selectionMode` Single or Multi a column of check boxes writes the
// field `selectedField` (SELECTED) of the rows and raises `selectionChange`.
// A click on the number of a row raises `rowPress`.
//
// Nothing the app sends is read as HTML: titles, group names and texts are
// escaped, numbers and dates formatted here.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/DataGridMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, DataGridMath, ThemeColor) => {
    "use strict";

    const M = DataGridMath;
    const ROW = "__row";
    const SELECT = "__sel";

    // Tabulator's plain stylesheet in the colours and the font of the UI5
    // theme, once per page
    const STYLE_ID = "z2ui5CciDataGridTheme";
    const c = ThemeColor.base;
    const CSS = [
      `.z2ui5CciDataGrid .tabulator{border:1px solid ${c("border")};background:${c("surface")};color:${c("text")};font-size:0.875rem;font-family:inherit}`,
      `.z2ui5CciDataGrid .tabulator .tabulator-header,.z2ui5CciDataGrid .tabulator .tabulator-header .tabulator-col{background:var(--sapList_HeaderBackground,#f2f2f2);color:var(--sapList_HeaderTextColor,#32363a);border-color:var(--sapList_BorderColor,#e5e5e5)}`,
      `.z2ui5CciDataGrid .tabulator-row,.z2ui5CciDataGrid .tabulator-row.tabulator-row-even{background:${c("surface")};color:${c("text")}}`,
      `.z2ui5CciDataGrid .tabulator-row .tabulator-cell{border-right:1px solid var(--sapList_BorderColor,#e5e5e5);border-bottom:1px solid var(--sapList_BorderColor,#e5e5e5)}`,
      `.z2ui5CciDataGrid .tabulator-row .tabulator-cell.z2ui5CciDataGridEditable{background:var(--sapField_Background,#ffffff)}`,
      `.z2ui5CciDataGrid .tabulator-row .tabulator-cell.z2ui5CciDataGridReadOnly{background:var(--sapField_ReadOnly_Background,rgba(242,242,242,0.5));color:${c("label")}}`,
      `.z2ui5CciDataGrid .tabulator-row .tabulator-cell.tabulator-range-selected:not(.tabulator-range-only-cell-selected):not(.tabulator-range-row-header){background:var(--sapList_SelectionBackgroundColor,#e5f0fa)}`,
      `.z2ui5CciDataGrid .tabulator .tabulator-tableholder .tabulator-range-overlay .tabulator-range,.z2ui5CciDataGrid .tabulator .tabulator-tableholder .tabulator-range-overlay .tabulator-range-cell-active{border-color:${c("selected")}}`,
      `.z2ui5CciDataGrid .tabulator-row .tabulator-cell.tabulator-editing{border:1px solid ${c("selected")}}`,
      `.z2ui5CciDataGrid .tabulator-row .tabulator-cell.tabulator-editing input{width:100%;height:100%;box-sizing:border-box;padding:0 4px;font:inherit;color:inherit;background:var(--sapField_Background,#ffffff);text-align:inherit}`,
      `.z2ui5CciDataGrid .tabulator-row.tabulator-range-highlight .tabulator-cell.tabulator-range-row-header,.z2ui5CciDataGrid .tabulator .tabulator-header .tabulator-col.tabulator-range-highlight{background:var(--sapList_Hover_Background,#f5f5f5);color:${c("text")}}`,
      `.z2ui5CciDataGrid .tabulator-row.tabulator-range-selected .tabulator-cell.tabulator-range-row-header,.z2ui5CciDataGrid .tabulator .tabulator-header .tabulator-col.tabulator-range-selected{background:${c("selected")};color:var(--sapContent_ContrastTextColor,#ffffff)}`,
      `.z2ui5CciDataGrid .tabulator-row.tabulator-group{background:var(--sapList_GroupHeaderBackground,#ffffff);color:var(--sapList_GroupHeaderTextColor,#32363a);border-color:var(--sapList_GroupHeaderBorderColor,#d9d9d9)}`,
      `.z2ui5CciDataGrid .tabulator-row.tabulator-group span{color:${c("label")}}`,
      `.z2ui5CciDataGrid .tabulator .tabulator-tableholder .tabulator-table .tabulator-row.tabulator-calcs,.z2ui5CciDataGrid .tabulator .tabulator-footer .tabulator-calcs-holder,.z2ui5CciDataGrid .tabulator .tabulator-footer .tabulator-calcs-holder .tabulator-row{background:var(--sapList_FooterBackground,#f2f2f2)!important;color:var(--sapList_FooterTextColor,#32363a)}`,
      `.z2ui5CciDataGrid .tabulator .tabulator-footer{background:var(--sapList_FooterBackground,#f2f2f2);border-color:var(--sapList_BorderColor,#e5e5e5);color:${c("text")}}`,
      `.z2ui5CciDataGrid .tabulator .tabulator-col .tabulator-header-filter input{font:inherit;color:inherit;background:var(--sapField_Background,#ffffff);border:1px solid var(--sapField_BorderColor,#89919a);box-sizing:border-box}`,
      `.tabulator-edit-list{background:${c("surface")};color:${c("text")};font-size:0.875rem}`,
      `.tabulator-edit-list .tabulator-edit-list-item.active{background:${c("selected")};color:var(--sapContent_ContrastTextColor,#ffffff)}`,
    ].join("\n");

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    return Control.extend("z2ui5_cci.cc.DataGrid", {
      metadata: {
        properties: {
          // [{ FIELD, TITLE, TYPE, EDITABLE, WIDTH, MIN_WIDTH, FROZEN, ALIGN,
          //    DECIMALS, OPTIONS, CALC, HEADER_FILTER, SUM_OF }]
          columns: { type: "object[]", defaultValue: [] },
          // the bound table - bind two-way to read the edits back
          rows: { type: "object[]", defaultValue: [] },
          // the cells the last user action changed: [{ ROW, FIELD, OLD, NEW }]
          changes: { type: "object[]", defaultValue: [] },
          // a FIELD to group the rows by, with the CALCs per group
          groupBy: { type: "string", defaultValue: "" },
          // None | Single | Multi - a column of check boxes
          selectionMode: { type: "string", defaultValue: "None" },
          // the field of the rows the check boxes write
          selectedField: { type: "string", defaultValue: "SELECTED" },
          // false: nothing can be edited, whatever the columns say
          editable: { type: "boolean", defaultValue: true },
          // true: a paste of more lines than there are rows below the
          // selected cell appends rows to the bound table
          addRows: { type: "boolean", defaultValue: false },
          // the language of numbers and dates (de, en-US ...); empty: UI5's
          language: { type: "string", defaultValue: "" },
          // CSS height; empty or auto: as high as the rows
          height: { type: "string", defaultValue: "400px" },
          width: { type: "string", defaultValue: "100%" },
          libUrl: { type: "string", defaultValue: LibUrls.tabulator },
          cssUrl: { type: "string", defaultValue: LibUrls.tabulatorCss },
        },
        events: {
          // cells were edited, pasted or emptied, or that was undone or done
          // again; `changes` holds them. added: rows appended by a paste,
          // negative for rows an undo dropped. action: edit, paste, delete,
          // undo or redo
          change: {
            parameters: {
              count: { type: "int" },
              fields: { type: "string" },
              added: { type: "int" },
              action: { type: "string" },
            },
          },
          // the check boxes changed; rows: positions from 1, comma separated
          selectionChange: { parameters: { rows: { type: "string" } } },
          // a click on the number of a row; row: its position from 1
          rowPress: { parameters: { row: { type: "int" } } },
        },
      },

      _locale() {
        const own = String(this.getLanguage() || "").trim();
        if (own) return own;
        try {
          const config = sap.ui.getCore().getConfiguration();
          const locale = config.getFormatLocale ? config.getFormatLocale() : config.getLanguage();
          if (locale) return String(locale);
        } catch (e) {
          // no UI5 core: the page's language
        }
        return document.documentElement.getAttribute("lang") || "en";
      },

      _rowsList() {
        const rows = this.getRows();
        return Array.isArray(rows) ? rows : [];
      },

      _selectable() {
        const mode = String(this.getSelectionMode() || "").toLowerCase();
        return mode === "single" || mode === "multi" ? mode : "";
      },

      // the rows as Tabulator holds them: copies, with their position in the
      // bound table, the sums of SUM_OF worked out and the check box
      _data() {
        return M.withSums(this._rowsList(), this._specs).map((row, i) => this._rowData(row, i));
      },

      _rowData(row, i) {
        const data = { ...row, [ROW]: i };
        if (this._selectable()) data[SELECT] = M.flag(row?.[String(this.getSelectedField() || "").trim()]);
        return data;
      },

      // an editor of the control's own: a text field that shows a number with
      // the decimal separator of the locale, and starts with the key that
      // was typed on the cell
      _editor(spec) {
        return (cell, onRendered, success, cancel) => {
          const input = document.createElement("input");
          input.type = spec.type === "date" ? "date" : "text";
          if (spec.type === "number" || spec.type === "integer") input.inputMode = "decimal";
          const value = cell.getValue();
          const typed = this._typed;
          this._typed = null;
          if (typed !== null && typed !== undefined && spec.type !== "date") input.value = typed;
          else if (spec.type === "number" || spec.type === "integer") input.value = M.editText(value, this._seps);
          else if (spec.type === "date") input.value = M.formatDate(M.parseDate(value), "");
          else input.value = value === null || value === undefined ? "" : String(value);
          let done = false;
          const commit = () => {
            if (done) return;
            done = true;
            const result = M.toValue(spec, input.value, value, this._seps, this._dayFirst);
            if (result.ok) success(result.value);
            else cancel();
          };
          input.addEventListener("blur", commit);
          input.addEventListener("keydown", (e) => {
            if (e.key === "Enter" || e.key === "Tab") commit();
            if (e.key === "Escape") {
              done = true;
              cancel();
            }
          });
          onRendered(() => {
            input.focus({ preventScroll: true });
            if (typed === null || typed === undefined) input.select();
          });
          return input;
        };
      },

      _formatter(spec) {
        const locale = this._localeName;
        switch (spec.type) {
          case "number":
          case "integer":
            return (cell) => M.escapeHtml(M.formatNumber(cell.getValue(), spec.decimals, locale));
          case "date":
            return (cell) => M.escapeHtml(M.showDate(cell.getValue(), locale));
          case "boolean":
            return (cell) => (M.flag(cell.getValue()) ? "\u2713" : "");
          default:
            return "plaintext";
        }
      },

      // what a copy puts on the clipboard: what Excel of the same locale reads
      _clipboardFormatter(spec) {
        switch (spec.type) {
          case "number":
          case "integer":
            return (cell) => M.editText(cell.getValue(), this._seps);
          case "date":
            return (cell) => M.formatDate(M.parseDate(cell.getValue()), "");
          case "boolean":
            return (cell) => (M.flag(cell.getValue()) ? "X" : "");
          default:
            return (cell) => {
              const value = cell.getValue();
              return value === null || value === undefined ? "" : String(value);
            };
        }
      },

      _column(spec) {
        const editable = spec.editable && this.getEditable();
        const column = {
          title: M.escapeHtml(spec.title),
          field: spec.field,
          hozAlign: spec.align,
          headerHozAlign: spec.align,
          headerSort: false,
          frozen: spec.frozen,
          formatter: this._formatter(spec),
          formatterClipboard: this._clipboardFormatter(spec),
          cssClass: editable ? "z2ui5CciDataGridEditable" : "z2ui5CciDataGridReadOnly",
        };
        if (spec.width !== undefined) column.width = spec.width;
        if (spec.minWidth !== undefined) column.minWidth = spec.minWidth;
        // the grid is measured once, by the values it starts with: a number
        // that grows later must still fit
        else if (spec.width === undefined && (spec.type === "number" || spec.type === "integer")) column.minWidth = 96;
        if (editable) {
          if (spec.type === "select") {
            column.editor = "list";
            column.editorParams = { values: spec.options, autocomplete: true, listOnEmpty: true };
          } else if (spec.type === "boolean") {
            column.cellClick = (e, cell) => this._flip(cell);
          } else {
            column.editor = this._editor(spec);
          }
        }
        if (spec.calc) {
          column.bottomCalc = spec.calc;
          const numeric = spec.type === "number" || spec.type === "integer";
          column.bottomCalcFormatter = (cell) => {
            const value = cell.getValue();
            if (spec.calc === "count") return M.escapeHtml(String(value ?? ""));
            if (!numeric) return M.escapeHtml(String(value ?? ""));
            return M.escapeHtml(M.formatNumber(value, spec.decimals, this._localeName));
          };
        }
        if (spec.headerFilter) {
          column.headerFilter = "input";
          column.headerFilterPlaceholder = "";
          column.headerFilterFunc = (term, value) => {
            const want = String(term ?? "").trim().toLowerCase();
            if (!want) return true;
            const shown =
              spec.type === "number" || spec.type === "integer"
                ? `${M.formatNumber(value, spec.decimals, this._localeName)} ${M.editText(value, this._seps)}`
                : spec.type === "date"
                  ? `${M.showDate(value, this._localeName)} ${value}`
                  : String(value ?? "");
            return shown.toLowerCase().includes(want);
          };
        }
        return column;
      },

      _options() {
        const columns = this._specs.map((spec) => this._column(spec));
        if (this._selectable()) {
          columns.unshift({
            field: SELECT,
            title: "",
            headerSort: false,
            frozen: true,
            resizable: false,
            hozAlign: "center",
            width: 40,
            formatter: (cell) => {
              const box = document.createElement("input");
              box.type = "checkbox";
              box.tabIndex = -1;
              box.checked = Boolean(cell.getValue());
              box.setAttribute("aria-label", "Select row");
              box.style.pointerEvents = "none";
              return box;
            },
            formatterClipboard: () => "",
            cellClick: (e, cell) => this._toggle(cell),
          });
        }
        const height = String(this.getHeight() || "").trim();
        const groupBy = String(this.getGroupBy() || "").trim();
        const options = {
          data: this._data(),
          index: ROW,
          columns,
          layout: "fitDataFill",
          reactiveData: false,
          selectableRange: 1,
          selectableRangeColumns: true,
          selectableRangeRows: true,
          selectableRangeCommitEditOnNavigate: true,
          editTriggerEvent: "dblclick",
          rowHeader: {
            formatter: "rownum",
            headerSort: false,
            resizable: false,
            frozen: true,
            hozAlign: "center",
            width: 44,
            formatterClipboard: () => "",
            cellClick: (e, cell) => this._rowPressed(cell),
          },
          clipboard: true,
          clipboardCopyStyled: false,
          clipboardCopyRowRange: "range",
          clipboardCopyConfig: { rowHeaders: false, columnHeaders: false, columnCalcs: false, rowGroups: false, formatCells: true },
          clipboardPasteParser: (clipboard) => {
            const cells = M.clipboardCells(clipboard);
            return cells.length ? cells : false;
          },
          clipboardPasteAction: (cells) => this._paste(cells),
          // the control keeps its own history - see _commit
          history: false,
          columnCalcs: groupBy ? "both" : true,
        };
        if (height && height.toLowerCase() !== "auto") options.height = Util.toCssSize(height);
        if (groupBy) {
          options.groupBy = groupBy;
          options.groupHeader = (value, count) =>
            `${M.escapeHtml(value === "" || value === undefined ? "-" : value)}<span>(${Number(count) || 0})</span>`;
        }
        return options;
      },

      // the first and the last cell of a range as cell components - Tabulator
      // 6 hands its own cells out here
      _bounds(range) {
        const bounds = range.getBounds() || {};
        const component = (cell) => (cell && typeof cell.getComponent === "function" ? cell.getComponent() : cell || null);
        return { start: component(bounds.start), end: component(bounds.end) };
      },

      // the cells of the clipboard into the editable cells from the active
      // one on: a range larger than the clipboard is filled by repeating it;
      // with addRows a clipboard longer than the rows below appends rows
      _paste(cells) {
        const table = this._table;
        const range = table && table.getRanges ? table.getRanges()[0] : null;
        if (!range || !this.getEditable()) return [];
        const bounds = this._bounds(range);
        if (!bounds.start) return [];
        const visible = table.getColumns().filter((column) => column.isVisible() && column.getField());
        const fields = visible.map((column) => column.getField());
        const startCol = fields.indexOf(bounds.start.getField());
        const endCol = bounds.end ? fields.indexOf(bounds.end.getField()) : startCol;
        const rows = table.getRows("active");
        const indexOf = (cell) => rows.findIndex((row) => row.getIndex() === cell.getRow().getIndex());
        const startRow = indexOf(bounds.start);
        const endRow = bounds.end ? indexOf(bounds.end) : startRow;
        if (startCol < 0 || startRow < 0) return [];
        const width = Math.max(endCol - startCol + 1, ...cells.map((row) => row.length));
        const height = Math.max(endRow - startRow + 1, cells.length);
        const bySpec = new Map(this._specs.map((spec) => [spec.field, spec]));
        const columns = fields.slice(startCol, startCol + width).map((field) => bySpec.get(field) || null);
        const bound = this._rowsList();
        const targets = rows.slice(startRow, startRow + height).map((row) => row.getIndex());
        if (this.getAddRows()) {
          for (let i = 0; targets.length < height; i += 1) targets.push(bound.length + i);
        }
        const selectedField = this._selectable() ? String(this.getSelectedField() || "").trim() : "";
        const blank = M.blankRow(bound, this._specs, selectedField);
        this._commit(M.pasteAction(bound, targets, columns, cells, blank, this._seps, this._dayFirst), "paste");
        return [];
      },

      // Delete and Backspace empty the editable cells of the range; a key
      // that types a character starts editing the active cell with it; Space
      // flips a flag
      _onKeyDown(e) {
        const table = this._table;
        if (!table || !this.getEditable()) return;
        // in an editor Ctrl+Z is the editor's
        if (e.target && /^(INPUT|SELECT|TEXTAREA)$/.test(e.target.tagName)) return;
        const step = M.historyKey(e);
        if (step) {
          e.preventDefault();
          this._step(step);
          return;
        }
        if (e.ctrlKey || e.metaKey || e.altKey) return;
        const range = table.getRanges ? table.getRanges()[0] : null;
        if (!range) return;
        const bySpec = new Map(this._specs.map((spec) => [spec.field, spec]));
        if (e.key === "Delete" || e.key === "Backspace") {
          let any = false;
          // a list of the rows of the range, each a list of its cells
          range.getCells().flat().forEach((cell) => {
            const spec = bySpec.get(cell.getField());
            if (!spec || !spec.editable) return;
            const result = M.toValue(spec, "", cell.getValue(), this._seps, this._dayFirst);
            if (result.ok) {
              cell.getRow().update({ [spec.field]: result.value });
              any = true;
            }
          });
          if (any) {
            e.preventDefault();
            this._sync("delete");
          }
          return;
        }
        const cell = this._bounds(range).start;
        const spec = cell ? bySpec.get(cell.getField()) : null;
        if (!spec || !spec.editable) return;
        if (spec.type === "boolean" && e.key === " ") {
          e.preventDefault();
          this._flip(cell);
          return;
        }
        if (e.key.length !== 1 || spec.type === "boolean" || spec.type === "select" || spec.type === "date") return;
        e.preventDefault();
        this._typed = e.key;
        cell.edit(true);
        // the editor took it - or there was none
        this._typed = null;
      },

      _flip(cell) {
        if (!this.getEditable()) return;
        cell.getRow().update({ [cell.getField()]: !M.flag(cell.getValue()) });
        this._sync();
      },

      // what the grid holds, compared with the bound rows: the cells that
      // changed are one action
      _sync(kind = "edit") {
        const table = this._table;
        if (!table || Util.isDestroyed(this)) return;
        const before = this._rowsList();
        const editable = this._specs.filter((spec) => spec.editable);
        const after = table.getData().map((data) => {
          const index = data[ROW];
          return { index, values: M.changedValues(editable, data, before[index], this._seps, this._dayFirst) };
        });
        const changes = M.diff(
          before,
          after,
          editable.map((spec) => spec.field),
        );
        this._commit(M.changeAction(before, changes), kind);
      },

      // Ctrl+Z and Ctrl+Y: the last action undone or done again, in one step
      _step(step) {
        const history = this._history;
        const action = history ? (step === "undo" ? history.undo() : history.redo()) : null;
        if (action) this._commit(action, step);
      },

      // an action into the bound rows, `changes`, the grid and one `change`;
      // a new one - not an undo or a redo - into the history
      _commit(action, kind) {
        const table = this._table;
        if (!table || Util.isDestroyed(this) || !action) return;
        const before = this._rowsList();
        const result = M.applyAction(before, action, this._specs, kind === "undo");
        if (!result.changes.length && !result.added) return;
        if (kind !== "undo" && kind !== "redo") this._history.push(action);
        const rows = result.rows;
        // the grid shows what the rows now hold - the sums, a rounded number,
        // the rows a paste added or an undo dropped
        const kept = Math.min(before.length, rows.length);
        const touched = [...new Set(result.changes.map((change) => change.ROW - 1))].filter((index) => index < kept);
        const fail = (e) => Util.logError("DataGrid: the grid could not follow the rows", e);
        if (touched.length) {
          table
            .updateData(
              touched.map((index) => {
                const update = { [ROW]: index };
                this._specs.forEach((spec) => {
                  update[spec.field] = rows[index][spec.field];
                });
                return update;
              }),
            )
            .catch(fail);
        }
        if (result.added > 0) {
          const added = rows.slice(before.length).map((row, i) => this._rowData(row, before.length + i));
          table.addData(added, false).catch(fail);
        } else if (result.added < 0) {
          const dropped = [];
          for (let i = rows.length; i < before.length; i += 1) dropped.push(i);
          table.deleteRow(dropped).catch(fail);
        }
        this._signature = JSON.stringify(rows);
        this.setProperty("rows", rows, true);
        const list = result.changes.map(({ ROW: row, FIELD, OLD, NEW }) => ({ ROW: row, FIELD, OLD, NEW }));
        this.setProperty("changes", list, true);
        this.fireChange({
          count: list.length,
          fields: [...new Set(list.map((change) => change.FIELD))].join(","),
          added: result.added,
          action: kind,
        });
      },

      _toggle(cell) {
        const index = cell.getRow().getIndex();
        const field = String(this.getSelectedField() || "").trim();
        const rows = M.toggled(this._rowsList(), index, field, this._selectable() === "single");
        if (!rows) return;
        this._table.updateData(rows.map((row, i) => ({ [ROW]: i, [SELECT]: M.flag(row[field]) })));
        this._signature = JSON.stringify(rows);
        this.setProperty("rows", rows, true);
        this.fireSelectionChange({ rows: M.selected(rows, field) });
      },

      _rowPressed(cell) {
        const index = cell.getRow().getIndex();
        if (typeof index === "number") this.fireRowPress({ row: index + 1 });
      },

      _create(stage) {
        ensureStyle();
        this._destroyTable();
        stage.textContent = "";
        this._specs = M.columns(this.getColumns());
        this._localeName = this._locale();
        this._seps = M.separators(this._localeName);
        this._dayFirst = M.dayFirst(this._localeName);
        this._signature = JSON.stringify(this._rowsList());
        this._history = M.actionHistory();
        this._shape = JSON.stringify([this.getColumns(), this.getGroupBy(), this.getSelectionMode(), this.getEditable()]);
        const holder = document.createElement("div");
        stage.appendChild(holder);
        try {
          this._table = new window.Tabulator(holder, this._options());
        } catch (e) {
          this._table = null;
          Util.logError("DataGrid: could not draw the grid", e);
          return;
        }
        const table = this._table;
        table.on("cellEdited", () => this._sync("edit"));
        this._keyDown = (e) => this._onKeyDown(e);
        holder.addEventListener("keydown", this._keyDown);
      },

      _destroyTable() {
        if (!this._table) return;
        try {
          this._table.destroy();
        } catch (e) {
          // a table that never finished building
        }
        this._table = null;
      },

      // rows from ABAP: the same cells - what the control wrote back - change
      // nothing; others replace the data where the user scrolled to, and the
      // history, which names rows by their position, starts anew
      setRows(value) {
        this.setProperty("rows", value, true);
        if (!this._table || JSON.stringify(value) === this._signature) return this;
        this._signature = JSON.stringify(value);
        if (this._history) this._history.clear();
        this._table.replaceData(this._data());
        return this;
      },

      // a column, the grouping or the selection changed: the grid is made anew
      _rebuild() {
        if (!this._table) return;
        const shape = JSON.stringify([this.getColumns(), this.getGroupBy(), this.getSelectionMode(), this.getEditable()]);
        if (shape === this._shape) return;
        const stage = document.getElementById(`${this.getId()}-stage`);
        if (stage) this._create(stage);
      },

      // what the control writes for the app to read: nothing to draw
      setChanges(value) {
        this.setProperty("changes", value, true);
        return this;
      },

      setColumns(value) {
        this.setProperty("columns", value, true);
        this._rebuild();
        return this;
      },

      setGroupBy(value) {
        this.setProperty("groupBy", value, true);
        this._rebuild();
        return this;
      },

      onBeforeRendering() {
        this._destroyTable();
      },

      onAfterRendering() {
        Util.loadStyle(this.getCssUrl()).catch((e) => Util.logError("DataGrid: stylesheet not available", e));
        Util.loadScript(this.getLibUrl(), () => typeof window.Tabulator === "function")
          .then(() => {
            if (Util.isDestroyed(this) || this._table) return;
            const stage = document.getElementById(`${this.getId()}-stage`);
            if (stage) this._create(stage);
          })
          .catch((e) => Util.logError("DataGrid: library not available", e));
      },

      exit() {
        this._destroyTable();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.class("z2ui5CciDataGrid");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("box-sizing", "border-box");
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
