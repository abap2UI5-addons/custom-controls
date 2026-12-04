// z2ui5_cci.cc.ThemeColor - the semantic colours of the UI5 theme for the
// controls that draw on a canvas or in WebGL.
//
// An SVG or an HTML element takes `var(--sapPositiveColor,#107e3e)` as it is
// and follows the theme. A canvas (Cytoscape.js, Konva) and a WebGL material
// (three.js) do not: they need the colour itself. So the controls describe a
// colour the way the SVG ones do, and resolve( ) reads the value of the
// variable from the control's DOM element when it draws - the literal after
// the comma is what a theme without CSS variables (before UI5 1.84, Belize)
// gets.
//
// Pure apart from resolve( ), which reads getComputedStyle of the element it
// is given; tools/theme-color.test.mjs checks the rest without a browser.
sap.ui.define([], () => {
  "use strict";

  // the value states an ABAP developer knows from UI5 - the same as
  // FloorPlan's
  const STATES = {
    none: ["--sapNeutralColor", "#6a6d70"],
    success: ["--sapPositiveColor", "#107e3e"],
    warning: ["--sapCriticalColor", "#e9730c"],
    error: ["--sapNegativeColor", "#bb0000"],
    information: ["--sapInformativeColor", "#0a6ed1"],
  };

  // the neutral colours of the controls' own surfaces
  const BASE = {
    background: ["--sapBackgroundColor", "#f7f7f7"],
    surface: ["--sapList_Background", "#ffffff"],
    border: ["--sapContent_ForegroundBorderColor", "#89919a"],
    text: ["--sapTextColor", "#32363a"],
    label: ["--sapContent_LabelColor", "#6a6d70"],
    selected: ["--sapSelectedColor", "#0854a0"],
    focus: ["--sapContent_FocusColor", "#000000"],
    button: ["--sapButton_Background", "#ffffff"],
    buttonBorder: ["--sapButton_BorderColor", "#0854a0"],
    buttonText: ["--sapButton_TextColor", "#0854a0"],
  };

  const css = ([name, fallback]) => `var(${name},${fallback})`;

  /** The colour of a value state as a CSS value; an unknown state is none. */
  function state(value) {
    return css(STATES[String(value ?? "").trim().toLowerCase()] || STATES.none);
  }

  /** One of the names of BASE as a CSS value. */
  function base(name) {
    return css(BASE[name] || BASE.text);
  }

  /** A row's own COLOR when it has one, else the colour of its STATE. */
  function ofRow(row) {
    const own = String(row?.COLOR ?? "").trim();
    return own || state(row?.STATE);
  }

  // var(--name,fallback) -> [name, fallback]; anything else -> null
  const VAR = /^var\(\s*(--[\w-]+)\s*(?:,\s*(.+?)\s*)?\)$/;
  function parse(value) {
    const match = VAR.exec(String(value ?? "").trim());
    return match ? [match[1], match[2] ?? ""] : null;
  }

  /**
   * The colour a canvas can paint with: a CSS variable read from `element`
   * (its fallback when the theme does not set it), any other colour as it
   * is.
   */
  function resolve(value, element) {
    const parts = parse(value);
    if (!parts) return String(value ?? "").trim();
    let found = "";
    try {
      if (element && typeof getComputedStyle === "function") {
        found = getComputedStyle(element).getPropertyValue(parts[0]).trim();
      }
    } catch (e) {
      found = "";
    }
    return found || parts[1];
  }

  return { STATES, BASE, base, ofRow, parse, resolve, state };
});
