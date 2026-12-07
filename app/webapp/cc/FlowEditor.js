// z2ui5_cci.cc.FlowEditor - steps and the links between them, drawn and
// edited with Drawflow.
//
// An approval workflow, the steps of a production routing, an onboarding
// process, a data-flow of interfaces: ABAP binds the steps (a title, a line
// of text, a value state, where they stand) and the links from an output of
// one step to an input of another. The user moves the steps, draws a link
// from an output to an input, removes a link (click it, then Delete) or a
// step - and the two tables come back as they are now, with `change` saying
// what happened. ABAP adds steps by adding rows.
//
// With the keyboard: Tab reaches the steps, the arrow keys move the one with
// the focus (Shift: further), Enter on one step and Enter on another links
// them (output 1 to input 1), Delete removes it.
//
// The steps are drawn from the rows as text: what ABAP binds is escaped,
// and the HTML of a step is cleaned by DOMPurify before Drawflow puts it on
// the page. The colours come from the UI5 theme.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/FlowEditorMath"],
  (Control, Util, LibUrls, FlowEditorMath) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-flow-editor-style";
    const CSS = `
.z2ui5CciFlowEditor{position:relative;box-sizing:border-box;overflow:hidden;font-family:var(--sapFontFamily,Arial,Helvetica,sans-serif);
font-size:var(--sapFontSize,.875rem);color:var(--sapTextColor,#32363a);background-color:var(--sapShell_Background,#eff4f9);
background-image:radial-gradient(var(--sapContent_ForegroundBorderColor,#89919a) 1px,transparent 1px);background-size:20px 20px;
border:1px solid var(--sapList_BorderColor,#e5e5e5);border-radius:var(--sapElement_BorderCornerRadius,.25rem)}
.z2ui5CciFlowEditor:focus-visible{outline:2px dotted var(--sapContent_FocusColor,#000);outline-offset:-2px}
.z2ui5CciFlowEditor .drawflow .drawflow-node.z2ui5CciFlowStep{display:flex;width:12rem;min-height:3rem;padding:.5rem .75rem;box-sizing:border-box;
background:var(--sapTile_Background,#fff);color:var(--sapTile_TitleTextColor,#32363a);border:1px solid var(--sapTile_BorderColor,#d9d9d9);
border-left:4px solid var(--sapNeutralColor,#6a6d70);border-radius:var(--sapElement_BorderCornerRadius,.5rem);
box-shadow:var(--sapContent_Shadow0,0 0 .125rem 0 rgba(0,0,0,.15),0 .125rem .25rem 0 rgba(0,0,0,.15))}
.z2ui5CciFlowEditor .drawflow .drawflow-node.z2ui5CciFlowStep:focus-visible{outline:2px dotted var(--sapContent_FocusColor,#000);outline-offset:2px}
.z2ui5CciFlowEditor .drawflow .drawflow-node.z2ui5CciFlowStep.selected{background:var(--sapList_SelectionBackgroundColor,#e5f0fa);
border-color:var(--sapList_SelectionBorderColor,#0854a0)}
.z2ui5CciFlowEditor .drawflow .drawflow-node.z2ui5CciFlowLinking{outline:2px dashed var(--sapSelectedColor,#0854a0);outline-offset:3px}
.z2ui5CciFlowEditor .drawflow .drawflow-node.z2ui5CciFlowStep.z2ui5CciFlowState-success{border-left-color:var(--sapPositiveColor,#107e3e)}
.z2ui5CciFlowEditor .drawflow .drawflow-node.z2ui5CciFlowStep.z2ui5CciFlowState-warning{border-left-color:var(--sapCriticalColor,#e9730c)}
.z2ui5CciFlowEditor .drawflow .drawflow-node.z2ui5CciFlowStep.z2ui5CciFlowState-error{border-left-color:var(--sapNegativeColor,#bb0000)}
.z2ui5CciFlowEditor .drawflow .drawflow-node.z2ui5CciFlowStep.z2ui5CciFlowState-information{border-left-color:var(--sapInformativeColor,#0a6ed1)}
.z2ui5CciFlowTitle{font-weight:bold;overflow-wrap:anywhere}
.z2ui5CciFlowText{margin-top:.125rem;font-size:var(--sapFontSmallSize,.75rem);color:var(--sapContent_LabelColor,#6a6d70);overflow-wrap:anywhere}
.z2ui5CciFlowEditor .drawflow .drawflow-node .input,.z2ui5CciFlowEditor .drawflow .drawflow-node .output{width:14px;height:14px;
background:var(--sapField_Background,#fff);border:2px solid var(--sapSelectedColor,#0854a0)}
.z2ui5CciFlowEditor .drawflow .drawflow-node .input{left:-21px}
.z2ui5CciFlowEditor .drawflow .drawflow-node .output{right:-9px}
.z2ui5CciFlowEditor .drawflow .drawflow-node .output:hover,.z2ui5CciFlowEditor .drawflow .drawflow-node .input:hover{background:var(--sapSelectedColor,#0854a0)}
.z2ui5CciFlowEditor .drawflow .connection .main-path{stroke:var(--sapChart_OrderedColor_1,#5899da);stroke-width:3px}
.z2ui5CciFlowEditor .drawflow .connection .main-path:hover{stroke:var(--sapSelectedColor,#0854a0)}
.z2ui5CciFlowEditor .drawflow .connection .main-path.selected{stroke:var(--sapNegativeColor,#bb0000)}
.z2ui5CciFlowEditor .drawflow-delete{background:var(--sapButton_Reject_Background,#bb0000);color:var(--sapButton_Emphasized_TextColor,#fff);
border-color:var(--sapField_Background,#fff)}
.z2ui5CciFlowEditor.z2ui5CciFlowFixed .drawflow .drawflow-node:hover{cursor:default}
.z2ui5CciFlowNote{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;padding:1rem;text-align:center;color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciFlowError{color:var(--sapNegativeTextColor,#bb0000)}
.z2ui5CciFlowLive{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0);white-space:nowrap}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    const esc = (value) =>
      String(value ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);

    // the HTML of a step: its title and text, escaped - and cleaned again
    // by DOMPurify before Drawflow writes it with innerHTML
    const stepHtml = (step) =>
      Util.purify(`<div class="z2ui5CciFlowTitle">${esc(step.title)}</div>${step.text ? `<div class="z2ui5CciFlowText">${esc(step.text)}</div>` : ""}`);

    const STEP = 20;

    return Control.extend("z2ui5_cci.cc.FlowEditor", {
      metadata: {
        properties: {
          // [{ KEY, TITLE, TEXT, STATE, X, Y, INPUTS, OUTPUTS }] - bind
          // two-way: moved and removed steps come back
          nodes: { type: "object[]", defaultValue: [] },
          // [{ FROM, OUTPUT, TO, INPUT }] - bind two-way: the links as they
          // are drawn now come back
          links: { type: "object[]", defaultValue: [] },
          // false: the flow is only shown - it can be moved as a whole
          editable: { type: "boolean", defaultValue: true },
          // the zoom it starts with, 0.5 to 1.6
          zoom: { type: "float", defaultValue: 1 },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "28rem" },
          libUrl: { type: "string", defaultValue: LibUrls.drawflow },
          cssUrl: { type: "string", defaultValue: LibUrls.drawflowCss },
          purifyUrl: { type: "string", defaultValue: LibUrls.domPurify },
        },
        events: {
          // the flow changed: nodes and links hold it. kind: move, link,
          // unlink or remove; key: the step moved or removed, or the step a
          // link starts at
          change: {
            parameters: {
              kind: { type: "string" },
              key: { type: "string" },
            },
          },
          // a step was clicked, or Space pressed on it
          stepPress: { parameters: { key: { type: "string" } } },
        },
      },

      init() {
        this._editor = null;
        this._ids = {};
        this._drawn = undefined;
        this._linkFrom = "";
        this._quiet = false;
      },

      _el(suffix) {
        return document.getElementById(`${this.getId()}-${suffix}`);
      },

      _announce(text) {
        const live = this._el("live");
        if (live) live.textContent = text;
      },

      setNodes(value) {
        this.setProperty("nodes", value, true);
        this._refresh();
        return this;
      },

      setLinks(value) {
        this.setProperty("links", value, true);
        this._refresh();
        return this;
      },

      setEditable(value) {
        this.setProperty("editable", value, true);
        if (this._editor) this._editor.editor_mode = value ? "edit" : "view";
        const root = this.getDomRef();
        if (root) root.classList.toggle("z2ui5CciFlowFixed", !value);
        return this;
      },

      // rows from the server: drawn again when they differ from the drawing
      _refresh() {
        if (!this._editor) return;
        if (this._signature() === this._drawn) return;
        this._import();
      },

      _signature() {
        return FlowEditorMath.signature(this.getNodes(), this.getLinks());
      },

      _import() {
        const editor = this._editor;
        const steps = FlowEditorMath.nodes(this.getNodes());
        const edges = FlowEditorMath.links(this.getLinks(), steps);
        const { doc, ids } = FlowEditorMath.flowDocument(steps, edges, stepHtml);
        this._ids = ids;
        this._quiet = true;
        try {
          editor.import(doc);
        } finally {
          this._quiet = false;
        }
        this._drawn = this._signature();
        this._decorate();
      },

      // the steps reachable with Tab, named for a screen reader
      _decorate() {
        const root = this._el("flow");
        if (!root) return;
        root.querySelectorAll(".drawflow-node").forEach((node) => {
          const key = this._ids[node.id.replace("node-", "")];
          if (!key) return;
          node.setAttribute("tabindex", "0");
          node.setAttribute("role", "button");
          node.setAttribute("data-key", key);
          node.setAttribute("aria-roledescription", "step");
          const title = node.querySelector(".z2ui5CciFlowTitle");
          const text = node.querySelector(".z2ui5CciFlowText");
          node.setAttribute("aria-label", [title && title.textContent, text && text.textContent].filter(Boolean).join(", "));
        });
      },

      // what Drawflow holds now, into the two properties, and the event.
      // The position comes from the step as it is drawn: Drawflow 0.0.60
      // stores a drag twice over in its data (it reads offsetLeft after it
      // set the new left), the element is where the user put it.
      _commit(kind, key) {
        if (this._quiet || !this._editor) return;
        const data = this._editor.drawflow.drawflow[FlowEditorMath.MODULE].data;
        this._el("flow").querySelectorAll(".drawflow-node").forEach((el) => {
          const node = data[el.id.replace("node-", "")];
          const x = parseFloat(el.style.left);
          const y = parseFloat(el.style.top);
          if (node && Number.isFinite(x) && Number.isFinite(y)) {
            node.pos_x = x;
            node.pos_y = y;
          }
        });
        const rows = FlowEditorMath.rowsOf(this._editor.export(), this._ids, this.getNodes());
        this.setProperty("nodes", rows.nodes, true);
        this.setProperty("links", rows.links, true);
        this._drawn = this._signature();
        this.fireChange({ kind, key: key || "" });
      },

      _keyOf(id) {
        return this._ids[String(id).replace("node-", "")] || "";
      },

      _nodeOf(key) {
        const id = Object.keys(this._ids).find((candidate) => this._ids[candidate] === key);
        return id ? { id, el: this._el("flow").querySelector(`#node-${id}`) } : null;
      },

      _move(key, dx, dy) {
        const editor = this._editor;
        const node = this._nodeOf(key);
        if (!node || !node.el) return;
        const data = editor.drawflow.drawflow[FlowEditorMath.MODULE].data[node.id];
        data.pos_x += dx;
        data.pos_y += dy;
        node.el.style.left = `${data.pos_x}px`;
        node.el.style.top = `${data.pos_y}px`;
        editor.updateConnectionNodes(`node-${node.id}`);
        this._commit("move", key);
      },

      _link(from, to) {
        const a = this._nodeOf(from);
        const b = this._nodeOf(to);
        if (!a || !b || from === to) return false;
        const data = this._editor.drawflow.drawflow[FlowEditorMath.MODULE].data;
        if (!data[a.id].outputs.output_1 || !data[b.id].inputs.input_1) return false;
        this._editor.addConnection(a.id, b.id, "output_1", "input_1");
        return true;
      },

      _onKey(event) {
        const node = event.target.closest ? event.target.closest(".drawflow-node[data-key]") : null;
        if (!node) return;
        const key = node.getAttribute("data-key");
        if (event.key === " ") {
          event.preventDefault();
          this.fireStepPress({ key });
          return;
        }
        if (!this.getEditable()) return;
        const step = event.shiftKey ? STEP * 5 : STEP;
        const moves = { ArrowLeft: [-step, 0], ArrowRight: [step, 0], ArrowUp: [0, -step], ArrowDown: [0, step] };
        if (moves[event.key]) {
          event.preventDefault();
          event.stopPropagation();
          this._move(key, ...moves[event.key]);
          return;
        }
        if (event.key === "Enter") {
          event.preventDefault();
          if (!this._linkFrom) {
            this._linkFrom = key;
            node.classList.add("z2ui5CciFlowLinking");
            this._announce(`Linking from ${node.getAttribute("aria-label")}: press Enter on the step to link to, Escape to stop`);
            return;
          }
          const from = this._linkFrom;
          this._stopLinking();
          if (from !== key && this._link(from, key)) this._announce("Linked");
          return;
        }
        if (event.key === "Escape" && this._linkFrom) {
          this._stopLinking();
          this._announce("Linking stopped");
          return;
        }
        if (event.key === "Delete") {
          event.preventDefault();
          event.stopPropagation();
          const target = this._nodeOf(key);
          if (target) {
            this._editor.removeNodeId(`node-${target.id}`);
            this._announce("Step removed");
            this._el("flow").focus();
          }
        }
      },

      _stopLinking() {
        this._linkFrom = "";
        const root = this._el("flow");
        if (root) root.querySelectorAll(".z2ui5CciFlowLinking").forEach((n) => n.classList.remove("z2ui5CciFlowLinking"));
      },

      _start(Drawflow) {
        const container = this._el("flow");
        if (!container || Util.isDestroyed(this)) return;
        container.replaceChildren();
        const editor = new Drawflow(container);
        editor.editor_mode = this.getEditable() ? "edit" : "view";
        editor.curvature = 0.4;
        editor.line_path = 3;
        editor.zoom = Math.min(editor.zoom_max, Math.max(editor.zoom_min, Number(this.getZoom()) || 1));
        // Drawflow's own Delete on a selected step: only while the focus is
        // in this editor and not on a step - those this control handles
        const key = editor.key;
        editor.key = (event) => {
          if (event.target.closest && event.target.closest(".drawflow-node[data-key]")) return false;
          return key.call(editor, event);
        };
        editor.start();
        if (editor.zoom !== 1) editor.zoom_refresh();
        this._editor = editor;
        editor.on("nodeMoved", (id) => this._commit("move", this._keyOf(id)));
        editor.on("nodeRemoved", (id) => {
          this._commit("remove", this._keyOf(id));
        });
        editor.on("connectionCreated", (c) => this._commit("link", this._keyOf(c.output_id)));
        editor.on("connectionRemoved", (c) => this._commit("unlink", this._keyOf(c.output_id)));
        editor.on("nodeCreated", () => this._decorate());
        let down = null;
        editor.on("click", (e) => {
          const node = e.target.closest ? e.target.closest(".drawflow-node[data-key]") : null;
          down = node && !e.target.closest(".input, .output") ? { key: node.getAttribute("data-key"), x: e.clientX, y: e.clientY } : null;
        });
        editor.on("clickEnd", (e) => {
          if (down && Math.abs(e.clientX - down.x) < 4 && Math.abs(e.clientY - down.y) < 4) this.fireStepPress({ key: down.key });
          down = null;
        });
        container.addEventListener("keydown", (event) => this._onKey(event));
        this._import();
      },

      onBeforeRendering() {
        this._editor = null;
        this._drawn = undefined;
        this._linkFrom = "";
      },

      onAfterRendering() {
        ensureStyle();
        const container = this._el("flow");
        if (!container) return;
        Promise.all([
          Util.loadScript(this.getLibUrl(), () => typeof window.Drawflow !== "undefined"),
          Util.loadStyle(this.getCssUrl()),
          Util.loadScript(this.getPurifyUrl(), () => typeof window.DOMPurify !== "undefined"),
        ])
          .then(() => {
            if (Util.isDestroyed(this) || this._el("flow") !== container) return;
            const lib = window.Drawflow;
            this._start(typeof lib === "function" ? lib : lib.default);
          })
          .catch((e) => {
            Util.logError("FlowEditor: library not available", e);
            const note = document.createElement("div");
            note.className = "z2ui5CciFlowNote z2ui5CciFlowError";
            note.setAttribute("role", "alert");
            note.textContent = "The flow cannot be drawn: its library did not load.";
            container.replaceChildren(note);
          });
      },

      exit() {
        this._editor = null;
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          rm.openStart("div", control);
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.style("position", "relative");
          rm.openEnd();
          rm.openStart("div", `${control.getId()}-flow`);
          rm.class("z2ui5CciFlowEditor");
          if (!control.getEditable()) rm.class("z2ui5CciFlowFixed");
          rm.attr("tabindex", "0");
          rm.attr("role", "application");
          rm.attr("aria-roledescription", "flow editor");
          rm.attr("aria-label", "Flow: Tab to the steps, arrow keys move a step, Enter then Enter on another step links them, Delete removes a step");
          rm.style("width", "100%");
          rm.style("height", "100%");
          rm.openEnd();
          rm.openStart("div");
          rm.class("z2ui5CciFlowNote");
          rm.openEnd();
          rm.text("Loading ...");
          rm.close("div");
          rm.close("div");
          rm.openStart("div", `${control.getId()}-live`);
          rm.class("z2ui5CciFlowLive");
          rm.attr("aria-live", "polite");
          rm.openEnd();
          rm.close("div");
          rm.close("div");
        },
      },
    });
  },
);
