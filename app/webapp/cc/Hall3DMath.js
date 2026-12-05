// z2ui5_cci.cc.Hall3DMath - the rows of a Hall3D as boxes in space, and the
// camera that shows them all.
//
// The plan is the one of FloorPlan: x to the right, y downwards, in plan
// units (metres, say). In the 3D scene the floor is the plane y = 0, a plan's
// x is the scene's x and a plan's y the scene's z, both moved so that the
// middle of the hall is the origin; HEIGHT goes up, from ELEVATION - a box
// can stand on the floor (a lane) or float above it (a shelf of a rack).
//
// Pure: rows in, plain objects out. tools/hall-3d.test.mjs checks it without
// a browser - or a graphics card.
sap.ui.define([], () => {
  "use strict";

  const num = (value, fallback = 0) => {
    const parsed = typeof value === "number" ? value : Number.parseFloat(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  };
  const text = (value) => String(value ?? "").trim();
  const flag = (value) => value === true || value === "X" || value === "true";

  /**
   * The floor: the size the app gives, else the rectangle from (0, 0) that
   * holds every box and door. { w, d }; at least 1 x 1.
   */
  function floor(width, depth, boxes, doors) {
    let w = num(width);
    let d = num(depth);
    if (!(w > 0) || !(d > 0)) {
      let maxX = 0;
      let maxY = 0;
      [...(boxes || []), ...(doors || [])].forEach((row) => {
        maxX = Math.max(maxX, num(row?.X) + Math.max(num(row?.WIDTH), 0));
        maxY = Math.max(maxY, num(row?.Y) + Math.max(num(row?.DEPTH), 0));
      });
      if (!(w > 0)) w = maxX;
      if (!(d > 0)) d = maxY;
    }
    return { w: Math.max(w, 1), d: Math.max(d, 1) };
  }

  /**
   * A box of the plan in the scene: its centre (x, z), its bottom y (the
   * ELEVATION above the floor, at least 0) and its size, and the filled part -
   * from its bottom up to FILL of the height. A box without a size, without a
   * height or without a key is null.
   */
  function box(row, hall) {
    const key = text(row?.KEY);
    const w = num(row?.WIDTH);
    const d = num(row?.DEPTH);
    const h = num(row?.HEIGHT);
    if (!key || !(w > 0) || !(d > 0) || !(h > 0)) return null;
    const fill = Math.min(Math.max(num(row?.FILL), 0), 1);
    return {
      key,
      x: num(row?.X) + w / 2 - hall.w / 2,
      z: num(row?.Y) + d / 2 - hall.d / 2,
      y: Math.max(num(row?.ELEVATION), 0),
      w,
      d,
      h,
      fill,
      fillHeight: h * fill,
      disabled: flag(row?.DISABLED),
    };
  }

  /** Every box of the table, the first row of a key winning. */
  function boxes(rows, hall) {
    const seen = new Set();
    const out = [];
    (Array.isArray(rows) ? rows : []).forEach((row, index) => {
      const b = box(row, hall);
      if (!b || seen.has(b.key)) return;
      seen.add(b.key);
      out.push({ ...b, index });
    });
    return out;
  }

  /** A point of the plan in the scene: { x, z }. */
  const point = (x, y, hall) => ({ x: num(x) - hall.w / 2, z: num(y) - hall.d / 2 });

  /**
   * The pieces of a route: one per pair of points, with its middle, its
   * length and the angle about the vertical axis. A piece of length 0 is
   * left out.
   */
  function segments(points, hall) {
    const list = (Array.isArray(points) ? points : []).map((p) => point(p?.X, p?.Y, hall));
    const out = [];
    for (let i = 1; i < list.length; i += 1) {
      const a = list[i - 1];
      const b = list[i];
      const length = Math.hypot(b.x - a.x, b.z - a.z);
      if (!(length > 0)) continue;
      out.push({
        x: (a.x + b.x) / 2,
        z: (a.z + b.z) / 2,
        length,
        angle: -Math.atan2(b.z - a.z, b.x - a.x),
      });
    }
    return out;
  }

  /**
   * Where the camera stands to show the whole hall: looking at the middle
   * from above and from the front, far enough for a vertical field of view
   * of `fov` degrees.
   */
  function home(hall, height, fov = 45, aspect = 1.6) {
    const radius = Math.hypot(hall.w, hall.d, Math.max(num(height), 0)) / 2;
    const half = ((fov / 2) * Math.PI) / 180;
    // the narrower of the two angles decides
    const halfX = Math.atan(Math.tan(half) * Math.max(aspect, 0.1));
    // a sphere around the hall would be safe and leave half the control
    // empty: the hall is flat, so the tangent is enough
    const distance = (radius / Math.tan(Math.min(half, halfX))) * 0.75;
    const polar = (55 * Math.PI) / 180;
    const azimuth = (25 * Math.PI) / 180;
    return {
      x: distance * Math.sin(polar) * Math.sin(azimuth),
      y: distance * Math.cos(polar),
      z: distance * Math.sin(polar) * Math.cos(azimuth),
      distance,
    };
  }

  /**
   * The tooltip of a box: title, text and the share that is full - or, when
   * the row has an INFO, that instead (a line in the language of the app).
   */
  function tooltip(row) {
    const lines = [text(row?.TITLE) || text(row?.KEY), text(row?.TEXT)];
    const info = text(row?.INFO);
    const fill = num(row?.FILL, NaN);
    if (info) lines.push(info);
    else if (Number.isFinite(fill)) lines.push(`${Math.round(Math.min(Math.max(fill, 0), 1) * 100)} % full`);
    return lines.filter(Boolean);
  }

  /** The top of the highest box: its elevation and its height. */
  const top = (list) => (Array.isArray(list) ? list : []).reduce((max, b) => Math.max(max, num(b?.y) + num(b?.h)), 0);

  return { boxes, box, floor, home, num, point, segments, tooltip, top };
});
