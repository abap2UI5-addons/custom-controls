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
// the rows, and a move reaches them), and the Scheduler and the ProjectGantt
// against EventCalendar and dhtmlxGantt as read back from src/01 (the rows are
// drawn, a drag with the mouse reaches them, two charts on one page).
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
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { abapMethodResult } from "./abap-text.mjs";
import { LIB_CLASS_PREFIX, controlModules, controlScript } from "./app2abap.mjs";
import { loadConfig } from "./vendor.mjs";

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
// z2ui5_cl_cci_bundle joins them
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
// ...and EventCalendar and dhtmlxGantt the same way, for the Scheduler and
// the ProjectGantt
servedLibrary("eventCalendar", "event_calendar.js");
servedLibrary("eventCalendarCss", "event_calendar.css");
servedLibrary("dhtmlxGantt", "dhtmlx_gantt.js");
servedLibrary("dhtmlxGanttCss", "dhtmlx_gantt.css");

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
