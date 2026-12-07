// z2ui5_cci.cc.MindMap - a mind map of topics, drawn and edited with Mind
// Elixir.
//
// The topics of a project kick-off, the causes of a quality problem, the
// parts of a product launch, a brainstorming: ABAP binds the topics as flat
// rows (a key, the key of the parent, the text, a value state, tags). The
// user adds a topic (Tab: a child, Enter: a sibling), renames it (F2 or a
// double click), moves it (drag, Alt + arrow keys), folds it, removes it
// (Delete) - and the rows come back as they are now, with `change` saying
// what happened. The arrow keys move between topics.
//
// A topic is text: what ABAP binds is never read as HTML, and nothing that
// would load a picture or open a link reaches Mind Elixir. The colours of
// the lines and the topics come from the UI5 theme.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/MindMapMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, MindMapMath, ThemeColor) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-mind-map-style";
    // Mind Elixir draws the button that folds a topic with an SVG in a
    // data: URL - replaced here by a sign in the theme's colours, so that a
    // page needs no img-src data:
    const CSS = `
.z2ui5CciMindMap{position:relative;box-sizing:border-box;overflow:hidden;border:1px solid var(--sapList_BorderColor,#e5e5e5);
border-radius:var(--sapElement_BorderCornerRadius,.25rem);font-family:var(--sapFontFamily,Arial,Helvetica,sans-serif)}
.z2ui5CciMindMap .map-container{font-family:var(--sapFontFamily,Arial,Helvetica,sans-serif)}
.z2ui5CciMindMap .map-container .me-parent .me-epd,.z2ui5CciMindMap .map-container .me-parent .me-epd.minus{background-image:none!important;
box-sizing:border-box;border-radius:50%;border:1px solid var(--sapButton_BorderColor,#0854a0);background-color:var(--sapButton_Background,#fff);
color:var(--sapButton_TextColor,#0854a0);font:bold 14px/16px var(--sapFontFamily,Arial,sans-serif);text-align:center}
.z2ui5CciMindMap .map-container .me-parent .me-epd::before{content:"+"}
.z2ui5CciMindMap .map-container .me-parent .me-epd.minus::before{content:"\\2212"}
.z2ui5CciMindMap .map-container .me-tpc:focus-visible,.z2ui5CciMindMap .map-container:focus-visible{outline:2px dotted var(--sapContent_FocusColor,#000);outline-offset:2px}
.z2ui5CciMindMapNote{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;padding:1rem;text-align:center;color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciMindMapError{color:var(--sapNegativeTextColor,#bb0000)}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    // the lines of the main branches: the ordered chart colours of the
    // theme, resolved - Mind Elixir writes them into SVG attributes
    const PALETTE = [
      ["--sapChart_OrderedColor_1", "#5899da"],
      ["--sapChart_OrderedColor_2", "#e8743b"],
      ["--sapChart_OrderedColor_3", "#19a979"],
      ["--sapChart_OrderedColor_4", "#ed4a7b"],
      ["--sapChart_OrderedColor_5", "#945ecf"],
      ["--sapChart_OrderedColor_6", "#13a4b4"],
      ["--sapChart_OrderedColor_7", "#525df4"],
      ["--sapChart_OrderedColor_8", "#bf399e"],
      ["--sapChart_OrderedColor_9", "#6c8893"],
      ["--sapChart_OrderedColor_10", "#ee6868"],
    ];

    // the rest as CSS variables of the theme: Mind Elixir sets them on its
    // container, where var( ) works
    const CSS_VARS = {
      "--root-color": "var(--sapButton_Emphasized_TextColor,#fff)",
      "--root-bgcolor": "var(--sapButton_Emphasized_Background,#0a6ed1)",
      "--root-border-color": "transparent",
      "--main-color": "var(--sapTextColor,#32363a)",
      "--main-bgcolor": "var(--sapTile_Background,#fff)",
      "--main-bgcolor-transparent": "var(--sapTile_Background,#fff)",
      "--color": "var(--sapTextColor,#32363a)",
      "--bgcolor": "var(--sapBackgroundColor,#f7f7f7)",
      "--selected": "var(--sapSelectedColor,#0854a0)",
      "--accent-color": "var(--sapHighlightColor,#0854a0)",
      "--panel-color": "var(--sapTextColor,#32363a)",
      "--panel-bgcolor": "var(--sapGroup_ContentBackground,#fff)",
      "--panel-border-color": "var(--sapGroup_ContentBorderColor,#d9d9d9)",
    };

    const DIRECTIONS = { Left: 0, Right: 1, Side: 2 };

    return Control.extend("z2ui5_cci.cc.MindMap", {
      metadata: {
        properties: {
          // [{ KEY, PARENT, TOPIC, STATE, TAGS, COLLAPSED }] - bind two-way:
          // the topics as they are now come back
          rows: { type: "object[]", defaultValue: [] },
          // false: only shown - folded and moved around, not changed
          editable: { type: "boolean", defaultValue: true },
          // Side (both sides of the root), Right or Left
          direction: { type: "string", defaultValue: "Side" },
          // the bar with zoom, centre and full screen at the bottom
          toolbar: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "30rem" },
          libUrl: { type: "string", defaultValue: LibUrls.mindElixir },
          cssUrl: { type: "string", defaultValue: LibUrls.mindElixirCss },
        },
        events: {
          // the map changed: rows holds it. kind: add, rename, move,
          // remove or fold; key: the topic
          change: {
            parameters: {
              kind: { type: "string" },
              key: { type: "string" },
            },
          },
          // a topic was selected - clicked or reached with the arrow keys
          select: { parameters: { key: { type: "string" } } },
        },
      },

      init() {
        this._mind = null;
        this._drawn = undefined;
        this._selected = "";
        this._pending = "";
      },

      _el(suffix) {
        return document.getElementById(`${this.getId()}-${suffix}`);
      },

      setRows(value) {
        this.setProperty("rows", value, true);
        if (this._mind && MindMapMath.signature(value) !== this._drawn) this._draw();
        return this;
      },

      _theme(host) {
        return {
          name: "UI5",
          type: "light",
          palette: PALETTE.map(([name, fallback]) => ThemeColor.resolve(`var(${name},${fallback})`, host)),
          cssVar: CSS_VARS,
        };
      },

      _draw() {
        const root = MindMapMath.tree(this.getRows()) || { id: "root", topic: "", children: [] };
        this._mind.refresh({ nodeData: root });
        this._drawn = MindMapMath.signature(this.getRows());
      },

      // what Mind Elixir holds now, into rows - without the event
      _take() {
        if (!this._mind) return;
        const rows = MindMapMath.rowsOf(this._mind.getData().nodeData, this.getRows());
        this.setProperty("rows", rows, true);
        this._drawn = MindMapMath.signature(rows);
      },

      _commit(kind, key) {
        this._take();
        this.fireChange({ kind, key });
      },

      // An added topic opens for its text at once. The roundtrip of an
      // event would take the focus from it, so `add` is raised when the
      // text is typed (or left as it is), with the topic as it is then.
      _onOperation(operation) {
        const kind = MindMapMath.kindOf(operation);
        if (kind === "add") {
          this._take();
          this._pending = MindMapMath.keyOf(operation);
          setTimeout(() => {
            const box = this._el("map") && this._el("map").querySelector("#input-box");
            if (box) box.addEventListener("blur", () => setTimeout(() => this._flush()), { once: true });
            else this._flush();
          });
          return;
        }
        if (kind === "rename" && this._pending) {
          this._take();
          this._flush();
          return;
        }
        if (kind) this._commit(kind, MindMapMath.keyOf(operation));
      },

      _flush() {
        if (!this._pending || Util.isDestroyed(this)) return;
        const key = this._pending;
        this._pending = "";
        this._commit("add", key);
      },

      _start(MindElixir) {
        const host = this._el("map");
        if (!host || Util.isDestroyed(this)) return;
        host.replaceChildren();
        const editable = this.getEditable();
        const mind = new MindElixir({
          el: host,
          direction: DIRECTIONS[this.getDirection()] ?? DIRECTIONS.Side,
          editable,
          keypress: editable,
          contextMenu: editable ? { focus: true, link: false } : false,
          toolBar: this.getToolbar(),
          allowUndo: editable,
          overflowHidden: false,
          alignment: "root",
          theme: this._theme(host),
        });
        const root = MindMapMath.tree(this.getRows()) || { id: "root", topic: "", children: [] };
        mind.init({ nodeData: root });
        // the whole map in view (never drawn larger than it is)
        if (typeof mind.scaleFit === "function") mind.scaleFit();
        this._mind = mind;
        this._drawn = MindMapMath.signature(this.getRows());
        mind.bus.addListener("operation", (operation) => this._onOperation(operation));
        mind.bus.addListener("selectNodes", (nodes) => {
          const key = String(nodes?.[0]?.id ?? "");
          // not the topic just added: it is being typed, a roundtrip would
          // take the focus from it
          if (!key || key === this._selected || key === this._pending) return;
          this._selected = key;
          this.fireSelect({ key });
        });
        mind.bus.addListener("unselectNodes", () => {
          this._selected = "";
        });
      },

      onBeforeRendering() {
        if (this._mind && typeof this._mind.destroy === "function") this._mind.destroy();
        this._mind = null;
        this._drawn = undefined;
      },

      onAfterRendering() {
        ensureStyle();
        const host = this._el("map");
        if (!host) return;
        Promise.all([
          Util.loadScript(this.getLibUrl(), () => typeof window.z2ui5CciMindElixir !== "undefined"),
          Util.loadStyle(this.getCssUrl()),
        ])
          .then(() => {
            if (Util.isDestroyed(this) || this._el("map") !== host) return;
            this._start(window.z2ui5CciMindElixir.default);
          })
          .catch((e) => {
            Util.logError("MindMap: library not available", e);
            const note = document.createElement("div");
            note.className = "z2ui5CciMindMapNote z2ui5CciMindMapError";
            note.setAttribute("role", "alert");
            note.textContent = "The mind map cannot be drawn: its library did not load.";
            host.replaceChildren(note);
          });
      },

      exit() {
        if (this._mind && typeof this._mind.destroy === "function") this._mind.destroy();
        this._mind = null;
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          rm.openStart("div", control);
          rm.class("z2ui5CciMindMap");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.openEnd();
          rm.openStart("div", `${control.getId()}-map`);
          rm.attr("role", "application");
          rm.attr("aria-roledescription", "mind map");
          rm.attr(
            "aria-label",
            control.getEditable()
              ? "Mind map: arrow keys move between topics, Tab adds a child, Enter a sibling, F2 renames, Delete removes"
              : "Mind map: arrow keys move between topics",
          );
          rm.style("width", "100%");
          rm.style("height", "100%");
          rm.openEnd();
          rm.openStart("div");
          rm.class("z2ui5CciMindMapNote");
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
