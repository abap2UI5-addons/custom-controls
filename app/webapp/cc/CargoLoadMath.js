// z2ui5_cci.cc.CargoLoadMath - what may stand where on a load floor, and how
// the load is balanced.
//
// The floor is a grid of cells: x along the vehicle from its front, y across
// it, both from 0. An item takes WIDTH x DEPTH cells at X, Y and is HEIGHT
// cells high. An item whose ON names another one stands on that one, at the
// same place; one that is not LOADED waits on the dock beside the floor.
//
// The rules are the ones of z2ui5_cl_cci_cargo_load in ABAP - the control
// refuses a drop the class would refuse, and the class decides.
//
// Pure: rows in, plain objects out. tools/cargo-load.test.mjs checks it
// without a browser.
sap.ui.define([], () => {
  "use strict";

  const num = (value, fallback = 0) => {
    const parsed = typeof value === "number" ? value : Number.parseFloat(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  };
  const text = (value) => String(value ?? "").trim();
  const flag = (value) => value === true || value === "X" || value === "true";

  /** The floor: its cells along and across, the payload (0: none) and how many items may stand on one another. */
  function deck(width, depth, payload, levels) {
    return {
      w: Math.max(Math.round(num(width, 1)), 1),
      d: Math.max(Math.round(num(depth, 1)), 1),
      payload: Math.max(num(payload), 0),
      levels: Math.max(Math.round(num(levels, 2)), 1),
    };
  }

  /** A row as an item; a row without a key or a footprint is null. */
  function item(row, index = 0) {
    const key = text(row?.KEY);
    const w = Math.round(num(row?.WIDTH));
    const d = Math.round(num(row?.DEPTH));
    if (!key || !(w > 0) || !(d > 0)) return null;
    return {
      key,
      x: Math.round(num(row?.X)),
      y: Math.round(num(row?.Y)),
      w,
      d,
      h: Math.max(num(row?.HEIGHT, 1), 0.1),
      kg: Math.max(num(row?.WEIGHT), 0),
      on: text(row?.ON),
      loaded: flag(row?.LOADED),
      index,
    };
  }

  /** The items of the rows; of two rows with one key the first wins. */
  function items(rows) {
    const seen = new Set();
    const list = [];
    (Array.isArray(rows) ? rows : []).forEach((row, index) => {
      const entry = item(row, index);
      if (!entry || seen.has(entry.key)) return;
      seen.add(entry.key);
      list.push(entry);
    });
    return list;
  }

  const loaded = (list) => list.filter((p) => p.loaded);

  /** Whether another loaded item stands on this one. */
  const covered = (list, key) => list.some((p) => p.loaded && p.on === key);

  /** On which level an item stands: 1 on the floor, 2 on an item on the floor ... */
  function level(list, entry) {
    let n = 1;
    let below = entry.on ? list.find((p) => p.key === entry.on) : null;
    while (below && n < 99) {
      n += 1;
      below = below.on ? list.find((p) => p.key === below.on) : null;
    }
    return n;
  }

  /** How high the bottom of an item is above the floor, in cells. */
  function elevation(list, entry) {
    let sum = 0;
    let below = entry.on ? list.find((p) => p.key === entry.on) : null;
    let guard = 0;
    while (below && guard < 99) {
      sum += below.h;
      below = below.on ? list.find((p) => p.key === below.on) : null;
      guard += 1;
    }
    return sum;
  }

  /**
   * Why `entry` may not stand where it says, among the other loaded items:
   * "" when it may, else "covered" (another item stands on it), "payload",
   * "support", "outside" or "occupied".
   */
  function refusal(list, entry, floor) {
    const others = loaded(list).filter((p) => p.key !== entry.key);
    if (covered(others, entry.key)) return "covered";
    if (floor.payload > 0 && others.reduce((sum, p) => sum + p.kg, entry.kg) > floor.payload) return "payload";
    if (entry.on) {
      const base = others.find((p) => p.key === entry.on);
      // fully supported, alone on its base, and not higher than allowed
      if (!base || covered(others, base.key)) return "support";
      if (entry.x !== base.x || entry.y !== base.y || entry.w > base.w || entry.d > base.d) return "support";
      if (level(others, base) + 1 > floor.levels) return "support";
      return "";
    }
    if (entry.x < 0 || entry.y < 0 || entry.x + entry.w > floor.w || entry.y + entry.d > floor.d) return "outside";
    const hit = others.some(
      (p) => !p.on && entry.x < p.x + p.w && entry.x + entry.w > p.x && entry.y < p.y + p.d && entry.y + entry.d > p.y,
    );
    return hit ? "occupied" : "";
  }

  /** `entry` set on `base`: at its place, turned by a quarter when only that fits. */
  function stackOn(entry, base) {
    const turn = (entry.w > base.w || entry.d > base.d) && entry.d <= base.w && entry.w <= base.d;
    return { ...entry, x: base.x, y: base.y, w: turn ? entry.d : entry.w, d: turn ? entry.w : entry.d, on: base.key, loaded: true };
  }

  /**
   * The first free place on the floor for `entry`, from the front, as it
   * stands or turned by a quarter - or null.
   */
  function place(list, entry, floor) {
    const turns = entry.w === entry.d ? [[entry.w, entry.d]] : [[entry.w, entry.d], [entry.d, entry.w]];
    for (const [w, d] of turns) {
      for (let x = 0; x + w <= floor.w; x += 1) {
        for (let y = 0; y + d <= floor.d; y += 1) {
          const candidate = { ...entry, x, y, w, d, on: "", loaded: true };
          if (!refusal(list, candidate, floor)) return candidate;
        }
      }
    }
    return null;
  }

  /**
   * The load: its weight, how it rests on the front and the rear end of the
   * floor, its centre of mass in cells and the share of the floor it covers.
   */
  function balance(list, floor) {
    let kg = 0;
    let mx = 0;
    let my = 0;
    let area = 0;
    let count = 0;
    loaded(list).forEach((p) => {
      kg += p.kg;
      mx += p.kg * (p.x + p.w / 2);
      my += p.kg * (p.y + p.d / 2);
      if (!p.on) area += p.w * p.d;
      count += 1;
    });
    const rear = Math.round(mx / floor.w);
    return {
      count,
      weight: kg,
      front: kg - rear,
      rear,
      x: kg ? mx / kg : floor.w / 2,
      y: kg ? my / kg : floor.d / 2,
      fill: Math.round((100 * area) / (floor.w * floor.d)),
    };
  }

  /**
   * Where the items that are not loaded wait: in rows beside the floor, from
   * its front, a cell apart - key -> { x, y }, y beyond the floor's depth.
   */
  function dock(list, floor) {
    const at = new Map();
    let x = 0;
    let y = floor.d + 2;
    let deepest = 0;
    list
      .filter((p) => !p.loaded)
      .forEach((p) => {
        if (x > 0 && x + p.w > floor.w) {
          x = 0;
          y += deepest + 1;
          deepest = 0;
        }
        at.set(p.key, { x, y });
        x += p.w + 1;
        deepest = Math.max(deepest, p.d);
      });
    return at;
  }

  /**
   * What a drop does to `key`: on the floor at a cell, on another item, or
   * back on the dock - { ok, reason, entry }: the item as it would stand.
   * `target` is { cell: [x, y] }, { on: key } or { dock: true }.
   */
  function drop(list, key, target, floor) {
    const entry = list.find((p) => p.key === key);
    if (!entry) return { ok: false, reason: "unknown", entry: null };
    if (entry.loaded && covered(list, key)) return { ok: false, reason: "covered", entry };
    if (target && target.dock) return { ok: true, reason: "", entry: { ...entry, on: "", loaded: false } };
    let candidate;
    if (target && target.on) {
      const base = list.find((p) => p.key === target.on && p.loaded && p.key !== key);
      if (!base) return { ok: false, reason: "support", entry };
      candidate = stackOn(entry, base);
    } else {
      const [x, y] = (target && target.cell) || [entry.x, entry.y];
      candidate = { ...entry, x: Math.round(x), y: Math.round(y), on: "", loaded: true };
    }
    const reason = refusal(list, candidate, floor);
    return { ok: !reason, reason, entry: candidate };
  }

  /** The item turned by a quarter where it stands - { ok, reason, entry }. */
  function turn(list, key, floor) {
    const entry = list.find((p) => p.key === key);
    if (!entry) return { ok: false, reason: "unknown", entry: null };
    if (entry.loaded && covered(list, key)) return { ok: false, reason: "covered", entry };
    const candidate = { ...entry, w: entry.d, d: entry.w };
    const reason = entry.loaded ? refusal(list, candidate, floor) : "";
    return { ok: !reason, reason, entry: candidate };
  }

  /** The rows with the row of `entry` set to where it stands now; the other rows as they are. */
  function write(rows, entry) {
    return (Array.isArray(rows) ? rows : []).map((row, index) =>
      index === entry.index ? { ...row, X: entry.x, Y: entry.y, WIDTH: entry.w, DEPTH: entry.d, ON: entry.on, LOADED: entry.loaded } : row,
    );
  }

  /** What a refusal says to the user, in English - the app has its own words for its event. */
  const REASON = {
    covered: "Move the item on top first.",
    payload: "The payload would be exceeded.",
    support: "An item stands on one that carries it fully, and not higher than allowed.",
    outside: "Outside the load floor.",
    occupied: "The place is taken.",
  };

  /**
   * Where a camera has to look and how far away it has to be to show all of
   * `points` ([x, up, z] each): it looks at the middle of their box, from
   * `azimuth` degrees around it and `tilt` degrees above the floor, and every
   * point is held against the half angles of the picture.
   */
  function fit(points, azimuth, tilt, fov, aspect) {
    const list = (Array.isArray(points) ? points : []).filter((p) => Array.isArray(p) && p.length === 3 && p.every(Number.isFinite));
    if (!list.length) return { target: [0, 0, 0], distance: 1 };
    const target = [0, 1, 2].map((i) => (Math.min(...list.map((p) => p[i])) + Math.max(...list.map((p) => p[i]))) / 2);
    const up = (Math.min(Math.max(num(tilt), 5), 89) * Math.PI) / 180;
    const around = (num(azimuth) * Math.PI) / 180;
    const tall = Math.tan((num(fov, 40) * Math.PI) / 360);
    const wide = tall * Math.max(num(aspect, 1), 0.1);
    const toCamera = [Math.cos(up) * Math.sin(around), Math.sin(up), Math.cos(up) * Math.cos(around)];
    const right = [Math.cos(around), 0, -Math.sin(around)];
    const above = [-Math.sin(up) * Math.sin(around), Math.cos(up), -Math.sin(up) * Math.cos(around)];
    let far = 0.1;
    list.forEach((p) => {
      const along = (axis) => axis[0] * (p[0] - target[0]) + axis[1] * (p[1] - target[1]) + axis[2] * (p[2] - target[2]);
      far = Math.max(far, Math.abs(along(right)) / wide + along(toCamera), Math.abs(along(above)) / tall + along(toCamera));
    });
    return { target, distance: far };
  }

  return { REASON, balance, covered, deck, dock, drop, elevation, fit, flag, item, items, level, num, place, refusal, stackOn, text, turn, write };
});
