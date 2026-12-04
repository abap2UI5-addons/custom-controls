// z2ui5_cci.cc.DocFlow - a document flow: documents as boxes, laid out from
// left to right along the arrows between them, with Cytoscape.js and its
// dagre layout.
//
// Sales order -> delivery -> warehouse tasks -> handling unit -> goods issue
// -> invoice: two ABAP tables, one row per document and one per link, and the
// layout works out the columns. A box carries a type with a short icon text
// in front, a title, a subtitle and the colour of its state as a stripe on the
// left; a link carries a word. The user zooms with the wheel or two fingers
// and pans with a drag; the buttons in the corner zoom and show everything. A
// click on a box raises `nodePress` with its key and writes it into
// `selectedKey`.
//
// A change of a table lays the graph out again; a change of `selectedKey`
// only moves the selection. Cytoscape draws on a canvas, so the colours of
// the theme are read from the control's element when it draws
// (ThemeColor.resolve) - a theme switch takes effect on the next layout.
//
// Cytoscape.js and the layout are two libraries of this repository
// (lib/cytoscape.js and lib/cytoscape_dagre.js), loaded on first use. Neither
// evaluates a string, starts a worker or fetches anything.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/DocFlowMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, DocFlowMath, ThemeColor) => {
    "use strict";

    const NODE_W = 180;
    const NODE_H = 64;

    return Control.extend("z2ui5_cci.cc.DocFlow", {
      metadata: {
        properties: {
          // [{ KEY, TYPE, ICON, TITLE, SUBTITLE, STATE, COLOR, DISABLED }]
          nodes: { type: "object[]", defaultValue: [] },
          // [{ FROM, TO, LABEL, STATE, COLOR, DASHED }]
          edges: { type: "object[]", defaultValue: [] },
          // the key of the selected node; bind two-way
          selectedKey: { type: "string", defaultValue: "" },
          // LR (left to right, default), TB (top down), RL, BT
          direction: { type: "string", defaultValue: "LR" },
          // the zoom buttons in the corner
          showControls: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "400px" },
          libUrl: { type: "string", defaultValue: LibUrls.cytoscape },
          layoutUrl: { type: "string", defaultValue: LibUrls.cytoscapeDagre },
        },
        events: {
          // a node was clicked
          nodePress: { parameters: { key: { type: "string" } } },
        },
      },

      _stage() {
        return document.getElementById(`${this.getId()}-stage`);
      },

      _load() {
        return Util.loadScript(this.getLibUrl(), () => typeof window.cytoscape === "function")
          .then(() => Util.loadScript(this.getLayoutUrl(), () => Boolean(window.z2ui5CciDagre)))
          .then(() => {
            const cytoscape = window.cytoscape;
            // the bundle registers itself when cytoscape is already there
            if (!cytoscape("layout", "dagre") && window.z2ui5CciDagre) {
              window.z2ui5CciDagre.register(cytoscape);
            }
          });
      },

      _colour(name) {
        return ThemeColor.resolve(ThemeColor.base(name), this.getDomRef());
      },

      _style() {
        const c = (name) => this._colour(name);
        const surface = c("surface");
        return [
          {
            selector: "node",
            style: {
              shape: "round-rectangle",
              width: NODE_W,
              height: NODE_H,
              "background-color": surface,
              // a stripe in the colour of the state on the left edge
              "background-fill": "linear-gradient",
              "background-gradient-direction": "to-right",
              "background-gradient-stop-colors": (ele) => `${ele.data("color")} ${ele.data("color")} ${surface} ${surface}`,
              "background-gradient-stop-positions": "0% 4% 4% 100%",
              "border-width": 1,
              "border-color": c("border"),
              label: "data(label)",
              "text-wrap": "wrap",
              "text-max-width": NODE_W - 20,
              "text-valign": "center",
              "text-halign": "center",
              "font-size": 11,
              "line-height": 1.3,
              color: c("text"),
              "font-family": "Arial, Helvetica, sans-serif",
            },
          },
          { selector: "node[?disabled]", style: { opacity: 0.55 } },
          {
            selector: "node.z2-selected",
            style: { "border-width": 3, "border-color": c("selected") },
          },
          {
            selector: "edge",
            style: {
              width: 1.5,
              "curve-style": "taxi",
              "taxi-direction": "auto",
              "line-color": (ele) => ele.data("color") || c("label"),
              "target-arrow-color": (ele) => ele.data("color") || c("label"),
              "target-arrow-shape": "triangle",
              "arrow-scale": 1,
              label: "data(label)",
              "font-size": 10,
              color: c("label"),
              "text-background-color": c("background"),
              "text-background-opacity": 1,
              "text-background-padding": 2,
              "text-rotation": "none",
            },
          },
          { selector: "edge[?dashed]", style: { "line-style": "dashed" } },
        ];
      },

      _elements() {
        const dom = this.getDomRef();
        return DocFlowMath.elements(this.getNodes(), this.getEdges(), (row) =>
          ThemeColor.resolve(ThemeColor.ofRow(row), dom),
        );
      },

      _create(stage) {
        // a re-render can leave the previous canvases in the stage
        stage.textContent = "";
        const elements = this._elements();
        this._signature = DocFlowMath.signature(elements);
        this._cy = window.cytoscape({
          container: stage,
          elements,
          style: this._style(),
          layout: { name: "preset" },
          minZoom: 0.1,
          maxZoom: 2.5,
          boxSelectionEnabled: false,
          autoungrabify: true,
          autounselectify: true,
        });
        this._cy.on("tap", "node", (event) => this._onTap(event.target));
        this._layout();
        this._select();
      },

      _layout() {
        if (!this._cy) return;
        this._cy
          .layout({
            name: "dagre",
            rankDir: DocFlowMath.rankDir(this.getDirection()),
            nodeSep: 24,
            rankSep: 70,
            edgeSep: 12,
            fit: false,
          })
          .run();
        this._fit();
      },

      // everything in view, but never larger than life: a flow of three
      // documents must not fill a wall screen with three boxes
      _fit() {
        if (!this._cy) return;
        this._cy.resize();
        this._cy.fit(undefined, 24);
        if (this._cy.zoom() > 1.2) {
          this._cy.zoom(1.2);
          this._cy.center();
        }
      },

      _zoomBy(factor) {
        if (!this._cy) return;
        const cy = this._cy;
        const level = Math.min(Math.max(cy.zoom() * factor, cy.minZoom()), cy.maxZoom());
        cy.zoom({ level, renderedPosition: { x: cy.width() / 2, y: cy.height() / 2 } });
      },

      _onTap(node) {
        if (node.data("disabled")) return;
        const key = node.id();
        this.setProperty("selectedKey", key, true);
        this._select();
        this.fireNodePress({ key });
      },

      _select() {
        if (!this._cy) return;
        const key = this.getSelectedKey();
        this._cy.nodes().forEach((node) => {
          if (node.id() === key) node.addClass("z2-selected");
          else node.removeClass("z2-selected");
        });
      },

      // a table changed: lay the graph out again - unless it says what is
      // already drawn, then zoom and position stay
      _refresh() {
        if (!this._cy) return;
        const elements = this._elements();
        const signature = DocFlowMath.signature(elements);
        if (signature === this._signature) return;
        this._signature = signature;
        this._cy.batch(() => {
          this._cy.elements().remove();
          this._cy.add(elements);
        });
        this._layout();
        this._select();
      },

      setNodes(value) {
        this.setProperty("nodes", value, true);
        this._refresh();
        return this;
      },

      setEdges(value) {
        this.setProperty("edges", value, true);
        this._refresh();
        return this;
      },

      setDirection(value) {
        this.setProperty("direction", value, true);
        this._layout();
        return this;
      },

      setSelectedKey(value) {
        this.setProperty("selectedKey", value, true);
        this._select();
        return this;
      },

      _destroyGraph() {
        if (this._resizeObserver) {
          this._resizeObserver.disconnect();
          this._resizeObserver = null;
        }
        if (this._cy) {
          try {
            this._cy.destroy();
          } catch (e) {
            Util.logError("DocFlow: could not destroy the graph", e);
          }
          this._cy = null;
        }
      },

      onBeforeRendering() {
        this._destroyGraph();
      },

      onAfterRendering() {
        const root = this.getDomRef();
        if (root && !root._z2ui5CciClick) {
          root._z2ui5CciClick = true;
          root.addEventListener("click", (event) => {
            const button = event.target.closest && event.target.closest("button[data-action]");
            if (!button) return;
            const action = button.getAttribute("data-action");
            if (action === "in") this._zoomBy(1.25);
            else if (action === "out") this._zoomBy(0.8);
            else this._fit();
          });
        }
        this._load()
          .then(() => {
            if (Util.isDestroyed(this)) return;
            const stage = this._stage();
            if (!stage || this._cy) return;
            this._create(stage);
            if (window.ResizeObserver) {
              let size = `${stage.clientWidth}x${stage.clientHeight}`;
              this._resizeObserver = new window.ResizeObserver(() => {
                const now = `${stage.clientWidth}x${stage.clientHeight}`;
                if (now === size || !this._cy) return;
                size = now;
                this._fit();
              });
              this._resizeObserver.observe(stage);
            }
          })
          .catch((e) => Util.logError("DocFlow: library not available", e));
      },

      exit() {
        this._destroyGraph();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.attr("role", "group");
          rm.attr("aria-label", "Document flow");
          rm.style("position", "relative");
          rm.style("box-sizing", "border-box");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.style("background", ThemeColor.base("background"));
          rm.style("border", `1px solid ${ThemeColor.base("border")}`);
          rm.style("border-radius", "0.25rem");
          rm.openEnd();

          rm.openStart("div", `${control.getId()}-stage`);
          rm.style("position", "absolute");
          rm.style("left", "0");
          rm.style("top", "0");
          rm.style("right", "0");
          rm.style("bottom", "0");
          rm.openEnd();
          rm.close("div");

          if (control.getShowControls()) {
            rm.openStart("div");
            rm.style("position", "absolute");
            rm.style("top", "0.5rem");
            rm.style("right", "0.5rem");
            rm.style("display", "flex");
            rm.style("flex-direction", "column");
            rm.style("gap", "0.25rem");
            rm.style("z-index", "1");
            rm.openEnd();
            [
              ["in", "+", "Zoom in"],
              ["out", "−", "Zoom out"],
              ["all", "▢", "Show all"],
            ].forEach(([action, sign, label]) => {
              rm.openStart("button");
              rm.attr("type", "button");
              rm.attr("data-action", action);
              rm.attr("title", label);
              rm.attr("aria-label", label);
              rm.style("width", "2rem");
              rm.style("height", "2rem");
              rm.style("padding", "0");
              rm.style("font-size", "1rem");
              rm.style("line-height", "1");
              rm.style("cursor", "pointer");
              rm.style("border-radius", "0.25rem");
              rm.style("border", `1px solid ${ThemeColor.base("buttonBorder")}`);
              rm.style("background", ThemeColor.base("button"));
              rm.style("color", ThemeColor.base("buttonText"));
              rm.openEnd();
              rm.text(sign);
              rm.close("button");
            });
            rm.close("div");
          }

          rm.close("div");
        },
      },
    });
  },
);
