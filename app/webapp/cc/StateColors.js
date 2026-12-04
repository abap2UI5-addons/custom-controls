// z2ui5_cci.cc.StateColors - the colour of a state of the UI5 theme.
//
// The values of z2ui5_cl_cci_floor_plan=>cs_state (Success, Warning, Error,
// Information, empty) - what z2ui5_cl_cci_band hands out - as the theme's
// semantic colours, so a marker, a micro chart or a fill level shows a state
// the way an ObjectStatus next to it does, in every theme.
//
// Two forms: css( ) for a style - `var(--sapPositiveColor, #107e3e)` - which
// follows the theme on its own; resolved( ) for a library that writes the
// colour into an SVG attribute (jsvectormap), where var( ) does not work: the
// theme parameter as the page has it now, else the fallback.
sap.ui.define([], () => {
  "use strict";

  // state -> [theme parameter, fallback (Horizon)]
  const STATES = {
    success: ["--sapPositiveColor", "#256f3a"],
    warning: ["--sapCriticalColor", "#e76500"],
    error: ["--sapNegativeColor", "#aa0808"],
    information: ["--sapInformativeColor", "#0070f2"],
    none: ["--sapNeutralColor", "#788fa6"],
  };

  // "Success", "success", "Positive" (sap.ui.core.ValueState and
  // MessageType spell some of them differently) -> the key of STATES;
  // anything else is no state
  const ALIASES = {
    success: "success",
    positive: "success",
    good: "success",
    warning: "warning",
    critical: "warning",
    error: "error",
    negative: "error",
    information: "information",
    informative: "information",
    neutral: "none",
    none: "none",
  };

  /** The key of a state, or "" for no state. */
  const keyOf = (state) => ALIASES[String(state || "").trim().toLowerCase()] || "";

  /** Whether a text names a state. */
  const isState = (state) => keyOf(state) !== "";

  /**
   * The colour of a state for a CSS style: var(--sap..., fallback); empty
   * for no state.
   */
  function css(state) {
    const key = keyOf(state);
    if (!key) return "";
    const [param, fallback] = STATES[key];
    return `var(${param}, ${fallback})`;
  }

  /**
   * The colour of a state as the page has it now - for an SVG attribute,
   * where var( ) is not read; empty for no state.
   */
  function resolved(state) {
    const key = keyOf(state);
    if (!key) return "";
    const [param, fallback] = STATES[key];
    try {
      if (typeof document !== "undefined" && typeof getComputedStyle === "function") {
        const value = getComputedStyle(document.documentElement).getPropertyValue(param).trim();
        if (value) return value;
      }
    } catch (e) {
      // no document (a Node test): the fallback
    }
    return fallback;
  }

  /**
   * The colour an entry asks for: its own COLOR, else the colour of its
   * STATE, else `fallback`.
   */
  function pick(color, state, fallback, form = css) {
    const own = String(color || "").trim();
    if (own) return own;
    return form(state) || fallback;
  }

  return { STATES, css, isState, keyOf, pick, resolved };
});
