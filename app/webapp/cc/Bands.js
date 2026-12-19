// z2ui5_cci.cc.Bands - the state of a number by thresholds or bands, in the
// browser.
//
// The same rules as z2ui5_cl_cci_band, so that a FillLevel or a bullet
// MicroChart coloured in the browser agrees with an ObjectStatus coloured in
// ABAP next to it:
//
//   state( )          two thresholds: above the one a warning, above the
//                     other an error; with lowIsBad below them. A value
//                     equal to a threshold is still on the good side of it.
//   stateByBands( )   the state of the first band the value is in, the bands
//                     ascending by UPTO, a value equal to UPTO inside the
//                     band; above the last band `above` (Error).
//
// A band is a row of z2ui5_cl_cci_band=>ty_t_band as abap2UI5 sends it:
// { UPTO, STATE }. tools/bands-fill-level.test.mjs holds the cases of the
// ABAP Unit tests of z2ui5_cl_cci_band.
sap.ui.define([], () => {
  "use strict";

  const STATE = {
    none: "",
    success: "Success",
    warning: "Warning",
    error: "Error",
    information: "Information",
  };

  // a threshold travels as text so that 0 survives: empty is "none"
  const limitOf = (value) => {
    if (value === undefined || value === null || String(value).trim() === "") return undefined;
    const n = Number(value);
    return Number.isFinite(n) ? n : undefined;
  };

  const num = (value, fallback = 0) => {
    const parsed = typeof value === "number" ? value : Number.parseFloat(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  };

  /** z2ui5_cl_cci_band=>state( ). */
  function state(value, warning, error, lowIsBad = false) {
    if (lowIsBad) {
      if (value < error) return STATE.error;
      if (value < warning) return STATE.warning;
      return STATE.success;
    }
    if (value > error) return STATE.error;
    if (value > warning) return STATE.warning;
    return STATE.success;
  }

  /** The bands as { upto, state }, ascending by upto; rows without UPTO are dropped. */
  function normalize(bands) {
    return (bands || [])
      .map((band) => ({
        upto: limitOf(band && (band.UPTO ?? band.upto)),
        state: String((band && (band.STATE ?? band.state)) || ""),
      }))
      .filter((band) => band.upto !== undefined)
      .sort((a, b) => a.upto - b.upto);
  }

  /** z2ui5_cl_cci_band=>state_by_bands( ). */
  function stateByBands(value, bands, above = STATE.error) {
    const found = normalize(bands).find((band) => value <= band.upto);
    return found ? found.state : above;
  }

  /**
   * The state of a value as a control's properties ask for it: an explicit
   * state wins; else the bands; else the two thresholds when both are set;
   * else `fallback`.
   *
   * @param {number} value
   * @param {{ state?: string, bands?: object[], above?: string,
   *   warning?: string, error?: string, lowIsBad?: boolean }} options
   * @param {string} [fallback]
   */
  function resolve(value, options = {}, fallback = STATE.none) {
    if (options.state) return String(options.state);
    if (normalize(options.bands).length) return stateByBands(value, options.bands, options.above || STATE.error);
    const warning = limitOf(options.warning);
    const error = limitOf(options.error);
    if (warning !== undefined && error !== undefined) return state(value, warning, error, Boolean(options.lowIsBad));
    return fallback;
  }

  return { STATE, limitOf, normalize, num, resolve, state, stateByBands };
});
