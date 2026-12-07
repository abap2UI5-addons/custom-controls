// z2ui5_cci.cc.Ocr - reads the printed text of a photo into a bound ABAP
// field: a type plate, a delivery note, a label.
//
// A button opens the camera (on a phone) or a file dialog; the picture is
// recognised in the browser by tesseract.js - Tesseract OCR compiled to
// WebAssembly, in a Web Worker - and the text is written to `value`, then
// `recognized` fires. No picture leaves the browser.
//
// Everything comes from the abap2UI5 endpoint, nothing from a CDN: the
// library, its worker, the engine and the language data ship with this
// repository (tools/libs.json). tesseract.js builds the URLs of its engine
// and its language data by appending file names to a directory, which the
// endpoint - one URL, the file named in its query - does not have. So the
// worker (tools/tesseract-worker-entry.mjs) is handed the URLs themselves, in
// the fragment of its own URL, and loads them with importScripts; tesseract.js
// never builds one.
//
// What the page has to allow:
//
//   - WebAssembly: 'wasm-unsafe-eval' in the script-src of the
//     Content-Security-Policy - the one sent with the endpoint's answers,
//     since the worker is loaded from there. abap2UI5's default policy
//     carries it from abap2UI5/abap2UI5#2810 on
//   - nothing else: the worker is an ordinary script of the endpoint
//     (worker-src falls back to 'self'), no blob: and no data: URL is used
//
// The first recognition loads about 8 MB for English (4.5 MB compressed),
// German adds 1.8 MB; the browser keeps them, the URLs carry their version.
sap.ui.define(
  ["sap/ui/core/Control", "sap/m/Button", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls"],
  (Control, Button, Util, LibUrls) => {
    "use strict";

    // The languages that ship, by their Tesseract code.
    const LANGUAGES = {
      eng: LibUrls.tesseractEng,
      deu: LibUrls.tesseractDeu,
    };

    // What tools/tesseract-worker-entry.mjs answers in place of a download.
    const LANG_PATH = "z2ui5-cci-lang:/";

    // tesseract.js waits forever when its worker cannot start - WebAssembly
    // blocked by the Content-Security-Policy, a script that does not load.
    // Starting includes loading about 10 MB on a first use.
    const START_TIMEOUT = 180000;
    const RECOGNIZE_TIMEOUT = 120000;

    // One worker per set of languages and URLs, for the whole page: starting
    // one costs the engine and the data, recognising with it is cheap.
    const workers = new Map();

    function withTimeout(promise, ms, message) {
      let timer;
      return Promise.race([
        promise,
        new Promise((resolve, reject) => {
          timer = setTimeout(() => reject(new Error(message)), ms);
        }),
      ]).finally(() => clearTimeout(timer));
    }

    function absolute(url) {
      return new URL(url, document.baseURI).toString();
    }

    function ocrError(error) {
      const message = String((error && error.message) || error);
      if (/unsafe-eval|blocked by CSP|CompileError/i.test(message)) {
        return (
          "The Content-Security-Policy blocks WebAssembly - " +
          "add 'wasm-unsafe-eval' to its script-src."
        );
      }
      return message;
    }

    return Control.extend("z2ui5_cci.cc.Ocr", {
      metadata: {
        properties: {
          // The text of the last picture, lines separated by a line feed.
          // Bind it to a string.
          value: { type: "string", defaultValue: "" },
          // The languages to read, as Tesseract codes joined by "+":
          // `eng` (the default), `deu`, `eng+deu`. More than one costs time
          // and helps only where the text mixes them.
          lang: { type: "string", defaultValue: "eng" },
          // `environment` opens the back camera on a phone, `user` the front
          // one; empty offers the photo library and the files as well. A
          // desktop browser opens the file dialog either way.
          capture: { type: "string", defaultValue: "environment" },
          // the button
          text: { type: "string", defaultValue: "" },
          icon: { type: "string", defaultValue: "sap-icon://camera" },
          type: { type: "string", defaultValue: "Default" },
          enabled: { type: "boolean", defaultValue: true },
          // where tesseract.js, its worker and its engine come from
          libUrl: { type: "string", defaultValue: LibUrls.tesseract },
          workerUrl: { type: "string", defaultValue: LibUrls.tesseractWorker },
          coreUrl: { type: "string", defaultValue: LibUrls.tesseractCore },
        },
        aggregations: {
          _button: { type: "sap.m.Button", multiple: false, visibility: "hidden" },
        },
        events: {
          // `value` holds the text of a picture; `confidence` is Tesseract's
          // mean word confidence, 0 to 100
          recognized: { parameters: { confidence: { type: "int" } } },
          // the engine could not start or the picture could not be read
          error: { parameters: { message: { type: "string" } } },
        },
      },

      init() {
        this._running = false;
        this.setAggregation(
          "_button",
          new Button({ busyIndicatorDelay: 0, press: () => this._pick() }),
        );
      },

      onBeforeRendering() {
        const button = this.getAggregation("_button");
        if (!button) return;
        button.setText(this.getText());
        button.setIcon(this.getIcon());
        button.setType(this.getType());
        button.setEnabled(this.getEnabled() && !this._running);
      },

      onAfterRendering() {
        const input = this._input();
        if (!input) return;
        input.onchange = () => {
          const file = input.files && input.files[0];
          // the same photo can be picked again
          input.value = "";
          if (file) this.recognize(file);
        };
      },

      _input() {
        return document.getElementById(`${this.getId()}-file`);
      },

      _pick() {
        const input = this._input();
        if (input && !this._running) input.click();
      },

      // Recognises a picture - a File, a Blob, an <img>, a <canvas> or the URL
      // of an image - writes its text to `value` and fires `recognized`.
      // Public, so a picture can come from somewhere else than the button.
      async recognize(image) {
        if (this._running) return;
        this._setRunning(true);
        try {
          const worker = await this._worker();
          const { data } = await withTimeout(
            worker.recognize(image),
            RECOGNIZE_TIMEOUT,
            `The picture was not read within ${RECOGNIZE_TIMEOUT / 1000} s.`,
          );
          if (Util.isDestroyed(this)) return;
          // the model first, the event second: abap2UI5 sends the model with
          // the event's roundtrip
          this.setProperty("value", this._clean(data.text), true);
          this.fireRecognized({ confidence: Math.round(Number(data.confidence) || 0) });
        } catch (e) {
          if (!Util.isDestroyed(this)) this._fail(ocrError(e));
        } finally {
          if (!Util.isDestroyed(this)) this._setRunning(false);
        }
      },

      _setRunning(running) {
        this._running = running;
        const button = this.getAggregation("_button");
        if (!button) return;
        button.setBusy(running);
        button.setEnabled(this.getEnabled() && !running);
      },

      // The languages asked for, each one that ships - or an error naming
      // the one that does not.
      _languages() {
        const codes = String(this.getLang() || "eng")
          .split(/[+,\s]+/)
          .map((code) => code.trim().toLowerCase())
          .filter(Boolean);
        const unknown = codes.find((code) => !LANGUAGES[code]);
        if (unknown) {
          throw new Error(
            `The language "${unknown}" does not ship - use ${Object.keys(LANGUAGES).join(", ")} or several joined by +.`,
          );
        }
        return [...new Set(codes.length ? codes : ["eng"])];
      },

      // The URL the worker is started with: its own, and in the fragment the
      // URLs of the engine and the language data it loads.
      _workerPath(urls) {
        const config = { core: absolute(urls.core), langs: {} };
        for (const [code, url] of Object.entries(urls.langs)) config.langs[code] = absolute(url);
        return `${absolute(urls.worker)}#${encodeURIComponent(JSON.stringify(config))}`;
      },

      async _worker() {
        const languages = this._languages();
        const names = {
          lib: this.getLibUrl(),
          worker: this.getWorkerUrl(),
          core: this.getCoreUrl(),
        };
        const key = JSON.stringify([names, languages]);
        if (!workers.has(key)) {
          const started = this._startWorker(names, languages);
          workers.set(key, started);
          // a failed start is not kept - the next picture tries again
          started.catch(() => workers.delete(key));
        }
        return workers.get(key);
      },

      async _startWorker(names, languages) {
        const [worker, core, ...data] = await Promise.all(
          [names.worker, names.core, ...languages.map((code) => LANGUAGES[code])].map((name) =>
            Util.libUrl(name),
          ),
        );
        await Util.loadScript(names.lib, () => Boolean(window.z2ui5CciTesseract));
        const tesseract = window.z2ui5CciTesseract;
        if (!tesseract || typeof tesseract.createWorker !== "function") {
          throw new Error(`${names.lib} did not define tesseract.js`);
        }
        const langs = {};
        languages.forEach((code, i) => {
          langs[code] = data[i];
        });
        let reported = "";
        const created = tesseract.createWorker(languages.join("+"), tesseract.OEM.LSTM_ONLY, {
          workerPath: this._workerPath({ worker, core, langs }),
          workerBlobURL: false,
          langPath: LANG_PATH,
          gzip: true,
          cacheMethod: "none",
          errorHandler: (error) => {
            reported = String((error && error.message) || error);
            Util.logError("Ocr: tesseract.js", error);
          },
        });
        return withTimeout(created, START_TIMEOUT, "").catch((e) => {
          const message = String((e && e.message) || e) || reported;
          throw new Error(
            message ||
              `The OCR engine did not start within ${START_TIMEOUT / 1000} s - ` +
                "does the Content-Security-Policy allow 'wasm-unsafe-eval' in its script-src?",
          );
        });
      },

      // Tesseract's text: lines without trailing blanks, no runs of empty
      // lines, nothing after the last line.
      _clean(text) {
        return String(text || "")
          .replace(/\r\n?/g, "\n")
          .replace(/[ \t]+$/gm, "")
          .replace(/\n{3,}/g, "\n\n")
          .trim();
      },

      _fail(message) {
        Util.logError(`Ocr: ${message}`);
        this.fireError({ message });
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("span", control);
          rm.openEnd();
          rm.renderControl(control.getAggregation("_button"));
          rm.voidStart("input", `${control.getId()}-file`);
          rm.attr("type", "file");
          rm.attr("accept", "image/*");
          if (control.getCapture()) rm.attr("capture", control.getCapture());
          rm.attr("tabindex", "-1");
          rm.attr("aria-hidden", "true");
          rm.style("display", "none");
          rm.voidEnd();
          rm.close("span");
        },
      },
    });
  },
);
