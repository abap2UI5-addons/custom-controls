// z2ui5_cci.cc.DocPreview - an attachment shown on the page, without a
// download: a Word document, a picture, a PDF, a text.
//
// `value` is the file as a data: URL or as plain base64 - what an ABAP app
// has of an attachment (an xstring through base64) - with `mimeType` and
// `fileName`; the kind is read from the MIME type, else from the extension
// of the name:
//   * .docx with docx-preview, which reads the file with JSZip and draws it
//     as HTML - pages, tables, pictures, headers and footers;
//   * pictures (PNG, JPEG, GIF, WebP, BMP, SVG) with Viewer.js - zoom, turn,
//     full screen; `items` ([{ NAME, MIME, VALUE }]) shows several as a
//     gallery. An SVG is drawn as an <img> only, so a script in it never runs;
//   * PDF by the browser's own viewer, in an <iframe> of a blob: URL - the
//     way sap.m.PDFViewer does it; where the browser has none (most phones)
//     a hint and the download instead;
//   * text, CSV, XML, JSON (indented) and HTML as preformatted text, never
//     as markup;
//   * anything else: name, size and a download button.
// A bar above names the file, its size and offers the download.
//
// `loaded` (kind) when the file is shown, `error` (message) when it cannot
// be - a broken file, a Content-Security-Policy that blocks what the kind
// needs. What that is, see the README: data: images, blob: frames for a
// PDF, <style> elements for a .docx.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/DocPreviewMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, DocPreviewMath, ThemeColor) => {
    "use strict";

    const M = DocPreviewMath;
    const c = ThemeColor.base;

    const el = (tag, styles = {}, textContent = undefined) => {
      const node = document.createElement(tag);
      Object.assign(node.style, styles);
      if (textContent !== undefined) node.textContent = textContent;
      return node;
    };

    return Control.extend("z2ui5_cci.cc.DocPreview", {
      metadata: {
        properties: {
          // the file: a data: URL, or base64 with mimeType
          value: { type: "string", defaultValue: "" },
          mimeType: { type: "string", defaultValue: "" },
          fileName: { type: "string", defaultValue: "" },
          // [{ NAME, MIME, VALUE }] - pictures shown as a gallery, when there
          // is no value
          items: { type: "object[]", defaultValue: [] },
          // the bar with the name, the size and the download
          showHeader: { type: "boolean", defaultValue: true },
          // what is shown without a file
          noDataText: { type: "string", defaultValue: "No document" },
          height: { type: "string", defaultValue: "400px" },
          width: { type: "string", defaultValue: "100%" },
          docxUrl: { type: "string", defaultValue: LibUrls.docxPreview },
          jszipUrl: { type: "string", defaultValue: LibUrls.jszip },
          viewerUrl: { type: "string", defaultValue: LibUrls.viewerJs },
          viewerCssUrl: { type: "string", defaultValue: LibUrls.viewerJsCss },
        },
        events: {
          // the file is shown; kind: docx, image, gallery, pdf, text, other
          loaded: { parameters: { kind: { type: "string" } } },
          error: { parameters: { message: { type: "string" } } },
        },
      },

      // ---- what is shown --------------------------------------------------

      // the file of `value`: { kind, mime, name, base64 } or null
      _file() {
        const content = M.parse(this.getValue());
        if (!content || !content.base64) return null;
        const mime = M.mimeOf(this.getMimeType(), this.getFileName(), content.mime);
        return { kind: M.kind(mime), mime, name: String(this.getFileName() || "").trim(), base64: content.base64 };
      },

      _body() {
        return document.getElementById(`${this.getId()}-body`);
      },

      _show() {
        const body = this._body();
        if (!body) return;
        this._clear();
        const token = (this._token = (this._token || 0) + 1);
        const current = () => token === this._token && !Util.isDestroyed(this);

        const file = this._file();
        if (!file) {
          const { images, skipped } = M.gallery(this.getItems());
          if (skipped.length) Util.logError(`DocPreview: items left out (no picture or no content): ${skipped.join(", ")}`);
          this._header(images.length ? `${images.length} pictures` : "", null);
          if (images.length) {
            this._gallery(body, images, current);
            return;
          }
          if (String(this.getValue() || "").trim()) this._fail(body, "The file is neither a data URL nor base64.");
          else this._message(body, this.getNoDataText());
          return;
        }
        this._header(file.name || file.mime, file);
        this._watchPolicy(file.kind, current);
        try {
          switch (file.kind) {
            case "docx":
              this._docx(body, file, current);
              break;
            case "image":
              this._gallery(body, [{ name: file.name, mime: file.mime, base64: file.base64 }], current, "image");
              break;
            case "pdf":
              this._pdf(body, file, current);
              break;
            case "text":
              this._text(body, file);
              break;
            default:
              this._other(body, file);
          }
        } catch (e) {
          this._fail(body, `The file cannot be shown: ${e.message || e}`, file);
        }
      },

      // the bar above: name, size, download
      _header(title, file) {
        const bar = document.getElementById(`${this.getId()}-header`);
        if (!bar) return;
        bar.textContent = "";
        const name = el("span", { flex: "1 1 auto", overflow: "hidden", textOverflow: "ellipsis", whiteSpace: "nowrap", fontWeight: "bold" }, title);
        name.title = title;
        bar.appendChild(name);
        if (!file) return;
        bar.appendChild(el("span", { color: c("label"), whiteSpace: "nowrap" }, M.humanSize(M.size(file.base64))));
        bar.appendChild(this._downloadButton(file));
      },

      _downloadButton(file) {
        const button = el("button", {
          font: "inherit",
          fontSize: "0.875rem",
          padding: "0.25rem 0.75rem",
          borderRadius: "0.375rem",
          cursor: "pointer",
          border: `1px solid ${c("buttonBorder")}`,
          background: c("button"),
          color: c("buttonText"),
          whiteSpace: "nowrap",
        }, "Download");
        button.type = "button";
        button.addEventListener("click", () => this._download(file));
        return button;
      },

      _download(file) {
        try {
          // octet-stream: the browser saves it and opens nothing
          const blob = new Blob([M.bytes(file.base64)], { type: "application/octet-stream" });
          const url = URL.createObjectURL(blob);
          const link = document.createElement("a");
          link.href = url;
          link.download = M.downloadName(file.name, file.mime);
          document.body.appendChild(link);
          link.click();
          link.remove();
          setTimeout(() => URL.revokeObjectURL(url), 60000);
        } catch (e) {
          Util.logError("DocPreview: download failed", e);
        }
      },

      _message(body, message) {
        body.appendChild(el("div", { padding: "1rem", color: c("label"), textAlign: "center" }, message));
      },

      _fail(body, message, file = null) {
        body.textContent = "";
        const box = el("div", { padding: "1rem", display: "flex", flexDirection: "column", gap: "0.75rem", alignItems: "flex-start" });
        box.appendChild(el("div", { color: ThemeColor.state("error") }, message));
        if (file) box.appendChild(this._downloadButton(file));
        body.appendChild(box);
        Util.logError(`DocPreview: ${message}`);
        this.fireError({ message });
      },

      // A Content-Security-Policy that blocks what a kind needs blocks it
      // silently - an empty frame, a picture that is not drawn. The browser
      // reports it on the document; the report becomes an error here.
      _watchPolicy(kind, current) {
        const needs = { image: ["img-src"], docx: ["img-src", "style-src"], pdf: ["frame-src", "child-src", "object-src"] }[kind];
        if (!needs || typeof document.addEventListener !== "function") return;
        this._policy = (e) => {
          if (!current()) return;
          const directive = String(e.effectiveDirective || e.violatedDirective || "");
          const blocked = String(e.blockedURI || "");
          if (!needs.some((name) => directive.startsWith(name))) return;
          if (!/^(data|blob|inline)/.test(blocked)) return;
          const message = `The Content-Security-Policy of the page blocks ${blocked.split(":")[0] || blocked}: in ${directive}, which this file needs.`;
          if (this._reported === message) return;
          this._reported = message;
          Util.logError(`DocPreview: ${message}`);
          this.fireError({ message });
        };
        document.addEventListener("securitypolicyviolation", this._policy);
      },

      // ---- the kinds ------------------------------------------------------

      _text(body, file) {
        const content = M.pretty(M.decodeText(M.bytes(file.base64)), file.mime);
        const pre = el("pre", {
          margin: "0",
          padding: "0.75rem 1rem",
          fontFamily: "var(--sapFontFamilyMono, monospace)",
          fontSize: "0.8125rem",
          whiteSpace: "pre",
          tabSize: "8",
          color: c("text"),
        }, content);
        body.appendChild(pre);
        this.fireLoaded({ kind: "text" });
      },

      _other(body, file) {
        const box = el("div", { padding: "1.5rem", display: "flex", flexDirection: "column", gap: "0.5rem", alignItems: "center", textAlign: "center" });
        box.appendChild(el("div", { fontWeight: "bold", wordBreak: "break-all" }, file.name || "file"));
        box.appendChild(el("div", { color: c("label") }, `${file.mime} - ${M.humanSize(M.size(file.base64))}`));
        box.appendChild(el("div", { color: c("label") }, "This kind of file cannot be shown here."));
        box.appendChild(this._downloadButton(file));
        body.appendChild(box);
        this.fireLoaded({ kind: "other" });
      },

      _pdf(body, file, current) {
        // a browser without a PDF viewer of its own (phones) draws nothing in
        // a frame; navigator.pdfViewerEnabled says so where it is known
        if (typeof navigator !== "undefined" && navigator.pdfViewerEnabled === false) {
          const box = el("div", { padding: "1.5rem", display: "flex", flexDirection: "column", gap: "0.75rem", alignItems: "center", textAlign: "center" });
          box.appendChild(el("div", {}, "This browser cannot show a PDF inside the page."));
          box.appendChild(this._downloadButton(file));
          body.appendChild(box);
          this.fireLoaded({ kind: "other" });
          return;
        }
        // the blob says application/pdf, so the browser hands it to its PDF
        // viewer and never reads it as a page of its own
        const url = URL.createObjectURL(new Blob([M.bytes(file.base64)], { type: "application/pdf" }));
        this._urls.push(url);
        const frame = el("iframe", { width: "100%", height: "100%", border: "0", display: "block" });
        frame.title = file.name || "PDF";
        frame.addEventListener("load", () => {
          if (current()) this.fireLoaded({ kind: "pdf" });
        });
        frame.src = url;
        body.appendChild(frame);
      },

      _gallery(body, images, current, kind = "gallery") {
        Util.loadStyle(this.getViewerCssUrl()).catch((e) => Util.logError("DocPreview: Viewer.js stylesheet not available", e));
        const holder = el("div", { width: "100%", height: "100%", position: "relative" });
        const list = el("ul", { display: "none", margin: "0", padding: "0" });
        images.forEach((image) => {
          const item = el("li");
          const img = el("img");
          img.alt = image.name;
          // a picture in an <img>: an SVG's scripts and links never run
          img.src = M.dataUrl(image.mime, image.base64);
          item.appendChild(img);
          list.appendChild(item);
        });
        holder.appendChild(list);
        body.appendChild(holder);
        Util.loadScript(this.getViewerUrl(), () => typeof window.Viewer === "function")
          .then(() => {
            if (!current()) return;
            const several = images.length > 1;
            this._viewer = new window.Viewer(list, {
              inline: true,
              navbar: several,
              title: [1, (image) => image.alt],
              backdrop: true,
              button: true,
              tooltip: true,
              transition: false,
              keyboard: true,
              toolbar: {
                zoomIn: 1,
                zoomOut: 1,
                oneToOne: 1,
                reset: 1,
                prev: several ? 1 : 0,
                play: 0,
                next: several ? 1 : 0,
                rotateLeft: 1,
                rotateRight: 1,
                flipHorizontal: 0,
                flipVertical: 0,
              },
              viewed: () => {
                if (current() && !this._viewed) {
                  this._viewed = true;
                  this.fireLoaded({ kind });
                }
              },
            });
          })
          .catch((e) => {
            if (current()) this._fail(body, `The picture viewer is not available: ${e.message || e}`);
          });
      },

      _docx(body, file, current) {
        const page = el("div", { background: "var(--sapBackgroundColor,#f7f7f7)", minHeight: "100%" });
        // the <style> elements docx-preview writes, inside the control
        const styles = el("div");
        body.appendChild(styles);
        body.appendChild(page);
        this._message(page, "Loading ...");
        Util.loadScript(this.getJszipUrl(), () => typeof window.JSZip === "function")
          .then(() => Util.loadScript(this.getDocxUrl(), () => Boolean(window.docx && typeof window.docx.renderAsync === "function")))
          .then(() => {
            if (!current()) return undefined;
            page.textContent = "";
            return window.docx
              .renderAsync(M.bytes(file.base64), page, styles, {
                className: "docx",
                inWrapper: true,
                breakPages: true,
                // the fonts of a document are left out: they would need
                // font-src data:, and the page's fonts read just as well
                ignoreFonts: true,
                // pictures as data: URLs rather than blob: ones
                useBase64URL: true,
                // an HTML part of a document would be a frame with its markup
                renderAltChunks: false,
                renderComments: false,
                renderChanges: false,
                experimental: false,
              })
              .then(() => {
                if (!current()) return;
                // the pages on the theme's background; a page wider than
                // the control scrolls, instead of being cut off on the left
                // by the centring of the wrapper
                page.querySelectorAll(".docx-wrapper").forEach((wrapper) => {
                  wrapper.style.background = "var(--sapBackgroundColor,#f7f7f7)";
                  wrapper.style.minWidth = "fit-content";
                  wrapper.style.padding = "1rem 1rem 0";
                });
                // a link may stay a link to the web, a mail or the document
                page.querySelectorAll("a[href]").forEach((link) => {
                  const href = M.safeHref(link.getAttribute("href"));
                  if (!href) link.removeAttribute("href");
                  else if (!href.startsWith("#")) {
                    link.target = "_blank";
                    link.rel = "noopener noreferrer";
                  }
                });
                this.fireLoaded({ kind: "docx" });
              });
          })
          .catch((e) => {
            if (current()) this._fail(body, `The document cannot be shown: ${e.message || e}`, file);
          });
      },

      // ---- life cycle -----------------------------------------------------

      _clear() {
        if (this._viewer) {
          try {
            this._viewer.destroy();
          } catch (e) {
            // a viewer whose element is gone already
          }
          this._viewer = null;
        }
        (this._urls || []).forEach((url) => URL.revokeObjectURL(url));
        this._urls = [];
        if (this._policy) document.removeEventListener("securitypolicyviolation", this._policy);
        this._policy = null;
        this._reported = "";
        this._viewed = false;
        const body = this._body();
        if (body) body.textContent = "";
      },

      // the same pictures again - a roundtrip that sends the table back -
      // are not shown anew
      setItems(value) {
        const same = JSON.stringify(value || []) === JSON.stringify(this.getItems() || []);
        this.setProperty("items", value, same);
        return this;
      },

      onBeforeRendering() {
        this._clear();
      },

      onAfterRendering() {
        this._show();
      },

      exit() {
        this._token = (this._token || 0) + 1;
        this._clear();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.class("z2ui5CciDocPreview");
          rm.attr("role", "document");
          rm.style("display", "flex");
          rm.style("flex-direction", "column");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.style("box-sizing", "border-box");
          rm.style("border", `1px solid ${c("border")}`);
          rm.style("border-radius", "0.25rem");
          rm.style("background", c("surface"));
          rm.style("color", c("text"));
          rm.style("font-size", "0.875rem");
          rm.style("overflow", "hidden");
          rm.openEnd();

          rm.openStart("div", `${control.getId()}-header`);
          rm.style("display", control.getShowHeader() ? "flex" : "none");
          rm.style("align-items", "center");
          rm.style("gap", "0.75rem");
          rm.style("flex", "none");
          rm.style("padding", "0.375rem 0.75rem");
          rm.style("border-bottom", `1px solid ${c("border")}`);
          rm.style("background", c("background"));
          rm.openEnd();
          rm.close("div");

          rm.openStart("div", `${control.getId()}-body`);
          rm.style("flex", "1 1 auto");
          rm.style("min-height", "0");
          rm.style("overflow", "auto");
          rm.style("position", "relative");
          rm.openEnd();
          rm.close("div");

          rm.close("div");
        },
      },
    });
  },
);
