// The photo of the Panorama demo (z2ui5_cl_cci_sample_51): a made-up
// warehouse aisle as a 360-degree camera would take it - equirectangular,
// 1024 x 512 pixels: racks on both sides, one upright bent, a fire
// extinguisher sign at the far end, the gate behind. Drawn on a canvas in
// Chromium (the Playwright of web/) and saved as a JPEG of about 34 KB,
// which the demo holds as string literals:
//
//   node tools/panorama-photo.mjs     prints the ABAP statements to paste
//
// tools/panorama.test.mjs holds the demo's literals to a JPEG of 2:1.
import { createRequire } from "node:module";

const require = createRequire(new URL("../web/package.json", import.meta.url));
const { chromium } = require("playwright");
const browser = await chromium.launch();
const page = await browser.newPage();
const url = await page.evaluate(() => {
  const W = 2048, H = 1024;
  const c = document.createElement("canvas"); c.width = W; c.height = H;
  const g = c.getContext("2d");
  // equirectangular: x = longitude (0..360), y = latitude (+90 top .. -90 bottom)
  const X = (lon) => ((lon % 360) + 360) % 360 / 360 * W;
  const Y = (lat) => (90 - lat) / 180 * H;
  // a hall: walls at distance d, height of an object at distance r -> latitude atan(h/r)
  const lat = (h, r) => Math.atan2(h, r) * 180 / Math.PI;
  // ceiling
  let gr = g.createLinearGradient(0, 0, 0, Y(0));
  gr.addColorStop(0, "#5a6068"); gr.addColorStop(1, "#c9ced4");
  g.fillStyle = gr; g.fillRect(0, 0, W, Y(0));
  // floor
  gr = g.createLinearGradient(0, Y(0), 0, H);
  gr.addColorStop(0, "#9a9a94"); gr.addColorStop(1, "#5f5f5a");
  g.fillStyle = gr; g.fillRect(0, Y(0), W, H - Y(0));
  const eye = 1.6;
  // the far wall band
  g.fillStyle = "#d8dde2"; g.fillRect(0, Y(lat(6 - eye, 30)), W, Y(lat(-eye, 30)) - Y(lat(6 - eye, 30)));
  // ceiling lights
  for (let lon = 0; lon < 360; lon += 30) for (const r of [6, 12, 24]) {
    const y = Y(lat(8 - eye, r)); const w = 120 / r * 6;
    g.fillStyle = "#fffbe8"; g.fillRect(X(lon) - w / 2, y - 3, w, 6);
  }
  // racks: on the left (lon 40..140) and right (lon 220..320) sides, each a set of bays
  const rack = (lon0, lon1, r, damaged) => {
    const levels = [0, 1.5, 3, 4.5];
    for (let lon = lon0; lon < lon1; lon += 0.5) {
      // distance grows away from the side's centre
      const centre = (lon0 + lon1) / 2;
      const d = r / Math.cos((lon - centre) * Math.PI / 180);
      const top = Y(lat(6 - eye, d)), bottom = Y(lat(-eye, d));
      const x = X(lon), w = W / 720 + 0.5;
      // goods on the levels
      for (let i = 0; i < 3; i++) {
        const yb = Y(lat(levels[i] + 0.15 - eye, d)), yt = Y(lat(levels[i] + 1.2 - eye, d));
        const shade = ((Math.floor((lon - lon0) / 6) + i) % 3);
        g.fillStyle = ["#c49a5a", "#b88a4f", "#d2aa6a"][shade];
        g.fillRect(x, yt, w, yb - yt);
      }
      // beams
      for (const lv of levels) {
        const yb = Y(lat(lv - eye, d)), yt = Y(lat(lv + 0.15 - eye, d));
        g.fillStyle = "#e8711c"; g.fillRect(x, yt, w, Math.max(2, yb - yt));
      }
      // uprights every 9 degrees
      if (Math.abs(((lon - lon0) % 9)) < 0.5) {
        g.fillStyle = damaged && Math.abs(lon - (lon0 + 27)) < 1 ? "#1d3f8f" : "#1f4fb4";
        const dx = damaged && Math.abs(lon - (lon0 + 27)) < 1 ? 6 : 0;
        g.beginPath(); g.moveTo(x - 3, top); g.lineTo(x + 4, top); g.lineTo(x + 4 + dx, bottom); g.lineTo(x - 3 + dx, bottom); g.fill();
      }
    }
  };
  rack(35, 145, 4, true);
  rack(215, 325, 4, false);
  // the aisle: yellow floor lines towards 0 and 180 degrees
  g.strokeStyle = "#e3c11d"; g.lineWidth = 6;
  for (const side of [-1, 1]) {
    g.beginPath();
    let first = true;
    for (let lon = side > 0 ? 3 : 183; lon <= (side > 0 ? 177 : 357); lon += 1) {
      const s = Math.abs(Math.sin(lon * Math.PI / 180));
      const y = Y(lat(-eye, Math.min(2.2 / s, 60)));
      if (first) g.moveTo(X(lon), y); else g.lineTo(X(lon), y);
      first = false;
    }
    g.stroke();
  }
  // a fire extinguisher sign at the far end (lon 180)
  g.fillStyle = "#c4161c"; g.fillRect(X(178), Y(lat(2.4 - eye, 30)), X(182) - X(178), Y(lat(1.8 - eye, 30)) - Y(lat(2.4 - eye, 30)));
  // the gate at lon 0
  const gy = Y(lat(4 - eye, 30)), gh = Y(lat(-eye, 30)) - gy;
  g.fillStyle = "#7d858d"; g.fillRect(X(354), gy, W - X(354), gh); g.fillRect(0, gy, X(6), gh);
  g.fillStyle = "#5d646b"; for (let k = 0; k < 8; k++) { g.fillRect(X(354) + k * 6, gy, 2, gh); g.fillRect(k * 6, gy, 2, gh); }
  // noise
  const s = document.createElement("canvas");
  s.width = 1024;
  s.height = 512;
  s.getContext("2d").drawImage(c, 0, 0, 1024, 512);
  return s.toDataURL("image/jpeg", 0.7);
});
await browser.close();
const base64 = url.split(",")[1];
const lines = base64.match(/.{1,200}/g);
console.log("    result = concat_lines_of( VALUE string_table(");
lines.forEach((line, i) => console.log(`      ( \`${line}\` )${i === lines.length - 1 ? " ) )." : ""}`));
