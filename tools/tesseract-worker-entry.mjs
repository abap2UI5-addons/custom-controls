// The Web Worker of the control Ocr: tesseract.js's worker script plus a few
// lines that keep it from building URLs of its own. The abap2UI5 endpoint
// addresses a file by query string (?z2ui5-bundle=cci&z2ui5-name=lib/<file>
// &z2ui5-version=<hash>), tesseract.js appends file names to a directory
// path - the two do not meet, so the paths are never handed to it:
//
//   new Worker(<URL of lib/tesseract_worker.js> + "#" +
//              encodeURIComponent(JSON.stringify({ core, langs: { eng: <URL> } })))
//
// The fragment never reaches the server; the worker reads it off its own
// location. It loads the core with importScripts, which defines
// TesseractCore, so tesseract's getCore never builds a core URL. The language
// data travels as base64 scripts (tools/embed-wasm.mjs, kind "binary"); the
// worker's fetch answers tesseract's request for
// <langPath>/<lang>.traineddata.gz from them, loaded on first use.
import { Buffer } from "buffer";
import "tesseract.js/src/worker-script/browser/index.js";

// zlibjs (the gunzip of the language data) and bmp-js build Node Buffers;
// tesseract's own dist/worker.min.js carries the same polyfill. Only read
// when a job runs, so setting it after the imports is early enough.
self.Buffer = Buffer;

// A Content-Security-Policy without 'wasm-unsafe-eval' makes the engine fail
// inside a promise nobody waits for, and tesseract.js would wait forever. An
// empty module compiled here first throws at once instead - an error of the
// worker, which tesseract.js hands to the page.
new WebAssembly.Module(Uint8Array.of(0x00, 0x61, 0x73, 0x6d, 0x01, 0x00, 0x00, 0x00));

const cfg = JSON.parse(decodeURIComponent(self.location.hash.slice(1) || "{}"));
// the data scripts register on window.z2ui5_cci_binary - a worker has no window
self.window = self;
if (cfg.core) importScripts(cfg.core);

const PREFIX = "z2ui5-cci-lang:/";
const realFetch = self.fetch;
self.fetch = (input, init) => {
  const url = typeof input === "string" ? input : input.url;
  if (!url.startsWith(PREFIX)) return realFetch.call(self, input, init);
  const lang = (/\/([a-z_]+)\.traineddata\.gz$/.exec(url) || [])[1];
  if (!lang || !cfg.langs || !cfg.langs[lang]) return Promise.resolve(new Response(null, { status: 404 }));
  const key = `${lang}.traineddata.gz`;
  if (!(self.z2ui5_cci_binary && self.z2ui5_cci_binary[key])) importScripts(cfg.langs[lang]);
  const bin = atob(self.z2ui5_cci_binary[key]);
  delete self.z2ui5_cci_binary[key];
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i += 1) bytes[i] = bin.charCodeAt(i);
  return Promise.resolve(new Response(bytes, { status: 200 }));
};
