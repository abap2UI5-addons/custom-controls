// z2ui5_cci.cc.Diagram - a diagram drawn by mermaid from its text: a
// flowchart, a sequence, a state machine, a class or ER model, a Gantt, a
// pie, a mind map, a timeline.
//
// The order-to-cash process of a company, the states of a document, the
// tables of an app, the plan of a project: ABAP writes the diagram as
// mermaid text and the control draws it in the colours and the font of the
// UI5 theme. A press on a node of a flowchart, a class, a state or an
// entity (or Enter on it) raises nodePress with its key - for example to
// show the document behind a step.
//
// mermaid draws with securityLevel "strict": the text of a label is text,
// a click directive of the diagram is not run, a link is cleaned. What of
// the SVG would request anything - a picture of another host, a url( ) in
// its CSS - is dropped; an image shape with a picture of another host is
// not drawn at all, so nothing is requested. mermaid writes style attributes into the SVG and
// sets them while it draws; the control hands them over through the CSSOM
// and the SVG's stylesheet as a constructed stylesheet, so a page needs no
// style-src 'unsafe-inline'. A label with $$ math $$ is drawn by the KaTeX
// of this repository, as MathML.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/DiagramMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, DiagramMath, ThemeColor) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-diagram-style";
    const CSS = `
.z2ui5CciDiagram{box-sizing:border-box;overflow:auto;position:relative}
.z2ui5CciDiagram svg{display:block;margin:0 auto;height:auto}
.z2ui5CciDiagram g.z2ui5CciDiagramNode{cursor:pointer}
.z2ui5CciDiagram g.z2ui5CciDiagramNode:focus{outline:none}
.z2ui5CciDiagram g.z2ui5CciDiagramNode:focus-visible>*:first-child{stroke:var(--sapContent_FocusColor,#000)!important;stroke-width:2px!important;stroke-dasharray:4 2}
.z2ui5CciDiagramNote{padding:1rem;color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciDiagramError{color:var(--sapNegativeTextColor,#bb0000);white-space:pre-wrap;font-family:var(--sapContent_MonospaceFontFamily,monospace)}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    // mermaid draws one diagram at a time: it is configured globally
    let queue = Promise.resolve();
    let drawn = 0;

    const STAMP = "data-z2ui5-style";

    // HTML with style attributes as HTML without them, and the styles: each
    // element that had one is stamped with the index of its style. Parsed
    // in a document of its own, where no policy applies and nothing runs.
    function unstyle(html) {
      const parsed = new DOMParser().parseFromString(`<!doctype html><body>${html}`, "text/html");
      const styles = [];
      parsed.body.querySelectorAll("img, image").forEach((el) => {
        if (PICTURE.some((name) => el.hasAttribute(name) && !pictureAllowed(el.getAttribute(name)))) el.remove();
      });
      parsed.body.querySelectorAll("[style]").forEach((el) => {
        el.setAttribute(STAMP, String(styles.length));
        styles.push(el.getAttribute("style"));
        el.removeAttribute("style");
      });
      return { html: parsed.body.innerHTML, styles };
    }

    // the names that make an img or an SVG image load its picture
    const PICTURE = ["src", "href", "xlink:href"];
    const pictureAllowed = (value) => DiagramMath.urlAllowed(value, window.location.origin, "picture");
    const isPicture = (el, name) =>
      (el.localName === "img" || el.localName === "image") && PICTURE.includes(String(name).toLowerCase());
    const refuse = () => {
      throw new Error("A picture from another host is not loaded.");
    };

    // the stamped elements under root (and root) styled through the CSSOM
    function restyle(root, styles, clean = (css) => css) {
      const els = [...root.querySelectorAll(`[${STAMP}]`)];
      if (root.hasAttribute && root.hasAttribute(STAMP)) els.unshift(root);
      els.forEach((el) => {
        el.style.cssText = clean(styles[Number(el.getAttribute(STAMP))] ?? "");
        el.removeAttribute(STAMP);
      });
    }

    // While mermaid draws, a style attribute it sets - with setAttribute or
    // in HTML it writes with innerHTML - is set through the CSSOM instead:
    // the same style, which a Content-Security-Policy without
    // 'unsafe-inline' does not block. A picture mermaid would load (the
    // image shape, an <img> in a label) must come from the page's own
    // origin, else drawing stops before anything is requested.
    async function withStyleThroughCssom(work) {
      const proto = Element.prototype;
      const set = proto.setAttribute;
      const setNS = proto.setAttributeNS;
      const inner = Object.getOwnPropertyDescriptor(proto, "innerHTML");
      const src = Object.getOwnPropertyDescriptor(HTMLImageElement.prototype, "src");
      Object.defineProperty(HTMLImageElement.prototype, "src", {
        configurable: true,
        enumerable: src.enumerable,
        get() {
          return src.get.call(this);
        },
        set(value) {
          if (!pictureAllowed(value)) refuse();
          src.set.call(this, value);
        },
      });
      proto.setAttribute = function setAttribute(name, value) {
        if (isPicture(this, name) && !pictureAllowed(value)) refuse();
        if (String(name).toLowerCase() === "style" && this.style) {
          this.style.cssText = String(value);
          return undefined;
        }
        return set.call(this, name, value);
      };
      proto.setAttributeNS = function setAttributeNS(ns, name, value) {
        if (isPicture(this, String(name).replace(/^.*:/, "")) && !pictureAllowed(value)) refuse();
        if (!ns && String(name).toLowerCase() === "style" && this.style) {
          this.style.cssText = String(value);
          return undefined;
        }
        return setNS.call(this, ns, name, value);
      };
      Object.defineProperty(proto, "innerHTML", {
        configurable: true,
        enumerable: inner.enumerable,
        get() {
          return inner.get.call(this);
        },
        set(value) {
          const text = String(value ?? "");
          if (!/\sstyle\s*=|<img/i.test(text)) {
            inner.set.call(this, text);
            return;
          }
          const { html, styles } = unstyle(text);
          inner.set.call(this, html);
          restyle(this, styles);
        },
      });
      try {
        return await work();
      } finally {
        proto.setAttribute = set;
        proto.setAttributeNS = setNS;
        Object.defineProperty(proto, "innerHTML", inner);
        Object.defineProperty(HTMLImageElement.prototype, "src", src);
      }
    }

    const LINKS = ["href", "xlink:href"];

    return Control.extend("z2ui5_cci.cc.Diagram", {
      metadata: {
        properties: {
          // the diagram as mermaid text
          source: { type: "string", defaultValue: "" },
          width: { type: "string", defaultValue: "100%" },
          // empty: as high as the diagram
          height: { type: "string", defaultValue: "" },
          libUrl: { type: "string", defaultValue: LibUrls.mermaid },
          katexUrl: { type: "string", defaultValue: LibUrls.katex },
        },
        events: {
          // a node was pressed: key is its id in the diagram text
          nodePress: { parameters: { key: { type: "string" } } },
          // the text is no diagram mermaid can draw: message says why
          error: { parameters: { message: { type: "string" } } },
        },
      },

      init() {
        this._sheet = null;
        this._ticket = 0;
        this._svgId = "";
      },

      _el(suffix) {
        return document.getElementById(`${this.getId()}-${suffix}`);
      },

      setSource(value) {
        const before = this.getSource();
        this.setProperty("source", value, true);
        if (value !== before && this._el("host")) this._draw();
        return this;
      },

      _note(text, error) {
        const host = this._el("host");
        if (!host) return;
        const note = document.createElement("div");
        note.className = error ? "z2ui5CciDiagramNote z2ui5CciDiagramError" : "z2ui5CciDiagramNote";
        if (error) note.setAttribute("role", "alert");
        note.textContent = text;
        host.replaceChildren(note);
      },

      _dropSheet() {
        if (this._sheet && document.adoptedStyleSheets) {
          document.adoptedStyleSheets = document.adoptedStyleSheets.filter((s) => s !== this._sheet);
        }
        this._sheet = null;
      },

      _config(host) {
        const resolve = (name, fallback) => ThemeColor.resolve(`var(${name},${fallback})`, host);
        const font = ThemeColor.resolve("var(--sapFontFamily,Arial,Helvetica,sans-serif)", host);
        return {
          startOnLoad: false,
          securityLevel: "strict",
          theme: "base",
          themeVariables: DiagramMath.themeVariables(resolve, font),
          fontFamily: font,
          // ELK, mermaid 12's default, is not part of lib/mermaid.js (see
          // tools/libs.json): dagre lays out instead
          layout: "dagre",
          state: { layout: "dagre" },
          suppressErrorRendering: true,
          // what a diagram may not set for itself in its front matter or an
          // %%{init}%% directive: the safety, and the theme
          secure: ["secure", "securityLevel", "startOnLoad", "maxTextSize", "suppressErrorRendering", "maxEdges", "theme", "themeVariables", "themeCSS", "fontFamily", "darkMode", "layout"],
        };
      },

      _draw() {
        const host = this._el("host");
        if (!host) return;
        const ticket = (this._ticket += 1);
        const source = String(this.getSource() ?? "").trim();
        if (!source) {
          this._dropSheet();
          this._note("No diagram.", false);
          return;
        }
        const scripts = [Util.loadScript(this.getLibUrl(), () => typeof window.z2ui5CciMermaid?.default?.render === "function")];
        if (DiagramMath.hasMath(source)) scripts.push(Util.loadScript(this.getKatexUrl(), () => typeof window.katex !== "undefined"));
        queue = queue
          .then(() => Promise.all(scripts))
          .then(async () => {
            if (Util.isDestroyed(this) || ticket !== this._ticket || this._el("host") !== host) return;
            const mermaid = window.z2ui5CciMermaid.default;
            drawn += 1;
            const svgId = `z2ui5CciDiagram${drawn}`;
            let svg;
            try {
              svg = await withStyleThroughCssom(async () => {
                mermaid.initialize(this._config(host));
                return (await mermaid.render(svgId, source)).svg;
              });
            } catch (e) {
              // mermaid leaves its scratch element behind after an error
              document.getElementById(`d${svgId}`)?.remove();
              if (ticket !== this._ticket) return;
              const message = String(e?.message ?? e).trim();
              this._dropSheet();
              this._note(`The diagram cannot be drawn:\n${message}`, true);
              Util.logError(`Diagram (${this.getId()}): ${message}`);
              setTimeout(() => {
                if (!Util.isDestroyed(this)) this.fireError({ message });
              });
              return;
            }
            if (Util.isDestroyed(this) || ticket !== this._ticket || this._el("host") !== host) return;
            this._show(host, svg, svgId);
          })
          .catch((e) => {
            Util.logError("Diagram: mermaid not available", e);
            if (ticket === this._ticket) this._note("The diagram cannot be drawn: its library did not load.", true);
          });
      },

      // the SVG of mermaid into the page: its style attributes through the
      // CSSOM, its stylesheet as a constructed one, nothing that loads
      _show(host, svgText, svgId) {
        const parsed = new DOMParser().parseFromString(`<!doctype html><body>${svgText}`, "text/html");
        const svg = parsed.querySelector("svg");
        if (!svg) {
          this._note("The diagram cannot be drawn: mermaid returned no picture.", true);
          return;
        }
        const origin = window.location.origin;
        const css = [];
        parsed.querySelectorAll("style").forEach((style) => {
          css.push(style.textContent);
          style.remove();
        });
        const styles = [];
        [svg, ...svg.querySelectorAll("*")].forEach((el) => {
          [...el.attributes].forEach((attr) => {
            const name = attr.name.toLowerCase();
            if (name.startsWith("on")) el.removeAttribute(attr.name);
          });
          if (el.hasAttribute("style")) {
            el.setAttribute(STAMP, String(styles.length));
            styles.push(el.getAttribute("style"));
            el.removeAttribute("style");
          }
          const tag = el.localName;
          const kind = tag === "a" ? "link" : "picture";
          [...LINKS, "src"].forEach((name) => {
            if (el.hasAttribute(name) && !DiagramMath.urlAllowed(el.getAttribute(name), origin, kind)) {
              if (kind === "picture" && (tag === "image" || tag === "img")) el.remove();
              else el.removeAttribute(name);
            }
          });
        });
        const node = document.importNode(svg, true);
        restyle(node, styles, DiagramMath.cleanCss);
        this._dropSheet();
        const text = DiagramMath.cleanCss(css.join("\n"));
        if (typeof CSSStyleSheet === "function" && "adoptedStyleSheets" in document) {
          const sheet = new CSSStyleSheet();
          sheet.replaceSync(text);
          document.adoptedStyleSheets = [...document.adoptedStyleSheets, sheet];
          this._sheet = sheet;
        } else {
          const style = document.createElement("style");
          style.textContent = text;
          node.prepend(style);
        }
        this._svgId = svgId;
        this._nodes(node, svgId);
        host.replaceChildren(node);
      },

      // the nodes a press reaches: reachable with Tab, named
      _nodes(svg, svgId) {
        if (!this.hasListeners("nodePress")) return;
        svg.querySelectorAll("g[id]").forEach((g) => {
          const key = DiagramMath.nodeKey(g.id, svgId, g.getAttribute("class") || "");
          if (!key) return;
          g.classList.add("z2ui5CciDiagramNode");
          g.setAttribute("data-key", key);
          g.setAttribute("tabindex", "0");
          g.setAttribute("role", "button");
          g.setAttribute("aria-label", g.textContent.trim().replace(/\s+/g, " ") || key);
        });
      },

      _press(event) {
        const node = event.target?.closest?.("g.z2ui5CciDiagramNode[data-key]");
        if (!node || !this._el("host")?.contains(node)) return false;
        this.fireNodePress({ key: node.getAttribute("data-key") });
        return true;
      },

      onclick(event) {
        this._press(event);
      },

      onkeydown(event) {
        if ((event.key === "Enter" || event.key === " ") && this._press(event)) event.preventDefault();
      },

      onAfterRendering() {
        ensureStyle();
        this._draw();
      },

      exit() {
        this._ticket += 1;
        this._dropSheet();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          rm.openStart("div", control);
          rm.class("z2ui5CciDiagram");
          rm.style("width", Util.toCssSize(control.getWidth()));
          if (control.getHeight()) rm.style("height", Util.toCssSize(control.getHeight()));
          rm.openEnd();
          rm.openStart("div", `${control.getId()}-host`);
          rm.openEnd();
          rm.openStart("div");
          rm.class("z2ui5CciDiagramNote");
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
