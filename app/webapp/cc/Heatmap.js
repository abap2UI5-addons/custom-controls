// z2ui5_cci.cc.Heatmap - a table of cells, each the darker the larger its
// value.
//
// The load of a warehouse by weekday and hour, the picks per aisle and shift,
// the errors per line and week: two axes, one number per crossing, and the
// question is where it is dense. A chart of bars answers that badly; a grid
// whose cells are coloured by their value answers it at a glance.
//
// `rows` and `columns` are the axes - bound tables of { KEY, TEXT }, in the
// order they are drawn. `cells` holds one row per crossing that has a value:
// { ROW, COLUMN, VALUE, TEXT, COLOR }. A crossing without a cell stays empty.
// The scale runs from the smallest to the largest value, or from `min` to
// `max` when the app sets them - so that two heatmaps side by side can share
// one scale.
//
// No library, and no colour arithmetic either: a cell is a box in ONE colour
// (the theme's, `color`, or the cell's own COLOR) whose opacity is the share
// of the scale its value stands for. That follows the theme, works in every
// browser and needs no parsing of colour strings.
//
// A click on a cell raises `cellPress` with its row, column and value - a
// normal backend event, so the app can filter a table or a plan by it.
//
// The arithmetic sits in HeatmapMath, where it is tested without a browser.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/HeatmapMath"],
  (Control, Util, HeatmapMath) => {
    "use strict";

    const COLOURS = {
      cell: "var(--sapInformativeColor,#0a6ed1)",
      empty: "var(--sapList_Background,#ffffff)",
      border: "var(--sapList_BorderColor,#e4e4e4)",
      text: "var(--sapTextColor,#32363a)",
      label: "var(--sapContent_LabelColor,#6a6d70)",
    };

    // a cell this dark is read with light text
    const DARK_FROM = 0.55;

    return Control.extend("z2ui5_cci.cc.Heatmap", {
      metadata: {
        properties: {
          // [{ KEY, TEXT }] - the rows, top to bottom
          rows: { type: "object[]", defaultValue: [] },
          // [{ KEY, TEXT }] - the columns, left to right
          columns: { type: "object[]", defaultValue: [] },
          // [{ ROW, COLUMN, VALUE, TEXT, COLOR }]
          cells: { type: "object[]", defaultValue: [] },
          // the ends of the scale, as text so that 0 survives; empty: from
          // the data
          min: { type: "string", defaultValue: "" },
          max: { type: "string", defaultValue: "" },
          // any CSS colour; empty: the theme's informative colour
          color: { type: "string", defaultValue: "" },
          // the value (or TEXT) inside each cell
          showValues: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "100%" },
          // height of one row of cells
          cellHeight: { type: "string", defaultValue: "2rem" },
        },
        events: {
          cellPress: {
            parameters: {
              row: { type: "string" },
              column: { type: "string" },
              value: { type: "float" },
            },
          },
        },
      },

      onclick(event) {
        const node = event.target.closest ? event.target.closest("[data-cell]") : null;
        if (!node) return;
        const cell = (this.getCells() || [])[Number(node.getAttribute("data-cell"))];
        if (!cell) return;
        this.fireCellPress({
          row: String(cell.ROW ?? ""),
          column: String(cell.COLUMN ?? ""),
          value: HeatmapMath.num(cell.VALUE),
        });
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          const plan = HeatmapMath.layout(
            control.getRows(),
            control.getColumns(),
            control.getCells(),
            control.getMin(),
            control.getMax(),
          );
          const base = String(control.getColor() || "").trim() || COLOURS.cell;
          const showValues = control.getShowValues();

          rm.openStart("div", control);
          rm.attr("role", "table");
          rm.style("display", "grid");
          rm.style("box-sizing", "border-box");
          rm.style("width", Util.toCssSize(control.getWidth()));
          // the row header takes what its text needs, the cells share the rest
          rm.style("grid-template-columns", `max-content repeat(${Math.max(plan.columns.length, 1)}, minmax(0, 1fr))`);
          rm.style("gap", "1px");
          rm.style("font-size", "0.75rem");
          rm.style("color", COLOURS.text);
          rm.openEnd();

          // the corner, then one header per column
          rm.openStart("div").openEnd().close("div");
          plan.columns.forEach((column) => {
            rm.openStart("div");
            rm.attr("role", "columnheader");
            rm.style("text-align", "center");
            rm.style("padding", "0 0.125rem 0.25rem");
            rm.style("color", COLOURS.label);
            rm.style("overflow", "hidden");
            rm.style("text-overflow", "ellipsis");
            rm.style("white-space", "nowrap");
            rm.openEnd();
            rm.text(column.text);
            rm.close("div");
          });

          plan.rows.forEach((row, r) => {
            rm.openStart("div");
            rm.attr("role", "rowheader");
            rm.style("display", "flex");
            rm.style("align-items", "center");
            rm.style("padding-right", "0.5rem");
            rm.style("color", COLOURS.label);
            rm.style("white-space", "nowrap");
            rm.openEnd();
            rm.text(row.text);
            rm.close("div");

            plan.columns.forEach((column, c) => {
              const cell = plan.grid[r][c];
              const text = HeatmapMath.label(cell);

              rm.openStart("div");
              rm.attr("role", "cell");
              if (cell) {
                rm.attr("data-cell", String(cell.index));
                rm.attr("title", `${row.text} / ${column.text}: ${text}`);
                rm.style("cursor", "pointer");
              }
              rm.style("position", "relative");
              rm.style("height", Util.toCssSize(control.getCellHeight()));
              rm.style("background", COLOURS.empty);
              rm.style("outline", `1px solid ${COLOURS.border}`);
              rm.openEnd();

              if (cell) {
                // the colour, as strong as the value is large
                rm.openStart("div");
                rm.style("position", "absolute");
                rm.style("left", "0");
                rm.style("top", "0");
                rm.style("right", "0");
                rm.style("bottom", "0");
                rm.style("background", cell.color || base);
                rm.style("opacity", String(cell.share));
                rm.openEnd();
                rm.close("div");

                if (showValues && text) {
                  rm.openStart("div");
                  rm.style("position", "absolute");
                  rm.style("left", "0");
                  rm.style("top", "0");
                  rm.style("right", "0");
                  rm.style("bottom", "0");
                  rm.style("display", "flex");
                  rm.style("align-items", "center");
                  rm.style("justify-content", "center");
                  rm.style("overflow", "hidden");
                  if (cell.share >= DARK_FROM) rm.style("color", "#ffffff");
                  rm.openEnd();
                  rm.text(text);
                  rm.close("div");
                }
              }

              rm.close("div");
            });
          });

          rm.close("div");
        },
      },
    });
  },
);
