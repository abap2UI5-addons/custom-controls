// z2ui5_cci.cc.OrgChart - an organisation chart: people as boxes under their
// manager, laid out top down with Cytoscape.js and its dagre layout.
//
// One ABAP table, one row per position: its key and the key of the position
// it reports to (PARENT, empty for the top; several tops are allowed), a
// name, a title, an org unit, a picture or the initials in its place, the
// colour of a state as a stripe along the top. A vacant position is drawn
// with a dashed border and says so; an assistant hangs on a dashed line.
//
// Below every box that has direct reports sits a badge with their number. A
// click on it collapses that part of the tree - the badge then says +3 - and
// a second click opens it again. The collapsed keys are the property
// `collapsed`, a comma separated list bound two-way, so the app can open a
// chart folded and keep what the user folded. A click on a box raises
// `nodePress` with its key and writes it into `selectedKey`; a key the app
// writes into `selectedKey` is opened (its managers are unfolded), selected
// and moved into the middle - a search is a selectedKey.
//
// A row that reports to a key that is not in the table, or to itself, or that
// closes a cycle, is drawn as one more top and named in the console. A
// picture is a data:image URL or an address of the same origin; any other is
// left out and the initials shown (OrgChartMath.photo).
//
// Cytoscape draws on a canvas, so the colours of the theme are read from the
// control's element when it draws (ThemeColor.resolve) - a theme switch takes
// effect on the next layout. Cytoscape.js and the layout are two libraries of
// this repository (lib/cytoscape.js and lib/cytoscape_dagre.js) shared with
// DocFlow, loaded on first use. Neither evaluates a string, starts a worker
// or fetches anything.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/OrgChartMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, OrgChartMath, ThemeColor) => {
    "use strict";

    const NODE_W = 230;
    const NODE_H = 76;
    const PHOTO = 44;
    // the badge in the middle of the lower edge
    const BADGE_W = 34;
    const BADGE_H = 20;
    const BADGE = "\u0001badge";

    return Control.extend("z2ui5_cci.cc.OrgChart", {
      metadata: {
        properties: {
          // [{ KEY, PARENT, NAME, TITLE, UNIT, PHOTO, INITIALS, STATE,
          //    COLOR, VACANT, ASSISTANT }]
          nodes: { type: "object[]", defaultValue: [] },
          // the key of the selected node; bind two-way
          selectedKey: { type: "string", defaultValue: "" },
          // the keys whose reports are hidden, comma separated; bind two-way
          collapsed: { type: "string", defaultValue: "" },
          // the zoom buttons in the corner
          showControls: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "500px" },
          libUrl: { type: "string", defaultValue: LibUrls.cytoscape },
          layoutUrl: { type: "string", defaultValue: LibUrls.cytoscapeDagre },
        },
        events: {
          // a node was clicked
          nodePress: { parameters: { key: { type: "string" } } },
          // the badge of a node was clicked; `collapsed` holds the new list
          toggle: {
            parameters: {
              key: { type: "string" },
              // true when its reports are hidden now
              collapsed: { type: "boolean" },
            },
          },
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

      _tree() {
        const tree = OrgChartMath.tree(this.getNodes());
        const issues = tree.issues.join(", ");
        if (issues && issues !== this._issues) Util.logError(`OrgChart: ${issues}`);
        this._issues = issues;
        return tree;
      },

      _style() {
        const c = (name) => this._colour(name);
        const surface = c("surface");
        return [
          {
            selector: "node.z2-person",
            style: {
              shape: "round-rectangle",
              width: NODE_W,
              height: NODE_H,
              "background-color": surface,
              // a stripe in the colour of the state along the top
              "background-fill": "linear-gradient",
              "background-gradient-direction": "to-bottom",
              "background-gradient-stop-colors": (ele) => `${ele.data("color")} ${ele.data("color")} ${surface} ${surface}`,
              "background-gradient-stop-positions": "0% 6% 6% 100%",
              // the picture (or the initials) and a ring that makes it round
              "background-image": (ele) => [ele.data("image"), ele.data("ring")],
              "background-width": [`${PHOTO}px`, `${PHOTO + 2}px`],
              "background-height": [`${PHOTO}px`, `${PHOTO + 2}px`],
              "background-position-x": ["12px", "11px"],
              "background-position-y": ["50%", "50%"],
              "background-fit": ["none", "none"],
              "background-clip": ["none", "none"],
              "background-image-containment": ["over", "over"],
              "border-width": 1,
              "border-color": c("border"),
              label: "data(label)",
              "text-wrap": "wrap",
              "text-max-width": NODE_W - PHOTO - 36,
              "text-valign": "center",
              "text-halign": "center",
              "text-justification": "left",
              "text-margin-x": (PHOTO + 12) / 2,
              "font-size": 11,
              "line-height": 1.35,
              color: c("text"),
              "font-family": "Arial, Helvetica, sans-serif",
            },
          },
          { selector: "node[?vacant]", style: { "border-style": "dashed", "border-width": 2, color: c("label") } },
          { selector: "node[?assistant]", style: { "border-style": "dotted" } },
          {
            selector: "node.z2-selected",
            style: { "border-width": 3, "border-color": c("selected") },
          },
          {
            selector: "node.z2-badge",
            style: {
              shape: "round-rectangle",
              width: BADGE_W,
              height: BADGE_H,
              "background-color": surface,
              "border-width": 1,
              "border-style": "solid",
              "border-color": c("buttonBorder"),
              label: "data(label)",
              "text-valign": "center",
              "text-halign": "center",
              "font-size": 10,
              "font-family": "Arial, Helvetica, sans-serif",
              "font-weight": "bold",
              color: c("buttonText"),
            },
          },
          {
            selector: "node.z2-badge[?collapsed]",
            style: { "background-color": c("buttonText"), color: surface },
          },
          {
            selector: "edge",
            style: {
              width: 1.5,
              "curve-style": "taxi",
              "taxi-direction": "downward",
              "line-color": c("border"),
              "target-arrow-shape": "none",
            },
          },
          { selector: "edge[?assistant]", style: { "line-style": "dashed" } },
        ];
      },

      // a row's colour, picture and ring, as the canvas paints them
      _look(row) {
        const dom = this.getDomRef();
        const color = ThemeColor.resolve(ThemeColor.ofRow(row), dom);
        const surface = this._colour("surface");
        const vacant = OrgChartMath.flag(row?.VACANT);
        const own = vacant ? "" : OrgChartMath.photo(row?.PHOTO, document.baseURI);
        const letters = vacant ? "?" : String(row?.INITIALS ?? "").trim() || OrgChartMath.initials(row?.NAME);
        return {
          color,
          image: own || OrgChartMath.initialsImage(letters, vacant ? this._colour("label") : color, surface),
          ring: OrgChartMath.ringImage(surface),
        };
      },

      _elements() {
        this._t = this._tree();
        const ring = {};
        const out = OrgChartMath.elements(this._t, OrgChartMath.list(this.getCollapsed()), (row) => {
          const look = this._look(row);
          ring.value = look.ring;
          return look;
        });
        const badges = [];
        out.forEach((element) => {
          if (element.group !== "nodes") return;
          element.classes = "z2-person";
          element.data.ring = ring.value;
          if (!element.data.reports) return;
          badges.push({
            group: "nodes",
            classes: "z2-badge",
            data: {
              id: element.data.id + BADGE,
              owner: element.data.id,
              label: element.data.collapsed ? `+${element.data.reports}` : String(element.data.reports),
              collapsed: element.data.collapsed,
            },
          });
        });
        return out.concat(badges);
      },

      _create(stage) {
        // a re-render can leave the previous canvases in the stage
        stage.textContent = "";
        const elements = this._elements();
        this._signature = OrgChartMath.signature(elements);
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
        this._fit();
        this._select(true);
      },

      // dagre on the people only; the badges go to the lower edges after
      _layout() {
        if (!this._cy) return;
        const cy = this._cy;
        const badges = cy.nodes(".z2-badge");
        cy.elements()
          .difference(badges)
          .layout({
            name: "dagre",
            rankDir: "TB",
            nodeSep: 28,
            rankSep: 56,
            edgeSep: 12,
            fit: false,
          })
          .run();
        badges.forEach((badge) => {
          const owner = cy.getElementById(badge.data("owner"));
          const p = owner.position();
          badge.position({ x: p.x, y: p.y + NODE_H / 2 });
        });
      },

      // everything in view, but never larger than life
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
        if (node.hasClass("z2-badge")) {
          this._toggle(node.data("owner"));
          return;
        }
        const key = node.id();
        this.setProperty("selectedKey", key, true);
        this._select(false);
        this.fireNodePress({ key });
      },

      _toggle(key) {
        const tree = this._t || this._tree();
        const next = OrgChartMath.toggle(this.getCollapsed(), tree, key);
        const collapsed = next.includes(key);
        this.setProperty("collapsed", next.join(","), true);
        // the box that was clicked stays where it is on the screen
        this._refresh(key);
        this.fireToggle({ key, collapsed });
      },

      // mark the selected node; `center` moves it into the middle
      _select(center) {
        if (!this._cy) return;
        const key = this.getSelectedKey();
        let hit = null;
        this._cy.nodes().forEach((node) => {
          if (node.id() === key) {
            node.addClass("z2-selected");
            hit = node;
          } else node.removeClass("z2-selected");
        });
        if (center && hit) this._cy.animate({ center: { eles: hit } }, { duration: 250 });
      },

      // a property changed: lay the graph out again - unless it says what is
      // already drawn. With `anchor`, that node keeps its place on screen;
      // without, the whole graph is fitted in.
      _refresh(anchor) {
        if (!this._cy) return;
        const elements = this._elements();
        const signature = OrgChartMath.signature(elements);
        if (signature === this._signature) return;
        this._signature = signature;
        const cy = this._cy;
        const node = anchor ? cy.getElementById(anchor) : null;
        const before = node && node.length ? { ...node.renderedPosition() } : null;
        cy.batch(() => {
          cy.elements().remove();
          cy.add(elements);
        });
        this._layout();
        if (before) {
          const after = cy.getElementById(anchor).renderedPosition();
          cy.panBy({ x: before.x - after.x, y: before.y - after.y });
        } else this._fit();
        this._select(false);
      },

      setNodes(value) {
        this.setProperty("nodes", value, true);
        this._refresh();
        return this;
      },

      setCollapsed(value) {
        this.setProperty("collapsed", value, true);
        this._refresh();
        return this;
      },

      setSelectedKey(value) {
        const changed = value !== this.getSelectedKey();
        this.setProperty("selectedKey", value, true);
        if (!changed || !this._cy) return this;
        // a node inside a collapsed part is opened first
        const tree = this._t || this._tree();
        const open = OrgChartMath.reveal(this.getCollapsed(), tree, value).join(",");
        if (open !== OrgChartMath.list(this.getCollapsed()).join(",")) {
          this.setProperty("collapsed", open, true);
          this._refresh(value);
        }
        this._select(true);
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
            Util.logError("OrgChart: could not destroy the graph", e);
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
          .catch((e) => Util.logError("OrgChart: library not available", e));
      },

      exit() {
        this._destroyGraph();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.attr("role", "group");
          rm.attr("aria-label", "Organisation chart");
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
