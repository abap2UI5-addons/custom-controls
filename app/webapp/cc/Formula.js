// z2ui5_cci.cc.Formula - a formula written in TeX, drawn with KaTeX.
//
// The economic order quantity of a material, the formula behind a price
// rule, a tolerance in a quality inspection, an exercise in a training app:
// bind the TeX to an ABAP string and the formula is drawn - in a line of its
// own (display) or inside a text (inline), at the size of the text around it
// or larger, in the text colour of the UI5 theme.
//
// KaTeX (lib/katex.js) builds the formula as DOM nodes, never as a string of
// HTML; its stylesheet (lib/katex.css) carries the fonts as data URIs. The
// TeX is the app's data, so two things keep it from reaching further than a
// formula: KaTeX's trust stays off - \href, \url, \includegraphics and the
// \html... commands are errors - and what KaTeX built is cleaned by DOMPurify
// in place (no HTML is parsed, so the styles KaTeX set on its nodes stay and
// need no 'unsafe-inline'). A macro, a recursion or a TeX that is too long
// stops with an error.
//
// A TeX that KaTeX cannot read is shown as text with KaTeX's message in the
// colour of an error, and `texError` tells the app once per wrong TeX.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/FormulaMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, FormulaMath, ThemeColor) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-formula-style";
    const CSS = `
.z2ui5CciFormula{color:var(--sapTextColor,#32363a);max-width:100%}
.z2ui5CciFormula.z2ui5CciFormulaBlock{display:block;overflow-x:auto;overflow-y:hidden}
.z2ui5CciFormula.z2ui5CciFormulaInline{display:inline-block;vertical-align:baseline}
.z2ui5CciFormula .katex-display{margin:.25em 0}
.z2ui5CciFormulaError{font-family:var(--sapFontFamily,Arial,Helvetica,sans-serif);font-size:var(--sapFontSmallSize,.75rem);
color:var(--sapNegativeTextColor,#bb0000)}
.z2ui5CciFormulaSource{font-family:var(--sapContent_MonospaceFontFamily,monospace);white-space:pre-wrap;overflow-wrap:anywhere;
color:var(--sapTextColor,#32363a)}
`;

    // DOMPurify over KaTeX's nodes, in place: no HTML is parsed, so the
    // styles KaTeX set through the DOM stay. <semantics> and <annotation>
    // carry the TeX inside the MathML; without them DOMPurify keeps the TeX
    // as loose text that a screen reader reads out after the formula.
    const PURIFY = Object.freeze({
      ...Util.PURIFY,
      ADD_TAGS: ["semantics", "annotation"],
      ADD_ATTR: ["encoding"],
      IN_PLACE: true,
    });

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    return Control.extend("z2ui5_cci.cc.Formula", {
      metadata: {
        properties: {
          // the formula in TeX, e.g. Q^* = \sqrt{\frac{2DS}{H}}
          value: { type: "string", defaultValue: "" },
          // a block of its own, centred (true), or inside a line of text
          display: { type: "boolean", defaultValue: true },
          // a display formula at the start of the line instead of centred
          alignLeft: { type: "boolean", defaultValue: false },
          // the number of a \tag on the left instead of the right
          leqno: { type: "boolean", defaultValue: false },
          // the font size, e.g. 1.5rem; empty: KaTeX's, a fifth larger than
          // the text around it
          size: { type: "string", defaultValue: "" },
          // [{ NAME, DEFINITION }]: \NAME stands for DEFINITION, #1 for its
          // first argument - e.g. NAME `\EUR` DEFINITION `\text{EUR}`
          macros: { type: "object", defaultValue: [] },
          width: { type: "string", defaultValue: "" },
          libUrl: { type: "string", defaultValue: LibUrls.katex },
          cssUrl: { type: "string", defaultValue: LibUrls.katexCss },
          purifyUrl: { type: "string", defaultValue: LibUrls.domPurify },
        },
        events: {
          // the TeX could not be read: KaTeX's message and the position in
          // the TeX (from 0, -1 when it is not known). Once per wrong TeX.
          texError: { parameters: { message: { type: "string" }, position: { type: "int" } } },
        },
      },

      _host() {
        return document.getElementById(`${this.getId()}-host`);
      },

      // KaTeX into a node of its own, DOMPurify over it in place, then into
      // the host. Returns the error, or null.
      _draw() {
        const host = this._host();
        if (!host) return null;
        const { tex, error: tooLong } = FormulaMath.source(this.getValue());
        let failure = tooLong ? { message: tooLong, position: -1 } : null;
        const built = document.createElement("div");
        if (!failure && tex.trim()) {
          try {
            window.katex.render(
              tex,
              built,
              FormulaMath.options({
                display: this.getDisplay(),
                leqno: this.getLeqno(),
                fleqn: this.getAlignLeft(),
                macros: this.getMacros(),
                // an untrusted or unknown command is drawn in it
                errorColor: ThemeColor.resolve(ThemeColor.state("error"), host),
              }),
            );
            window.DOMPurify.sanitize(built, PURIFY);
          } catch (e) {
            failure = FormulaMath.error(e);
          }
        }
        if (failure) {
          built.textContent = "";
          const message = document.createElement("div");
          message.className = "z2ui5CciFormulaError";
          message.setAttribute("role", "alert");
          message.textContent = failure.message;
          const code = document.createElement("div");
          code.className = "z2ui5CciFormulaSource";
          code.textContent = tex;
          built.append(message, code);
        }
        host.replaceChildren(...built.childNodes);
        return failure;
      },

      _render() {
        const failure = this._draw();
        const key = failure ? `${this.getValue()}\u0000${failure.message}` : "";
        // on the next task: a value that arrives from the model is set in the
        // middle of the model's update, and an event raised there reaches an
        // app's handler before the update is through
        if (failure && key !== this._reported) {
          setTimeout(() => {
            if (!Util.isDestroyed(this)) this.fireTexError(failure);
          });
        }
        this._reported = key;
      },

      setValue(value) {
        this.setProperty("value", value, true);
        if (this._ready) this._render();
        return this;
      },

      onAfterRendering() {
        ensureStyle();
        const host = this._host();
        if (host && !host.firstChild && this.getValue()) host.textContent = this.getValue();
        Promise.all([
          Util.loadStyle(this.getCssUrl()),
          Util.loadScript(this.getLibUrl(), () => typeof window.katex !== "undefined"),
          Util.loadScript(this.getPurifyUrl(), () => typeof window.DOMPurify !== "undefined"),
        ])
          .then(() => {
            if (Util.isDestroyed(this)) return;
            this._ready = true;
            this._render();
          })
          .catch((e) => Util.logError("Formula: library not available", e));
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          const block = control.getDisplay();
          rm.openStart(block ? "div" : "span", control);
          rm.class("z2ui5CciFormula");
          rm.class(block ? "z2ui5CciFormulaBlock" : "z2ui5CciFormulaInline");
          if (control.getWidth()) rm.style("width", Util.toCssSize(control.getWidth()));
          if (control.getSize()) rm.style("font-size", Util.toCssSize(control.getSize()));
          rm.openEnd();
          rm.openStart(block ? "div" : "span", `${control.getId()}-host`);
          rm.openEnd();
          rm.close(block ? "div" : "span");
          rm.close(block ? "div" : "span");
        },
      },
    });
  },
);
