// z2ui5_cci.cc.FillLevel - a silo, a tank or a rack that fills up to a
// share, coloured by thresholds.
//
// How full the silos of a mill are, the tanks of a dairy, the racks of an
// aisle: a shape the user recognises and a level he reads at a glance,
// coloured the way an ObjectStatus next to it is - Success, Warning, Error.
//
// `value` of `max` (100 by default, so a percentage) is the fill. Its state:
// `state` when the app sets one; else the first of `bands` the percentage
// is in ({ UPTO, STATE } ascending - z2ui5_cl_cci_band=>ty_t_band, with the
// rules of z2ui5_cl_cci_band=>state_by_bands, `above` beyond the last); else
// the two thresholds `warning` and `error` (z2ui5_cl_cci_band=>state, with
// `lowIsBad` the lower the worse); else the theme's informative colour.
// `color` overrides the colour and keeps the state for the text.
//
// The level rises and falls smoothly when the value changes (a CSS
// transition of a transform - nothing runs while nothing changes);
// `animate` false switches it off. A rack fills its shelves bottom up.
//
// Plain SVG, no library. A click raises `press`. The geometry sits in
// FillLevelMath, the band rules in Bands, both tested without a browser.
sap.ui.define(
  [
    "sap/ui/core/Control",
    "z2ui5_cci/cc/Util",
    "z2ui5_cci/cc/FillLevelMath",
    "z2ui5_cci/cc/Bands",
    "z2ui5_cci/cc/StateColors",
  ],
  (Control, Util, FillLevelMath, Bands, StateColors) => {
    "use strict";

    const COLOURS = {
      outline: "var(--sapContent_ForegroundBorderColor, #758ca4)",
      empty: "var(--sapField_Background, #ffffff)",
      text: "var(--sapTextColor, #1d2d3e)",
      label: "var(--sapContent_LabelColor, #556b82)",
    };

    return Control.extend("z2ui5_cci.cc.FillLevel", {
      metadata: {
        properties: {
          // silo, tank or rack
          shape: { type: "string", defaultValue: "silo" },
          value: { type: "float", defaultValue: 0 },
          max: { type: "float", defaultValue: 100 },
          // the shelves of a rack
          levels: { type: "int", defaultValue: 4 },
          // shown below the shape
          label: { type: "string", defaultValue: "" },
          // [{ UPTO, STATE }] in percent, ascending
          bands: { type: "object[]", defaultValue: [] },
          // the state above the last band
          above: { type: "string", defaultValue: "Error" },
          // thresholds in percent, as text so that 0 survives
          warning: { type: "string", defaultValue: "" },
          error: { type: "string", defaultValue: "" },
          lowIsBad: { type: "boolean", defaultValue: false },
          // Success, Warning, Error, Information - wins over bands and thresholds
          state: { type: "string", defaultValue: "" },
          // any CSS colour for the content - wins over the state's
          color: { type: "string", defaultValue: "" },
          showValue: { type: "boolean", defaultValue: true },
          animate: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "6rem" },
          height: { type: "string", defaultValue: "9rem" },
        },
        events: {
          press: {},
        },
      },

      onclick() {
        this.firePress();
      },

      // the state the content is drawn in, for the tests in tools/
      _state() {
        const { percent } = FillLevelMath.share(this.getValue(), this.getMax());
        return Bands.resolve(percent, {
          state: this.getState(),
          bands: this.getBands(),
          above: this.getAbove(),
          warning: this.getWarning(),
          error: this.getError(),
          lowIsBad: this.getLowIsBad(),
        });
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          const { share, percent } = FillLevelMath.share(control.getValue(), control.getMax());
          const state = control._state();
          const colour = StateColors.pick(control.getColor(), state, StateColors.css("Information"));
          const geometry = FillLevelMath.shape(control.getShape(), control.getLevels());
          const clip = `${control.getId()}-clip`;
          const transition = control.getAnimate() ? "transform 0.6s ease-out" : "none";

          rm.openStart("div", control);
          rm.style("display", "inline-flex");
          rm.style("flex-direction", "column");
          rm.style("align-items", "center");
          rm.style("box-sizing", "border-box");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          if (control.hasListeners("press")) rm.style("cursor", "pointer");
          rm.attr("role", "meter");
          rm.attr("aria-valuemin", "0");
          rm.attr("aria-valuemax", "100");
          rm.attr("aria-valuenow", String(Math.round(percent)));
          if (control.getLabel()) rm.attr("aria-label", control.getLabel());
          rm.openEnd();

          rm.openStart("svg");
          rm.attr("viewBox", `0 0 ${FillLevelMath.WIDTH} ${FillLevelMath.HEIGHT}`);
          rm.attr("preserveAspectRatio", "xMidYMid meet");
          rm.style("flex", "1 1 auto");
          rm.style("min-height", "0");
          rm.style("width", "100%");
          rm.openEnd();

          rm.openStart("defs").openEnd();
          rm.openStart("clipPath", clip).openEnd();
          rm.openStart("path").attr("d", geometry.outline).openEnd().close("path");
          rm.close("clipPath");
          rm.close("defs");

          // the inside, empty
          rm.openStart("path");
          rm.attr("d", geometry.outline);
          rm.style("fill", COLOURS.empty);
          rm.openEnd();
          rm.close("path");

          if (geometry.kind === "rack") {
            renderRack(rm, geometry, share, colour, transition);
          } else {
            // the content: the whole inside, scaled from the bottom - so a
            // changed value is one transition of one transform
            rm.openStart("g");
            rm.attr("clip-path", `url(#${clip})`);
            rm.openEnd();
            rm.openStart("rect");
            rm.attr("x", "0");
            rm.attr("y", String(geometry.top));
            rm.attr("width", String(FillLevelMath.WIDTH));
            rm.attr("height", String(geometry.bottom - geometry.top));
            rm.style("fill", colour);
            rm.style("fill-opacity", "0.85");
            rm.style("transform-box", "fill-box");
            rm.style("transform-origin", "50% 100%");
            rm.style("transform", `scaleY(${share})`);
            rm.style("transition", transition);
            rm.openEnd();
            rm.close("rect");
            rm.close("g");
          }

          // the outline over everything
          rm.openStart("path");
          rm.attr("d", geometry.outline);
          rm.style("fill", "none");
          rm.style("stroke", COLOURS.outline);
          rm.attr("stroke-width", "2.5");
          rm.attr("stroke-linejoin", "round");
          rm.openEnd();
          rm.close("path");

          if (control.getShowValue()) {
            rm.openStart("text");
            rm.attr("x", "50");
            rm.attr("y", String((geometry.top + geometry.bottom) / 2 + 6));
            rm.attr("text-anchor", "middle");
            rm.style("font-size", "17px");
            rm.style("font-weight", "bold");
            rm.style("fill", COLOURS.text);
            rm.style("paint-order", "stroke");
            rm.style("stroke", "var(--sapBackgroundColor, #f5f6f7)");
            rm.style("stroke-width", "4px");
            rm.openEnd();
            rm.text(FillLevelMath.format(Math.round(percent * 10) / 10));
            rm.close("text");
          }
          rm.close("svg");

          if (control.getLabel()) {
            rm.openStart("div");
            rm.style("font-size", "0.75rem");
            rm.style("color", COLOURS.label);
            rm.style("text-align", "center");
            rm.style("white-space", "nowrap");
            rm.style("overflow", "hidden");
            rm.style("text-overflow", "ellipsis");
            rm.style("max-width", "100%");
            rm.style("padding-top", "0.125rem");
            rm.openEnd();
            rm.text(control.getLabel());
            rm.close("div");
          }
          rm.close("div");
        },
      },
    });

    // the shelves bottom up: a board under each, the goods on it as wide as
    // its part of the fill
    function renderRack(rm, geometry, share, colour, transition) {
      const width = geometry.right - geometry.left - 8;
      FillLevelMath.rackFill(share, geometry.shelves).forEach((level) => {
        const height = level.floor - level.ceiling - 6;
        rm.openStart("rect");
        rm.attr("x", String(geometry.left + 4));
        rm.attr("y", String(level.ceiling + 4));
        rm.attr("width", String(width));
        rm.attr("height", String(Math.max(height, 1)));
        rm.style("fill", colour);
        rm.style("fill-opacity", "0.85");
        rm.style("transform-box", "fill-box");
        rm.style("transform-origin", "0 50%");
        rm.style("transform", `scaleX(${level.part})`);
        rm.style("transition", transition);
        rm.openEnd();
        rm.close("rect");

        rm.openStart("path");
        rm.attr("d", `M${geometry.left},${level.floor} L${geometry.right},${level.floor}`);
        rm.style("stroke", COLOURS.outline);
        rm.attr("stroke-width", "3");
        rm.openEnd();
        rm.close("path");
      });
    }
  },
);
