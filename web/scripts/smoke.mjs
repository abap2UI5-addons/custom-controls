/*
 * Browser smoke of the static build: the backend boots in the browser, the
 * overview lists the demos, its Open button starts one in a new tab - and
 * every demo of src/00 boots on its own, without a script error, a failed
 * request or the frontend's error popup. And without a request to any host
 * but the site's own and UI5's (sdk.openui5.org): a control that fetches a script,
 * a font, a worker or data from anywhere else fails here.
 *
 *   node scripts/smoke.mjs              every demo
 *   node scripts/smoke.mjs 03 17        only these
 *
 * A blank page is what every failure of this build looks like, and nothing
 * but a browser sees it - so this runs before the site is published.
 * Screenshots land in ./build-smoke/ for a human to look at.
 */
import fs from "node:fs";
import path from "node:path";
import {fileURLToPath} from "node:url";
import {chromium} from "playwright";
import {serve} from "./serve.mjs";

const ROOT = fileURLToPath(new URL("../", import.meta.url));
const SHOTS = path.join(ROOT, "build-smoke");
const PORT = 8391;
// the hosts a page may reach: the site, and the UI5 it boots
const ALLOWED = new Set([`localhost:${PORT}`, "sdk.openui5.org"]);
const BASE = `http://localhost:${PORT}/custom-controls/`;

// what a demo may log without failing: the camera and the microphone are not
// there in a headless browser, and a demo that asks for them says so
const TOLERATED = [
  /NotFoundError|NotAllowedError|NotSupportedError|Requested device not found|getUserMedia/i,
  /Permissions policy violation/i,
];

const only = process.argv.slice(2);
const demos = fs.readdirSync(path.join(ROOT, "..", "src", "00"))
  .map((file) => /^(z2ui5_cl_cci_sample_(\d+))\.clas\.abap$/.exec(file))
  .filter((match) => match && match[2] !== "00" && (only.length === 0 || only.includes(match[2])))
  .map((match) => match[1])
  .sort();

fs.rmSync(SHOTS, {recursive: true, force: true});
fs.mkdirSync(SHOTS, {recursive: true});

const failures = [];
const server = await serve(PORT);
const browser = await chromium.launch();

// One page, its problems collected while it lives.
async function open(context, url) {
  const page = await context.newPage();
  const problems = [];
  watch(page, problems);
  await page.goto(url, {waitUntil: "load", timeout: 120000});
  return {page, problems};
}

function watch(page, problems) {
  page.on("console", (message) => {
    if (message.type() !== "error") return;
    const text = message.text();
    if (!TOLERATED.some((pattern) => pattern.test(text))) problems.push(`console: ${text.slice(0, 300)}`);
  });
  page.on("pageerror", (error) => problems.push(`page error: ${error.message.slice(0, 300)}`));
  page.on("request", (request) => {
    const url = new URL(request.url());
    if (!/^https?:$/.test(url.protocol) || ALLOWED.has(url.host)) return;
    problems.push(`request to another host: ${request.url().slice(0, 200)}`);
  });
  page.on("response", (response) => {
    if (response.status() >= 400) problems.push(`HTTP ${response.status()} ${response.url()}`);
  });
}

// Rendered: the frontend has put a page on the screen, and no error popup of
// abap2UI5 (a dump of the backend, a failed roundtrip) is open.
async function rendered(page, problems) {
  await page.waitForSelector(".sapMPage, .sapFDynamicPage, .sapUxAPObjectPageLayout, .sapMShellContent", {timeout: 60000});
  // the controls load their libraries after the first rendering
  await page.waitForTimeout(2500);
  const popup = await page.locator(".sapMMessageBoxError, .sapMDialog .sapMMsgBoxText, .sapMDialogError").count();
  if (popup) problems.push(`an error popup is open: ${(await page.locator(".sapMDialog").first().innerText()).slice(0, 300)}`);
}

try {
  const context = await browser.newContext({viewport: {width: 1400, height: 900}});

  // the overview: one row per demo, and Open starts one in a new tab
  {
    const {page, problems} = await open(context, BASE);
    try {
      await page.waitForSelector(".sapMLIB.sapMListTblRow", {timeout: 120000});
      const rows = await page.locator(".sapMLIB.sapMListTblRow").count();
      if (rows < 10) problems.push(`the overview lists ${rows} demos`);
      if (!page.url().includes("app_start=z2ui5_cl_cci_sample_00")) problems.push(`the page did not open on the overview (${page.url()})`);
      await page.screenshot({path: path.join(SHOTS, "00-overview.png")});
      if (only.length === 0) {
        const [tab] = await Promise.all([
          context.waitForEvent("page", {timeout: 30000}),
          page.getByRole("button", {name: /Open/}).first().click(),
        ]);
        const tabProblems = [];
        watch(tab, tabProblems);
        await tab.waitForLoadState("load");
        await rendered(tab, tabProblems);
        if (!/app_start=z2ui5_cl_cci_sample_\d+/i.test(tab.url())) tabProblems.push(`Open did not start a demo (${tab.url()})`);
        problems.push(...tabProblems.map((p) => `Open: ${p}`));
        await tab.close();
      }
    } catch (error) {
      problems.push(error.message.split("\n")[0]);
    }
    await page.close();
    if (problems.length) failures.push({demo: "overview", problems});
    console.log(`smoke: overview ${problems.length ? "FAILED" : "ok"}`);
  }

  for (const demo of demos) {
    const {page, problems} = await open(context, `${BASE}?app_start=${demo}`);
    try {
      await rendered(page, problems);
    } catch (error) {
      problems.push(error.message.split("\n")[0]);
    }
    await page.screenshot({path: path.join(SHOTS, `${demo.slice(-2)}.png`)}).catch(() => {});
    await page.close();
    if (problems.length) failures.push({demo, problems});
    console.log(`smoke: ${demo} ${problems.length ? "FAILED" : "ok"}`);
  }
} finally {
  await browser.close();
  server.close();
}

if (failures.length > 0) {
  console.error(`\nsmoke: ${failures.length} of ${demos.length + 1} pages with problems`);
  for (const {demo, problems} of failures) {
    console.error(`  ${demo}`);
    for (const problem of problems) console.error(`    ${problem}`);
  }
  process.exit(1);
}
console.log(`smoke: the overview and ${demos.length} demos boot in the browser, screenshots in build-smoke/`);
