// Runs the Ocr control against the engine as a system serves it, and fails
// on any FAIL. Optional: not part of `npm run check`.
//
// The Node tests (tools/ocr.test.mjs) cover what the control decides; this
// covers what only a browser can answer - whether tesseract.js, its worker,
// the WebAssembly engine and the language data, read back from the classes
// under src/01 the way ABAP evaluates their get( ), recognise a picture when
// every one of them is addressed the way the abap2UI5 endpoint addresses a
// file: one URL, the file named in its query,
//
//   /sap/bc/z2ui5?sap-client=100&z2ui5-bundle=cci&z2ui5-name=lib%2F<file>&z2ui5-version=<hash>
//
// answered as JavaScript. Ocr.js, Util.js and LibUrls.js are the real ones,
// behind a small stand-in for sap.ui.define. Checked as well:
//
// - nothing but the page's own origin is asked for: Chromium resolves no
//   other host name at all, and every request to another origin fails the run
// - the page and the endpoint send `default-src 'self'; script-src 'self'
//   'wasm-unsafe-eval'` - what the README says the control needs - and with
//   the 'wasm-unsafe-eval' taken out of the endpoint's policy the control
//   fires `error` with the hint, at once instead of after its timeout
// - a second picture reuses the worker, German loads only when asked for
//
// The pictures are drawn by the page: printed lines on a sheet, turned by a
// few degrees, with a shadow, noise and blur, saved as JPEG.
//
// Needs Playwright with its Chromium (require("playwright"), e.g. global) and
// is skipped without it.
//
// Run: npm run check:ocr
import { readFileSync, readdirSync } from "node:fs";
import { createServer } from "node:http";
import { createRequire } from "node:module";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { abapMethodResult } from "./abap-text.mjs";
import { LIB_CLASS_PREFIX } from "./app2abap.mjs";
import { loadConfig } from "./vendor.mjs";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

let chromium;
try {
  ({ chromium } = createRequire(import.meta.url)("playwright"));
} catch (e) {
  console.log("ocr-check: no Playwright found, skipping");
  process.exit(0);
}

// The library files as the endpoint serves them: the classes of each entry,
// read back and joined in the order z2ui5_cl_cci_bundle joins them.
const part = (file) => Number(/_(\d+)\.clas\.abap$/.exec(file)?.[1] ?? 1);
const files = readdirSync(join(ROOT, "src", "01"));
const served = new Map();
for (const entry of loadConfig().entries.filter((candidate) => candidate.key.startsWith("tesseract"))) {
  const classes = files
    .filter((file) => new RegExp(`^${LIB_CLASS_PREFIX}${entry.id}(_\\d+)?\\.clas\\.abap$`).test(file))
    .sort((a, b) => part(a) - part(b));
  served.set(
    `lib/${entry.target}`,
    classes.map((file) => abapMethodResult(readFileSync(join(ROOT, "src", "01", file), "utf8"), "get")).join(""),
  );
}

const STRICT = "default-src 'self'; script-src 'self' 'wasm-unsafe-eval'";
const NO_WASM = "default-src 'self'; script-src 'self'";
let endpointPolicy = STRICT;
const requests = [];

const server = createServer((req, res) => {
  const url = new URL(req.url, "http://localhost");
  requests.push(url.pathname === "/sap/bc/z2ui5" ? url.searchParams.get("z2ui5-name") : url.pathname);
  if (url.pathname === "/sap/bc/z2ui5") {
    const name = url.searchParams.get("z2ui5-name");
    if (url.searchParams.get("z2ui5-bundle") !== "cci" || !served.has(name)) {
      res.writeHead(404);
      res.end();
      return;
    }
    res.writeHead(200, {
      "Content-Type": name.endsWith(".css") ? "text/css" : "application/javascript",
      "Content-Security-Policy": endpointPolicy,
    });
    res.end(served.get(name));
    return;
  }
  const modules = { "/cc/Ocr.js": "Ocr.js", "/cc/Util.js": "Util.js", "/cc/LibUrls.js": "LibUrls.js" };
  if (modules[url.pathname]) {
    res.writeHead(200, { "Content-Type": "application/javascript" });
    res.end(readFileSync(join(ROOT, "app", "webapp", "cc", modules[url.pathname])));
    return;
  }
  if (url.pathname === "/" || url.pathname === "/check.js") {
    const html = url.pathname === "/";
    res.writeHead(200, {
      "Content-Type": html ? "text/html" : "application/javascript",
      ...(html ? { "Content-Security-Policy": STRICT } : {}),
    });
    res.end(html ? '<!doctype html><meta charset="utf-8"><body><script src="check.js"></script>' : PAGE_SCRIPT);
    return;
  }
  res.writeHead(404);
  res.end();
});

// In the page: sap.ui.define for the three modules, a control made of the
// definition Ocr.js hands to Control.extend, and a sheet to photograph.
const PAGE_SCRIPT = `
"use strict";
const ENDPOINT = location.origin + "/sap/bc/z2ui5?sap-client=100";
const modules = {
  "sap/ui/core/Element": {},
  "sap/ui/core/Control": { extend: (name, definition) => definition },
  "sap/m/Button": function Button() {},
};
let defined;
window.sap = { ui: {
  define(names, factory) { defined = factory(...names.map((name) => modules[name])); },
  // what the served control list defines: the address it was loaded from
  require(id) { return id === "z2ui5_cci/cc/Origin" ? { url: ENDPOINT } : undefined; },
} };
const load = (name) => new Promise((ok, ko) => {
  const tag = document.createElement("script");
  tag.src = "cc/" + name + ".js";
  tag.onload = () => { modules["z2ui5_cci/cc/" + name] = defined; ok(); };
  tag.onerror = () => ko(new Error("could not load " + name));
  document.head.appendChild(tag);
});
const ready = load("LibUrls").then(() => load("Util")).then(() => load("Ocr"));

function control(lang) {
  const Ocr = modules["z2ui5_cci/cc/Ocr"], LibUrls = modules["z2ui5_cci/cc/LibUrls"];
  const events = [];
  const instance = Object.assign(Object.create(Ocr), {
    events,
    getLang: () => lang,
    getEnabled: () => true,
    getAggregation: () => null,
    getLibUrl: () => LibUrls.tesseract,
    getWorkerUrl: () => LibUrls.tesseractWorker,
    getCoreUrl: () => LibUrls.tesseractCore,
    setProperty: (name, value) => events.push({ setProperty: name, value }),
    fireRecognized: (p) => events.push({ recognized: p }),
    fireError: (p) => events.push({ error: p }),
  });
  return instance;
}

// A sheet of printed lines, photographed: turned, lit unevenly, noisy, soft.
function photo(lines) {
  const sheet = document.createElement("canvas");
  sheet.width = 1100; sheet.height = 90 + lines.length * 52;
  let g = sheet.getContext("2d");
  g.fillStyle = "#f4f2ec"; g.fillRect(0, 0, sheet.width, sheet.height);
  g.fillStyle = "#1c1c22";
  lines.forEach((line, i) => {
    g.font = (i === 0 ? "bold 44px" : "30px") + " 'Liberation Sans', 'DejaVu Sans', Arial, sans-serif";
    g.fillText(line, 50, 70 + i * 52);
  });
  const out = document.createElement("canvas");
  out.width = 1400; out.height = sheet.height + 260;
  g = out.getContext("2d");
  g.fillStyle = "#5c544a"; g.fillRect(0, 0, out.width, out.height);
  g.save();
  g.translate(out.width / 2, out.height / 2); g.rotate(-2.5 * Math.PI / 180);
  g.shadowColor = "rgba(0,0,0,.5)"; g.shadowBlur = 24;
  g.filter = "blur(0.8px)";
  g.drawImage(sheet, -sheet.width / 2, -sheet.height / 2);
  g.restore();
  const light = g.createRadialGradient(400, 250, 50, 400, 250, 1200);
  light.addColorStop(0, "rgba(255,255,255,.12)"); light.addColorStop(1, "rgba(0,0,0,.22)");
  g.fillStyle = light; g.fillRect(0, 0, out.width, out.height);
  const pixels = g.getImageData(0, 0, out.width, out.height);
  let seed = 7;
  for (let i = 0; i < pixels.data.length; i += 4) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    const n = (seed % 25) - 12;
    pixels.data[i] += n; pixels.data[i + 1] += n; pixels.data[i + 2] += n;
  }
  g.putImageData(pixels, 0, 0);
  return new Promise((ok) => out.toBlob(ok, "image/jpeg", 0.82));
}

window.CHECK = async (lang, lines) => {
  await ready;
  const ocr = control(lang);
  const picture = await photo(lines);
  const t0 = performance.now();
  await ocr.recognize(picture);
  return { events: ocr.events, ms: Math.round(performance.now() - t0) };
};
`;

const TYPE_PLATE = [
  "ACME DRIVES",
  "Type: ASM 132 M-4   No. 2026-118842",
  "3~ Motor   400 V   50 Hz   7.5 kW",
  "IP55   S1   IEC 60034",
];
const DELIVERY_NOTE = [
  "LIEFERSCHEIN",
  "Lieferschein-Nr. 80012346   Datum: 07.12.2026",
  "10   MAT-4711   Sechskantschraube M12 x 60   250 ST",
  "20   MAT-0815   Unterlegscheibe DIN 125   500 ST",
  "Bruttogewicht: 48,6 kg   Packst\u00fccke: 3",
];

let failures = 0;
const report = (ok, what, detail = "") => {
  if (!ok) failures += 1;
  console.log(`${ok ? "ok  " : "FAIL"} ${what}${detail ? ` - ${detail}` : ""}`);
};
const text = (result) => (result.events.find((event) => event.setProperty === "value") || {}).value || "";

await new Promise((ok) => server.listen(0, "127.0.0.1", ok));
const origin = `http://127.0.0.1:${server.address().port}`;
const browser = await chromium.launch({ args: ["--host-resolver-rules=MAP * ~NOTFOUND , EXCLUDE 127.0.0.1"] });
try {
  const offOrigin = [];
  const open = async () => {
    const context = await browser.newContext();
    await context.route("**/*", (route) => {
      const url = route.request().url();
      if (url.startsWith(`${origin}/`)) return route.continue();
      offOrigin.push(url);
      return route.abort("blockedbyclient");
    });
    const page = await context.newPage();
    page.on("pageerror", (error) => console.log(`     page error: ${error.message}`));
    await page.goto(`${origin}/`);
    return { context, page };
  };

  // English: a type plate, then a second picture with the same worker
  {
    const { context, page } = await open();
    requests.length = 0;
    const first = await page.evaluate(([lang, lines]) => window.CHECK(lang, lines), ["eng", TYPE_PLATE]);
    const plate = text(first);
    report(/ASM 132/.test(plate) && /IEC 60034/.test(plate), "eng: the type plate is read", `${first.ms} ms, ${JSON.stringify(plate)}`);
    report(first.events.at(-1)?.recognized?.confidence > 60, "eng: recognized fires after the value", JSON.stringify(first.events.at(-1)));
    report(!requests.includes("lib/tesseract_deu.js"), "eng: German is not loaded");
    const before = requests.length;
    const second = await page.evaluate(([lang, lines]) => window.CHECK(lang, lines), ["eng", TYPE_PLATE.slice(1)]);
    report(/ASM 132/.test(text(second)), "eng: a second picture", `${second.ms} ms`);
    report(requests.length === before, "eng: the second picture loads nothing", requests.slice(before).join(", "));
    await context.close();
  }

  // English and German: a delivery note with umlauts
  {
    const { context, page } = await open();
    const result = await page.evaluate(([lang, lines]) => window.CHECK(lang, lines), ["eng+deu", DELIVERY_NOTE]);
    const note = text(result);
    report(/Unterlegscheibe/.test(note) && /80012346/.test(note), "eng+deu: the delivery note is read", `${result.ms} ms, ${JSON.stringify(note)}`);
    await context.close();
  }

  // the endpoint's policy without 'wasm-unsafe-eval': an error at once
  {
    endpointPolicy = NO_WASM;
    const { context, page } = await open();
    const result = await page.evaluate(([lang, lines]) => window.CHECK(lang, lines), ["eng", TYPE_PLATE]);
    const error = result.events.find((event) => event.error);
    report(
      Boolean(error) && /wasm-unsafe-eval/.test(error.error.message) && result.ms < 30000,
      "no 'wasm-unsafe-eval': error names it, without waiting for the timeout",
      `${result.ms} ms, ${JSON.stringify(result.events)}`,
    );
    endpointPolicy = STRICT;
    await context.close();
  }

  report(offOrigin.length === 0, "no request left the origin", offOrigin.join(", "));
} finally {
  await browser.close();
  server.close();
}

if (failures) {
  console.log(`ocr-check: ${failures} FAIL`);
  process.exit(1);
}
console.log("ocr-check: all ok");
