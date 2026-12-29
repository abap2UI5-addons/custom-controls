// Tests for the Scene3D control: app/webapp/cc/Scene3DMath.js - the parts of
// the plan in space, the groups, a group on its path, a glide, the camera.
//
// What this cannot cover: WebGL - three.js needs a browser and a graphics
// card.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("Scene3DMath");
const near = (actual, expected, message) => assert.ok(Math.abs(actual - expected) < 1e-9, `${message ?? ""} ${actual} is not ${expected}`);

test("Scene3D: the floor is the size given, else what holds every part", () => {
  assert.deepEqual(M.floor("40", 20, []), { w: 40, d: 20 });
  assert.deepEqual(M.floor("", 0, [{ X: 2, Y: 3, WIDTH: 10, DEPTH: 2 }, { X: 20, Y: 1, WIDTH: "4", DEPTH: 1 }]), { w: 24, d: 5 });
  assert.deepEqual(M.floor(0, 0, []), { w: 1, d: 1 });
});

test("Scene3D: a part is centred on the middle of the floor and stands at its elevation", () => {
  const hall = { w: 20, d: 10 };
  const p = M.part({ KEY: "A", X: 2, Y: 1, ELEVATION: 3, WIDTH: 4, DEPTH: 2, HEIGHT: 6 }, hall, 7);
  assert.deepEqual(
    { x: p.x, y: p.y, z: p.z, w: p.w, h: p.h, d: p.d, group: p.group, shape: p.shape, index: p.index },
    { x: -6, y: 6, z: -3, w: 4, h: 6, d: 2, group: "A", shape: "box", index: 7 },
  );
});

test("Scene3D: a part without a key or a size is left out, the first of a key wins", () => {
  const hall = { w: 10, d: 10 };
  assert.equal(M.part({ KEY: "", WIDTH: 1, DEPTH: 1, HEIGHT: 1 }, hall), null);
  assert.equal(M.part({ KEY: "A", WIDTH: 1, DEPTH: 0, HEIGHT: 1 }, hall), null);
  const list = M.parts(
    [
      { KEY: "A", WIDTH: 1, DEPTH: 1, HEIGHT: 1 },
      { KEY: "B", WIDTH: 0, DEPTH: 1, HEIGHT: 1 },
      { KEY: "A", WIDTH: 5, DEPTH: 5, HEIGHT: 5 },
      { KEY: "C", WIDTH: 2, DEPTH: 2, HEIGHT: 2 },
    ],
    hall,
  );
  assert.deepEqual(list.map((p) => [p.key, p.index, p.w]), [["A", 0, 1], ["C", 3, 2]]);
});

test("Scene3D: an opacity of 0 or 1 is opaque, a rotation turns clockwise on the plan", () => {
  const hall = { w: 10, d: 10 };
  const row = { KEY: "A", WIDTH: 1, DEPTH: 1, HEIGHT: 1 };
  assert.equal(M.part(row, hall).opacity, 1);
  assert.equal(M.part({ ...row, OPACITY: "0.4" }, hall).opacity, 0.4);
  assert.equal(M.part({ ...row, OPACITY: 1 }, hall).opacity, 1);
  near(M.part({ ...row, ROTATION: 90 }, hall).turn, -Math.PI / 2);
  assert.equal(M.part({ ...row, DISABLED: "X" }, hall).disabled, true);
});

test("Scene3D: a cylinder fills its box along the axis it is given", () => {
  const hall = { w: 10, d: 10 };
  const row = { KEY: "A", SHAPE: "Cylinder", WIDTH: 6, DEPTH: 2, HEIGHT: 3 };
  // upright: as wide and deep as the box, as high as the box
  assert.deepEqual(M.fit(M.part(row, hall)), { sx: 6, sy: 3, sz: 2, lay: "" });
  // along the plan's x: as long as the box is wide
  assert.deepEqual(M.fit(M.part({ ...row, AXIS: "X" }, hall)), { sx: 3, sy: 6, sz: 2, lay: "x" });
  // along the plan's y: as long as the box is deep
  assert.deepEqual(M.fit(M.part({ ...row, AXIS: "y" }, hall)), { sx: 6, sy: 2, sz: 3, lay: "z" });
  // a box has no axis
  assert.deepEqual(M.fit(M.part({ ...row, SHAPE: "box", AXIS: "X" }, hall)), { sx: 6, sy: 3, sz: 2, lay: "" });
});

test("Scene3D: the bounds hold every part, and the floor without one", () => {
  const hall = { w: 10, d: 4 };
  const empty = M.bounds([], hall);
  assert.deepEqual(empty.min, [-5, 0, -2]);
  assert.deepEqual(empty.max, [5, 0, 2]);
  const list = M.parts([{ KEY: "T", X: 8, Y: 1, WIDTH: 6, DEPTH: 2, HEIGHT: 9 }], hall);
  const box = M.bounds(list, hall);
  assert.deepEqual(box.max, [9, 9, 2]);
  assert.deepEqual(box.centre, [2, 4.5, 0]);
  near(box.radius, Math.hypot(14, 9, 4) / 2);
});

test("Scene3D: the camera stands further away for a larger scene and a narrow picture", () => {
  const small = M.home({ centre: [0, 0, 0], radius: 5 }, 40, 1.6, 0, 30);
  const large = M.home({ centre: [0, 0, 0], radius: 50 }, 40, 1.6, 0, 30);
  const narrow = M.home({ centre: [0, 0, 0], radius: 5 }, 40, 0.5, 0, 30);
  near(large.distance, small.distance * 10);
  assert.ok(narrow.distance > small.distance);
  // from the front and above
  near(small.x, 0);
  assert.ok(small.y > 0 && small.z > 0);
  near(Math.hypot(small.x, small.y, small.z), small.distance);
  // a quarter around: from the right
  const side = M.home({ centre: [1, 2, 3], radius: 5 }, 40, 1.6, 90, 30);
  assert.ok(side.x > 1);
  near(side.z, 3);
  assert.deepEqual(side.target, [1, 2, 3]);
});

test("Scene3D: parts of one group are one thing, anchored at the middle of its footprint", () => {
  const hall = { w: 10, d: 10 };
  const list = M.parts(
    [
      { KEY: "body", GROUP: "truck", X: 0, Y: 4, ELEVATION: 1, WIDTH: 4, DEPTH: 2, HEIGHT: 2 },
      { KEY: "cab", GROUP: "truck", X: 4, Y: 4, ELEVATION: 1, WIDTH: 2, DEPTH: 2, HEIGHT: 3 },
      { KEY: "alone", X: 8, Y: 8, WIDTH: 1, DEPTH: 1, HEIGHT: 1 },
    ],
    hall,
  );
  const groups = M.groups(list);
  assert.deepEqual([...groups.keys()], ["truck", "alone"]);
  assert.deepEqual(groups.get("truck").members, [0, 1]);
  assert.deepEqual(groups.get("truck").anchor, { x: -2, y: 1, z: 0 });
});

test("Scene3D: a group on a path is where its share of the time has taken it", () => {
  const hall = { w: 20, d: 20 };
  const way = M.path({ KEY: "g", POINTS: [{ X: 10, Y: 10 }, { X: 14, Y: 10 }, { X: 14, Y: 16 }], DURATION: 10, TURN: "X" }, hall);
  assert.equal(way.length, 10);
  assert.deepEqual(M.along(way, 0), { x: 0, y: 0, z: 0, heading: 0, done: false });
  const mid = M.along(way, 2);
  near(mid.x, 2);
  near(mid.z, 0);
  // on the second piece: down the plan, the group turned a quarter clockwise
  const later = M.along(way, 7);
  near(later.x, 4);
  near(later.z, 3);
  near(later.heading, -Math.PI / 2);
  // it stays at the end
  const end = M.along(way, 99);
  near(end.z, 6);
  assert.equal(end.done, true);
});

test("Scene3D: a path that loops starts over, a delay holds the group back", () => {
  const hall = { w: 20, d: 20 };
  const way = M.path({ KEY: "g", POINTS: [{ X: 0, Y: 10 }, { X: 10, Y: 10 }], DURATION: 4, LOOP: true, DELAY: 2 }, hall);
  near(M.along(way, 1).x, -10, "before the delay is over");
  near(M.along(way, 3).x, -7.5);
  near(M.along(way, 7).x, -7.5, "one round later");
  assert.equal(M.along(way, 7).done, false);
  // a path that does not turn its group has no heading
  assert.equal(M.along(way, 3).heading, 0);
  assert.equal(M.path({ KEY: "g", POINTS: [{ X: 1, Y: 1 }] }, hall), null);
});

test("Scene3D: a path climbs with the elevation of its points", () => {
  const hall = { w: 10, d: 10 };
  const way = M.path({ KEY: "lift", POINTS: [{ X: 5, Y: 5 }, { X: 5, Y: 5, ELEVATION: 8 }], DURATION: 2, TURN: true }, hall);
  near(M.along(way, 1).y, 4);
  // straight up there is no direction of travel
  assert.equal(M.along(way, 1).heading, 0);
});

test("Scene3D: a glide starts and ends slowly and arrives where the part is", () => {
  assert.equal(M.ease(0), 0);
  assert.equal(M.ease(1), 1);
  assert.equal(M.ease(0.5), 0.5);
  assert.ok(M.ease(0.1) < 0.1 && M.ease(0.9) > 0.9);
  assert.equal(M.ease(7), 1);
  const from = { x: 0, y: 0, z: 0, w: 1, h: 1, d: 1, turn: 0, key: "old" };
  const to = { x: 10, y: 2, z: -4, w: 3, h: 1, d: 1, turn: 1, key: "new" };
  assert.equal(M.moved(from, to), true);
  assert.equal(M.moved(to, { ...to }), false);
  const half = M.between(from, to, 0.5);
  assert.deepEqual([half.x, half.y, half.z, half.w, half.turn, half.key], [5, 1, -2, 2, 0.5, "new"]);
  assert.deepEqual(M.between(from, to, 1), to);
});

test("Scene3D: the tooltip is the title, else the group or the key, and the text", () => {
  assert.deepEqual(M.tooltip({ KEY: "a", GROUP: "press", TITLE: "Press 4", TEXT: "running" }), ["Press 4", "running"]);
  assert.deepEqual(M.tooltip({ KEY: "a", GROUP: "press" }), ["press"]);
  assert.deepEqual(M.tooltip({ KEY: "a" }), ["a"]);
});
