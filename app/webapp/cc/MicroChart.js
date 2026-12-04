// z2ui5_cci.cc.MicroChart - a chart small enough for a table cell: a line
// (sparkline), columns or a bullet chart, coloured by a state of the theme.
//
// The throughput of the last days next to a line of a list, the stock of a
// bin against its capacity in a column: the shape matters, not the axes. So
// no axis, no legend, no library - plain SVG in a box the control stretches
// over its width and height, with strokes that keep their width. A
// sap.suite.ui.microchart would do this on SAPUI5, but not on OpenUI5.
//
//   type line    `values` as a line, the area under it lightly filled, a dot
//                on the last value
//   type bar     `values` as columns from the zero line; a row may have a
//                STATE or COLOR of its own
//   type bullet  `actual` as a bar against `target` (a mark across it), the
//                `bands` behind it as quiet ranges - { UPTO, STATE }, the
//                bands of z2ui5_cl_cci_band
//
// `values` is a bound table of { VALUE, LABEL, STATE, COLOR } or a text
// "3,5,2". The colour: `color`, else `state` (Success, Warning, Error,
// Information), else - for a bullet - the state of `actual` by the bands
// (z2ui5_cl_cci_band=>state_by_bands rules), else the theme's neutral chart
// colour. `showValue` writes the last value (the actual value) next to it.
//
// A click raises `press`. The geometry sits in MicroChartMath, the band rules
// in Bands, both tested without a browser.
sap.ui.define(
  [
    "sap/ui/core/Control",
    "z2ui5_cci/cc/Util",
    "z2ui5_cci/cc/MicroChartMath",
    "z2ui5_cci/cc/Bands",
    "z2ui5_cci/cc/StateColors",
  ],
  (Control, Util, MicroChartMath, Bands, StateColors) => {
    "use strict";

    const COLOURS = {
      chart: "var(--sapChart_OrderedColor_1, #168eff)",
      track: "var(--sapField_BorderColor, #bcc3ca)",
      target: "var(--sapTextColor, #1d2d3e)",
      text: "var(--sapTextColor, #1d2d3e)",
    };

    return Control.extend("z2ui5_cci.cc.MicroChart", {
      metadata: {
        properties: {
          // line, bar or bullet
          type: { type: "string", defaultValue: "line" },
          // [{ VALUE, LABEL, STATE, COLOR }] or "3,5,2" - line and bar
          values: { type: "any", defaultValue: [] },
          // bullet: the value, the target, as text so that 0 survives
          actual: { type: "string", defaultValue: "" },
          target: { type: "string", defaultValue: "" },
          // bullet: [{ UPTO, STATE }] ascending - z2ui5_cl_cci_band=>ty_t_band
          bands: { type: "object[]", defaultValue: [] },
          // the ends of the scale, as text; empty: from the data
          min: { type: "string", defaultValue: "" },
          max: { type: "string", defaultValue: "" },
          // Success, Warning, Error, Information; empty: see the header
          state: { type: "string", defaultValue: "" },
          // any CSS colour; wins over state
          color: { type: "string", defaultValue: "" },
          showValue: { type: "boolean", defaultValue: false },
          // text after the value: %, pcs
          unit: { type: "string", defaultValue: "" },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "2rem" },
        },
        events: {
          press: {},
        },
      },

      onclick() {
        this.firePress();
      },

      // the state the chart is drawn in, for the tests in tools/
      _state() {
        if (this.getState()) return this.getState();
        if (this.getType() === "bullet") {
          return Bands.resolve(Bands.num(this.getActual()), { bands: this.getBands() });
        }
        return "";
      },

      _colour(state) {
        return StateColors.pick(this.getColor(), state, COLOURS.chart);
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          const type = control.getType();
          const state = control._state();
          const colour = control._colour(state);
          const list = MicroChartMath.values(control.getValues());
          const lastValue =
            type === "bullet"
              ? Bands.num(control.getActual())
              : list.length
                ? list[list.length - 1].value
                : null;
          const label =
            control.getShowValue() && lastValue !== null
              ? `${MicroChartMath.format(lastValue)}${control.getUnit() ? ` ${control.getUnit()}` : ""}`
              : "";

          rm.openStart("div", control);
          rm.style("display", "inline-flex");
          rm.style("align-items", "center");
          rm.style("gap", "0.375rem");
          rm.style("box-sizing", "border-box");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.style("vertical-align", "middle");
          if (control.hasListeners("press")) rm.style("cursor", "pointer");
          rm.attr("role", "img");
          rm.attr("aria-label", `${type} ${label || ""}`.trim());
          rm.openEnd();

          rm.openStart("svg");
          rm.attr("viewBox", `0 0 ${MicroChartMath.SIZE} ${MicroChartMath.SIZE}`);
          rm.attr("preserveAspectRatio", "none");
          rm.style("flex", "1 1 auto");
          rm.style("min-width", "0");
          rm.style("height", "100%");
          rm.style("overflow", "visible");
          rm.openEnd();
          if (type === "bar") renderBars(rm, list, control, colour);
          else if (type === "bullet") renderBullet(rm, control, colour);
          else renderLine(rm, list, control, colour);
          rm.close("svg");

          if (label) {
            rm.openStart("span");
            rm.style("font-size", "0.75rem");
            rm.style("white-space", "nowrap");
            rm.style("color", state ? StateColors.css(state) : COLOURS.text);
            rm.openEnd();
            rm.text(label);
            rm.close("span");
          }
          rm.close("div");
        },
      },
    });

    // a stroke that keeps its width however the box is stretched
    function stroke(rm, colour, width) {
      rm.attr("stroke", "currentColor");
      rm.style("color", colour);
      rm.attr("stroke-width", String(width));
      rm.attr("vector-effect", "non-scaling-stroke");
      rm.attr("fill", "none");
    }

    function renderLine(rm, list, control, colour) {
      if (!list.length) return;
      const shape = MicroChartMath.line(list, control.getMin(), control.getMax());
      rm.openStart("polygon");
      rm.attr("points", shape.area);
      rm.style("fill", colour);
      rm.style("fill-opacity", "0.15");
      rm.openEnd();
      rm.close("polygon");

      rm.openStart("polyline");
      rm.attr("points", shape.points.map((p) => p.join(",")).join(" "));
      stroke(rm, colour, 1.5);
      rm.attr("stroke-linejoin", "round");
      rm.openEnd();
      rm.close("polyline");

      // a line of no length with a round cap is a dot that stays round
      const [x, y] = shape.last;
      rm.openStart("path");
      rm.attr("d", `M${x},${y} L${x},${y}`);
      stroke(rm, colour, 5);
      rm.attr("stroke-linecap", "round");
      rm.openEnd();
      rm.close("path");
    }

    function renderBars(rm, list, control, colour) {
      MicroChartMath.bars(list, control.getMin(), control.getMax()).forEach((bar) => {
        rm.openStart("rect");
        rm.attr("x", String(bar.x));
        rm.attr("y", String(bar.y));
        rm.attr("width", String(bar.width));
        rm.attr("height", String(bar.height));
        rm.style("fill", StateColors.pick(bar.entry.color, bar.entry.state, colour));
        rm.openEnd();
        if (bar.entry.label) {
          rm.openStart("title").openEnd();
          rm.text(`${bar.entry.label}: ${MicroChartMath.format(bar.entry.value)}`);
          rm.close("title");
        }
        rm.close("rect");
      });
    }

    function renderBullet(rm, control, colour) {
      const shape = MicroChartMath.bullet(
        control.getActual(),
        control.getTarget(),
        control.getBands(),
        control.getMin(),
        control.getMax(),
      );
      // the track, then the bands as quiet ranges
      rm.openStart("rect");
      rm.attr("x", "0");
      rm.attr("y", "15");
      rm.attr("width", "100");
      rm.attr("height", "70");
      rm.style("fill", COLOURS.track);
      rm.style("fill-opacity", "0.25");
      rm.openEnd();
      rm.close("rect");
      shape.ranges.forEach((range) => {
        if (!range.width) return;
        rm.openStart("rect");
        rm.attr("x", String(range.x));
        rm.attr("y", "15");
        rm.attr("width", String(range.width));
        rm.attr("height", "70");
        rm.style("fill", StateColors.css(range.state) || COLOURS.track);
        rm.style("fill-opacity", "0.22");
        rm.openEnd();
        rm.close("rect");
      });
      rm.openStart("rect");
      rm.attr("x", String(shape.bar.x));
      rm.attr("y", "32");
      rm.attr("width", String(Math.max(shape.bar.width, 0.5)));
      rm.attr("height", "36");
      rm.style("fill", colour);
      rm.openEnd();
      rm.close("rect");
      if (shape.target !== null) {
        rm.openStart("path");
        rm.attr("d", `M${shape.target},6 L${shape.target},94`);
        stroke(rm, COLOURS.target, 2);
        rm.openEnd();
        rm.close("path");
      }
    }
  },
);
