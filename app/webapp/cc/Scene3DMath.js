// z2ui5_cci.cc.Scene3DMath - the rows of a Scene3D as solids in space, where
// a part is on its way, and the camera that shows them all.
//
// The plan is the one of FloorPlan and Hall3D: x to the right, y downwards, in
// plan units (metres, say); ELEVATION and HEIGHT go up. In the scene the floor
// is the plane y = 0, a plan's x is the scene's x and a plan's y the scene's z,
// both moved so that the middle of the floor is the origin.
//
// A part is the solid that fills the box X, Y, ELEVATION + WIDTH, DEPTH,
// HEIGHT: a box, or a cylinder whose AXIS runs along one of the three.
//
// Pure: rows in, plain objects out. tools/scene-3d.test.mjs checks it without
// a browser - or a graphics card.
sap.ui.define([], () => {
  "use strict";

  const num = (value, fallback = 0) => {
    const parsed = typeof value === "number" ? value : Number.parseFloat(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  };
  const text = (value) => String(value ?? "").trim();
  const flag = (value) => value === true || value === "X" || value === "true";
  const clamp = (value, low, high) => Math.min(Math.max(value, low), high);
  const RAD = Math.PI / 180;

  /**
   * The floor: the size the app gives, else the rectangle from (0, 0) that
   * holds every part. { w, d }; at least 1 x 1.
   */
  function floor(width, depth, rows) {
    let w = num(width);
    let d = num(depth);
    if (!(w > 0) || !(d > 0)) {
      let maxX = 0;
      let maxY = 0;
      (rows || []).forEach((row) => {
        maxX = Math.max(maxX, num(row?.X) + Math.max(num(row?.WIDTH), 0));
        maxY = Math.max(maxY, num(row?.Y) + Math.max(num(row?.DEPTH), 0));
      });
      if (!(w > 0)) w = maxX;
      if (!(d > 0)) d = maxY;
    }
    return { w: Math.max(w, 1), d: Math.max(d, 1) };
  }

  /** A point of the plan, with its elevation, in the scene. */
  function point(x, y, elevation, hall) {
    return { x: num(x) - hall.w / 2, y: num(elevation), z: num(y) - hall.d / 2 };
  }

  /**
   * A part in the scene: its centre, the size of the box it fills (w along
   * x, h up, d along z), its turn about the vertical in radians and what it
   * is picked as - its GROUP, else its KEY. A part without a key or without a
   * size is null.
   */
  function part(row, hall, index = 0) {
    const key = text(row?.KEY);
    const w = num(row?.WIDTH);
    const d = num(row?.DEPTH);
    const h = num(row?.HEIGHT);
    if (!key || !(w > 0) || !(d > 0) || !(h > 0)) return null;
    const shape = text(row?.SHAPE).toLowerCase() === "cylinder" ? "cylinder" : "box";
    const axis = ["x", "y"].includes(text(row?.AXIS).toLowerCase()) ? text(row?.AXIS).toLowerCase() : "z";
    const opacity = num(row?.OPACITY);
    return {
      key,
      group: text(row?.GROUP) || key,
      shape,
      // of a cylinder: along the plan's x, the plan's y or upright (z)
      axis: shape === "cylinder" ? axis : "z",
      x: num(row?.X) + w / 2 - hall.w / 2,
      y: num(row?.ELEVATION) + h / 2,
      z: num(row?.Y) + d / 2 - hall.d / 2,
      w,
      h,
      d,
      turn: -num(row?.ROTATION) * RAD,
      // 0 and 1 are opaque: an initial ABAP field is 0
      opacity: opacity > 0 && opacity < 1 ? opacity : 1,
      disabled: flag(row?.DISABLED),
      index,
    };
  }

  /** The parts of the rows; of two rows with one key the first wins. */
  function parts(rows, hall) {
    const seen = new Set();
    const list = [];
    (Array.isArray(rows) ? rows : []).forEach((row, index) => {
      const entry = part(row, hall, index);
      if (!entry || seen.has(entry.key)) return;
      seen.add(entry.key);
      list.push(entry);
    });
    return list;
  }

  /**
   * How the unit solid becomes the part: the scale of a unit box, or of a
   * unit cylinder that stands on the y axis, and the turn that lays the
   * cylinder along its axis - { sx, sy, sz, lay }, lay one of "", "x", "z".
   */
  function fit(entry) {
    if (entry.shape === "cylinder" && entry.axis === "x") return { sx: entry.h, sy: entry.w, sz: entry.d, lay: "x" };
    if (entry.shape === "cylinder" && entry.axis === "y") return { sx: entry.w, sy: entry.d, sz: entry.h, lay: "z" };
    return { sx: entry.w, sy: entry.h, sz: entry.d, lay: "" };
  }

  /**
   * What holds every part: { min, max, centre, radius } - the radius of the
   * sphere around the centre. Without parts, the floor.
   */
  function bounds(list, hall) {
    const min = [-hall.w / 2, 0, -hall.d / 2];
    const max = [hall.w / 2, 0, hall.d / 2];
    (list || []).forEach((p) => {
      // a turned part reaches as far as its diagonal
      const reach = p.turn ? Math.hypot(p.w, p.d) / 2 : 0;
      const hw = reach || p.w / 2;
      const hd = reach || p.d / 2;
      min[0] = Math.min(min[0], p.x - hw);
      max[0] = Math.max(max[0], p.x + hw);
      min[1] = Math.min(min[1], p.y - p.h / 2);
      max[1] = Math.max(max[1], p.y + p.h / 2);
      min[2] = Math.min(min[2], p.z - hd);
      max[2] = Math.max(max[2], p.z + hd);
    });
    const centre = [0, 1, 2].map((i) => (min[i] + max[i]) / 2);
    const radius = Math.hypot(max[0] - min[0], max[1] - min[1], max[2] - min[2]) / 2;
    return { min, max, centre, radius: Math.max(radius, 0.5) };
  }

  /**
   * Where the camera stands to show everything: `azimuth` degrees around the
   * vertical (0 looks from the front, the plan's bottom edge) and `tilt`
   * degrees above the floor, far enough for the sphere of the bounds to fit
   * the narrower side of the picture.
   */
  function home(box, fov, aspect, azimuth, tilt) {
    const half = (fov * RAD) / 2;
    const narrow = aspect >= 1 ? half : Math.atan(Math.tan(half) * Math.max(aspect, 0.1));
    // a scene is flat rather than a ball: nearer than its sphere asks for
    const distance = (box.radius / Math.sin(narrow)) * 0.9;
    const up = clamp(num(tilt, 35), 5, 89) * RAD;
    const around = num(azimuth, -35) * RAD;
    return {
      x: box.centre[0] + distance * Math.cos(up) * Math.sin(around),
      y: box.centre[1] + distance * Math.sin(up),
      z: box.centre[2] + distance * Math.cos(up) * Math.cos(around),
      target: box.centre.slice(),
      distance,
    };
  }

  /**
   * The groups: for each, the indices of its parts in the list and the middle
   * of its footprint on its lowest level - what a path moves.
   */
  function groups(list) {
    const map = new Map();
    (list || []).forEach((p, i) => {
      let g = map.get(p.group);
      if (!g) {
        g = { key: p.group, members: [], min: [Infinity, Infinity, Infinity], max: [-Infinity, -Infinity, -Infinity] };
        map.set(p.group, g);
      }
      g.members.push(i);
      g.min[0] = Math.min(g.min[0], p.x - p.w / 2);
      g.max[0] = Math.max(g.max[0], p.x + p.w / 2);
      g.min[1] = Math.min(g.min[1], p.y - p.h / 2);
      g.max[1] = Math.max(g.max[1], p.y + p.h / 2);
      g.min[2] = Math.min(g.min[2], p.z - p.d / 2);
      g.max[2] = Math.max(g.max[2], p.z + p.d / 2);
    });
    map.forEach((g) => {
      g.anchor = { x: (g.min[0] + g.max[0]) / 2, y: g.min[1], z: (g.min[2] + g.max[2]) / 2 };
    });
    return map;
  }

  /**
   * A path of the app as the scene's: its points, the length up to each and
   * the whole length. Fewer than two points: null.
   */
  function path(row, hall) {
    const points = (Array.isArray(row?.POINTS) ? row.POINTS : []).map((p) => point(p?.X, p?.Y, p?.ELEVATION, hall));
    if (points.length < 2) return null;
    const at = [0];
    for (let i = 1; i < points.length; i += 1) {
      const a = points[i - 1];
      const b = points[i];
      at.push(at[i - 1] + Math.hypot(b.x - a.x, b.y - a.y, b.z - a.z));
    }
    return {
      key: text(row?.KEY),
      points,
      at,
      length: at[at.length - 1],
      duration: Math.max(num(row?.DURATION, 4), 0.05),
      loop: flag(row?.LOOP),
      turn: flag(row?.TURN),
      // seconds the group waits before it sets off - one part behind another
      delay: Math.max(num(row?.DELAY), 0),
    };
  }

  /**
   * Where a group on a path is `seconds` after it set off: { x, y, z, heading,
   * done } - heading in radians about the vertical, the direction of travel
   * (0 where the path does not turn its group). A path that loops starts
   * over; one that does not stays at its end, done.
   */
  function along(way, seconds) {
    const first = way.points[0];
    const t = (num(seconds) - way.delay) / way.duration;
    if (!(way.length > 0) || t <= 0) return { ...first, heading: way.turn ? heading(way, 0) : 0, done: false };
    const done = !way.loop && t >= 1;
    const share = way.loop ? t - Math.floor(t) : Math.min(t, 1);
    const target = share * way.length;
    let i = 1;
    while (i < way.at.length - 1 && way.at[i] < target) i += 1;
    const a = way.points[i - 1];
    const b = way.points[i];
    const piece = way.at[i] - way.at[i - 1];
    const k = piece > 0 ? (target - way.at[i - 1]) / piece : 0;
    return {
      x: a.x + (b.x - a.x) * k,
      y: a.y + (b.y - a.y) * k,
      z: a.z + (b.z - a.z) * k,
      heading: way.turn ? heading(way, i - 1) : 0,
      done,
    };
  }

  // the direction of piece i on the floor; of a piece straight up, the one before
  function heading(way, i) {
    for (let k = i; k >= 0; k -= 1) {
      const a = way.points[k];
      const b = way.points[k + 1];
      if (b && (Math.abs(b.x - a.x) > 1e-9 || Math.abs(b.z - a.z) > 1e-9)) return Math.atan2(-(b.z - a.z), b.x - a.x) || 0;
    }
    return 0;
  }

  /** Slow, fast, slow: the share of a glide after the share `k` of its time. */
  function ease(k) {
    const t = clamp(num(k), 0, 1);
    return t * t * (3 - 2 * t);
  }

  /** A part between where it was and where it is, after the share `k`. */
  function between(from, to, k) {
    const e = ease(k);
    const mix = (a, b) => a + (b - a) * e;
    return {
      ...to,
      x: mix(from.x, to.x),
      y: mix(from.y, to.y),
      z: mix(from.z, to.z),
      w: mix(from.w, to.w),
      h: mix(from.h, to.h),
      d: mix(from.d, to.d),
      turn: mix(from.turn, to.turn),
    };
  }

  /** Whether a part stands elsewhere, or is of another size, than before. */
  function moved(from, to) {
    return ["x", "y", "z", "w", "h", "d", "turn"].some((name) => Math.abs(from[name] - to[name]) > 1e-6);
  }

  /** The lines of the tooltip of a part: its title, else its key, and its text. */
  function tooltip(row) {
    return [text(row?.TITLE) || text(row?.GROUP) || text(row?.KEY), text(row?.TEXT)].filter(Boolean);
  }

  return { along, between, bounds, ease, fit, flag, floor, groups, home, moved, num, part, parts, path, point, text, tooltip };
});
