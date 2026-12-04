// z2ui5_cci.cc.ImageMarkup - marks drawn on a picture: arrows, ellipses,
// rectangles, freehand strokes and text, in a colour of the user's choice,
// with Konva.
//
// The picture comes from `src` - a data URL (a photo from the camera, a
// scan) or an address of the same origin; without one the control is a
// white board. A toolbar above it picks the tool and the colour, takes the
// last mark back and clears them all. After every mark the picture WITH the
// marks is handed to the backend as a PNG data URL in `value`, at the size of
// the picture (at most `maxExportWidth` pixels wide), and `change` is raised -
// the way SignaturePad hands over a signature. With no mark left `value` is
// empty.
//
// Like SignaturePad, clearing is backend-driven too: an empty `value` from
// the model takes the marks away. A new `src` starts a new picture: the marks
// of the old one go and `value` is emptied, without `change`.
//
// The marks are kept in the coordinates of the picture, so a resized control
// shows them where they were drawn, and a line is as thick in the export as
// it looked when it was drawn.
//
// Konva is lib/konva.js of this repository, loaded on first use: it draws on
// a canvas and neither evaluates a string nor starts a worker. A picture of
// another origin taints the canvas - the browser then refuses the export, and
// the control logs it.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/ImageMarkupMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, M, ThemeColor) => {
    "use strict";

    // tool, symbol, tooltip
    const TOOLBAR = [
      ["arrow", "↗", "Arrow"],
      ["ellipse", "◯", "Ellipse"],
      ["rect", "▭", "Rectangle"],
      ["pen", "✎", "Freehand"],
      ["text", "T", "Text"],
    ];

    const buttonStyle = (rm) => {
      rm.style("min-width", "2rem");
      rm.style("height", "2rem");
      rm.style("padding", "0 0.4rem");
      rm.style("font-size", "1rem");
      rm.style("line-height", "1");
      rm.style("cursor", "pointer");
      rm.style("border-radius", "0.25rem");
      rm.style("border", `1px solid ${ThemeColor.base("buttonBorder")}`);
      rm.style("background", ThemeColor.base("button"));
      rm.style("color", ThemeColor.base("buttonText"));
    };

    return Control.extend("z2ui5_cci.cc.ImageMarkup", {
      metadata: {
        properties: {
          // the picture: a data URL or an address of the same origin
          src: { type: "string", defaultValue: "" },
          // the picture with the marks as a PNG data URL; bind two-way
          value: { type: "string", defaultValue: "" },
          // arrow | ellipse | rect | pen | text
          tool: { type: "string", defaultValue: "arrow" },
          color: { type: "string", defaultValue: "#e00000" },
          // the colours the toolbar offers, comma separated
          colors: { type: "string", defaultValue: "#e00000,#e9730c,#ffd700,#107e3e,#0a6ed1,#000000,#ffffff" },
          // the width of a line in pixels on the screen
          strokeWidth: { type: "float", defaultValue: 4 },
          // the size of a text in pixels on the screen
          fontSize: { type: "int", defaultValue: 22 },
          showToolbar: { type: "boolean", defaultValue: true },
          editable: { type: "boolean", defaultValue: true },
          // the export is at most this wide; 0 = the picture's own size
          maxExportWidth: { type: "int", defaultValue: 1600 },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "400px" },
          libUrl: { type: "string", defaultValue: LibUrls.konva },
        },
        events: {
          // a mark was drawn, taken back or all were cleared
          change: { parameters: { value: { type: "string" } } },
        },
      },

      _stageDiv() {
        return document.getElementById(`${this.getId()}-stage`);
      },

      // ------------------------------------------------------------------
      // the stage
      // ------------------------------------------------------------------

      _create(div) {
        div.textContent = "";
        const Konva = window.Konva;
        this._stage = new Konva.Stage({ container: div, width: div.clientWidth || 1, height: div.clientHeight || 1 });
        this._layer = new Konva.Layer();
        this._stage.add(this._layer);
        this._content = new Konva.Group();
        this._layer.add(this._content);
        this._marks = new Konva.Group();
        this._shapes = [];
        this._stage.on("pointerdown", (e) => this._onDown(e));
        this._stage.on("pointermove", (e) => this._onMove(e));
        this._stage.on("pointerup pointercancel", () => this._onUp());
        this._loadPicture();
      },

      // the picture, or a white board of the size of the control
      _loadPicture() {
        const Konva = window.Konva;
        const src = this.getSrc();
        this._content.destroyChildren();
        // nothing to draw on until the picture is there
        this._picture = null;
        this._marks = new Konva.Group();
        this._shapes = [];
        this._ticket = (this._ticket || 0) + 1;
        const ticket = this._ticket;
        const board = () => {
          const w = this._stage.width();
          const h = this._stage.height();
          this._picture = { w, h };
          this._content.add(new Konva.Rect({ x: 0, y: 0, width: w, height: h, fill: "#ffffff" }));
          this._content.add(this._marks);
          this._place();
        };
        if (!src) {
          board();
          return;
        }
        const img = new Image();
        img.onload = () => {
          if (Util.isDestroyed(this) || ticket !== this._ticket || !this._stage) return;
          this._picture = { w: img.naturalWidth, h: img.naturalHeight };
          this._content.add(new Konva.Image({ image: img, x: 0, y: 0, width: img.naturalWidth, height: img.naturalHeight }));
          this._content.add(this._marks);
          this._place();
        };
        img.onerror = () => {
          if (ticket !== this._ticket) return;
          Util.logError("ImageMarkup: the picture could not be loaded - a white board instead");
          if (this._stage) board();
        };
        img.src = src;
      },

      // the picture whole and centred in the stage
      _place() {
        if (!this._stage || !this._picture) return;
        const at = M.fit(this._picture.w, this._picture.h, this._stage.width(), this._stage.height());
        this._fit = at;
        this._content.position({ x: at.x, y: at.y });
        this._content.scale({ x: at.scale, y: at.scale });
        this._layer.batchDraw();
      },

      _resize() {
        const div = this._stageDiv();
        if (!div || !this._stage) return;
        const w = div.clientWidth;
        const h = div.clientHeight;
        if (!w || !h || (w === this._stage.width() && h === this._stage.height())) return;
        this._stage.size({ width: w, height: h });
        this._place();
      },

      // ------------------------------------------------------------------
      // drawing
      // ------------------------------------------------------------------

      // the pointer in the coordinates of the picture
      _point() {
        const pos = this._stage.getPointerPosition();
        if (!pos) return null;
        return this._content.getAbsoluteTransform().copy().invert().point(pos);
      },

      _scale() {
        return (this._fit && this._fit.scale) || 1;
      },

      _onDown(event) {
        if (!this.getEditable() || !this._picture || this._editing) return;
        const p = this._point();
        if (!p) return;
        const tool = M.tool(this.getTool());
        if (tool === "text") {
          if (event.evt) event.evt.preventDefault();
          this._askText(p);
          return;
        }
        const Konva = window.Konva;
        const color = this.getColor();
        const width = this.getStrokeWidth() / this._scale();
        this._start = p;
        if (tool === "pen") {
          this._draft = new Konva.Line({
            points: [p.x, p.y, p.x, p.y],
            stroke: color,
            strokeWidth: width,
            lineCap: "round",
            lineJoin: "round",
          });
          this._marks.add(this._draft);
          this._layer.batchDraw();
        }
      },

      _onMove() {
        if (!this._start) return;
        const p = this._point();
        if (!p) return;
        const tool = M.tool(this.getTool());
        if (tool === "pen") {
          this._draft.points(this._draft.points().concat([p.x, p.y]));
          this._layer.batchDraw();
          return;
        }
        const spec = M.shape(tool, this._start, p, 2 / this._scale());
        if (this._draft) {
          this._draft.destroy();
          this._draft = null;
        }
        if (spec) {
          this._draft = this._make(spec);
          this._marks.add(this._draft);
        }
        this._layer.batchDraw();
      },

      _onUp() {
        if (!this._start) return;
        this._start = null;
        const shape = this._draft;
        this._draft = null;
        if (!shape) return;
        this._shapes.push(shape);
        this._commit();
      },

      _make(spec) {
        const Konva = window.Konva;
        const color = this.getColor();
        const width = this.getStrokeWidth() / this._scale();
        if (spec.kind === "ellipse") {
          return new Konva.Ellipse({ x: spec.x, y: spec.y, radiusX: spec.radiusX, radiusY: spec.radiusY, stroke: color, strokeWidth: width });
        }
        if (spec.kind === "rect") {
          return new Konva.Rect({ x: spec.x, y: spec.y, width: spec.width, height: spec.height, stroke: color, strokeWidth: width });
        }
        return new Konva.Arrow({
          points: spec.points,
          stroke: color,
          fill: color,
          strokeWidth: width,
          pointerLength: width * 4,
          pointerWidth: width * 4,
          lineCap: "round",
        });
      },

      // a text field where the user clicked; Enter or leaving it puts the
      // text on the picture, Escape drops it
      _askText(p) {
        const div = this._stageDiv();
        if (!div) return;
        const pos = this._stage.getPointerPosition();
        const input = document.createElement("input");
        input.type = "text";
        input.setAttribute("aria-label", "Text");
        input.style.position = "absolute";
        input.style.left = `${pos.x}px`;
        input.style.top = `${pos.y}px`;
        input.style.zIndex = "2";
        input.style.font = `${this.getFontSize()}px Arial, sans-serif`;
        input.style.color = this.getColor();
        input.style.background = "rgba(255,255,255,0.85)";
        input.style.border = `1px dashed ${this.getColor()}`;
        input.style.padding = "0 2px";
        input.style.minWidth = "8rem";
        div.appendChild(input);
        this._editing = true;
        let done = false;
        const finish = (keep) => {
          if (done) return;
          done = true;
          this._editing = false;
          const value = input.value.trim();
          input.remove();
          if (!keep || !value || !this._stage) return;
          const text = new window.Konva.Text({
            x: p.x,
            y: p.y,
            text: value,
            fontSize: this.getFontSize() / this._scale(),
            fontFamily: "Arial, sans-serif",
            fontStyle: "bold",
            fill: this.getColor(),
          });
          this._marks.add(text);
          this._shapes.push(text);
          this._commit();
        };
        input.addEventListener("keydown", (e) => {
          if (e.key === "Enter") finish(true);
          else if (e.key === "Escape") finish(false);
        });
        input.addEventListener("blur", () => finish(true));
        input.focus();
        // the pointer that opened the field may still take the focus away
        setTimeout(() => {
          if (!done) input.focus();
        }, 0);
      },

      undo() {
        const last = this._shapes && this._shapes.pop();
        if (!last) return;
        last.destroy();
        this._commit();
      },

      clear() {
        if (!this._shapes || !this._shapes.length) return;
        this._shapes.forEach((shape) => shape.destroy());
        this._shapes = [];
        this._commit();
      },

      // the picture with the marks, at the picture's size
      _export() {
        if (!this._shapes.length || !this._fit) return "";
        const size = M.exportSize(this._picture.w, this._picture.h, this.getMaxExportWidth());
        const shown = this._picture.w * this._fit.scale;
        this._layer.batchDraw();
        return this._stage.toDataURL({
          x: this._fit.x,
          y: this._fit.y,
          width: shown,
          height: this._picture.h * this._fit.scale,
          pixelRatio: size.width / shown,
          mimeType: "image/png",
        });
      },

      // one value per mark, never per pointer move
      _commit() {
        this._layer.batchDraw();
        let value;
        try {
          value = this._export();
        } catch (e) {
          Util.logError("ImageMarkup: the picture cannot be exported (an image of another origin?)", e);
          return;
        }
        this._own = value;
        this.setProperty("value", value, true);
        this.fireChange({ value });
      },

      // ------------------------------------------------------------------
      // properties
      // ------------------------------------------------------------------

      setValue(value) {
        const previous = this.getValue();
        this.setProperty("value", value, true);
        // the backend emptied it: the marks go
        if (!value && previous && this._shapes && this._shapes.length) {
          this._shapes.forEach((shape) => shape.destroy());
          this._shapes = [];
          this._layer.batchDraw();
        }
        return this;
      },

      setSrc(value) {
        const previous = this.getSrc();
        this.setProperty("src", value, true);
        if (value !== previous && this._stage) {
          this._loadPicture();
          if (this.getValue()) this.setProperty("value", "", true);
        }
        return this;
      },

      setTool(value) {
        this.setProperty("tool", value, true);
        this._paintToolbar();
        return this;
      },

      setColor(value) {
        this.setProperty("color", value, true);
        this._paintToolbar();
        return this;
      },

      // the chosen tool and colour stand out
      _paintToolbar() {
        const bar = document.getElementById(`${this.getId()}-toolbar`);
        if (!bar) return;
        const tool = M.tool(this.getTool());
        const color = String(this.getColor()).toLowerCase();
        bar.querySelectorAll("button[data-tool]").forEach((button) => {
          const on = button.getAttribute("data-tool") === tool;
          button.setAttribute("aria-pressed", String(on));
          button.style.background = on ? ThemeColor.base("selected") : ThemeColor.base("button");
          button.style.color = on ? "#ffffff" : ThemeColor.base("buttonText");
        });
        bar.querySelectorAll("button[data-color]").forEach((button) => {
          const on = button.getAttribute("data-color").toLowerCase() === color;
          button.setAttribute("aria-pressed", String(on));
          button.style.outline = on ? `2px solid ${ThemeColor.base("selected")}` : "none";
          button.style.outlineOffset = "1px";
        });
      },

      _onToolbar(event) {
        const button = event.target.closest && event.target.closest("button");
        if (!button || !this.getEditable()) return;
        if (button.hasAttribute("data-tool")) this.setProperty("tool", button.getAttribute("data-tool"), true);
        else if (button.hasAttribute("data-color")) this.setProperty("color", button.getAttribute("data-color"), true);
        else if (button.getAttribute("data-action") === "undo") this.undo();
        else if (button.getAttribute("data-action") === "clear") this.clear();
        this._paintToolbar();
      },

      // ------------------------------------------------------------------
      // lifecycle
      // ------------------------------------------------------------------

      _destroyStage() {
        if (this._resizeObserver) {
          this._resizeObserver.disconnect();
          this._resizeObserver = null;
        }
        if (this._stage) {
          this._stage.destroy();
          this._stage = null;
        }
      },

      onBeforeRendering() {
        this._destroyStage();
      },

      onAfterRendering() {
        const bar = document.getElementById(`${this.getId()}-toolbar`);
        if (bar && !bar._z2ui5CciClick) {
          bar._z2ui5CciClick = true;
          bar.addEventListener("click", (e) => this._onToolbar(e));
        }
        this._paintToolbar();
        Util.loadScript(this.getLibUrl(), () => Boolean(window.Konva))
          .then(() => {
            if (Util.isDestroyed(this) || this._stage) return;
            const div = this._stageDiv();
            if (!div) return;
            this._create(div);
            if (window.ResizeObserver) {
              this._resizeObserver = new window.ResizeObserver(() => this._resize());
              this._resizeObserver.observe(div);
            }
          })
          .catch((e) => Util.logError("ImageMarkup: library not available", e));
      },

      exit() {
        this._destroyStage();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.attr("role", "group");
          rm.attr("aria-label", "Image markup");
          rm.style("display", "flex");
          rm.style("flex-direction", "column");
          rm.style("box-sizing", "border-box");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.style("border", `1px solid ${ThemeColor.base("border")}`);
          rm.style("border-radius", "0.25rem");
          rm.style("background", ThemeColor.base("background"));
          rm.openEnd();

          if (control.getShowToolbar() && control.getEditable()) {
            rm.openStart("div", `${control.getId()}-toolbar`);
            rm.attr("role", "toolbar");
            rm.style("display", "flex");
            rm.style("flex-wrap", "wrap");
            rm.style("align-items", "center");
            rm.style("gap", "0.25rem");
            rm.style("padding", "0.25rem");
            rm.style("border-bottom", `1px solid ${ThemeColor.base("border")}`);
            rm.openEnd();
            TOOLBAR.forEach(([tool, sign, label]) => {
              rm.openStart("button");
              rm.attr("type", "button");
              rm.attr("data-tool", tool);
              rm.attr("title", label);
              rm.attr("aria-label", label);
              buttonStyle(rm);
              rm.openEnd();
              rm.text(sign);
              rm.close("button");
            });
            rm.openStart("span");
            rm.style("width", "0.5rem");
            rm.openEnd();
            rm.close("span");
            M.colours(control.getColors()).forEach((color) => {
              rm.openStart("button");
              rm.attr("type", "button");
              rm.attr("data-color", color);
              rm.attr("title", color);
              rm.attr("aria-label", `Colour ${color}`);
              rm.style("width", "1.5rem");
              rm.style("height", "1.5rem");
              rm.style("padding", "0");
              rm.style("cursor", "pointer");
              rm.style("border-radius", "50%");
              rm.style("border", `1px solid ${ThemeColor.base("border")}`);
              rm.style("background", color);
              rm.openEnd();
              rm.close("button");
            });
            rm.openStart("span");
            rm.style("flex", "1");
            rm.openEnd();
            rm.close("span");
            [
              ["undo", "↶", "Undo"],
              ["clear", "✕", "Clear"],
            ].forEach(([action, sign, label]) => {
              rm.openStart("button");
              rm.attr("type", "button");
              rm.attr("data-action", action);
              rm.attr("title", label);
              rm.attr("aria-label", label);
              buttonStyle(rm);
              rm.openEnd();
              rm.text(sign);
              rm.close("button");
            });
            rm.close("div");
          }

          rm.openStart("div", `${control.getId()}-stage`);
          rm.style("position", "relative");
          rm.style("flex", "1 1 auto");
          rm.style("min-height", "0");
          rm.style("overflow", "hidden");
          rm.style("touch-action", "none");
          rm.style("cursor", control.getEditable() ? "crosshair" : "default");
          rm.openEnd();
          rm.close("div");

          rm.close("div");
        },
      },
    });
  },
);
