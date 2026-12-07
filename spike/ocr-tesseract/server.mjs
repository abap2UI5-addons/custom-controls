// Stand-in for the abap2UI5 endpoint: GET /sap/bc/z2ui5?z2ui5-bundle=cci&z2ui5-name=lib/<file>
// answers the text, Content-Type text/css for .css, JavaScript otherwise, like the core.
import http from "node:http";
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { embedWasm } from "../../tools/embed-wasm.mjs";
const ROOT = new URL("../../", import.meta.url).pathname;
const NM = ROOT + "node_modules/";
const W = new URL("./www/", import.meta.url).pathname;
const t = (p) => readFileSync(p, "utf8");
const data = (l) => embedWasm(readFileSync(`${NM}@tesseract.js-data/${l}/4.0.0_best_int/${l}.traineddata.gz`), `${l}.traineddata.gz`, `@tesseract.js-data/${l} 4.0.0_best_int`);
export const LIB = {
  "tesseract.min.js": t(NM + "tesseract.js/dist/tesseract.min.js"),
  "tess_tworker.js": t(NM + "tesseract.js/dist/worker.min.js"),
  "tess_worker.js": t(W + "tess_worker.js"),
  "tess_core_simd.js": t(NM + "tesseract.js-core/tesseract-core-simd-lstm.wasm.js"),
  "tess_core_plain.js": t(NM + "tesseract.js-core/tesseract-core-lstm.wasm.js"),
  "tess_core_rsimd.js": t(NM + "tesseract.js-core/tesseract-core-relaxedsimd-lstm.wasm.js"),
  "tess_eng.js": data("eng"),
  "tess_deu.js": data("deu"),
};
if (process.env.LIBDIR) { const { readdirSync } = await import("node:fs"); for (const k of Object.keys(LIB)) delete LIB[k]; for (const f of readdirSync(process.env.LIBDIR)) LIB[f] = t(process.env.LIBDIR + "/" + f); }
for (const f of process.env.EXTRA_LIBS ? JSON.parse(process.env.EXTRA_LIBS) : []) LIB[f.name] = t(f.path);
const HASH0 = Object.fromEntries(Object.entries(LIB).map(([k, v]) => [k, createHash("sha1").update(v).digest("hex")]));
// with LIBDIR: the hashes LibUrls.js carries, as Util.libUrl sends them
const HASH = { ...HASH0 };
if (process.env.LIBURLS) { const src = t(process.env.LIBURLS); for (const m of src.matchAll(/"lib\/([A-Za-z0-9_.]+)": "([0-9a-f]+)"/g)) HASH[m[1]] = m[2]; }
export const log = [];
export function start(port, csp) {
  return new Promise((ok) => {
    const srv = http.createServer((req, res) => {
      const u = new URL(req.url, "http://x");
      log.push(req.url);
      if (u.pathname === "/sap/bc/z2ui5") {
        const name = (u.searchParams.get("z2ui5-name") || "").replace(/^lib\//, "");
        if (u.searchParams.get("z2ui5-bundle") !== "cci" || !LIB[name]) { res.writeHead(404); return res.end(); }
        res.writeHead(200, { "Content-Type": name.endsWith(".css") ? "text/css" : "application/javascript", "Cache-Control": "max-age=31536000, immutable", ...(process.env.ENDPOINT_CSP ? { "Content-Security-Policy": process.env.ENDPOINT_CSP } : {}) });
        return res.end(LIB[name]);
      }
      if (u.pathname === "/hashes.json") { res.writeHead(200, { "Content-Type": "application/json" }); return res.end(JSON.stringify(HASH)); }
      let file = u.pathname === "/" ? "index.html" : u.pathname.slice(1);
      try {
        const body = file.startsWith("img/") ? readFileSync(new URL("./img/" + file.slice(4), import.meta.url)) : readFileSync(W + file);
        const ct = file.endsWith(".html") ? "text/html" : file.endsWith(".js") ? "application/javascript" : "image/jpeg";
        const h = { "Content-Type": ct };
        if (csp && file.endsWith(".html")) h["Content-Security-Policy"] = csp;
        res.writeHead(200, h); res.end(body);
      } catch { res.writeHead(404); res.end(); }
    });
    srv.listen(port, "127.0.0.1", () => ok(srv));
  });
}
