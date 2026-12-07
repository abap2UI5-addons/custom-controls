// Tests for the Ocr control (app/webapp/cc/Ocr.js): which languages it asks
// for, the URL its worker is started with, the text that reaches ABAP and
// the order of model and event. The engine itself needs a browser with
// WebAssembly and a worker - npm run check:ocr (tools/ocr-check.mjs) runs it.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const LIB_URLS = {
  tesseract: "lib/tesseract.js",
  tesseractWorker: "lib/tesseract_worker.js",
  tesseractCore: "lib/tesseract_core.js",
  tesseractEng: "lib/tesseract_eng.js",
  tesseractDeu: "lib/tesseract_deu.js",
  hashes: {},
};

const Ocr = loadModule("Ocr", { "z2ui5_cci/cc/LibUrls": LIB_URLS });

// _workerPath resolves the URLs against the page
globalThis.document ??= { baseURI: "https://sap.example/sap/bc/z2ui5?sap-client=100" };

function ocr(properties = {}) {
  const values = { lang: "eng", ...properties };
  const calls = [];
  return {
    ...Ocr,
    calls,
    getLang: () => values.lang,
    getEnabled: () => true,
    getAggregation: () => null,
    setProperty(name, value) {
      calls.push(["setProperty", name, value]);
    },
    fireRecognized(parameters) {
      calls.push(["fireRecognized", parameters]);
    },
    fireError(parameters) {
      calls.push(["fireError", parameters]);
    },
  };
}

test("Ocr: the languages asked for, each once, English without any", () => {
  assert.deepEqual(ocr()._languages(), ["eng"]);
  assert.deepEqual(ocr({ lang: "" })._languages(), ["eng"]);
  assert.deepEqual(ocr({ lang: "eng+deu" })._languages(), ["eng", "deu"]);
  assert.deepEqual(ocr({ lang: " DEU , eng+deu" })._languages(), ["deu", "eng"]);
});

test("Ocr: a language that does not ship is an error that names it", () => {
  assert.throws(() => ocr({ lang: "eng+fra" })._languages(), /"fra" does not ship - use eng, deu/);
});

test("Ocr: the worker gets the engine and the data by their URLs, in its fragment", () => {
  const url = (name) => `https://sap.example/sap/bc/z2ui5?sap-client=100&z2ui5-bundle=cci&z2ui5-name=lib%2F${name}&z2ui5-version=1a`;
  const path = ocr()._workerPath({
    worker: url("tesseract_worker.js"),
    core: url("tesseract_core.js"),
    langs: { eng: url("tesseract_eng.js"), deu: "/custom/deu.js" },
  });
  const [worker, fragment] = path.split("#");
  assert.equal(worker, url("tesseract_worker.js"), "the worker's own URL is unchanged - the endpoint reads its query");
  assert.deepEqual(JSON.parse(decodeURIComponent(fragment)), {
    core: url("tesseract_core.js"),
    // a relative URL is made absolute: inside the worker it would resolve
    // against the worker's URL
    langs: { eng: url("tesseract_eng.js"), deu: "https://sap.example/custom/deu.js" },
  });
});

test("Ocr: the text loses trailing blanks, runs of empty lines and the end", () => {
  assert.equal(ocr()._clean("DELIVERY NOTE  \n\n\n\nNo. 4711\t\n\n"), "DELIVERY NOTE\n\nNo. 4711");
  assert.equal(ocr()._clean("a\r\nb"), "a\nb");
  assert.equal(ocr()._clean(undefined), "");
});

test("Ocr: the text reaches the model before the event fires", async () => {
  const control = ocr();
  control._worker = async () => ({
    recognize: async () => ({ data: { text: "Type: ASM 132  \n", confidence: 87.6 } }),
  });
  control._setRunning = () => {};
  await control.recognize("photo");
  assert.deepEqual(control.calls, [
    ["setProperty", "value", "Type: ASM 132"],
    ["fireRecognized", { confidence: 88 }],
  ]);
});

test("Ocr: an engine that cannot start fires error and leaves the value alone", async () => {
  const control = ocr();
  control._worker = async () => {
    throw new Error("CompileError: WebAssembly.instantiate(): ... 'unsafe-eval' is not an allowed source");
  };
  control._setRunning = () => {};
  await control.recognize("photo");
  assert.deepEqual(control.calls, [
    ["fireError", { message: "The Content-Security-Policy blocks WebAssembly - add 'wasm-unsafe-eval' to its script-src." }],
  ]);
});

test("Ocr: a second picture while one is read is ignored", async () => {
  const control = ocr();
  let release;
  control._worker = async () => ({
    recognize: () =>
      new Promise((resolve) => {
        release = () => resolve({ data: { text: "one", confidence: 90 } });
      }),
  });
  const first = control.recognize("first");
  await new Promise((resolve) => setImmediate(resolve));
  await control.recognize("second");
  release();
  await first;
  assert.deepEqual(
    control.calls.filter(([name]) => name === "setProperty"),
    [["setProperty", "value", "one"]],
  );
});
