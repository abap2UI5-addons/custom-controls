// Drives the Kanban and the OrgChart in a real OpenUI5 with real input, and
// fails on any FAIL. Optional: not part of `npm run check`.
//
// The browser check (overlay-check) renders the controls with a stand-in for
// the RenderManager. This one boots OpenUI5 and lets its renderer draw them -
// apiVersion 2, which patches the DOM it finds instead of writing it anew -
// and moves cards the way a user does: a native HTML5 drag with the mouse
// (SortableJS in its native mode), a drag with a finger (touch events, its
// fallback mode) and Ctrl with an arrow key; after each the model, the event
// and the DOM must say the same, with no card lost or doubled. Also: rows
// from the server during a drag, a rendering of the board and of a parent
// that writes a string, the focus and the scroll position over both. The
// OrgChart is walked with the keys from Tab to Home and End.
//
// It needs what the repository does not carry, and is skipped without it:
//
// - OpenUI5: the packages @openui5/sap.ui.core and sap.m with a theme
//   library, installed where package.json does not record them, e.g.
//     npm install --no-save @openui5/sap.ui.core@1.71.82 @openui5/sap.m@1.71.82 @openui5/themelib_sap_belize@1.71.82
//   or several versions side by side, each in a folder of its own, named in
//   UI5_DIRS (separated by the path delimiter):
//     UI5_DIRS=/tmp/ui5-171:/tmp/ui5-154 npm run check:ui5
//   (each folder holds node_modules/@openui5/...). The packages carry no
//   compiled theme, so the controls draw with the fallbacks of their CSS
//   variables - what is checked is behaviour, not colour.
// - Playwright with its Chromium (require("playwright"), e.g. global).
//
// Run: npm run check:ui5
import { existsSync, mkdirSync, readFileSync, readdirSync, statSync, writeFileSync } from "node:fs";
import { createServer } from "node:http";
import { createRequire } from "node:module";
import { delimiter, dirname, extname, join, normalize, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { abapMethodResult } from "./abap-text.mjs";
import { LIB_CLASS_PREFIX } from "./app2abap.mjs";
import { loadConfig } from "./vendor.mjs";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

const installs = (process.env.UI5_DIRS ? process.env.UI5_DIRS.split(delimiter) : [ROOT])
  .filter(Boolean)
  .map((dir) => join(resolve(dir), "node_modules", "@openui5"))
  .filter((dir) => existsSync(join(dir, "sap.ui.core", "src", "sap-ui-core.js")));
if (!installs.length) {
  console.log("ui5-check: no OpenUI5 found, skipping (npm install --no-save @openui5/sap.ui.core @openui5/sap.m, or UI5_DIRS)");
  process.exit(0);
}

let chromium;
try {
  ({ chromium } = createRequire(import.meta.url)("playwright"));
} catch (e) {
  console.log("ui5-check: no Playwright found, skipping");
  process.exit(0);
}

// lib/cytoscape_dagre.js as a system serves it: the committed classes, each
// read back the way ABAP would evaluate its get( )
{
  const entry = loadConfig().entries.find((candidate) => candidate.key === "cytoscapeDagre");
  const part = (file) => Number(/_(\d+)\.clas\.abap$/.exec(file)?.[1] ?? 1);
  const classes = readdirSync(join(ROOT, "src", "01"))
    .filter((file) => new RegExp(`^${LIB_CLASS_PREFIX}${entry.id}(_\\d+)?\\.clas\\.abap$`).test(file))
    .sort((a, b) => part(a) - part(b));
  mkdirSync(join(ROOT, "build", "check"), { recursive: true });
  writeFileSync(
    join(ROOT, "build", "check", "cytoscape_dagre.js"),
    classes.map((file) => abapMethodResult(readFileSync(join(ROOT, "src", "01", file), "utf8"), "get")).join(""),
    "utf8",
  );
}

const TYPES = { ".js": "text/javascript", ".html": "text/html", ".css": "text/css", ".json": "application/json" };

// /resources/ from the packages of one install, /repo/ from the repository
function serve(install) {
  const sources = readdirSync(install).map((name) => join(install, name, "src"));
  const server = createServer((request, response) => {
    const path = normalize(decodeURIComponent(new URL(request.url, "http://localhost").pathname));
    let file = null;
    if (path.startsWith("/resources/")) {
      file = sources.map((source) => join(source, path.slice(11))).find((candidate) => existsSync(candidate));
    } else if (path.startsWith("/repo/")) file = join(ROOT, path.slice(6));
    if (!file || !(file.startsWith(ROOT + sep) || sources.some((source) => file.startsWith(source + sep))) ||
      !existsSync(file) || statSync(file).isDirectory()) {
      response.writeHead(404);
      response.end();
      return;
    }
    response.writeHead(200, { "Content-Type": TYPES[extname(file)] || "application/octet-stream" });
    response.end(readFileSync(file));
  });
  return new Promise((done) => server.listen(0, "127.0.0.1", () => done(server)));
}

let failures = 0;
let prefix = "";
function check(ok, what) {
  console.log(`  ${ok ? "PASS" : "FAIL"}  ${prefix}${what}`);
  if (!ok) failures += 1;
}

// what the console says that is not the missing compiled theme
const IGNORED = /themes|library\.css|favicon|404|sap-ui-version|Permissions policy/;

async function open(browser, base, control, theme) {
  const context = await browser.newContext({ hasTouch: true });
  const page = await context.newPage();
  const errors = [];
  page.on("console", (message) => {
    if (message.type() === "error" && !IGNORED.test(message.text())) errors.push(message.text());
  });
  page.on("pageerror", (error) => errors.push(error.message));
  await page.goto(`${base}/repo/tools/ui5-check.html?control=${control}&theme=${theme}`);
  const version = await page.evaluate(() => window.ready);
  return { context, page, errors, version };
}

async function kanban(browser, base, theme) {
  const { context, page, errors } = await open(browser, base, "kanban", theme);
  const state = () => page.evaluate(() => window.state());
  const card = (key) => `#kb .z2ui5CciKanbanCard[data-key='${key}']`;
  const list = (column) => `#kb .z2ui5CciKanbanList[data-column='${column}']`;
  const box = (selector) => page.locator(selector).boundingBox();
  // a rendering, and SortableJS made anew on the lists it left
  const settle = async (renders) => {
    await page.waitForFunction((n) => window.renders > n, renders, { timeout: 5000 }).catch(() => {});
    await page
      .waitForFunction(() => {
        const lists = Array.from(document.querySelectorAll("#kb .z2ui5CciKanbanList"));
        const own = window.kb.control._sortables || [];
        return own.length === lists.length && own.every((s) => lists.includes(s.el));
      }, null, { timeout: 5000 })
      .catch(() => {});
    await page.waitForTimeout(250);
  };
  await settle(-1);
  let rows = 7;
  let moves = 0;

  async function verify(label, expect) {
    const s = await state();
    check(s.agree, `Kanban ${label}: the DOM is what the rows say (${JSON.stringify(s.dom)} / ${s.rows})`);
    check(!s.duplicates && !s.strays.length, `Kanban ${label}: no card twice, nothing else in a list ${s.strays.join(" ")}`);
    check(s.rows === s.controlRows && s.rowCount === rows && s.fieldsKept, `Kanban ${label}: the model has the control's rows, none lost (${s.rowCount})`);
    check(s.sortables === s.openLists && s.liveSortables === s.openLists,
      `Kanban ${label}: one SortableJS per open list, none left over (${s.liveSortables}/${s.sortables} of ${s.openLists})`);
    if (expect) {
      moves += 1;
      const event = s.events.filter((entry) => entry[0] === "cardMove");
      const last = event.length ? event[event.length - 1][1] : {};
      const column = s.dom[expect.to] || [];
      if (expect.column) check(column.join(",") === expect.column.join(","), `Kanban ${label}: ${expect.to} is ${expect.column.join(",")} (${column.join(",")})`);
      check(event.length === moves && last.key === expect.key && last.from === expect.from && last.to === expect.to && column[last.index] === expect.key,
        `Kanban ${label}: one cardMove, and it says where the card is drawn (${JSON.stringify(last)})`);
    }
    return s;
  }

  const point = async (selector, where) => {
    const b = await box(selector);
    return { x: b.x + b.width / 2, y: where === "top" ? b.y + 4 : where === "bottom" ? b.y + b.height - 6 : b.y + b.height / 2 };
  };

  // Playwright drives Chromium's own drag and drop: dragstart, dragover, drop
  async function mouseDrag(key, target, where, during) {
    const from = await point(card(key));
    const to = await point(target, where);
    const renders = (await state()).renders;
    await page.mouse.move(from.x, from.y);
    await page.mouse.down();
    await page.mouse.move(from.x + 5, from.y + 5, { steps: 3 });
    await page.mouse.move(to.x, to.y, { steps: 20 });
    await page.waitForTimeout(200);
    if (during) await during();
    await page.mouse.move(to.x, to.y + 1, { steps: 2 });
    await page.waitForTimeout(200);
    await page.mouse.up();
    await settle(renders);
  }

  // a finger: held past the delay of 150 ms, then moved
  async function touchDrag(key, target, where) {
    const cdp = await context.newCDPSession(page);
    const from = await point(card(key));
    const to = await point(target, where);
    const renders = (await state()).renders;
    const touch = (type, x, y) => cdp.send("Input.dispatchTouchEvent", { type, touchPoints: type === "touchEnd" ? [] : [{ x, y }] });
    await touch("touchStart", from.x, from.y);
    await page.waitForTimeout(300);
    for (let i = 1; i <= 20; i += 1) {
      await touch("touchMove", from.x + ((to.x - from.x) * i) / 20, from.y + ((to.y - from.y) * i) / 20);
      await page.waitForTimeout(25);
    }
    await page.waitForTimeout(200);
    await touch("touchMove", to.x, to.y + 1);
    await page.waitForTimeout(200);
    await touch("touchEnd");
    await settle(renders);
  }

  async function keys(key, combo) {
    const renders = (await state()).renders;
    if (key) await page.locator(card(key)).focus();
    await page.keyboard.press(combo);
    await settle(renders);
  }

  await verify("as drawn");
  await mouseDrag("1", card("4"), "bottom");
  let s = await verify("mouse drag 1 to Offer", { key: "1", from: "A", to: "B", column: ["4", "1", "5"] });
  check(s.focus === "1", `Kanban: the dragged card keeps the focus (${s.focus})`);
  await mouseDrag("5", card("6"), "top");
  await verify("mouse drag 5 to Won", { key: "5", from: "B", to: "C", column: ["5", "6"] });
  await mouseDrag("3", card("2"), "top");
  await verify("mouse drag 3 up in Lead", { key: "3", from: "A", to: "A", column: ["3", "2"] });
  await touchDrag("2", card("1"), "bottom");
  await verify("finger drag 2 to Offer", { key: "2", from: "A", to: "B", column: ["4", "1", "2"] });
  await touchDrag("2", list("A"), "bottom");
  await verify("finger drag 2 back to Lead", { key: "2", from: "B", to: "A", column: ["3", "2"] });
  await keys("6", "Control+ArrowLeft");
  s = await verify("Ctrl+ArrowLeft 6 to Offer", { key: "6", from: "C", to: "B", column: ["4", "6", "1"] });
  check(s.focus === "6" && /Offer, 2/.test(s.live), `Kanban: the focus stays on the card, the move is announced (${s.focus}, ${s.live})`);
  await keys("", "Control+ArrowDown");
  await verify("Ctrl+ArrowDown 6", { key: "6", from: "B", to: "B", column: ["4", "1", "6"] });
  await keys("", "Control+ArrowRight");
  s = await verify("Ctrl+ArrowRight 6 to Won", { key: "6", from: "B", to: "C", column: ["5", "6"] });
  check(s.focus === "6", `Kanban: the focus is still on the card after the third move (${s.focus})`);
  await mouseDrag("4", list("C"), "bottom");
  await verify("mouse drag 4 to the end of Won", { key: "4", from: "B", to: "C", column: ["5", "6", "4"] });

  // the rows back from the server, as a copy: nothing is drawn
  let renders = (await state()).renders;
  await page.evaluate(() => window.kb.model.setProperty("/cards", JSON.parse(JSON.stringify(window.kb.model.getProperty("/cards")))));
  await page.waitForTimeout(300);
  s = await verify("rows back from the server");
  check(s.renders === renders, "Kanban: the same rows from the server draw nothing");
  // the server moves a card itself
  await page.evaluate(() => {
    const next = JSON.parse(JSON.stringify(window.kb.model.getProperty("/cards")));
    next.find((row) => row.KEY === "5").COLUMN = "A";
    window.kb.model.setProperty("/cards", next);
  });
  await settle(renders);
  s = await verify("a move of the server");
  check(s.dom.A.includes("5"), "Kanban: a move of the server is drawn");

  // the focus and the scroll position over a rendering of the board (patched)
  // and of its parent (a string that replaces the DOM)
  renders = (await state()).renders;
  await page.evaluate(() => {
    const next = window.kb.model.getProperty("/cards").slice();
    for (let i = 0; i < 12; i += 1) next.push({ KEY: `x${i}`, COLUMN: "A", TITLE: `more ${i}` });
    window.kb.model.setProperty("/cards", next);
    window.kb.control.setHeight("300px");
  });
  rows += 12;
  await settle(renders);
  for (const whose of ["board", "parent"]) {
    const kept = await page.evaluate(async (which) => {
      document.querySelector("#kb .z2ui5CciKanbanList[data-column='A']").scrollTop = 90;
      document.querySelector("#kb .z2ui5CciKanbanCard[data-key='x3']").focus({ preventScroll: true });
      const before = window.renders;
      (which === "board" ? window.kb.control : window.kb.wrap).invalidate();
      await new Promise((done) => setTimeout(done, 300));
      return {
        renders: window.renders - before,
        top: document.querySelector("#kb .z2ui5CciKanbanList[data-column='A']").scrollTop,
        focus: document.activeElement.getAttribute("data-key"),
      };
    }, whose);
    check(kept.renders === 1 && kept.top === 90 && kept.focus === "x3",
      `Kanban: a rendering of the ${whose} keeps the scroll position and the focus (${JSON.stringify(kept)})`);
    await page.waitForTimeout(200);
    await verify(`after a rendering of the ${whose}`);
  }
  await page.evaluate(() => { document.querySelector("#kb .z2ui5CciKanbanList[data-column='A']").scrollTop = 0; });
  await mouseDrag("2", card("1"), "top");
  await verify("mouse drag after a string rendering", { key: "2", from: "A", to: "B", column: ["2", "1"] });

  // rows from the server during a drag are drawn after the drop
  renders = (await state()).renders;
  const won = (await state()).dom.C;
  let during = -1;
  await mouseDrag("3", list("C"), "bottom", async () => {
    await page.evaluate(() => {
      const next = JSON.parse(JSON.stringify(window.kb.model.getProperty("/cards")));
      next.push({ KEY: "new", COLUMN: "B", TITLE: "from the server" });
      window.kb.model.setProperty("/cards", next);
    });
    await page.waitForTimeout(150);
    during = await page.evaluate(() => window.renders);
  });
  rows += 1;
  s = await verify("drop after rows came during the drag", { key: "3", from: "A", to: "C", column: won.concat(["3"]) });
  check(during === renders && s.dom.B.includes("new"), `Kanban: nothing drawn during the drag, the new row after the drop (${renders} -> ${during})`);

  // a rendering the drag cannot wait for gives it up, the card stays
  const count = (await state()).events.length;
  await mouseDrag("1", list("A"), "bottom", () => page.evaluate(() => window.kb.wrap.invalidate()));
  s = await verify("drag given up by a rendering of the parent");
  check(s.events.length === count && s.dom.B.includes("1"), "Kanban: no cardMove for a drag that was given up");

  // between the drop and the rendering no frame shows the card back where
  // it came from
  await page.evaluate(() => {
    window.frames = [];
    const look = () => {
      window.frames.push(Array.from(document.querySelectorAll("#kb .z2ui5CciKanbanList"))
        .map((l) => `${l.getAttribute("data-column")}:${Array.from(l.children).map((c) => c.getAttribute("data-key")).join(",")},`).join(" "));
      if (window.frames.length < 400) requestAnimationFrame(look);
    };
    requestAnimationFrame(look);
  });
  const lead = (await state()).dom.A;
  await mouseDrag("6", list("A"), "bottom");
  s = await verify("mouse drag 6 to Lead", { key: "6", from: "C", to: "A" });
  check(lead.every((key) => s.dom.A.includes(key)), "Kanban: Lead keeps its cards");
  const frames = await page.evaluate(() => window.frames);
  const after = frames.slice(frames.findIndex((frame) => /A:[^ ]*\b6,/.test(frame)));
  check(after.length > 0 && !after.some((frame) => /C:[^ ]*\b6,/.test(frame)), `Kanban: no frame shows the card back in Won after the drop (${after.length} frames)`);

  check(!errors.length, `Kanban: no error in the console ${errors.join(" | ")}`);
  await context.close();
}

async function orgChart(browser, base, theme) {
  const { context, page, errors } = await open(browser, base, "orgchart", theme);
  await page.waitForFunction(() => window.oc.control._cy, null, { timeout: 15000 });
  await page.waitForTimeout(300);
  const state = () => page.evaluate(() => window.state());
  const press = async (key) => {
    await page.keyboard.press(key);
    await page.waitForTimeout(80);
    return state();
  };
  const x = (key) => page.evaluate((id) => window.oc.control._cy.getElementById(id).position("x"), key);

  await page.focus("#before");
  let s = await press("Tab");
  check(s.active === "oc" && s.ring === "CEO" && s.outline > 0 && s.live === "Anna Berg, Chief Executive, Board, 2 direct reports, open",
    `OrgChart: Tab reaches the chart, a ring on the top, announced (${s.ring}: ${s.live})`);
  const [left, right] = (await x("FIN")) < (await x("SAL")) ? ["FIN", "SAL"] : ["SAL", "FIN"];
  s = await press("ArrowDown");
  check(s.ring === left, `OrgChart: ArrowDown goes to the report on the left (${s.ring})`);
  s = await press("ArrowRight");
  check(s.ring === right, `OrgChart: ArrowRight to the colleague (${s.ring})`);
  s = await press("ArrowRight");
  check(s.ring === right, "OrgChart: and no further");
  if (right !== "SAL") s = await press("ArrowLeft");
  s = await press(" ");
  check(s.modelCollapsed === "SAL" && !s.shown.includes("EMEA") && /folded$/.test(s.live) &&
    JSON.stringify(s.events[s.events.length - 1]) === JSON.stringify(["toggle", "SAL", true]),
    `OrgChart: Space folds the team - the model, the chart, toggle, the announcement (${s.modelCollapsed}: ${s.live})`);
  s = await press("ArrowDown");
  check(s.ring === "SAL", "OrgChart: ArrowDown does not enter a folded team");
  s = await press("+");
  check(s.modelCollapsed === "" && s.shown.includes("EMEA") && /open$/.test(s.live), `OrgChart: + opens it (${s.live})`);
  s = await press("End");
  check(s.ring === s.shown[s.shown.length - 1] && s.inView, `OrgChart: End goes to the last box (${s.ring})`);
  s = await press("Enter");
  check(s.modelSelected === s.ring && s.selected === s.ring && JSON.stringify(s.events[s.events.length - 1]) === JSON.stringify(["nodePress", s.ring]),
    `OrgChart: Enter selects it - selectedKey in the model, nodePress (${s.modelSelected})`);
  s = await press("Home");
  check(s.ring === "CEO" && s.selected !== "CEO", "OrgChart: Home goes to the top; the selection stays where it was");

  // zoomed in on the top, the box the keys reach is moved into view
  await page.evaluate(() => {
    const cy = window.oc.control._cy;
    cy.zoom(2.5);
    cy.center(cy.getElementById("CEO"));
  });
  for (const key of ["ArrowDown", "ArrowDown", "ArrowRight"]) s = await press(key);
  check(s.inView && ["AP", "AR", "EMEA", "APJ"].includes(s.ring), `OrgChart: zoomed in, the focused box ${s.ring} is moved into view`);

  // a click on a badge that folds the focused box away: the chart keeps the
  // focus, which moves to the manager; no ring for the mouse until a key
  const manager = await page.evaluate((key) => window.oc.control._t.parent.get(key), s.ring);
  await page.evaluate(() => window.oc.control._fit());
  const badge = await page.evaluate((key) => {
    const at = window.oc.control._cy.getElementById(`${key}\u0001badge`).renderedPosition();
    const frame = document.getElementById("oc").getBoundingClientRect();
    return { x: frame.left + at.x, y: frame.top + at.y };
  }, manager);
  await page.mouse.click(badge.x, badge.y);
  await page.waitForTimeout(150);
  s = await state();
  check(s.modelCollapsed === manager && s.current === manager && s.active === "oc" && s.ring === "",
    `OrgChart: a badge clicked folds the focused box away, the focus goes to ${manager} (${s.current}, ${s.active})`);
  s = await press("ArrowUp");
  check(s.ring === "CEO" && s.outline > 0, `OrgChart: the next key shows the ring again (${s.ring})`);

  // a rendering of the control: the chart is drawn anew and still reached
  await page.evaluate(() => window.oc.control.invalidate());
  await page.waitForFunction(() => window.oc.control._cy, null, { timeout: 5000 });
  await page.waitForTimeout(300);
  await page.focus("#before");
  s = await press("Tab");
  check(s.active === "oc" && s.ring === "CEO", `OrgChart: after a rendering Tab reaches it again (${s.ring})`);
  s = await press("Tab");
  check(s.ring === "", "OrgChart: no ring once the focus has left");

  check(!errors.length, `OrgChart: no error in the console ${errors.join(" | ")}`);
  await context.close();
}

const browser = await chromium.launch();
try {
  for (const install of installs) {
    const server = await serve(install);
    const base = `http://127.0.0.1:${server.address().port}`;
    const theme = existsSync(join(install, "themelib_sap_horizon")) ? "sap_horizon" : "sap_belize";
    const version = JSON.parse(readFileSync(join(install, "sap.ui.core", "package.json"), "utf8")).version;
    console.log(`ui5-check: OpenUI5 ${version} (${theme}) from ${install}`);
    prefix = `${version} `;
    await kanban(browser, base, theme);
    await orgChart(browser, base, theme);
    server.close();
  }
} finally {
  await browser.close();
}

if (failures) {
  console.error(`ui5-check: ${failures} check(s) failed`);
  process.exit(1);
}
console.log("ui5-check: all checks passed");
