// Runs tools/overlay-check.html in a headless Chromium and fails on any FAIL.
//
// The unit tests cover the arithmetic; this covers the part only a layout
// engine can answer - whether the SVG overlay actually sits on the image, and
// whether a click at a point in the picture lands on the region drawn there.
// It found a real one already: the overlay's alignment depends on the image
// being `width: 100%` inside the frame, which the renderer now says out loud.
// The same page checks the SignaturePad on a real canvas (a clear blanks the
// bitmap), the RichTextEditor's code view against SunEditor from
// node_modules (an edit there reaches the model) and the PdfDesigner against
// pdfme as it is read back from the classes under src/01 (the canvas draws
// the rows, and a move reaches them), the Kanban against SortableJS from
// node_modules (a card dragged or moved with the keyboard reaches the rows),
// the OrgChart against Cytoscape.js and the dagre bundle of src/01 (a
// click on a badge folds the team away), and the ModelViewer against three.js
// read back the same way (models with pictures load in a frame whose
// Content-Security-Policy allows no request, three's GLTFLoader alone does
// not; the control draws the demo's pump and picks a part where Chromium has
// WebGL 2, and says so where it has none), the DataGrid against Tabulator (an
// edit, a paste of what Excel copies and a deletion reach the bound rows as
// one change each, a paste appends rows, Ctrl+Z and Ctrl+Y undo and redo a
// whole action) and the DocPreview against docx-preview, JSZip and
// Viewer.js (a .docx is drawn, an SVG is never inline), and the Scheduler and
// the ProjectGantt against EventCalendar and dhtmlxGantt as read back from
// src/01 (the rows are drawn, a drag with the mouse reaches them, two charts
// on one page), and the Formula against KaTeX read back from src/01 in a
// frame whose policy allows fonts as data: URLs and no request (the fonts
// come out of the stylesheet, a hostile TeX reaches no link or picture), and
// the DiffView against diff2html and jsdiff the same way, without eval, and
// the ImageCrop against Cropper.js and Compressor.js with pictures as blob:
// URLs only (a photo cut, turned and made smaller than its byte limit), and
// the FlowEditor against Drawflow (steps moved, linked and removed with the
// keyboard and the mouse reach the bound rows, a title is text), and the
// MindMap against Mind Elixir (topics added, renamed and removed with the
// keyboard reach the rows, no picture of its stylesheet is requested), and
// the Terminal against xterm.js (a command typed reaches the event, the
// answer is written under it, a link in it is not opened), and the
// Panorama against Pannellum (a photo from a data URL shown with no request
// and no picture URL, hot spots as text, a click on them raised), and the
// Survey against the SurveyJS Form Library (a form filled in reaches the
// answers, nothing of another host in a form is requested, its HTML runs
// nothing), and the Diagram against mermaid (diagrams drawn under a policy
// without style attributes, a node pressed, hostile text runs nothing).
//
// And it loads the script the abap2UI5 core serves for a control list - the
// generator's reference of z2ui5_cl_cci_bundle=>get( `Util` ), written to
// build/check/cci.js here - by a script tag: the modules arrive as preload
// entries, Origin is the address of that tag, and a library name becomes
// that address with z2ui5-bundle, z2ui5-name and z2ui5-version.
//
// No npm package involved. Chromium is looked up in the usual places, and when
// there is none the check reports that and exits 0 - a developer without a
// browser should not be blocked, and CI has one.
//
// Run: npm run check:browser
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { spawn } from "node:child_process";
import { tmpdir } from "node:os";
import { crc32, deflateSync } from "node:zlib";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { abapMethodResult } from "./abap-text.mjs";
import { LIB_CLASS_PREFIX, controlModules, controlScript } from "./app2abap.mjs";
import { loadConfig } from "./vendor.mjs";
import { pumpGltf } from "./pump-gltf.mjs";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const PAGE = join(ROOT, "tools", "overlay-check.html");

function findChromium() {
  const fromEnv = process.env.CHROMIUM_PATH || process.env.CHROME_PATH;
  if (fromEnv && existsSync(fromEnv)) return fromEnv;

  const fixed = [
    "/usr/bin/chromium",
    "/usr/bin/chromium-browser",
    "/usr/bin/google-chrome",
    "/usr/bin/google-chrome-stable",
    "/opt/google/chrome/chrome",
  ];
  for (const path of fixed) if (existsSync(path)) return path;

  // the Playwright browser pool, whose directories carry a build number
  const pool = process.env.PLAYWRIGHT_BROWSERS_PATH || "/opt/pw-browsers";
  if (existsSync(pool)) {
    for (const entry of readdirSync(pool)) {
      const path = join(pool, entry, "chrome-linux", "chrome");
      if (existsSync(path)) return path;
    }
  }
  return null;
}

const chromium = findChromium();
if (!chromium) {
  console.log("overlay-check: no Chromium found, skipping (set CHROMIUM_PATH to run it)");
  process.exit(0);
}

console.log(`overlay-check: ${chromium}`);

// the served script, for the page to load
const root = loadConfig().resourceRoot;
mkdirSync(join(ROOT, "build", "check"), { recursive: true });
writeFileSync(join(ROOT, "build", "check", "cci.js"), controlScript("Util", controlModules(undefined, root), root), "utf8");

// ...and lib/pdfme.js as a system serves it: the committed classes of the
// library, each read back the way ABAP would evaluate its get( ), in the order
// z2ui5_cl_cci_bundle joins them. The same for lib/cytoscape_dagre.js, the
// layout of OrgChart, a bundle esbuild made that exists nowhere else.
const part = (file) => Number(/_(\d+)\.clas\.abap$/.exec(file)?.[1] ?? 1);
function servedLibrary(key, name) {
  const entry = loadConfig().entries.find((candidate) => candidate.key === key);
  const classes = readdirSync(join(ROOT, "src", "01"))
    .filter((file) => new RegExp(`^${LIB_CLASS_PREFIX}${entry.id}(_\\d+)?\\.clas\\.abap$`).test(file))
    .sort((a, b) => part(a) - part(b));
  writeFileSync(
    join(ROOT, "build", "check", name),
    classes.map((file) => abapMethodResult(readFileSync(join(ROOT, "src", "01", file), "utf8"), "get")).join(""),
    "utf8",
  );
}
servedLibrary("pdfme", "pdfme.js");
servedLibrary("cytoscapeDagre", "cytoscape_dagre.js");
// ...and EventCalendar and dhtmlxGantt the same way, for the Scheduler and
// the ProjectGantt
servedLibrary("eventCalendar", "event_calendar.js");
servedLibrary("eventCalendarCss", "event_calendar.css");
servedLibrary("dhtmlxGantt", "dhtmlx_gantt.js");
servedLibrary("dhtmlxGanttCss", "dhtmlx_gantt.css");
// ...and KaTeX with the stylesheet that carries its fonts, for the Formula
servedLibrary("katex", "katex.js");
servedLibrary("katexCss", "katex.css");
// ...and diff2html with jsdiff, for the DiffView
servedLibrary("diff2html", "diff2html.js");
servedLibrary("diff2htmlCss", "diff2html.css");
// ...and Cropper.js and Compressor.js, for the ImageCrop
servedLibrary("cropper", "cropper.js");
servedLibrary("compressor", "compressor.js");
// ...and Drawflow, for the FlowEditor
servedLibrary("drawflow", "drawflow.js");
servedLibrary("drawflowCss", "drawflow.css");
// ...and Mind Elixir, for the MindMap
servedLibrary("mindElixir", "mind_elixir.js");
servedLibrary("mindElixirCss", "mind_elixir.css");
// ...and xterm.js, for the Terminal
servedLibrary("xterm", "xterm.js");
servedLibrary("xtermCss", "xterm.css");
// ...and Pannellum, for the Panorama
servedLibrary("pannellum", "pannellum.js");
servedLibrary("pannellumCss", "pannellum.css");
// ...and the SurveyJS Form Library, for the Survey
servedLibrary("surveyCore", "survey_core.js");
servedLibrary("surveyJsUi", "survey_js_ui.js");
servedLibrary("surveyCss", "survey_core.css");
// ...and mermaid, for the Diagram
servedLibrary("mermaid", "mermaid.js");

// ...and lib/three.js the same way, for ModelViewer, with the models it is
// checked with: the pump of its demo, and a GLB and a .gltf whose triangle
// carries a picture - the case a Content-Security-Policy of 'self' trips over
const libClasses = (id) =>
  readdirSync(join(ROOT, "src", "01"))
    .filter((file) => new RegExp(`^${LIB_CLASS_PREFIX}${id}(_\\d+)?\\.clas\\.abap$`).test(file))
    .sort((a, b) => part(a) - part(b));
const three = loadConfig().entries.find((entry) => entry.key === "three");
writeFileSync(
  join(ROOT, "build", "check", "three.js"),
  libClasses(three.id)
    .map((file) => abapMethodResult(readFileSync(join(ROOT, "src", "01", file), "utf8"), "get"))
    .join(""),
  "utf8",
);
writeFileSync(join(ROOT, "build", "check", "models.js"), modelFixtures(), "utf8");

// a PNG of 2 x 2 pixels, red, green, blue and white
function png() {
  const chunk = (type, data) => {
    const length = Buffer.alloc(4);
    length.writeUInt32BE(data.length);
    const crc = Buffer.alloc(4);
    crc.writeUInt32BE(crc32(Buffer.concat([Buffer.from(type), data])));
    return Buffer.concat([length, Buffer.from(type), data, crc]);
  };
  const header = Buffer.alloc(13);
  header.writeUInt32BE(2, 0);
  header.writeUInt32BE(2, 4);
  // 8 bits, RGB
  header.set([8, 2, 0, 0, 0], 8);
  const rows = Buffer.from([0, 255, 0, 0, 0, 255, 0, 0, 0, 0, 255, 255, 255, 255]);
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk("IHDR", header),
    chunk("IDAT", deflateSync(rows)),
    chunk("IEND", Buffer.alloc(0)),
  ]);
}

// window.z2ui5CciModels: { pump, glb, gltf } - the pump as text, the GLB as
// base64, the .gltf with its buffer and its picture as data URIs
function modelFixtures() {
  const geometry = Buffer.from(new Float32Array([0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1]).buffer);
  const picture = png();
  const json = (images, buffer) => ({
    asset: { version: "2.0" },
    scenes: [{ nodes: [0] }],
    nodes: [{ name: "Label", mesh: 0 }],
    meshes: [{ primitives: [{ attributes: { POSITION: 0, TEXCOORD_0: 1 }, material: 0 }] }],
    materials: [{ pbrMetallicRoughness: { baseColorTexture: { index: 0 }, metallicFactor: 0 } }],
    textures: [{ source: 0 }],
    images,
    accessors: [
      { bufferView: 0, componentType: 5126, count: 3, type: "VEC3", min: [0, 0, 0], max: [1, 1, 0] },
      { bufferView: 0, byteOffset: 36, componentType: 5126, count: 3, type: "VEC2" },
    ],
    bufferViews: [{ buffer: 0, byteOffset: 0, byteLength: 60 }, ...(buffer.uri ? [] : [{ buffer: 0, byteOffset: 60, byteLength: picture.length }])],
    buffers: [buffer],
  });
  const padded = (data, fill) => Buffer.concat([data, Buffer.alloc((4 - (data.length % 4)) % 4, fill)]);
  const bin = padded(Buffer.concat([geometry, picture]), 0);
  const text = padded(Buffer.from(JSON.stringify(json([{ bufferView: 1, mimeType: "image/png" }], { byteLength: geometry.length + picture.length }))), 0x20);
  const header = Buffer.alloc(12);
  header.write("glTF", 0);
  header.writeUInt32LE(2, 4);
  header.writeUInt32LE(12 + 8 + text.length + 8 + bin.length, 8);
  const chunkHead = (length, type) => {
    const head = Buffer.alloc(8);
    head.writeUInt32LE(length, 0);
    head.writeUInt32LE(type, 4);
    return head;
  };
  const glb = Buffer.concat([header, chunkHead(text.length, 0x4e4f534a), text, chunkHead(bin.length, 0x004e4942), bin]);
  const gltf = json([{ uri: `data:image/png;base64,${picture.toString("base64")}` }], {
    byteLength: geometry.length,
    uri: `data:application/octet-stream;base64,${geometry.toString("base64")}`,
  });
  const models = { pump: pumpGltf(), glb: glb.toString("base64"), gltf: JSON.stringify(gltf) };
  return `window.z2ui5CciModels = ${JSON.stringify(models)};\n`;
}

// The page is driven over the DevTools protocol on a pipe (fd 3 and 4, no
// port, no npm package) in real time, until it has written #out. It used to be
// --dump-dom with a --virtual-time-budget: virtual time jumps from timer to
// timer and does not wait for work off the page's clock - pdfme's worker, a
// font face that loads - so on a busy machine the page's bounded waits ran out
// in virtual milliseconds while the canvas was still being drawn, and the
// PdfDesigner checks failed or the budget ended before any result.
const TIMEOUT = 120000;

function devtools(child) {
  const pending = new Map();
  let next = 0;
  let buffer = "";
  // a browser that goes away answers nothing more: fail what is still waiting
  child.on("exit", (code, signal) => {
    for (const call of pending.values()) call.reject(new Error(`${call.method}: Chromium exited (${code ?? signal})`));
    pending.clear();
  });
  child.stdio[4].on("data", (chunk) => {
    buffer += chunk.toString("utf8");
    let end;
    while ((end = buffer.indexOf("\0")) >= 0) {
      const message = JSON.parse(buffer.slice(0, end));
      buffer = buffer.slice(end + 1);
      const call = pending.get(message.id);
      if (!call) continue;
      pending.delete(message.id);
      if (message.error) call.reject(new Error(`${call.method}: ${message.error.message}`));
      else call.resolve(message.result);
    }
  });
  return (method, params = {}, sessionId = undefined) =>
    new Promise((resolve, reject) => {
      next += 1;
      pending.set(next, { method, resolve, reject });
      child.stdio[3].write(JSON.stringify({ id: next, method, params, sessionId }) + "\0");
    });
}

async function runPage() {
  const profile = mkdtempSync(join(tmpdir(), "overlay-check-"));
  const child = spawn(
    chromium,
    [
      "--headless",
      "--disable-gpu",
      "--no-sandbox",
      // the page reads the control sources next to it; without this the fetch
      // is blocked as a cross-origin request from file://
      "--allow-file-access-from-files",
      "--remote-debugging-pipe",
      `--user-data-dir=${profile}`,
      "about:blank",
    ],
    { stdio: ["ignore", "ignore", "ignore", "pipe", "pipe"] },
  );
  const exited = new Promise((resolve) => child.on("exit", resolve));
  const send = devtools(child);
  try {
    const { targetId } = await send("Target.createTarget", { url: `file://${PAGE}` });
    const { sessionId } = await send("Target.attachToTarget", { targetId, flatten: true });
    const deadline = Date.now() + TIMEOUT;
    for (;;) {
      const { result } = await send(
        "Runtime.evaluate",
        { expression: `document.getElementById("out")?.textContent ?? ""`, returnByValue: true },
        sessionId,
      );
      if (result.value) return result.value;
      if (Date.now() > deadline) return "";
      await new Promise((resolve) => setTimeout(resolve, 200));
    }
  } finally {
    // close the browser the way it expects, so its helper processes stop
    // writing to the profile; kill it only when it does not go in time
    await Promise.race([send("Browser.close").catch(() => {}), new Promise((resolve) => setTimeout(resolve, 5000))]);
    const gone = await Promise.race([exited.then(() => true), new Promise((resolve) => setTimeout(() => resolve(false), 5000))]);
    if (!gone) {
      child.kill();
      await exited;
    }
    // a helper process can still be flushing into the profile for a moment
    // after the browser itself exited (ENOTEMPTY on a busy runner): retry
    rmSync(profile, { recursive: true, force: true, maxRetries: 10, retryDelay: 200 });
  }
}

const out = await runPage();
const lines = out
  .split("\n")
  .map((line) => line.trim())
  .filter(Boolean);

lines.forEach((line) => console.log(`  ${line}`));

// An empty result means the page threw before it could report anything, or did
// not finish in TIMEOUT - that is a failure, not a pass with nothing to say.
if (!lines.length) {
  console.error(`overlay-check: the page produced no result within ${TIMEOUT / 1000} s`);
  process.exit(1);
}

const failed = lines.filter((line) => !line.startsWith("PASS"));
if (failed.length) {
  console.error(`overlay-check: ${failed.length} check(s) failed`);
  process.exit(1);
}

console.log(`overlay-check: ${lines.length} checks passed`);
