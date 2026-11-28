// z2ui5_cci.cc.MapShapes - the arithmetic behind the ImageMapster overlay.
//
// Two jobs, both pure: turn an HTML image map area into an SVG element spec,
// and resolve what that shape is painted with in a given state. They live in
// their own module because they are the part of the control that can be wrong
// in ways nobody sees - a polygon off by one coordinate pair, a colour that
// silently loses its `#`, a per-area override that does not win over the
// map-wide one. Out here they are ordinary functions with ordinary inputs, so
// tools/map-shapes.test.mjs can check every case without a browser.
//
// (The test lives under tools/ rather than next to this file because
// everything under app/webapp/cc/ is generated into ABAP by app2abap.)
sap.ui.define([], () => {
  "use strict";

  // ImageMapster's own defaults, kept so a view written against the previous
  // canvas-based control looks the same.
  //
  // They also carry the weight of a missing value: omit_initial drops initial
  // ABAP values, so an abap_bool `false` and "never set" arrive identically -
  // as nothing. Every boolean here therefore defaults to what the majority of
  // views want; the ones that default to true (fill, fade) are ty_flag text
  // in ABAP, and ImageMapster turns a `false` into false before it gets here.
  const DEFAULTS = {
    fill: true,
    fillColor: "000000",
    fillOpacity: 0.7,
    stroke: false,
    strokeColor: "ff0000",
    strokeOpacity: 1,
    strokeWidth: 1,
    fade: true,
    fadeDuration: 150,
  };

  // What `render_highlight` and `render_select` may override in ABAP.
  const RENDER_KEYS = Object.keys(DEFAULTS);

  // Colours are hex WITHOUT a leading `#` in the ABAP contract, because that
  // is how ImageMapster wanted them. SVG wants the `#`, so it is put back -
  // while anything that is not bare hex (a CSS colour name, an rgb(), a value
  // that already has its `#`) is passed through untouched.
  const colour = (value) =>
    /^[0-9a-fA-F]{3,8}$/.test(String(value ?? "")) ? `#${value}` : String(value ?? "");

  const numbers = (coords) =>
    String(coords ?? "")
      .split(",")
      .map((part) => Number.parseFloat(part.trim()))
      .filter((value) => Number.isFinite(value));

  const set = (value) => value !== undefined && value !== null && value !== "";

  /**
   * Turns one area's HTML image map geometry into an SVG element spec.
   *
   * The `coords` attribute of an <area> is read in the image's natural pixel
   * space, which is exactly what the overlay's viewBox is set to - so the
   * numbers carry over unchanged and nothing is scaled here.
   *
   * @param {object} area  a row of the bound area table
   * @param {{width: number, height: number}} size  the image's natural size
   * @returns {{tag: string, attr: object}|null}  null when the geometry is unusable
   */
  function shapeOf(area, size) {
    const shape = String(area?.SHAPE ?? "poly").toLowerCase();
    const points = numbers(area?.COORDS);

    if (shape === "default") {
      return {
        tag: "rect",
        attr: { x: 0, y: 0, width: size?.width ?? 0, height: size?.height ?? 0 },
      };
    }

    if (shape === "circle" || shape === "circ") {
      if (points.length < 3) return null;
      return { tag: "circle", attr: { cx: points[0], cy: points[1], r: points[2] } };
    }

    if (shape === "rect" || shape === "rectangle") {
      if (points.length < 4) return null;
      // an image map rectangle is two corners, and nothing says which corner
      // is written first
      const [x1, y1, x2, y2] = points;
      return {
        tag: "rect",
        attr: {
          x: Math.min(x1, x2),
          y: Math.min(y1, y2),
          width: Math.abs(x2 - x1),
          height: Math.abs(y2 - y1),
        },
      };
    }

    // poly, and anything unrecognised - a polygon is the image map default.
    // An odd trailing number is dropped rather than paired with nothing.
    if (points.length < 6) return null;
    const pairs = [];
    for (let i = 0; i + 1 < points.length; i += 2) pairs.push(`${points[i]},${points[i + 1]}`);
    return { tag: "polygon", attr: { points: pairs.join(" ") } };
  }

  /**
   * The fill and stroke settings for one area in one state.
   *
   * Three layers, each overriding the one before: the map-wide options, then
   * the options for the state (`renderSelect` / `renderHighlight`), then the
   * per-area overrides. That is the order ImageMapster resolved them in, and
   * views written against it depend on it.
   *
   * @param {object} config  the bound config structure
   * @param {object} area    the area row, for its own overrides
   * @param {string} state   `highlight` or `select`
   * @returns {object}       resolved settings
   */
  function paintOf(config, area, state) {
    const options = { ...DEFAULTS };

    RENDER_KEYS.forEach((key) => {
      if (set(config?.[key])) options[key] = config[key];
    });

    const layer = state === "select" ? config?.renderSelect : config?.renderHighlight;
    RENDER_KEYS.forEach((key) => {
      if (set(layer?.[key])) options[key] = layer[key];
    });

    if (set(area?.FILLCOLOR)) options.fillColor = area.FILLCOLOR;
    if (set(area?.FILLOPACITY)) options.fillOpacity = area.FILLOPACITY;
    if (set(area?.STROKECOLOR)) options.strokeColor = area.STROKECOLOR;

    return options;
  }

  /**
   * The SVG presentation attributes for an area in a state.
   *
   * `hidden` is a fully transparent shape rather than a missing one - it still
   * has to catch the pointer and the tab key.
   *
   * @param {object} config
   * @param {object} area
   * @param {string} state  `hidden`, `highlight` or `select`
   * @returns {object}      attribute name -> value
   */
  function paintAttributes(config, area, state) {
    if (state === "hidden") {
      return {
        fill: "#000000",
        "fill-opacity": 0,
        stroke: "none",
        "stroke-opacity": 0,
        "stroke-width": 0,
      };
    }

    const options = paintOf(config, area, state);
    const filled = options.fill !== false;
    const stroked = options.stroke !== false;

    return {
      fill: filled ? colour(options.fillColor) : "none",
      "fill-opacity": filled ? options.fillOpacity : 0,
      stroke: stroked ? colour(options.strokeColor) : "none",
      "stroke-opacity": stroked ? options.strokeOpacity : 0,
      "stroke-width": stroked ? options.strokeWidth : 0,
    };
  }

  return { DEFAULTS, colour, numbers, shapeOf, paintOf, paintAttributes };
});
