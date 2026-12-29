// z2ui5_cci.cc.ImageInspect - a picture inspected in the browser: where it
// differs from a reference, or how many things of one colour are on it.
//
// The picture comes from `src` - a data URL (a photo from the camera, an
// upload, a drawing the backend made) or an address of the same origin. The
// control looks at its pixels, frames what it finds on the picture, writes it
// into `regions` and raises `inspect`. Nothing leaves the browser but that
// table.
//
//   mode "compare" - `reference` is the picture as it should be. Both are cut
//                    into cells of `cellSize` pixels; a cell in which at least
//                    `minPixels` pixels are more than `threshold` apart
//                    counts, and cells that touch are one region. The two
//                    pictures have to show the same view at the same scale.
//   mode "count"   - the things of `objectColor` on the picture, whatever
//                    their brightness, and whether they carry `markColor`:
//                    cartons on a table and the red stickers on the damaged
//                    ones.
//
// Every row of `regions` is one finding: KEY (its number on the picture), X,
// Y, WIDTH, HEIGHT in pixels of the analysed picture, PIXELS and MARKED. The
// picture is analysed at most `analysisWidth` pixels wide, its proportions
// kept; `inspect` names that size.
//
// A control that finds what the bound table already says stays silent - a
// view that is displayed again does not raise the event again. A picture or a
// setting that changes while the control lives always raises it.
//
// No library: a canvas and its pixels. A picture of another origin taints the
// canvas - the browser then hands out no pixels, and the control raises
// `error`.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/ImageInspectMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, M, ThemeColor) => {
    "use strict";

    // the picture is drawn this many times larger than it is analysed, so
    // that the frames and their numbers are sharp
    const SHARP = 2;

    // a picture, loaded - or null for an empty address
    const load = (src) =>
      new Promise((resolve, reject) => {
        const address = String(src ?? "").trim();
        if (!address) {
          resolve(null);
          return;
        }
        const img = new Image();
        if (!address.startsWith("data:") && !address.startsWith("blob:")) img.crossOrigin = "anonymous";
        img.onload = () => resolve(img);
        img.onerror = () => reject(new Error("The picture could not be loaded."));
        img.src = address;
      });

    return Control.extend("z2ui5_cci.cc.ImageInspect", {
      metadata: {
        properties: {
          // the picture to inspect: a data URL or an address of the same origin
          src: { type: "string", defaultValue: "" },
          // compare: the picture as it should be
          reference: { type: "string", defaultValue: "" },
          // compare | count
          mode: { type: "string", defaultValue: "compare" },
          // what was found: [{ KEY, X, Y, WIDTH, HEIGHT, PIXELS, MARKED }]; bind two-way
          regions: { type: "object[]", defaultValue: [] },
          // compare: how far the three channels of a pixel are apart, together, to differ (0 - 765)
          threshold: { type: "int", defaultValue: 200 },
          // compare: the side of a cell in pixels, and how many of its pixels have to differ
          cellSize: { type: "int", defaultValue: 10 },
          minPixels: { type: "int", defaultValue: 8 },
          // count: the colour of the things, and of the mark on some of them
          objectColor: { type: "string", defaultValue: "#da9c5e" },
          markColor: { type: "string", defaultValue: "#d51a30" },
          // count: how far a pixel may be from a colour, in percent
          tolerance: { type: "int", defaultValue: 30 },
          // count: the share of the picture a thing takes at least, in percent
          minShare: { type: "float", defaultValue: 0.4 },
          // the picture is analysed at most this many pixels wide
          analysisWidth: { type: "int", defaultValue: 480 },
          // frame the findings on the picture, and number them
          showRegions: { type: "boolean", defaultValue: true },
          showNumbers: { type: "boolean", defaultValue: true },
          // what a screen reader calls the picture
          title: { type: "string", defaultValue: "Inspected picture" },
          width: { type: "string", defaultValue: "100%" },
        },
        events: {
          // a picture was inspected: how many findings, how many of them
          // marked, and the size it was analysed at
          inspect: {
            parameters: { count: { type: "int" }, marked: { type: "int" }, width: { type: "int" }, height: { type: "int" } },
          },
          // the picture could not be loaded or read
          error: { parameters: { message: { type: "string" } } },
        },
      },

      _canvas() {
        return document.getElementById(`${this.getId()}-canvas`);
      },

      // any CSS colour as [r, g, b] - a canvas knows them all
      _rgb(value, fallback) {
        const resolved = ThemeColor.resolve(value, this.getDomRef());
        const direct = M.rgb(resolved);
        if (direct) return direct;
        try {
          const ctx = document.createElement("canvas").getContext("2d");
          ctx.fillStyle = "#000000";
          ctx.fillStyle = resolved;
          return M.rgb(ctx.fillStyle) || fallback;
        } catch (e) {
          return fallback;
        }
      },

      // analyse soon - once, however many properties changed in one go
      _schedule() {
        if (this._scheduled || !this._canvas()) return;
        this._scheduled = true;
        Promise.resolve().then(() => {
          this._scheduled = false;
          this._run();
        });
      },

      // load, look, draw, tell
      _run() {
        const canvas = this._canvas();
        if (!canvas || Util.isDestroyed(this)) return;
        const run = (this._runs = (this._runs || 0) + 1);
        const compare = this.getMode() !== "count";
        Promise.all([load(this.getSrc()), compare ? load(this.getReference()) : null])
          .then(([picture, reference]) => {
            // a newer run, or a rendering, has taken over
            if (run !== this._runs || Util.isDestroyed(this) || canvas !== this._canvas()) return;
            if (!picture) {
              this._empty(canvas);
              this._tell([], 0, 0);
              return;
            }
            const size = M.size(picture.naturalWidth || picture.width, picture.naturalHeight || picture.height, this.getAnalysisWidth());
            if (!size.w || !size.h) throw new Error("The picture has no size.");
            const pixels = this._pixels(picture, size);
            let found = [];
            if (compare) {
              if (reference) {
                const cell = Math.max(this.getCellSize(), 1);
                found = M.regions(
                  M.cells(this._pixels(reference, size), pixels, size.w, size.h, { cell, threshold: this.getThreshold(), min: this.getMinPixels() }),
                  cell,
                );
              }
            } else {
              found = M.objects(pixels, size.w, size.h, {
                object: this._rgb(this.getObjectColor(), [218, 156, 94]),
                mark: this.getMarkColor() ? this._rgb(this.getMarkColor(), null) : null,
                tolerance: this.getTolerance(),
                minShare: this.getMinShare(),
              });
            }
            this._draw(canvas, picture, size, found);
            this._tell(found, size.w, size.h);
          })
          .catch((e) => {
            if (run !== this._runs || Util.isDestroyed(this)) return;
            Util.logError("ImageInspect: the picture could not be inspected", e);
            this._empty(canvas);
            const message = e && e.name === "SecurityError" ? "The picture is of another origin and may not be read." : String((e && e.message) || e);
            Util.fireWhenIdle(this, () => this.fireError({ message }));
          });
      },

      // the pixels of a picture at the size it is analysed at
      _pixels(picture, size) {
        const work = document.createElement("canvas");
        work.width = size.w;
        work.height = size.h;
        const ctx = work.getContext("2d", { willReadFrequently: true });
        ctx.drawImage(picture, 0, 0, size.w, size.h);
        return ctx.getImageData(0, 0, size.w, size.h).data;
      },

      _empty(canvas) {
        canvas.width = 480;
        canvas.height = 120;
        const ctx = canvas.getContext("2d");
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        ctx.fillStyle = ThemeColor.resolve(ThemeColor.base("label"), this.getDomRef()) || "#6a6d70";
        ctx.font = "16px sans-serif";
        ctx.textAlign = "center";
        ctx.textBaseline = "middle";
        ctx.fillText("No picture", canvas.width / 2, canvas.height / 2);
        canvas.setAttribute("aria-label", `${this.getTitle()}: no picture`);
      },

      // the picture, and a frame with its number around every finding
      _draw(canvas, picture, size, found) {
        canvas.width = size.w * SHARP;
        canvas.height = size.h * SHARP;
        const ctx = canvas.getContext("2d");
        ctx.drawImage(picture, 0, 0, canvas.width, canvas.height);
        const summary = M.summary(found);
        canvas.setAttribute("aria-label", `${this.getTitle()}: ${summary.count} found, ${summary.marked} marked`);
        if (!this.getShowRegions()) return;
        const root = this.getDomRef();
        const bad = ThemeColor.resolve(ThemeColor.state("Error"), root) || "#bb0000";
        const good = ThemeColor.resolve(ThemeColor.state("Success"), root) || "#107e3e";
        ctx.lineWidth = 2 * SHARP;
        ctx.font = `bold ${11 * SHARP}px sans-serif`;
        ctx.textBaseline = "bottom";
        found.forEach((entry, index) => {
          const colour = entry.marked ? bad : good;
          const x = entry.x * SHARP;
          const y = entry.y * SHARP;
          ctx.strokeStyle = colour;
          ctx.strokeRect(x, y, entry.w * SHARP, entry.h * SHARP);
          if (!this.getShowNumbers()) return;
          const label = String(index + 1);
          const width = ctx.measureText(label).width + 6 * SHARP;
          const height = 14 * SHARP;
          // above the frame, inside the picture
          const top = y - height >= 0 ? y - height : y;
          ctx.fillStyle = colour;
          ctx.fillRect(x - SHARP, top, width, height);
          ctx.fillStyle = "#ffffff";
          ctx.fillText(label, x + 2 * SHARP, top + height - SHARP);
        });
      },

      // the findings into the bound table, and the event - unless a new
      // instance found what the table already says
      _tell(found, width, height) {
        const rows = M.rows(found);
        const news = this._changed || !M.same(rows, this.getRegions());
        this._told = true;
        this._changed = false;
        if (!news) return;
        this.setProperty("regions", rows, true);
        const summary = M.summary(found);
        Util.fireWhenIdle(this, () => this.fireInspect({ count: summary.count, marked: summary.marked, width, height }));
      },

      // ------------------------------------------------------------------
      // properties: every one that changes what is found asks for a new look
      // ------------------------------------------------------------------

      _set(name, value) {
        const before = this.getProperty(name);
        this.setProperty(name, value, true);
        if (this.getProperty(name) !== before) {
          // once a picture was inspected, another one is news whatever it shows
          if (this._told) this._changed = true;
          this._schedule();
        }
        return this;
      },

      setSrc(value) {
        return this._set("src", value);
      },
      setReference(value) {
        return this._set("reference", value);
      },
      setMode(value) {
        return this._set("mode", value);
      },
      setThreshold(value) {
        return this._set("threshold", value);
      },
      setCellSize(value) {
        return this._set("cellSize", value);
      },
      setMinPixels(value) {
        return this._set("minPixels", value);
      },
      setObjectColor(value) {
        return this._set("objectColor", value);
      },
      setMarkColor(value) {
        return this._set("markColor", value);
      },
      setTolerance(value) {
        return this._set("tolerance", value);
      },
      setMinShare(value) {
        return this._set("minShare", value);
      },
      setAnalysisWidth(value) {
        return this._set("analysisWidth", value);
      },
      setShowRegions(value) {
        return this._set("showRegions", value);
      },
      setShowNumbers(value) {
        return this._set("showNumbers", value);
      },

      // what the backend sends back is what the control wrote: nothing to do
      setRegions(value) {
        this.setProperty("regions", value, true);
        return this;
      },

      onAfterRendering() {
        this._schedule();
      },

      exit() {
        // a run that is still loading finds a newer number and stops
        this._runs = (this._runs || 0) + 1;
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.style("box-sizing", "border-box");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("max-width", "100%");
          rm.style("line-height", "0");
          rm.style("background", ThemeColor.base("surface"));
          rm.style("border", `1px solid ${ThemeColor.base("border")}`);
          rm.style("border-radius", "0.25rem");
          rm.style("overflow", "hidden");
          rm.openEnd();

          rm.openStart("canvas", `${control.getId()}-canvas`);
          rm.attr("role", "img");
          rm.attr("aria-label", control.getTitle());
          rm.style("display", "block");
          rm.style("width", "100%");
          rm.style("height", "auto");
          rm.openEnd();
          rm.close("canvas");

          rm.close("div");
        },
      },
    });
  },
);
