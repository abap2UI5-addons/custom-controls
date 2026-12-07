// Playwright: web/'s devDependency, or the one installed globally next to Node
import { createRequire } from "node:module";
import { execSync } from "node:child_process";
const require = createRequire(import.meta.url);
const { chromium } = require(require.resolve("playwright", {
  paths: [new URL("../../web/node_modules", import.meta.url).pathname, execSync("npm root -g").toString().trim()],
}));
import { start, log } from "./server.mjs";
const [mode = "local", core = "tess_core_simd.js", langs = "eng", csp = "", imgs = "delivery_en.jpg,typeplate_en.jpg"] = process.argv.slice(2);
const PORT = 8123, ORIGIN = `http://127.0.0.1:${PORT}`;
const srv = await start(PORT, csp || null);
// backstop: no host name except the page's resolves at all
const browser = await chromium.launch({ args: ["--host-resolver-rules=MAP * ~NOTFOUND , EXCLUDE 127.0.0.1"] });
const ctx = await browser.newContext();
const offOrigin = [];
await ctx.route("**/*", (route) => {
  const u = route.request().url();
  if (u.startsWith(ORIGIN + "/") || u.startsWith("blob:") || u.startsWith("data:")) return route.continue();
  offOrigin.push(u); return route.abort("blockedbyclient");
});
const page = await ctx.newPage();
const consoleLines = [];
page.on("console", (m) => consoleLines.push(m.type() + ": " + m.text()));
page.on("pageerror", (e) => consoleLines.push("pageerror: " + e.message));
page.on("worker", (w) => consoleLines.push("worker started: " + w.url().slice(0, 140)));
page.on("requestfailed", (r) => { const u = r.url(); if (!u.startsWith(ORIGIN)) offOrigin.push("failed: " + u); });
// CDP: network events of every target (page and dedicated workers)
const cdp = await ctx.newCDPSession(page);
await page.goto(ORIGIN + "/index.html");
const res = await Promise.race([page.evaluate((o) => window.SPIKE(o), { mode, core, langs: langs.split("+"), images: imgs.split(",") }), new Promise((ok) => setTimeout(() => ok({ error: "timeout 60 s", timings: {}, texts: {} }), +(process.env.LIMIT || 60000)))]);
res.offOrigin = offOrigin;
res.serverLog = log.map((l) => l.replace(/z2ui5-version=[0-9a-f]+/, "z2ui5-version=<hash>").slice(0, 160));
res.console = consoleLines.slice(0, 40);
console.log(JSON.stringify(res, null, 1));
await browser.close(); srv.close();
const ok = !res.error && offOrigin.length === 0;
process.exit(ok ? 0 : 1);
