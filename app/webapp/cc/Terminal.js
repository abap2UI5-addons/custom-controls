// z2ui5_cci.cc.Terminal - a command line in the browser whose commands
// ABAP answers, drawn with xterm.js.
//
// A console for a support tool, a warehouse scanner dialogue, a shell over
// an RFC, a teaching aid: the user types a command and presses Enter; the
// control raises `command` and waits. ABAP answers in the same roundtrip:
// it sets `output` to the text to add and counts up `outputId` - the
// control writes the text under the command, then the prompt again -, and
// `outputState` colours it (an error red). The text may also carry the
// colours of a terminal (ANSI escape sequences); it is drawn, never run,
// and a link in it (OSC 8) is not opened.
//
// The line is edited in the browser: the arrow keys, Home, End, Backspace,
// Delete, the history with up and down, Ctrl+C to drop the line, Ctrl+L to
// clear the screen. The colours come from the UI5 theme.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/TerminalMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, TerminalMath, ThemeColor) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-terminal-style";
    const CSS = `
.z2ui5CciTerminal{box-sizing:border-box;position:relative;overflow:hidden;padding:.5rem;
background:var(--sapShell_Background,#eff4f9);border:1px solid var(--sapField_BorderColor,#89919a);border-radius:var(--sapElement_BorderCornerRadius,.25rem)}
.z2ui5CciTerminal:focus-within{outline:2px dotted var(--sapContent_FocusColor,#000);outline-offset:-2px}
.z2ui5CciTerminalBox{width:100%;height:100%}
.z2ui5CciTerminalNote{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;padding:1rem;color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciTerminalError{color:var(--sapNegativeTextColor,#bb0000)}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    // the colours xterm.js paints with, from the theme - resolved, as it
    // needs them
    function theme(host) {
      const c = (name, fallback) => ThemeColor.resolve(`var(${name},${fallback})`, host);
      return {
        background: c("--sapShell_Background", "#eff4f9"),
        foreground: c("--sapTextColor", "#32363a"),
        cursor: c("--sapSelectedColor", "#0854a0"),
        cursorAccent: c("--sapShell_Background", "#eff4f9"),
        selectionBackground: c("--sapList_SelectionBackgroundColor", "#e5f0fa"),
        selectionForeground: c("--sapTextColor", "#32363a"),
        red: c("--sapNegativeTextColor", "#bb0000"),
        green: c("--sapPositiveTextColor", "#107e3e"),
        yellow: c("--sapCriticalTextColor", "#e9730c"),
        blue: c("--sapInformativeTextColor", "#0a6ed1"),
        brightBlack: c("--sapContent_LabelColor", "#6a6d70"),
      };
    }

    return Control.extend("z2ui5_cci.cc.Terminal", {
      metadata: {
        properties: {
          // the text ABAP adds - written when outputId changes
          output: { type: "string", defaultValue: "" },
          // count it up whenever output is set, also to the same text
          outputId: { type: "int", defaultValue: 0 },
          // the colour of output: None, Success, Warning, Error, Information
          outputState: { type: "string", defaultValue: "None" },
          // what stands in front of the line the user types
          prompt: { type: "string", defaultValue: "> " },
          // false: only shows what ABAP writes, takes no command
          editable: { type: "boolean", defaultValue: true },
          // the size of the letters in pixels
          fontSize: { type: "int", defaultValue: 14 },
          // what a screen reader needs: the lines as text it can read
          screenReader: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "24rem" },
          libUrl: { type: "string", defaultValue: LibUrls.xterm },
          cssUrl: { type: "string", defaultValue: LibUrls.xtermCss },
        },
        events: {
          // Enter was pressed: the command, as typed
          command: { parameters: { command: { type: "string" } } },
        },
      },

      init() {
        this._term = null;
        this._fit = null;
        this._box = null;
        this._line = TerminalMath.line();
        // the outputId written last; -1: none yet
        this._written = -1;
        // a command was sent and its answer has not come
        this._waiting = false;
        this._focused = false;
      },

      _el(suffix) {
        return document.getElementById(`${this.getId()}-${suffix}`);
      },

      setOutput(value) {
        this.setProperty("output", value, true);
        this._schedule();
        return this;
      },

      setOutputId(value) {
        this.setProperty("outputId", value, true);
        this._schedule();
        return this;
      },

      setOutputState(value) {
        this.setProperty("outputState", value, true);
        return this;
      },

      setPrompt(value) {
        this.setProperty("prompt", value, true);
        return this;
      },

      setEditable(value) {
        this.setProperty("editable", value, true);
        if (this._term) this._term.options.disableStdin = !value;
        return this;
      },

      // output and outputId arrive one after the other: written once both are
      _schedule() {
        if (this._scheduled) return;
        this._scheduled = true;
        Promise.resolve().then(() => {
          this._scheduled = false;
          this._sync();
        });
      },

      // the answer of ABAP: the line given up, the text, the prompt again
      _sync() {
        const term = this._term;
        if (!term || this.getOutputId() === this._written) return;
        this._written = this.getOutputId();
        const text = TerminalMath.colour(TerminalMath.output(this.getOutput()), this.getOutputState());
        if (!this._waiting) term.write("\r\x1b[K");
        term.write(text);
        if (!TerminalMath.endsLine(text)) term.write("\r\n");
        this._waiting = false;
        this._prompt();
        if (this._focused) term.focus();
      },

      _prompt() {
        if (!this._term || !this.getEditable()) return;
        this._term.write(TerminalMath.draw(this.getPrompt(), this._line));
      },

      _onData(data) {
        if (!this.getEditable() || this._waiting) return;
        const result = TerminalMath.key(this.getPrompt(), this._line, data);
        this._line = result.state;
        if (result.clear) {
          this._term.clear();
          this._term.write("\x1b[2K\r");
          this._prompt();
          return;
        }
        if (result.write) this._term.write(result.write);
        if (result.cancel) this._prompt();
        if (result.command !== undefined) {
          this._waiting = true;
          this._focused = true;
          this.fireCommand({ command: result.command });
        }
      },

      _create(lib, host) {
        const box = document.createElement("div");
        box.className = "z2ui5CciTerminalBox";
        host.replaceChildren(box);
        const term = new lib.Terminal({
          fontSize: this.getFontSize(),
          // the monospace font of the theme (72 Mono in Horizon), resolved
          fontFamily: ThemeColor.resolve("var(--sapContent_MonospaceFontFamily,'Courier New', monospace)", host),
          cursorBlink: true,
          convertEol: false,
          scrollback: 5000,
          disableStdin: !this.getEditable(),
          screenReaderMode: this.getScreenReader(),
          // a link in the text (OSC 8) is not opened
          linkHandler: { activate: () => {}, allowNonHttpProtocols: false },
          theme: theme(host),
        });
        const fit = new lib.FitAddon();
        term.loadAddon(fit);
        term.open(box);
        term.onData((data) => this._onData(data));
        term.textarea?.addEventListener("focus", () => {
          this._focused = true;
        });
        term.textarea?.addEventListener("blur", () => {
          if (!this._waiting) this._focused = false;
        });
        this._term = term;
        this._fit = fit;
        this._box = box;
        this._resize = new ResizeObserver(() => this._refit());
        this._resize.observe(host);
        this._refit();
        // what ABAP had already set before the terminal was there
        if (this.getOutputId() !== this._written && this.getOutputId() > 0) this._sync();
        else {
          this._written = this.getOutputId();
          this._prompt();
        }
      },

      _refit() {
        if (!this._fit || !this._box || !this._box.isConnected) return;
        try {
          this._fit.fit();
        } catch (e) {
          // not laid out yet
        }
      },

      onBeforeRendering() {
        if (this._resize) this._resize.disconnect();
      },

      onAfterRendering() {
        ensureStyle();
        const host = this._el("host");
        if (!host) return;
        // drawn again: the terminal and all it shows move over
        if (this._term && this._box) {
          host.replaceChildren(this._box);
          this._resize = new ResizeObserver(() => this._refit());
          this._resize.observe(host);
          this._refit();
          return;
        }
        Promise.all([
          Util.loadScript(this.getLibUrl(), () => typeof window.z2ui5CciXterm !== "undefined"),
          Util.loadStyle(this.getCssUrl()),
        ])
          .then(() => {
            if (Util.isDestroyed(this) || this._el("host") !== host || this._term) return;
            this._create(window.z2ui5CciXterm, host);
          })
          .catch((e) => {
            Util.logError("Terminal: library not available", e);
            const note = document.createElement("div");
            note.className = "z2ui5CciTerminalNote z2ui5CciTerminalError";
            note.setAttribute("role", "alert");
            note.textContent = "The terminal cannot be shown: its library did not load.";
            host.replaceChildren(note);
          });
      },

      exit() {
        if (this._resize) this._resize.disconnect();
        if (this._term) this._term.dispose();
        this._term = null;
        this._fit = null;
        this._box = null;
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          rm.openStart("div", control);
          rm.class("z2ui5CciTerminal");
          rm.attr("role", "group");
          rm.attr("aria-label", control.getEditable() ? "Terminal: type a command and press Enter" : "Terminal");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.openEnd();
          rm.openStart("div", `${control.getId()}-host`);
          rm.style("width", "100%");
          rm.style("height", "100%");
          rm.openEnd();
          rm.openStart("div");
          rm.class("z2ui5CciTerminalNote");
          rm.openEnd();
          rm.text("Loading ...");
          rm.close("div");
          rm.close("div");
          rm.close("div");
        },
      },
    });
  },
);
