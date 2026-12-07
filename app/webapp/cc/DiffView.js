// z2ui5_cci.cc.DiffView - what changed between two texts, side by side or
// inline, with diff2html.
//
// Two versions of a contract clause, of a long text, of a configuration, of
// the source of a report: bind both texts, and the lines that went are red,
// the lines that came are green, and inside a changed line the words that
// changed are marked. Or bind a unified diff that was made elsewhere (git,
// an ABAP diff, a transport comparison) and it is drawn as it is - several
// files too.
//
// diff2html draws a diff, it does not make one. The diff of two texts is
// made in the browser by jsdiff (the package diff), which diff2html carries
// anyway for the changes inside a line - both are in lib/diff2html.js, one
// bundle. In the browser because the texts travel there to be shown in any
// case, and because jsdiff is a tested implementation of Myers' algorithm
// that ABAP would have to write again (ABAP Cloud releases no diff class).
//
// The texts are the app's data. diff2html escapes them into its HTML, and
// the HTML is cleaned by DOMPurify before it reaches the page all the same.
// The colours are the UI5 theme's (diff2html's own variables point at it),
// so a dark theme gets a dark diff. In side-by-side layout both halves
// scroll sideways together. `added` and `deleted` are written back: the
// lines the diff adds and deletes.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/DiffViewMath"],
  (Control, Util, LibUrls, DiffViewMath) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-diff-view-style";
    const CSS = `
.z2ui5CciDiffView{box-sizing:border-box;overflow:auto;font-family:var(--sapFontFamily,Arial,Helvetica,sans-serif);
color:var(--sapTextColor,#32363a);
--d2h-bg-color:var(--sapList_Background,#fff);
--d2h-border-color:var(--sapList_BorderColor,#ddd);
--d2h-dim-color:var(--sapContent_LabelColor,#6a6d70);
--d2h-line-border-color:var(--sapList_BorderColor,#eee);
--d2h-file-header-bg-color:var(--sapList_HeaderBackground,#f7f7f7);
--d2h-file-header-border-color:var(--sapList_BorderColor,#d8d8d8);
--d2h-empty-placeholder-bg-color:var(--sapNeutralBackground,#f1f1f1);
--d2h-empty-placeholder-border-color:var(--sapList_BorderColor,#e1e1e1);
--d2h-selected-color:var(--sapList_SelectionBackgroundColor,#c8e1ff);
--d2h-ins-bg-color:var(--sapSuccessBackground,#f1fdf6);
--d2h-ins-border-color:var(--sapSuccessBorderColor,#107e3e);
--d2h-ins-highlight-bg-color:color-mix(in srgb,var(--sapPositiveColor,#107e3e) 30%,transparent);
--d2h-ins-label-color:var(--sapPositiveTextColor,#107e3e);
--d2h-del-bg-color:var(--sapErrorBackground,#ffebeb);
--d2h-del-border-color:var(--sapErrorBorderColor,#bb0000);
--d2h-del-highlight-bg-color:color-mix(in srgb,var(--sapNegativeColor,#bb0000) 30%,transparent);
--d2h-del-label-color:var(--sapNegativeTextColor,#bb0000);
--d2h-change-ins-color:var(--sapSuccessBackground,#f1fdf6);
--d2h-change-del-color:var(--sapWarningBackground,#fef7f1);
--d2h-change-label-color:var(--sapCriticalTextColor,#e9730c);
--d2h-info-bg-color:var(--sapInformationBackground,#f5faff);
--d2h-info-border-color:var(--sapInformationBorderColor,#0a6ed1);
--d2h-moved-label-color:var(--sapInformativeColor,#0a6ed1)}
.z2ui5CciDiffView .d2h-wrapper{text-align:start}
.z2ui5CciDiffView .d2h-file-collapse{display:none}
.z2ui5CciDiffView .d2h-file-header{font-family:inherit}
.z2ui5CciDiffView .d2h-code-line,.z2ui5CciDiffView .d2h-code-side-line,.z2ui5CciDiffView .d2h-code-linenumber,
.z2ui5CciDiffView .d2h-code-side-linenumber{font-family:var(--sapContent_MonospaceFontFamily,monospace)}
.z2ui5CciDiffViewTexts .d2h-tag{display:none}
.z2ui5CciDiffViewNote{padding:.75rem;color:var(--sapContent_LabelColor,#6a6d70);font-size:var(--sapFontSize,.875rem)}
.z2ui5CciDiffViewError{color:var(--sapNegativeTextColor,#bb0000)}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    return Control.extend("z2ui5_cci.cc.DiffView", {
      metadata: {
        properties: {
          // the text before and the text after - compared line by line
          oldValue: { type: "string", defaultValue: "" },
          newValue: { type: "string", defaultValue: "" },
          // their names in the header, e.g. a version or a date
          oldName: { type: "string", defaultValue: "" },
          newName: { type: "string", defaultValue: "" },
          // a unified diff made elsewhere; when set, the two texts are not used
          diff: { type: "string", defaultValue: "" },
          // SideBySide or Inline
          layout: { type: "string", defaultValue: "SideBySide" },
          // the unchanged lines shown around a change; -1: the whole text
          context: { type: "int", defaultValue: 3 },
          // inside a changed line, mark whole words (true) or characters
          wordLevel: { type: "boolean", defaultValue: true },
          // written back: the lines the diff adds and deletes
          added: { type: "int", defaultValue: 0 },
          deleted: { type: "int", defaultValue: 0 },
          width: { type: "string", defaultValue: "100%" },
          // empty: as high as the diff; else it scrolls
          height: { type: "string", defaultValue: "" },
          libUrl: { type: "string", defaultValue: LibUrls.diff2html },
          cssUrl: { type: "string", defaultValue: LibUrls.diff2htmlCss },
          purifyUrl: { type: "string", defaultValue: LibUrls.domPurify },
        },
      },

      _host() {
        return document.getElementById(`${this.getId()}-host`);
      },

      _note(host, text, error) {
        const note = document.createElement("div");
        note.className = error ? "z2ui5CciDiffViewNote z2ui5CciDiffViewError" : "z2ui5CciDiffViewNote";
        if (error) note.setAttribute("role", "alert");
        note.textContent = text;
        host.replaceChildren(note);
      },

      _write(name, value) {
        if (this.getProperty(name) !== value) this.setProperty(name, value, true);
      },

      _draw() {
        const host = this._host();
        if (!host) return;
        const lib = window.z2ui5CciDiff2Html;
        let made;
        try {
          made = DiffViewMath.unified(
            {
              diff: this.getDiff(),
              oldValue: this.getOldValue(),
              newValue: this.getNewValue(),
              oldName: this.getOldName(),
              newName: this.getNewName(),
              context: this.getContext(),
            },
            lib.createTwoFilesPatch,
          );
        } catch (e) {
          made = { diff: "", error: String((e && e.message) || e) };
        }
        if (made.error) {
          this._note(host, made.error, true);
          return;
        }
        let files = [];
        try {
          files = made.diff ? lib.parse(made.diff) : [];
        } catch (e) {
          this._note(host, `The diff cannot be read: ${(e && e.message) || e}`, true);
          return;
        }
        const counted = DiffViewMath.stats(files);
        this._write("added", counted.added);
        this._write("deleted", counted.deleted);
        if (!files.length) {
          this._note(host, "No differences.", false);
          return;
        }
        const html = lib.html(files, DiffViewMath.options({ layout: this.getLayout(), wordLevel: this.getWordLevel() }));
        host.innerHTML = Util.purify(html);
        // two texts under two names are not a renamed file
        host.classList.toggle("z2ui5CciDiffViewTexts", !String(this.getDiff() || "").trim());
        this._syncScroll(host);
      },

      // side by side: the two halves of a file scroll sideways together
      _syncScroll(host) {
        host.querySelectorAll(".d2h-files-diff").forEach((pair) => {
          const sides = pair.querySelectorAll(".d2h-file-side-diff");
          if (sides.length !== 2) return;
          let busy = false;
          const follow = (from, to) => () => {
            if (busy) return;
            busy = true;
            to.scrollLeft = from.scrollLeft;
            requestAnimationFrame(() => {
              busy = false;
            });
          };
          sides[0].addEventListener("scroll", follow(sides[0], sides[1]), { passive: true });
          sides[1].addEventListener("scroll", follow(sides[1], sides[0]), { passive: true });
        });
      },

      _redraw() {
        if (this._ready) this._draw();
      },

      // a new text from the server is drawn without a rendering of the control
      setOldValue(value) {
        this.setProperty("oldValue", value, true);
        this._redraw();
        return this;
      },

      setNewValue(value) {
        this.setProperty("newValue", value, true);
        this._redraw();
        return this;
      },

      setDiff(value) {
        this.setProperty("diff", value, true);
        this._redraw();
        return this;
      },

      onAfterRendering() {
        ensureStyle();
        Promise.all([
          Util.loadStyle(this.getCssUrl()),
          Util.loadScript(this.getLibUrl(), () => typeof window.z2ui5CciDiff2Html !== "undefined"),
          Util.loadScript(this.getPurifyUrl(), () => typeof window.DOMPurify !== "undefined"),
        ])
          .then(() => {
            if (Util.isDestroyed(this)) return;
            this._ready = true;
            this._draw();
          })
          .catch((e) => {
            Util.logError("DiffView: library not available", e);
            const host = this._host();
            if (host) this._note(host, "The diff cannot be shown: its library did not load.", true);
          });
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          rm.openStart("div", control);
          rm.class("z2ui5CciDiffView");
          rm.style("width", Util.toCssSize(control.getWidth()));
          if (control.getHeight()) rm.style("height", Util.toCssSize(control.getHeight()));
          rm.openEnd();
          rm.openStart("div", `${control.getId()}-host`);
          rm.openEnd();
          rm.close("div");
          rm.close("div");
        },
      },
    });
  },
);
