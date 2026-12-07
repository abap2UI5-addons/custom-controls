// z2ui5_cci.cc.FormulaMath - what the Formula control decides before KaTeX
// sees the TeX: the options it renders with, the macros of the bound table,
// and the message of an error.
//
// Pure: no DOM, no KaTeX. tools/formula.test.mjs checks it in Node.
sap.ui.define([], () => {
  "use strict";

  // A macro name: a backslash and letters, or a backslash and one other
  // character - what TeX itself accepts as a control sequence.
  const MACRO_NAME = /^\\(?:[A-Za-z]+|[^A-Za-z\s])$/;

  // The longest TeX a formula takes, and how many macro expansions it may
  // make: a bound string that is far too long or a macro that calls itself
  // stops with an error instead of keeping the browser busy.
  const MAX_LENGTH = 20000;
  const MAX_EXPAND = 1000;

  /**
   * The macro table of the control - [{ NAME, DEFINITION }] or the camelCase
   * keys - as the object KaTeX takes. A name without its backslash gets one;
   * a name that is not a control sequence is left out, the first row of a
   * name wins.
   */
  function macros(rows) {
    const out = {};
    (Array.isArray(rows) ? rows : []).forEach((row) => {
      if (!row || typeof row !== "object") return;
      let name = String(row.NAME ?? row.name ?? "").trim();
      if (!name) return;
      if (!name.startsWith("\\")) name = `\\${name}`;
      if (!MACRO_NAME.test(name) || Object.prototype.hasOwnProperty.call(out, name)) return;
      out[name] = String(row.DEFINITION ?? row.definition ?? "");
    });
    return out;
  }

  /**
   * The options of katex.render. `trust` is always false: \href, \url,
   * \includegraphics and the \html... commands are errors, whatever the TeX
   * says. Errors are thrown, so that the control can show them as text and
   * raise an event; `strict` "ignore" lets TeX written for LaTeX through
   * (a \\ in inline mode, unicode text) instead of failing on it.
   */
  function options({ display = true, leqno = false, fleqn = false, macros: table = [], errorColor = "" } = {}) {
    return {
      displayMode: Boolean(display),
      leqno: Boolean(leqno),
      fleqn: Boolean(fleqn),
      throwOnError: true,
      errorColor: errorColor || "#bb0000",
      macros: macros(table),
      trust: false,
      strict: "ignore",
      maxExpand: MAX_EXPAND,
      maxSize: 50,
      output: "htmlAndMathml",
    };
  }

  /** The TeX to render: text, at most MAX_LENGTH characters, or an error. */
  function source(value) {
    const tex = value === undefined || value === null ? "" : String(value);
    if (tex.length > MAX_LENGTH) {
      return { tex: "", error: `The formula has ${tex.length} characters - at most ${MAX_LENGTH} are drawn.` };
    }
    return { tex, error: "" };
  }

  /**
   * What an error of KaTeX says, without its prefix, and where in the TeX it
   * is (-1 when it does not say).
   */
  function error(e) {
    const text = String((e && e.message) || e || "error").replace(/^KaTeX parse error:\s*/, "");
    const position = e && Number.isInteger(e.position) ? e.position : -1;
    return { message: text, position };
  }

  return { MAX_EXPAND, MAX_LENGTH, error, macros, options, source };
});
