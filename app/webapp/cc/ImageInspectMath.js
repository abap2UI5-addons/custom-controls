// z2ui5_cci.cc.ImageInspectMath - what the ImageInspect control finds in the
// pixels of a picture.
//
// Two questions, both answered in the browser, on RGBA pixels as a canvas
// hands them out (four bytes a pixel, row by row):
//
//   compare - where does a picture differ from its reference? The picture is
//             cut into cells; a cell with enough pixels that differ counts,
//             and cells that touch are one region.
//   count   - how many things of one colour are on it, and which of them
//             carry a mark of another colour? Pixels of a colour that touch
//             are one object.
//
// Pure: bytes in, plain objects out. tools/image-inspect.test.mjs checks it
// without a browser.
sap.ui.define([], () => {
  "use strict";

  const num = (value, fallback = 0) => {
    const parsed = typeof value === "number" ? value : Number.parseFloat(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  };

  /** A colour as [r, g, b]: #rgb, #rrggbb or rgb(r, g, b) - else null. */
  function rgb(value) {
    const text = String(value ?? "").trim().toLowerCase();
    let match = /^#([0-9a-f])([0-9a-f])([0-9a-f])$/.exec(text);
    if (match) return match.slice(1).map((c) => Number.parseInt(c + c, 16));
    match = /^#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/.exec(text);
    if (match) return match.slice(1).map((c) => Number.parseInt(c, 16));
    match = /^rgba?\(\s*(\d+)[\s,]+(\d+)[\s,]+(\d+)/.exec(text);
    if (match) return match.slice(1).map((c) => Math.min(Number.parseInt(c, 10), 255));
    return null;
  }

  /** The size a picture is analysed at: at most `limit` wide, its proportions kept. */
  function size(width, height, limit) {
    const w = Math.max(Math.round(num(width)), 0);
    const h = Math.max(Math.round(num(height)), 0);
    const most = Math.max(Math.round(num(limit, 480)), 16);
    if (!w || !h) return { w: 0, h: 0, scale: 1 };
    if (w <= most) return { w, h, scale: 1 };
    return { w: most, h: Math.max(Math.round((h * most) / w), 1), scale: most / w };
  }

  /**
   * The cells in which `sample` differs from `reference`: a pixel differs
   * when its three channels are together more than `threshold` apart, a cell
   * of `cell` x `cell` pixels counts from `min` such pixels on.
   * -> [{ x, y, w, h, pixels }]
   */
  function cells(reference, sample, w, h, options = {}) {
    const cell = Math.max(Math.round(num(options.cell, 10)), 1);
    const threshold = num(options.threshold, 200);
    const min = Math.max(Math.round(num(options.min, 8)), 1);
    const found = [];
    for (let y = 0; y < h; y += cell) {
      for (let x = 0; x < w; x += cell) {
        const right = Math.min(w, x + cell);
        const bottom = Math.min(h, y + cell);
        let bad = 0;
        for (let j = y; j < bottom; j += 1) {
          for (let i = x; i < right; i += 1) {
            const n = (j * w + i) * 4;
            const apart =
              Math.abs(reference[n] - sample[n]) + Math.abs(reference[n + 1] - sample[n + 1]) + Math.abs(reference[n + 2] - sample[n + 2]);
            if (apart > threshold) bad += 1;
          }
        }
        if (bad >= min) found.push({ x, y, w: right - x, h: bottom - y, pixels: bad });
      }
    }
    return found;
  }

  /**
   * Cells that touch - also at a corner - as one region: its bounding box and
   * the pixels that differ in it. -> [{ x, y, w, h, pixels, marked: true }],
   * from the top left.
   */
  function regions(list, cell = 10) {
    const step = Math.max(Math.round(num(cell, 10)), 1);
    const at = new Map(list.map((entry) => [`${entry.x / step}|${entry.y / step}`, entry]));
    const seen = new Set();
    const found = [];
    list.forEach((start) => {
      const first = `${start.x / step}|${start.y / step}`;
      if (seen.has(first)) return;
      seen.add(first);
      const queue = [start];
      const box = { left: start.x, top: start.y, right: start.x + start.w, bottom: start.y + start.h, pixels: 0 };
      for (let n = 0; n < queue.length; n += 1) {
        const entry = queue[n];
        box.left = Math.min(box.left, entry.x);
        box.top = Math.min(box.top, entry.y);
        box.right = Math.max(box.right, entry.x + entry.w);
        box.bottom = Math.max(box.bottom, entry.y + entry.h);
        box.pixels += entry.pixels;
        for (let dx = -1; dx <= 1; dx += 1) {
          for (let dy = -1; dy <= 1; dy += 1) {
            const key = `${entry.x / step + dx}|${entry.y / step + dy}`;
            if (!seen.has(key) && at.has(key)) {
              seen.add(key);
              queue.push(at.get(key));
            }
          }
        }
      }
      found.push({ x: box.left, y: box.top, w: box.right - box.left, h: box.bottom - box.top, pixels: box.pixels, marked: true });
    });
    return found;
  }

  // a colour without its brightness: every channel as a share of the largest
  const tone = (r, g, b) => {
    const max = Math.max(r, g, b, 1);
    return [r / max, g / max, b / max, max, (max - Math.min(r, g, b)) / max];
  };

  /**
   * A test whether a pixel has the colour `target`, whatever its brightness:
   * its tone is at most `tolerance` percent away. A colourful target is not
   * met by grey, white or black; a grey one only by grey of its brightness.
   */
  function matcher(target, tolerance) {
    const [tr, tg, tb, tmax, tsat] = tone(target[0], target[1], target[2]);
    const limit = (num(tolerance, 30) / 100) ** 2;
    const colourful = tsat >= 0.2;
    return (r, g, b) => {
      const max = Math.max(r, g, b);
      if (colourful) {
        if (max < 50 || (max - Math.min(r, g, b)) / max < 0.15) return false;
        const dr = r / max - tr;
        const dg = g / max - tg;
        const db = b / max - tb;
        return dr * dr + dg * dg + db * db <= limit;
      }
      const apart = (Math.abs(r - target[0]) + Math.abs(g - target[1]) + Math.abs(b - target[2])) / 765;
      return apart * apart <= limit && Math.abs(max - tmax) < 255;
    };
  }

  /**
   * The things of the colour `object` on a picture, and whether they carry
   * the colour `mark`: pixels of one of the two colours that touch are one
   * thing. It counts when it takes at least `minShare` percent of the picture,
   * fills at least `minFill` percent of its bounding box and is not mostly
   * mark; it is marked when at least `markShare` percent of it is mark.
   * -> [{ x, y, w, h, pixels, marked }], from the top left.
   */
  function objects(data, w, h, options = {}) {
    const isObject = matcher(options.object || [218, 156, 94], options.tolerance);
    const isMark = options.mark ? matcher(options.mark, options.tolerance) : () => false;
    const minPixels = (w * h * num(options.minShare, 0.4)) / 100;
    const minFill = num(options.minFill, 42) / 100;
    const markShare = num(options.markShare, 1.5) / 100;

    const mask = new Uint8Array(w * h);
    for (let i = 0; i < mask.length; i += 1) {
      const r = data[i * 4];
      const g = data[i * 4 + 1];
      const b = data[i * 4 + 2];
      if (isMark(r, g, b)) mask[i] = 2;
      else if (isObject(r, g, b)) mask[i] = 1;
    }

    const queue = new Int32Array(w * h);
    const found = [];
    for (let i = 0; i < mask.length; i += 1) {
      if (!mask[i]) continue;
      let left = w;
      let right = 0;
      let top = h;
      let bottom = 0;
      let marks = 0;
      let n = 0;
      const add = (k) => {
        if (!mask[k]) return;
        if (mask[k] === 2) marks += 1;
        mask[k] = 0;
        queue[n] = k;
        n += 1;
      };
      add(i);
      for (let j = 0; j < n; j += 1) {
        const k = queue[j];
        const x = k % w;
        const y = (k - x) / w;
        if (x < left) left = x;
        if (x > right) right = x;
        if (y < top) top = y;
        if (y > bottom) bottom = y;
        if (x > 0) add(k - 1);
        if (x < w - 1) add(k + 1);
        if (y > 0) add(k - w);
        if (y < h - 1) add(k + w);
      }
      const width = right - left + 1;
      const height = bottom - top + 1;
      if (n >= minPixels && n >= width * height * minFill && marks < n * 0.5) {
        found.push({ x: left, y: top, w: width, h: height, pixels: n, marked: marks >= n * markShare && marks > 0 });
      }
    }
    return found;
  }

  /** The regions as the rows the backend gets. */
  function rows(list) {
    return list.map((entry, index) => ({
      KEY: String(index + 1),
      X: entry.x,
      Y: entry.y,
      WIDTH: entry.w,
      HEIGHT: entry.h,
      PIXELS: entry.pixels,
      MARKED: Boolean(entry.marked),
    }));
  }

  /** Whether two tables of rows say the same - the control then has nothing to tell. */
  function same(a, b) {
    const left = Array.isArray(a) ? a : [];
    const right = Array.isArray(b) ? b : [];
    if (left.length !== right.length) return false;
    const flag = (value) => value === true || value === "X" || value === "true";
    return left.every((row, i) => {
      const other = right[i] || {};
      return (
        num(row.X) === num(other.X) &&
        num(row.Y) === num(other.Y) &&
        num(row.WIDTH) === num(other.WIDTH) &&
        num(row.HEIGHT) === num(other.HEIGHT) &&
        flag(row.MARKED) === flag(other.MARKED)
      );
    });
  }

  /** The figures of a result: how many regions, how many of them marked. */
  function summary(list) {
    return { count: list.length, marked: list.filter((entry) => entry.marked).length };
  }

  return { cells, matcher, num, objects, regions, rgb, rows, same, size, summary };
});
