// z2ui5_cci.cc.ImageCrop - a picture picked or taken, cut to size and made
// small, with Cropper.js 2 and Compressor.js.
//
// The photo of an employee for the badge, of a damaged part for a
// complaint, of a delivery note, of a meter reading: the user picks a
// picture or takes one with the camera of the phone, moves and resizes the
// frame over it (with the mouse, a finger or the arrow keys), turns it if
// needed, and applies. The cut-out is made at most maxWidth x maxHeight
// pixels, in JPEG, PNG or WebP of the given quality - and when maxBytes is
// set, lower qualities and then smaller sizes are tried until it fits. The
// result is written back into the bound value as a data URL
// (data:image/jpeg;base64,...) and `change` is raised with its size.
//
// Nothing leaves the browser before that, and nothing is requested: the
// picture is read from the file the user chose and shown through an object
// URL (blob:), the bound value only when it is a data URL of a picture - an
// http(s) URL is never requested. Cropper.js keeps its styles in the shadow
// roots of its elements (no stylesheet, no 'unsafe-inline'); Compressor.js
// draws the picture from a blob: URL. So a page needs img-src blob:.
//
// The buttons and the frame take the colours of the UI5 theme.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/ImageCropMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, ImageCropMath, ThemeColor) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-image-crop-style";
    const CSS = `
.z2ui5CciImageCrop{box-sizing:border-box;display:flex;flex-direction:column;gap:.5rem;font-family:var(--sapFontFamily,Arial,Helvetica,sans-serif);
font-size:var(--sapFontSize,.875rem);color:var(--sapTextColor,#32363a)}
.z2ui5CciImageCropStage{position:relative;flex:1 1 auto;min-height:12rem;box-sizing:border-box;overflow:hidden;display:flex;align-items:center;justify-content:center;
background:var(--sapField_Background,#fff);border:1px dashed var(--sapField_BorderColor,#89919a);border-radius:var(--sapElement_BorderCornerRadius,.25rem)}
.z2ui5CciImageCropStage cropper-canvas{width:100%;height:100%;position:absolute;inset:0}
.z2ui5CciImageCropStage img{max-width:100%;max-height:100%;object-fit:contain;display:block}
.z2ui5CciImageCropNote{padding:1rem;text-align:center;color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciImageCropError{color:var(--sapNegativeTextColor,#bb0000)}
.z2ui5CciImageCropBar{display:flex;flex-wrap:wrap;gap:.25rem;align-items:center}
.z2ui5CciImageCropBar .z2ui5CciImageCropInfo{margin-inline-start:auto;font-size:var(--sapFontSmallSize,.75rem);color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciImageCropBtn{min-height:2.25rem;padding:0 .75rem;cursor:pointer;border-radius:var(--sapButton_BorderCornerRadius,.25rem);font:inherit;
background:var(--sapButton_Background,#fff);border:1px solid var(--sapButton_BorderColor,#0854a0);color:var(--sapButton_TextColor,#0854a0)}
.z2ui5CciImageCropBtn:hover{background:var(--sapButton_Hover_Background,#ebf5fe)}
.z2ui5CciImageCropBtn:focus-visible{outline:2px dotted var(--sapContent_FocusColor,#000);outline-offset:-4px}
.z2ui5CciImageCropBtn[disabled]{opacity:.5;cursor:default}
.z2ui5CciImageCropEmph{background:var(--sapButton_Emphasized_Background,#0a6ed1);border-color:var(--sapButton_Emphasized_BorderColor,#0a6ed1);
color:var(--sapButton_Emphasized_TextColor,#fff)}
.z2ui5CciImageCropEmph:hover{background:var(--sapButton_Emphasized_Hover_Background,#085caf)}
.z2ui5CciImageCropFile{position:absolute;width:1px;height:1px;opacity:0;overflow:hidden;pointer-events:none}
.z2ui5CciImageCropLive{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0);white-space:nowrap}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    // base64 -> Blob, without fetch( ) of the data URL (connect-src)
    function blobOf(picture) {
      const binary = atob(picture.base64);
      const bytes = new Uint8Array(binary.length);
      for (let i = 0; i < binary.length; i += 1) bytes[i] = binary.charCodeAt(i);
      return new Blob([bytes], { type: picture.type });
    }

    const readDataUrl = (blob) =>
      new Promise((resolve, reject) => {
        const reader = new FileReader();
        reader.onload = () => resolve(String(reader.result));
        reader.onerror = () => reject(reader.error || new Error("the picture could not be read"));
        reader.readAsDataURL(blob);
      });

    const toBlob = (canvas) =>
      new Promise((resolve, reject) =>
        canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error("the cut-out could not be drawn"))), "image/png"),
      );

    const kb = (bytes) => (bytes >= 1048576 ? `${(bytes / 1048576).toFixed(1)} MB` : `${Math.max(1, Math.round(bytes / 1024))} KB`);

    return Control.extend("z2ui5_cci.cc.ImageCrop", {
      metadata: {
        properties: {
          // the picture as a data URL - bind it two-way: the result is
          // written back; a data URL of a picture from ABAP is shown
          value: { type: "string", defaultValue: "" },
          // width to height of the frame: 1, 4:3, 16/9 ...; empty: free
          aspectRatio: { type: "string", defaultValue: "" },
          // the largest cut-out in pixels; 0: as large as the picture is
          maxWidth: { type: "int", defaultValue: 1024 },
          maxHeight: { type: "int", defaultValue: 1024 },
          // the largest result in bytes; 0: no limit
          maxBytes: { type: "int", defaultValue: 0 },
          // image/jpeg (default), image/png or image/webp
          mimeType: { type: "string", defaultValue: "image/jpeg" },
          // 0.1 to 1, for JPEG and WebP
          quality: { type: "float", defaultValue: 0.85 },
          // on a phone: environment (the camera at the back), user (the one
          // at the front); empty: the phone asks for camera or gallery
          capture: { type: "string", defaultValue: "" },
          editable: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "24rem" },
          libUrl: { type: "string", defaultValue: LibUrls.cropper },
          compressorUrl: { type: "string", defaultValue: LibUrls.compressor },
        },
        events: {
          // a cut-out was applied and written into value: its bytes, pixels
          // and type
          change: {
            parameters: {
              size: { type: "int" },
              width: { type: "int" },
              height: { type: "int" },
              type: { type: "string" },
            },
          },
        },
      },

      init() {
        // the picture being cut: { url (object URL), name }
        this._source = null;
        // the object URL of the value as it is shown
        this._shownUrl = "";
        this._shownValue = undefined;
        this._busy = false;
        this._message = "";
      },

      _el(suffix) {
        return document.getElementById(`${this.getId()}-${suffix}`);
      },

      _announce(text) {
        const live = this._el("live");
        if (live) live.textContent = text;
      },

      setValue(value) {
        this.setProperty("value", value, true);
        // a new picture from the server: shown, unless one is being cut
        if (!this._source) this._showValue();
        return this;
      },

      // --- the stage ---------------------------------------------------------

      _showValue() {
        const stage = this._el("stage");
        if (!stage) return;
        const value = this.getValue();
        if (this._shownValue === value && stage.querySelector("img")) return;
        this._revokeShown();
        this._shownValue = value;
        const picture = ImageCropMath.picture(value);
        if (!picture) {
          if (String(value || "").trim()) Util.logError(`ImageCrop (${this.getId()}): value is not a data URL of a picture - not shown, not requested`);
          this._note(stage, this.getEditable() ? "No picture yet - choose one or take a photo." : "No picture.", false);
          this._updateInfo();
          return;
        }
        this._shownUrl = URL.createObjectURL(blobOf(picture));
        const img = document.createElement("img");
        img.alt = "The picture";
        img.src = this._shownUrl;
        stage.replaceChildren(img);
        this._updateInfo();
      },

      _note(stage, text, error) {
        const note = document.createElement("div");
        note.className = error ? "z2ui5CciImageCropNote z2ui5CciImageCropError" : "z2ui5CciImageCropNote";
        if (error) note.setAttribute("role", "alert");
        note.textContent = text;
        stage.replaceChildren(note);
      },

      _updateInfo() {
        const info = this._el("info");
        if (!info) return;
        const picture = ImageCropMath.picture(this.getValue());
        info.textContent = this._message || (picture && !this._source ? kb(ImageCropMath.bytesOf(picture.base64)) : "");
      },

      _revokeShown() {
        if (this._shownUrl) URL.revokeObjectURL(this._shownUrl);
        this._shownUrl = "";
        this._shownValue = undefined;
      },

      _revokeSource() {
        if (this._source) URL.revokeObjectURL(this._source.url);
        this._source = null;
      },

      // the elements of Cropper.js over the picture being cut
      _showCropper() {
        const stage = this._el("stage");
        if (!stage || !this._source) return;
        const make = (tag, attrs = {}) => {
          const node = document.createElement(tag);
          Object.entries(attrs).forEach(([name, value]) => node.setAttribute(name, value));
          return node;
        };
        const accent = ThemeColor.resolve(ThemeColor.base("selected"), stage) || "#0854a0";
        const canvas = make("cropper-canvas");
        const image = make("cropper-image", { src: this._source.url, alt: "The picture to cut", rotatable: "", scalable: "", translatable: "" });
        const shade = make("cropper-shade", { hidden: "" });
        const select = make("cropper-handle", { action: "select", plain: "" });
        const selection = make("cropper-selection", {
          movable: "",
          resizable: "",
          keyboard: "",
          outlined: "",
          tabindex: "0",
          "aria-label": "The cut-out: move it with the arrow keys",
          "theme-color": accent,
        });
        const ratio = ImageCropMath.ratio(this.getAspectRatio());
        if (Number.isFinite(ratio)) selection.setAttribute("aspect-ratio", String(ratio));
        selection.append(
          make("cropper-grid", { role: "grid", bordered: "", covered: "" }),
          make("cropper-crosshair", { centered: "" }),
          make("cropper-handle", { action: "move", "theme-color": "rgba(255, 255, 255, 0.35)" }),
          ...["n", "e", "s", "w", "ne", "nw", "se", "sw"].map((d) => make("cropper-handle", { action: `${d}-resize`, "theme-color": accent })),
        );
        canvas.append(image, shade, select, selection);
        stage.replaceChildren(canvas);
        this._image = image;
        this._selection = selection;
        // the frame stays on the picture
        selection.addEventListener("change", (event) => {
          const bounds = this._bounds();
          if (bounds && !ImageCropMath.inside(event.detail, bounds)) event.preventDefault();
        });
        image.$ready().then(() => {
          if (this._image !== image) return;
          this._fit();
          selection.focus({ preventScroll: true });
        }).catch((e) => {
          Util.logError("ImageCrop: the picture could not be read", e);
          this._cancel("The file is not a picture that can be shown.");
        });
      },

      // where the picture is on the stage, as the selection counts
      _bounds() {
        const image = this._image;
        const img = image && image.$image;
        const canvas = image && image.parentElement;
        if (!img || !img.naturalWidth || !canvas) return null;
        return ImageCropMath.shown(image.getBoundingClientRect(), canvas.getBoundingClientRect(), image.$getTransform());
      },

      // the picture fitted into the stage, the frame centred on it
      _fit() {
        if (!this._image || !this._selection) return;
        this._image.$center("contain");
        const bounds = this._bounds();
        if (!bounds) return;
        const frame = ImageCropMath.centred(bounds, ImageCropMath.ratio(this.getAspectRatio()));
        this._selection.$change(frame.x, frame.y, frame.width, frame.height);
      },

      _rotate(degrees) {
        if (!this._image) return;
        this._image.$rotate(`${degrees}deg`);
        this._fit();
        this._announce(`Turned by ${degrees} degrees`);
      },

      _reset() {
        if (!this._image) return;
        this._image.$resetTransform();
        this._fit();
      },

      // --- picking, applying -------------------------------------------------

      _pick() {
        const input = this._el("file");
        if (input) input.click();
      },

      _onFile(event) {
        const file = event.target.files && event.target.files[0];
        event.target.value = "";
        if (!file) return;
        if (!/^image\//.test(file.type)) {
          this._message = "";
          const stage = this._el("stage");
          if (stage) this._note(stage, `${file.name} is not a picture.`, true);
          return;
        }
        this._revokeSource();
        this._source = { url: URL.createObjectURL(file), name: file.name };
        this._message = "";
        this.invalidate();
      },

      _edit() {
        const picture = ImageCropMath.picture(this.getValue());
        if (!picture) return;
        this._revokeSource();
        this._source = { url: URL.createObjectURL(blobOf(picture)), name: "picture" };
        this._message = "";
        this.invalidate();
      },

      _cancel(message) {
        this._revokeSource();
        this._image = null;
        this._selection = null;
        this._message = "";
        this.invalidate();
        if (message) this._error = message;
      },

      _remove() {
        this.setProperty("value", "", true);
        this._message = "";
        this._showValue();
        this.fireChange({ size: 0, width: 0, height: 0, type: "" });
        this._announce("Picture removed");
      },

      // the cut-out: drawn as large as it is in the picture (within the
      // maximum), then made small by Compressor.js until it fits
      async _apply() {
        const selection = this._selection;
        const bounds = this._bounds();
        if (!selection || !bounds || this._busy) return;
        this._setBusy(true);
        try {
          const mimeType = ImageCropMath.type(this.getMimeType());
          const size = ImageCropMath.outputSize(selection.width, selection.height, bounds.scale, this.getMaxWidth(), this.getMaxHeight());
          const canvas = await selection.$toCanvas({ width: size.width, height: size.height });
          const png = await toBlob(canvas);
          const plan = ImageCropMath.attempts({ ...size, quality: this.getQuality(), mimeType, maxBytes: this.getMaxBytes() });
          let result = null;
          for (const step of plan) {
            result = await this._compress(png, step, mimeType);
            if (!(this.getMaxBytes() > 0) || result.blob.size <= this.getMaxBytes()) break;
          }
          if (Util.isDestroyed(this)) return;
          const value = await readDataUrl(result.blob);
          const fits = !(this.getMaxBytes() > 0) || result.blob.size <= this.getMaxBytes();
          this._revokeSource();
          this._image = null;
          this._selection = null;
          this.setProperty("value", value, true);
          this._message = fits ? "" : `${kb(result.blob.size)} - smaller than this it does not get`;
          this.invalidate();
          this._announce(`Picture applied, ${result.width} by ${result.height} pixels, ${kb(result.blob.size)}`);
          this.fireChange({ size: result.blob.size, width: result.width, height: result.height, type: result.blob.type });
        } catch (e) {
          Util.logError("ImageCrop: the picture could not be made", e);
          const stage = this._el("stage");
          this._message = "The picture could not be made.";
          this._updateInfo();
          if (stage && !this._selection) this._note(stage, this._message, true);
        } finally {
          this._setBusy(false);
        }
      },

      _compress(blob, step, mimeType) {
        return new Promise((resolve, reject) => {
          // eslint-disable-next-line no-new
          new window.Compressor(blob, {
            quality: step.quality,
            maxWidth: step.width,
            maxHeight: step.height,
            mimeType,
            // the cut-out is a PNG of the canvas: never "keep the original"
            strict: false,
            convertSize: Infinity,
            checkOrientation: false,
            success: (out) => {
              const image = new Image();
              const url = URL.createObjectURL(out);
              image.onload = () => {
                URL.revokeObjectURL(url);
                resolve({ blob: out, width: image.naturalWidth, height: image.naturalHeight });
              };
              image.onerror = () => {
                URL.revokeObjectURL(url);
                resolve({ blob: out, width: step.width, height: step.height });
              };
              image.src = url;
            },
            error: reject,
          });
        });
      },

      _setBusy(busy) {
        this._busy = busy;
        const root = this.getDomRef();
        if (!root) return;
        root.setAttribute("aria-busy", String(busy));
        root.querySelectorAll("button").forEach((button) => {
          button.disabled = busy;
        });
        if (busy) this._announce("Making the picture");
      },

      onclick(event) {
        const button = event.target.closest ? event.target.closest("button[data-action]") : null;
        if (!button || button.disabled || !this.getDomRef().contains(button)) return;
        const action = button.getAttribute("data-action");
        if (action === "pick") this._pick();
        else if (action === "edit") this._edit();
        else if (action === "remove") this._remove();
        else if (action === "left") this._rotate(-90);
        else if (action === "right") this._rotate(90);
        else if (action === "reset") this._reset();
        else if (action === "cancel") this._cancel();
        else if (action === "apply") this._apply();
      },

      onAfterRendering() {
        ensureStyle();
        const input = this._el("file");
        if (input) input.onchange = (event) => this._onFile(event);
        if (!this._source) {
          this._image = null;
          this._selection = null;
          this._shownValue = undefined;
          this._showValue();
          if (this._error) {
            const stage = this._el("stage");
            if (stage) this._note(stage, this._error, true);
            this._error = "";
          }
          return;
        }
        const stage = this._el("stage");
        if (stage) this._note(stage, "Loading ...", false);
        Promise.all([
          Util.loadScript(this.getLibUrl(), () => typeof window.Cropper !== "undefined"),
          Util.loadScript(this.getCompressorUrl(), () => typeof window.Compressor === "function"),
        ])
          .then(() => {
            if (Util.isDestroyed(this) || !this._source) return;
            this._showCropper();
          })
          .catch((e) => {
            Util.logError("ImageCrop: library not available", e);
            if (stage) this._note(stage, "The picture cannot be cut: its library did not load.", true);
          });
      },

      exit() {
        this._revokeSource();
        this._revokeShown();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          const id = control.getId();
          const editable = control.getEditable();
          const cutting = Boolean(control._source);
          const has = Boolean(ImageCropMath.picture(control.getValue()));
          rm.openStart("div", control);
          rm.class("z2ui5CciImageCrop");
          rm.attr("role", "group");
          rm.attr("aria-label", "Picture");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.openEnd();

          rm.openStart("div", `${id}-stage`);
          rm.class("z2ui5CciImageCropStage");
          rm.openEnd();
          rm.close("div");

          rm.openStart("div");
          rm.class("z2ui5CciImageCropBar");
          rm.attr("role", "toolbar");
          rm.openEnd();
          const button = (action, text, emphasized) => {
            rm.openStart("button");
            rm.class("z2ui5CciImageCropBtn");
            if (emphasized) rm.class("z2ui5CciImageCropEmph");
            rm.attr("type", "button");
            rm.attr("data-action", action);
            rm.openEnd();
            rm.text(text);
            rm.close("button");
          };
          if (cutting) {
            button("left", "↶ Turn left");
            button("right", "Turn right ↷");
            button("reset", "Reset");
            button("cancel", "Cancel");
            button("apply", "Apply", true);
          } else if (editable) {
            button("pick", has ? "Another picture" : "Choose or take a picture", !has);
            if (has) {
              button("edit", "Cut again");
              button("remove", "Remove");
            }
          }
          rm.openStart("span", `${id}-info`);
          rm.class("z2ui5CciImageCropInfo");
          rm.openEnd();
          rm.close("span");
          rm.close("div");

          rm.voidStart("input", `${id}-file`);
          rm.class("z2ui5CciImageCropFile");
          rm.attr("type", "file");
          rm.attr("accept", "image/*");
          rm.attr("tabindex", "-1");
          rm.attr("aria-hidden", "true");
          if (control.getCapture()) rm.attr("capture", control.getCapture());
          rm.voidEnd();

          rm.openStart("div", `${id}-live`);
          rm.class("z2ui5CciImageCropLive");
          rm.attr("aria-live", "polite");
          rm.openEnd();
          rm.close("div");
          rm.close("div");
        },
      },
    });
  },
);
