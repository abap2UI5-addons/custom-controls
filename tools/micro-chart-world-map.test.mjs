// Tests for the pure parts of z2ui5_cci.cc.MicroChart (MicroChartMath) and
// z2ui5_cci.cc.WorldMap (WorldMapMath and the options the control hands
// jsvectormap).
//
// What this cannot cover is the drawing: the SVG in a table cell, the map
// with its zoom - the browser check of the samples does (README, "Run it").
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const MicroChartMath = loadModule("MicroChartMath");
const WorldMapMath = loadModule("WorldMapMath");
const StateColors = loadModule("StateColors");
const WorldMap = loadModule("WorldMap", { "z2ui5_cci/cc/LibUrls": {} });

test("MicroChartMath: values from a table, an array or a text", () => {
  assert.deepEqual(MicroChartMath.values("3, 5;x 2").map((v) => v.value), [3, 5, 2]);
  assert.deepEqual(MicroChartMath.values([1, "2.5", null]).map((v) => v.value), [1, 2.5]);
  const [row] = MicroChartMath.values([{ VALUE: "7", LABEL: "Mon", STATE: "Error" }]);
  assert.deepEqual(row, { value: 7, label: "Mon", state: "Error", color: "" });
  assert.deepEqual(MicroChartMath.values(undefined), []);
});

test("MicroChartMath: a line spans the box, the highest value at the top", () => {
  const shape = MicroChartMath.line(MicroChartMath.values("0,10,5"));
  const { PAD, SIZE } = MicroChartMath;
  assert.deepEqual(shape.points[0], [PAD, SIZE - PAD]);
  assert.deepEqual(shape.points[1], [SIZE / 2, PAD]);
  assert.deepEqual(shape.last, [SIZE - PAD, SIZE / 2]);
  // one value is a flat line, not a dot
  assert.equal(MicroChartMath.line(MicroChartMath.values("4")).points.length, 2);
});

test("MicroChartMath: columns stand on the zero line, a negative one hangs from it", () => {
  const bars = MicroChartMath.bars(MicroChartMath.values("10,-10"));
  assert.equal(bars.length, 2);
  assert.equal(bars[0].y + bars[0].height, bars[1].y, "the first ends where the second starts");
  assert.ok(bars[0].x < bars[1].x);
  // without negatives the scale starts at 0
  const [only] = MicroChartMath.bars(MicroChartMath.values("5"));
  assert.equal(only.y + only.height, MicroChartMath.SIZE - MicroChartMath.PAD);
});

test("MicroChartMath: a bullet - bands as ranges, the bar to the value, the target", () => {
  const shape = MicroChartMath.bullet("60", "80", [{ UPTO: 50, STATE: "Error" }, { UPTO: 100, STATE: "Success" }], "", "100");
  assert.deepEqual(shape.ranges, [
    { x: 0, width: 50, state: "Error" },
    { x: 50, width: 50, state: "Success" },
  ]);
  assert.deepEqual(shape.bar, { x: 0, width: 60 });
  assert.equal(shape.target, 80);
  // without max the scale reaches a tenth beyond the largest
  assert.ok(Math.abs(MicroChartMath.bullet("100", "", [], "", "").scale.high - 110) < 1e-9);
  assert.equal(MicroChartMath.bullet("100", "", [], "", "").target, null);
});

test("StateColors: the theme parameter with a fallback, aliases, a colour of its own", () => {
  assert.equal(StateColors.css("Success"), "var(--sapPositiveColor, #256f3a)");
  assert.equal(StateColors.css("Critical"), StateColors.css("Warning"));
  assert.equal(StateColors.css(""), "");
  assert.equal(StateColors.resolved("Error"), "#aa0808", "no document: the fallback");
  assert.equal(StateColors.pick("#123456", "Error", "x"), "#123456");
  assert.equal(StateColors.pick("", "", "x"), "x");
});

test("WorldMapMath: markers keep a valid position and are named by KEY", () => {
  const { config, rows } = WorldMapMath.markers([
    { KEY: "HAM", NAME: "Hamburg", LAT: "53.55", LON: 9.99, STATE: "Error", SIZE: 9 },
    { KEY: "BAD", LAT: 95, LON: 0 },
    { KEY: "NONE" },
    { LAT: 0, LON: 0 },
  ]);
  assert.equal(config.length, 2);
  assert.deepEqual(config[0].coords, [53.55, 9.99]);
  assert.equal(config[0].name, "HAM");
  assert.equal(config[0].style.initial.fill, "#aa0808");
  assert.equal(config[0].style.initial.r, 9);
  assert.equal(config[1].name, "0,0");
  assert.deepEqual(rows[0], { key: "HAM", name: "Hamburg", tooltip: "" });
});

test("WorldMapMath: lines join two known markers", () => {
  const lines = WorldMapMath.lines(
    [
      { FROM: "A", TO: "B", COLOR: "#ff0000", WIDTH: 3, DASH: "4 2" },
      { FROM: "A", TO: "X" },
      { FROM: "A", TO: "A" },
      { FROM: "B", TO: "A", ANIMATE: "X" },
    ],
    ["A", "B"],
  );
  assert.equal(lines.length, 2);
  assert.deepEqual(lines[0], {
    from: "A",
    to: "B",
    style: { stroke: "#ff0000", strokeWidth: 3, strokeLinecap: "round", strokeDasharray: "4 2" },
  });
  assert.equal(lines[1].style.animation, true);
  assert.equal(lines[1].style.strokeDasharray, "6 3 6");
});

test("WorldMapMath: bands of equal width from low to high colour", () => {
  const bands = WorldMapMath.bands([0, 50, 100], 4, "", "", "#000000", "#ffffff");
  assert.equal(bands.length, 4);
  assert.equal(bands[0].label, "0 – 25");
  assert.equal(bands[3].label, "75 – 100");
  assert.equal(bands[0].color, "#000000");
  assert.equal(bands[3].color, "#ffffff");
  assert.equal(WorldMapMath.bandOf(25, bands), bands[0]);
  assert.equal(WorldMapMath.bandOf(26, bands), bands[1]);
  assert.equal(WorldMapMath.bandOf(500, bands), bands[3]);
  // one value everywhere: one band
  assert.equal(WorldMapMath.bands([7, 7], 5).length, 1);
  assert.deepEqual(WorldMapMath.bands([], 5), []);
  // a fixed scale, so that 0 survives
  assert.equal(WorldMapMath.bands([10], 2, "0", "40")[1].label, "20 – 40");
});

test("WorldMapMath: regions - a colour of their own, else the band of the value", () => {
  const { fills, legend, info } = WorldMapMath.regions(
    [
      { CODE: "de", VALUE: 100 },
      { CODE: "FR", VALUE: 0 },
      { CODE: "PL", COLOR: "#123456", VALUE: 5000 },
      { CODE: "IT", STATE: "Warning" },
      { CODE: "", VALUE: 3 },
    ],
    { steps: 2, low: "#000000", high: "#ffffff" },
  );
  assert.deepEqual(fills, { DE: "#ffffff", FR: "#000000", PL: "#123456", IT: "#e76500" });
  assert.deepEqual(legend.map((band) => band.label), ["0 – 50", "50 – 100"]);
  assert.equal(WorldMapMath.regionTooltip("Germany", info.DE), "Germany: 100");
  assert.equal(WorldMapMath.regionTooltip("Italy", info.IT), "Italy");
  assert.equal(WorldMapMath.regionTooltip("Spain", undefined), "Spain");
});

test("WorldMap: the options jsvectormap is constructed with", () => {
  const props = {
    markers: [{ KEY: "A", LAT: 50, LON: 8 }, { KEY: "B", LAT: 40, LON: -3 }],
    lines: [{ FROM: "A", TO: "B" }],
    regions: [{ CODE: "DE", VALUE: 1 }],
    steps: 5,
    min: "",
    max: "",
    colorLow: "#d1efff",
    colorHigh: "#0057d2",
    map: "nowhere",
    zoomButtons: true,
    zoomOnScroll: false,
    curvature: 0.2,
    regionColor: "",
    focus: "de, fr",
    legendTitle: "Sales",
  };
  const control = { ...WorldMap };
  Object.keys(props).forEach((key) => {
    control[`get${key[0].toUpperCase()}${key.slice(1)}`] = () => props[key];
  });
  const { options, markers } = control._options();
  assert.equal(options.map, "world", "an unknown map is the world");
  assert.equal(options.markers.length, 2);
  assert.equal(options.lines.length, 1);
  assert.deepEqual(options.focusOn, { regions: ["DE", "FR"], animate: false });
  assert.equal(options.zoomOnScroll, false);
  assert.equal(options.series.regions[0].attributes.DE, "#0057d2");
  assert.equal(options.series.regions[0].legend.title, "Sales");
  assert.equal(markers[1].key, "B");
  props.regions = [];
  assert.equal(control._options().options.series, undefined, "no region values, no series");
});
