/*
 * Serves ./build the way GitHub Pages serves a project page: below a sub
 * path, static files only.
 *
 *   node scripts/serve.mjs          http://localhost:8081/custom-controls/
 */
import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import {fileURLToPath} from "node:url";

const BUILD = fileURLToPath(new URL("../build/", import.meta.url));
const BASE = "/custom-controls/";
const TYPES = {
  ".html": "text/html; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json",
  ".wasm": "application/wasm",
};

export function serve(port) {
  const server = http.createServer((request, response) => {
    const pathname = new URL(request.url, "http://localhost").pathname;
    const file = path.join(BUILD, pathname.startsWith(BASE) ? pathname.slice(BASE.length) || "index.html" : "\0");
    if (!file.startsWith(BUILD) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) {
      response.statusCode = 404;
      response.end();
      return;
    }
    response.setHeader("Content-Type", TYPES[path.extname(file)] || "application/octet-stream");
    fs.createReadStream(file).pipe(response);
  });
  return new Promise((resolve) => server.listen(port, () => resolve(server)));
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const port = Number(process.env.PORT || 8081);
  await serve(port);
  console.log(`Serving ./build on http://localhost:${port}${BASE}`);
}
