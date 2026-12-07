// z2ui5_cci.cc.Panorama - a 360-degree photo turned and zoomed, with hot
// spots on it, drawn with Pannellum.
//
// A walk through a warehouse aisle, a plant, a building site, a room for a
// facility inspection: the photo (equirectangular, as a 360-degree camera
// takes it) comes from ABAP as a data URL, or as a path on the same server.
// The user turns it with the mouse, a finger or the arrow keys, zooms with
// the wheel, + and - , and the buttons of the bar. Hot spots from a table
// mark findings - a click or Enter on one raises hotSpotPress; a click on
// the photo raises pick with the pitch and yaw there, to place a new one.
// The view (pitch, yaw, field of view) is written back.
//
// Nothing is requested from another host, and Pannellum loads nothing
// itself: the control decodes the picture (createImageBitmap) and hands it
// over. Pannellum's buttons are data: pictures - the control hides them and
// draws its own, so a page needs no Content-Security-Policy exception.
// Pannellum needs WebGL; without it the control says so.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/PanoramaMath"],
  (Control, Util, LibUrls, PanoramaMath) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-panorama-style";
    const CSS = `
.z2ui5CciPanorama{position:relative;box-sizing:border-box;overflow:hidden;background:var(--sapBackgroundColor,#f7f7f7);
border:1px solid var(--sapList_BorderColor,#e5e5e5);border-radius:var(--sapElement_BorderCornerRadius,.25rem)}
.z2ui5CciPanoView{position:absolute;inset:0}
.z2ui5CciPanoView:focus-visible{outline:2px dotted var(--sapContent_FocusColor,#000);outline-offset:-3px}
.z2ui5CciPanorama .pnlm-container{background:var(--sapBackgroundColor,#f7f7f7);font-family:var(--sapFontFamily,Arial,Helvetica,sans-serif)}
.z2ui5CciPanorama .pnlm-grab{cursor:grab}
.z2ui5CciPanorama .pnlm-grabbing{cursor:grabbing}
.z2ui5CciPanorama .pnlm-controls-container,.z2ui5CciPanorama .pnlm-compass,.z2ui5CciPanorama .pnlm-about-msg,
.z2ui5CciPanorama .pnlm-load-button,.z2ui5CciPanorama .pnlm-panorama-info{display:none!important}
.z2ui5CciPanorama .pnlm-sprite{background-image:none!important}
.z2ui5CciPanorama .pnlm-load-box,.z2ui5CciPanorama .pnlm-error-msg{background:var(--sapGroup_ContentBackground,#fff);color:var(--sapTextColor,#32363a);
border-radius:var(--sapElement_BorderCornerRadius,.25rem)}
.z2ui5CciPanorama .pnlm-lbar-fill{background:var(--sapSelectedColor,#0854a0)}
.z2ui5CciPanoSpot{width:22px;height:22px;margin:-11px 0 0 -11px;box-sizing:border-box;border-radius:50%;cursor:pointer;
border:3px solid var(--sapGroup_ContentBackground,#fff);background:var(--sapInformativeColor,#0a6ed1);box-shadow:0 0 0 1px rgba(0,0,0,.4)}
.z2ui5CciPanoSpot-success{background:var(--sapPositiveColor,#107e3e)}
.z2ui5CciPanoSpot-warning{background:var(--sapCriticalColor,#e9730c)}
.z2ui5CciPanoSpot-error{background:var(--sapNegativeColor,#bb0000)}
.z2ui5CciPanoSpot:focus-visible{outline:2px dotted var(--sapContent_FocusColor,#000);outline-offset:2px}
.z2ui5CciPanorama div.pnlm-tooltip span{background:var(--sapGroup_ContentBackground,#fff);color:var(--sapTextColor,#32363a);
border:1px solid var(--sapGroup_ContentBorderColor,#d9d9d9);border-radius:.25rem;font-size:var(--sapFontSmallSize,.75rem)}
.z2ui5CciPanorama div.pnlm-tooltip span:after{border-color:var(--sapGroup_ContentBackground,#fff) transparent transparent transparent}
.z2ui5CciPanorama div.pnlm-tooltip:focus span{visibility:visible}
.z2ui5CciPanoBar{position:absolute;top:.5rem;left:.5rem;display:flex;flex-direction:column;gap:.25rem;z-index:3}
.z2ui5CciPanoBtn{width:2.25rem;height:2.25rem;padding:0;cursor:pointer;font:bold 1.125rem/1 var(--sapFontFamily,Arial,sans-serif);
border-radius:var(--sapButton_BorderCornerRadius,.25rem);background:var(--sapButton_Background,#fff);
border:1px solid var(--sapButton_BorderColor,#0854a0);color:var(--sapButton_TextColor,#0854a0)}
.z2ui5CciPanoBtn:hover{background:var(--sapButton_Hover_Background,#ebf5fe)}
.z2ui5CciPanoBtn:focus-visible{outline:2px dotted var(--sapContent_FocusColor,#000);outline-offset:-4px}
.z2ui5CciPanoNote{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;padding:1rem;text-align:center;
color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciPanoError{color:var(--sapNegativeTextColor,#bb0000)}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    const hasWebGL = () => {
      try {
        const canvas = document.createElement("canvas");
        return Boolean(window.WebGLRenderingContext && (canvas.getContext("webgl") || canvas.getContext("experimental-webgl")));
      } catch (e) {
        return false;
      }
    };

    function blobOf(base64, type) {
      const binary = atob(base64);
      const bytes = new Uint8Array(binary.length);
      for (let i = 0; i < binary.length; i += 1) bytes[i] = binary.charCodeAt(i);
      return new Blob([bytes], { type });
    }

    // the picture decoded, without a URL a policy would have to allow for
    // pictures: a data URL from its bytes, a path of the server by fetch( )
    async function decode(src) {
      let blob;
      if (src.kind === "data") blob = blobOf(src.base64, src.type);
      else {
        const response = await fetch(src.url, { credentials: "same-origin" });
        if (!response.ok) throw new Error(`the picture could not be loaded (${response.status})`);
        blob = await response.blob();
      }
      return createImageBitmap(blob);
    }

    return Control.extend("z2ui5_cci.cc.Panorama", {
      metadata: {
        properties: {
          // the photo: a data URL of a JPEG, PNG or WebP, or a path on the
          // same server; equirectangular, twice as wide as high
          src: { type: "string", defaultValue: "" },
          // the view - bind two-way to keep it: up/down, left/right, zoom
          pitch: { type: "float", defaultValue: 0 },
          yaw: { type: "float", defaultValue: 0 },
          hfov: { type: "float", defaultValue: 100 },
          // degrees per second it turns by itself until touched; 0: not
          autoRotate: { type: "float", defaultValue: 0 },
          // [{ KEY, PITCH, YAW, TEXT, STATE }]
          hotSpots: { type: "object[]", defaultValue: [] },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "28rem" },
          libUrl: { type: "string", defaultValue: LibUrls.pannellum },
          cssUrl: { type: "string", defaultValue: LibUrls.pannellumCss },
        },
        events: {
          // a hot spot was clicked, or Enter pressed on it
          hotSpotPress: { parameters: { key: { type: "string" } } },
          // the photo was clicked (not dragged): where, to place a hot spot
          pick: { parameters: { pitch: { type: "float" }, yaw: { type: "float" } } },
          // the photo could not be shown
          error: { parameters: { message: { type: "string" } } },
        },
      },

      init() {
        this._viewer = null;
        this._image = null;
        this._shown = undefined;
        this._spots = [];
      },

      _el(suffix) {
        return document.getElementById(`${this.getId()}-${suffix}`);
      },

      setSrc(value) {
        const before = this.getSrc();
        this.setProperty("src", value, true);
        if (value !== before && this.getDomRef()) this._load();
        return this;
      },

      setHotSpots(value) {
        this.setProperty("hotSpots", value, true);
        this._syncSpots();
        return this;
      },

      setPitch(value) {
        return this._setView("pitch", value);
      },

      setYaw(value) {
        return this._setView("yaw", value);
      },

      setHfov(value) {
        return this._setView("hfov", value);
      },

      _setView(name, value) {
        this.setProperty(name, value, true);
        const v = this._viewer;
        if (v && v.isLoaded() && !PanoramaMath.sameView(this._view(), this._written || {})) {
          v.lookAt(PanoramaMath.pitch(this.getPitch()), PanoramaMath.yaw(this.getYaw()), PanoramaMath.hfov(this.getHfov()), false);
        }
        return this;
      },

      _view() {
        return { pitch: this.getPitch(), yaw: this.getYaw(), hfov: this.getHfov() };
      },

      // the view as the user left it, into the properties
      _writeBack() {
        const v = this._viewer;
        if (!v || !v.isLoaded()) return;
        const view = { pitch: PanoramaMath.round(v.getPitch()), yaw: PanoramaMath.round(v.getYaw()), hfov: PanoramaMath.round(v.getHfov()) };
        if (PanoramaMath.sameView(view, this._view())) return;
        this._written = view;
        this.setProperty("pitch", view.pitch, true);
        this.setProperty("yaw", view.yaw, true);
        this.setProperty("hfov", view.hfov, true);
      },

      _note(text, error) {
        const host = this._el("view");
        if (!host) return;
        const note = document.createElement("div");
        note.className = error ? "z2ui5CciPanoNote z2ui5CciPanoError" : "z2ui5CciPanoNote";
        if (error) note.setAttribute("role", "alert");
        note.textContent = text;
        host.replaceChildren(note);
      },

      _fail(message) {
        this._note(message, true);
        Util.logError(`Panorama (${this.getId()}): ${message}`);
        setTimeout(() => {
          if (!Util.isDestroyed(this)) this.fireError({ message });
        });
      },

      _destroyViewer() {
        if (this._viewer) {
          try {
            this._viewer.destroy();
          } catch (e) {
            // already gone with its container
          }
        }
        this._viewer = null;
        if (this._image && typeof this._image.close === "function") this._image.close();
        this._image = null;
      },

      async _load() {
        const host = this._el("view");
        if (!host) return;
        const ticket = (this._ticket = (this._ticket || 0) + 1);
        this._destroyViewer();
        const src = PanoramaMath.source(this.getSrc(), window.location.origin);
        if (src.kind === "none") {
          this._note("No photo.", false);
          return;
        }
        if (src.kind === "refused") {
          this._fail(`The photo is not shown: ${src.reason} - give a data URL or a path on this server.`);
          return;
        }
        if (!hasWebGL()) {
          this._fail("The 360-degree photo needs WebGL, which this browser or device does not offer (or has turned off).");
          return;
        }
        this._note("Loading ...", false);
        try {
          await Promise.all([
            Util.loadScript(this.getLibUrl(), () => typeof window.pannellum !== "undefined"),
            Util.loadStyle(this.getCssUrl()),
          ]);
          const image = await decode(src);
          if (Util.isDestroyed(this) || ticket !== this._ticket || this._el("view") !== host) {
            image.close();
            return;
          }
          this._image = image;
          host.replaceChildren();
          this._start(host, image);
        } catch (e) {
          if (ticket === this._ticket) this._fail(`The photo cannot be shown: ${e.message || e}`);
        }
      },

      _start(host, image) {
        const viewer = window.pannellum.viewer(host, {
          type: "equirectangular",
          panorama: image,
          // a picture already decoded: Pannellum starts on it at once only
          // as a "dynamic" one (else it fetches a URL itself); updated
          // until the first frame, then left as it is
          dynamic: true,
          dynamicUpdate: true,
          autoLoad: true,
          showControls: false,
          compass: false,
          escapeHTML: true,
          pitch: PanoramaMath.pitch(this.getPitch()),
          yaw: PanoramaMath.yaw(this.getYaw()),
          hfov: PanoramaMath.hfov(this.getHfov()),
          minHfov: 30,
          maxHfov: 120,
          autoRotate: Number(this.getAutoRotate()) || 0,
          hotSpots: [],
          strings: { loadingLabel: "Loading ...", genericWebGLError: "The 360-degree photo needs WebGL." },
        });
        this._viewer = viewer;
        const loaded = () => {
          viewer.setUpdate(false);
          this._syncSpots();
        };
        // a decoded picture is often shown before on( ) can be called
        if (viewer.isLoaded()) loaded();
        else viewer.on("load", loaded);
        // a click or a tap that did not turn the photo: pick, where it was
        let down = null;
        const press = (event) => {
          const spot = !!event.target?.closest?.(".z2ui5CciPanoSpot");
          down = Number.isFinite(event.clientX) ? { x: event.clientX, y: event.clientY, spot } : null;
        };
        const release = (event) => {
          this._writeBack();
          const at = down;
          down = null;
          if (!at || at.spot || !Number.isFinite(event.clientX)) return;
          if (Math.abs(event.clientX - at.x) >= 4 || Math.abs(event.clientY - at.y) >= 4) return;
          const [p, y] = viewer.mouseEventToCoords(event);
          this.firePick({ pitch: PanoramaMath.round(p), yaw: PanoramaMath.round(PanoramaMath.yaw(y)) });
        };
        viewer.on("mousedown", press);
        viewer.on("mouseup", release);
        viewer.on("touchstart", press);
        viewer.on("touchend", release);
        viewer.on("animatefinished", () => this._writeBack());
        viewer.on("zoomchange", () => this._writeBack());
        viewer.on("error", (message) => this._fail(String(message ?? "Pannellum could not show the photo")));
      },

      // the hot spots of the rows on the photo: removed and added again
      _syncSpots() {
        const v = this._viewer;
        if (!v || !v.isLoaded()) return;
        this._spots.forEach((id) => v.removeHotSpot(id));
        const spots = PanoramaMath.hotSpots(this.getHotSpots());
        spots.forEach((spot) =>
          v.addHotSpot({
            ...spot,
            type: "info",
            clickHandlerFunc: (event) => {
              event?.stopPropagation?.();
              this.fireHotSpotPress({ key: spot.id });
            },
          }),
        );
        this._spots = spots.map((spot) => spot.id);
        // reachable with Tab, named, Enter presses them
        spots.forEach((spot) => {
          const div = this._spotDiv(spot);
          if (!div) return;
          div.setAttribute("data-key", spot.id);
          div.setAttribute("tabindex", "0");
          div.setAttribute("role", "button");
          div.setAttribute("aria-label", spot.text);
        });
      },

      // Pannellum keeps a hot spot's div in its config
      _spotDiv(spot) {
        const config = this._viewer.getConfig();
        const found = (config.hotSpots || []).find((hs) => hs.id === spot.id);
        return found && found.div;
      },

      onkeydown(event) {
        const spot = event.target.closest ? event.target.closest(".z2ui5CciPanoSpot[data-key]") : null;
        if (spot && (event.key === "Enter" || event.key === " ")) {
          event.preventDefault();
          this.fireHotSpotPress({ key: spot.getAttribute("data-key") });
        }
      },

      onkeyup(event) {
        // the arrow keys and + / - turned or zoomed the view
        if (/^(Arrow|\+|-|=|_)/.test(event.key)) setTimeout(() => this._writeBack(), 50);
      },

      onclick(event) {
        const button = event.target.closest ? event.target.closest("button[data-action]") : null;
        const v = this._viewer;
        if (!button || !v || !v.isLoaded()) return;
        const action = button.getAttribute("data-action");
        if (action === "in") v.setHfov(v.getHfov() - 15);
        else if (action === "out") v.setHfov(v.getHfov() + 15);
        else if (action === "left") v.setYaw(v.getYaw() - 45);
        else if (action === "right") v.setYaw(v.getYaw() + 45);
        setTimeout(() => this._writeBack(), 1100);
      },

      onBeforeRendering() {
        this._destroyViewer();
        this._spots = [];
      },

      onAfterRendering() {
        ensureStyle();
        this._load();
      },

      exit() {
        this._destroyViewer();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          rm.openStart("div", control);
          rm.class("z2ui5CciPanorama");
          rm.attr("role", "group");
          rm.attr("aria-roledescription", "360-degree photo");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.openEnd();

          rm.openStart("div", `${control.getId()}-view`);
          rm.class("z2ui5CciPanoView");
          rm.attr("tabindex", "0");
          rm.attr("aria-label", "360-degree photo: arrow keys turn it, plus and minus zoom");
          rm.openEnd();
          rm.close("div");

          rm.openStart("div");
          rm.class("z2ui5CciPanoBar");
          rm.attr("role", "toolbar");
          rm.openEnd();
          [
            ["in", "+", "Zoom in"],
            ["out", "−", "Zoom out"],
            ["left", "←", "Turn left"],
            ["right", "→", "Turn right"],
          ].forEach(([action, sign, label]) => {
            rm.openStart("button");
            rm.class("z2ui5CciPanoBtn");
            rm.attr("type", "button");
            rm.attr("data-action", action);
            rm.attr("title", label);
            rm.attr("aria-label", label);
            rm.openEnd();
            rm.text(sign);
            rm.close("button");
          });
          rm.close("div");
          rm.close("div");
        },
      },
    });
  },
);
