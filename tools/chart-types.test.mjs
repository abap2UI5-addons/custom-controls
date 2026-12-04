// Tests for z2ui5_cci.cc.ChartTypes: what the chart types of the plugins
// sankey, treemap, matrix and geo get filled in after ChartJs.normalize - and
// that a chart of another type is left alone.
//
// The geo part runs against the vendored chartjs-chart-geo build (for its
// topojson) and the world atlas, both read from node_modules in a sandbox.
// What this cannot cover is the drawing - the browser check of the samples
// does (README, "Run it").
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import vm from "node:vm";
import assert from "node:assert/strict";
import test from "node:test";
import { loadChartTypes, loadGeoCountries } from "./chart-types-module.mjs";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const LIBS = JSON.parse(readFileSync(join(ROOT, "tools", "libs.json"), "utf8"));
const fileOf = (key) => {
  const entry = LIBS.entries.find((candidate) => candidate.key === key);
  return join(ROOT, "node_modules", entry.package, entry.file);
};

const ChartTypes = loadChartTypes();
const GeoCountries = loadGeoCountries();

// Chart.js and the geo build in a sandbox: ChartGeo.topojson, as the browser has it
function geo() {
  const sandbox = vm.createContext({});
  for (const key of ["chartJs", "chartJsGeo"]) {
    vm.runInContext(readFileSync(fileOf(key), "utf8"), sandbox, { filename: key });
  }
  const atlas = JSON.parse(readFileSync(fileOf("worldAtlas110m"), "utf8"));
  return { atlas, topojson: sandbox.ChartGeo.topojson, sandbox };
}

test("ChartTypes: a chart of another type is not touched", () => {
  const config = { type: "bar", data: { labels: ["a"], datasets: [{ data: ["1"] }] } };
  const before = JSON.stringify(config);
  ChartTypes.prepare(config);
  assert.equal(JSON.stringify(config), before);
});

test("ChartTypes: sankey - flows as numbers, nodes as labels and colours", () => {
  const config = {
    type: "sankey",
    data: {
      datasets: [{
        data: [{ from: "DE", to: "PL", flow: "12.5" }, { from: "DE", to: "FR", flow: 3 }],
        nodes: [{ key: "DE", text: "Germany", color: "#107e3e" }],
      }],
    },
  };
  ChartTypes.prepare(config);
  const dataset = config.data.datasets[0];
  assert.deepEqual(dataset.data[0], { from: "DE", to: "PL", flow: 12.5 });
  assert.deepEqual(dataset.labels, { DE: "Germany" });
  assert.equal(dataset.nodes, undefined);
  assert.equal(dataset.colorMode, "gradient");
  const ctx = { dataset, dataIndex: 0 };
  assert.equal(dataset.colorFrom(ctx), "#107e3e");
  // PL is the second node: the second colour of the palette
  assert.equal(dataset.colorTo(ctx), ChartTypes.PALETTE[1]);
});

test("ChartTypes: treemap - groups when the rows have one, a label per leaf", () => {
  const config = {
    type: "treemap",
    data: {
      datasets: [{
        tree: [
          { group: "Hall 1", name: "A-01", value: "40" },
          { group: "Hall 1", name: "A-02", value: 20, color: "#bb0000" },
          { group: "Hall 2", name: "B-01", value: 30 },
        ],
      }],
    },
  };
  ChartTypes.prepare(config);
  const dataset = config.data.datasets[0];
  assert.equal(dataset.key, "value");
  assert.deepEqual(dataset.groups, ["parent", "leaf"]);
  assert.equal(dataset.tree, undefined);
  assert.equal(dataset.data[0].value, 40);
  assert.equal(dataset.captions.display, true);
  // the plugin (v5) hands a rectangle as the group it built: a leaf is the
  // group of one row
  const leaf = { l: 1, v: 20, isLeaf: true, _data: { label: "A-02", children: [dataset.data[1]] } };
  assert.deepEqual(dataset.labels.formatter({ raw: leaf }), ["A-02", "20"]);
  const hall = { l: 0, isLeaf: false, _data: { label: "Hall 1", group: "parent", children: dataset.data.slice(0, 2) } };
  assert.equal(dataset.labels.formatter({ raw: hall }), "");
  assert.equal(dataset.backgroundColor({ type: "data", raw: hall }), ChartTypes.withAlpha(ChartTypes.PALETTE[0], 0.15));
  assert.equal(ChartTypes.keyOf(leaf, "x"), "A-02");
  assert.equal(ChartTypes.keyOf(hall, "x"), "Hall 1");
  assert.equal(dataset.backgroundColor({ type: "data", raw: leaf }), "rgba(187, 0, 0, 0.85)");
  assert.equal(dataset.backgroundColor({ type: "dataset" }), "transparent");

  const flat = { type: "treemap", data: { datasets: [{ tree: [{ name: "x", value: 1 }] }] } };
  ChartTypes.prepare(flat);
  assert.deepEqual(flat.data.datasets[0].groups, ["leaf"]);
  assert.equal(flat.data.datasets[0].captions, undefined);
});

test("ChartTypes: matrix - the cell size follows the chart area, the colour the value", () => {
  const config = {
    type: "matrix",
    data: {
      datasets: [{
        data: [{ x: "W1", y: "Mon", v: "0", d: "2026-01-05" }, { x: "W2", y: "Mon", v: 8 }],
        valueColor: "#0a6ed1",
      }],
    },
    options: { scales: { x: { labels: ["W1", "W2", "W3", "W4"] } } },
  };
  ChartTypes.prepare(config);
  const dataset = config.data.datasets[0];
  assert.equal(dataset.data[0].v, 0);
  assert.equal(dataset.valueColor, undefined);
  const chart = { chartArea: { width: 400, height: 50 } };
  assert.equal(dataset.width({ chart }), 98);
  assert.equal(dataset.height({ chart }), 48);
  assert.equal(dataset.backgroundColor({ dataset, dataIndex: 1 }), "rgba(10, 110, 209, 1)");
  assert.equal(dataset.backgroundColor({ dataset, dataIndex: 0 }), "rgba(10, 110, 209, 0.08)");
  const label = config.options.plugins.tooltip.callbacks.label;
  assert.equal(label({ dataset, dataIndex: 0 }), "2026-01-05: 0");
});

test("ChartTypes: every code of GeoCountries names a country of the atlas", () => {
  const { atlas, topojson } = geo();
  const names = new Set(ChartTypes.countries(atlas, topojson).map((f) => f.properties.name));
  for (const [code, name] of Object.entries(GeoCountries.NAMES)) {
    assert.ok(names.has(name), `${code}: ${name} is not in the atlas`);
  }
  assert.ok(Object.keys(GeoCountries.NAMES).length >= 170);
});

test("ChartTypes: choropleth - countries by code, number or name, the rest missing", () => {
  const { atlas, topojson } = geo();
  const config = {
    type: "choropleth",
    data: { datasets: [{ dataGeo: [
      { key: "DE", value: "42" },
      { key: "250", value: 7 },
      { key: "Poland", value: 0, description: "PL plant" },
      { key: "XX", value: 1 },
    ] }] },
  };
  ChartTypes.prepare(config, { atlas, topojson });
  const dataset = config.data.datasets[0];
  assert.equal(dataset.dataGeo, undefined);
  assert.equal(dataset.data.length, ChartTypes.countries(atlas, topojson).length);
  assert.deepEqual(dataset.data.slice(0, 3).map((d) => [d.feature.properties.name, d.value, d.key]), [
    ["Germany", 42, "DE"], ["France", 7, "250"], ["Poland", 0, "Poland"],
  ]);
  assert.ok(Number.isNaN(dataset.data[3].value));
  assert.deepEqual(config.data.labels.slice(0, 3), ["Germany", "France", "PL plant"]);
  assert.equal(config.options.scales.projection.projection, "equalEarth");
  assert.equal(config.options.scales.color.quantize, 5);
  assert.equal(dataset.showOutline, true);
  assert.equal(ChartTypes.keyOf(dataset.data[0], "Germany"), "DE");
  assert.ok(ChartTypes.needsAtlas(config));
});

test("ChartTypes: bubbleMap - points with numbers, the countries as outline", () => {
  const { atlas, topojson } = geo();
  const config = {
    type: "bubbleMap",
    data: { datasets: [{ dataGeo: [{ key: "HAM", latitude: "53.55", longitude: "9.99", value: 120, description: "Hamburg" }] }] },
    options: { scales: { size: { range: [2, 10] } } },
  };
  ChartTypes.prepare(config, { atlas, topojson });
  const dataset = config.data.datasets[0];
  assert.deepEqual(
    { ...dataset.data[0] },
    { latitude: 53.55, longitude: 9.99, value: 120, description: "Hamburg", key: "HAM" },
  );
  assert.ok(dataset.outline.length > 150);
  assert.deepEqual(config.options.scales.size.range, [2, 10]);
  assert.deepEqual(config.data.labels, ["Hamburg"]);
});

test("ChartTypes: boxplot and violin - the raw values of each box as numbers", () => {
  for (const type of ["boxplot", "violin"]) {
    const config = {
      type,
      data: { labels: ["A", "B"], datasets: [{ data: [["10", "9.5", "100"], ["2", "x", 3]] }] },
    };
    ChartTypes.prepare(config);
    // as text, 100 would sort before 9.5
    assert.deepEqual(config.data.datasets[0].data, [[10, 9.5, 100], [2, 3]]);
  }
});

test("ChartTypes: funnel - the values as numbers", () => {
  const config = { type: "funnel", data: { labels: ["Lead", "Order"], datasets: [{ data: ["120", "17.5"] }] } };
  ChartTypes.prepare(config);
  assert.deepEqual(config.data.datasets[0].data, [120, 17.5]);
});

test("ChartTypes: a floating bar is labelled with its length, signed", () => {
  const config = {
    type: "bar",
    data: {
      labels: ["Plan", "Price", "Cost"],
      datasets: [{
        parsing: { xAxisKey: "y", yAxisKey: "x" },
        data: [{ x: ["0", "1000"], y: "Plan" }, { x: ["1000", "1040.5"], y: "Price" }, { x: ["1040.5", "980"], y: "Cost" }],
      }],
    },
  };
  ChartTypes.prepare(config);
  const { formatter } = config.data.datasets[0].datalabels;
  const data = config.data.datasets[0].data;
  assert.equal(formatter(data[0]), "+1000");
  assert.equal(formatter(data[1]), "+40.5");
  assert.equal(formatter(data[2]), "-60.5");
  // a pair as the entry itself, as Chart.js takes it too
  assert.equal(formatter(["5", "2"]), "-3");

  // a formatter of the app stays, a bar chart without floating bars is left alone
  const own = () => "own";
  const kept = { type: "bar", data: { datasets: [{ datalabels: { formatter: own }, data: [[1, 2]] }, { data: ["1"] }] } };
  ChartTypes.prepare(kept);
  assert.equal(kept.data.datasets[0].datalabels.formatter, own);
  assert.equal(kept.data.datasets[1].datalabels, undefined);
});

test("ChartTypes: keyOf - the key of a point, else the label", () => {
  assert.equal(ChartTypes.keyOf({ d: "2026-01-05" }, "x"), "2026-01-05");
  assert.equal(ChartTypes.keyOf({ _data: { name: "A-01" } }, "x"), "A-01");
  assert.equal(ChartTypes.keyOf({ from: "a", to: "b", flow: 1 }, "x"), "a -> b");
  assert.equal(ChartTypes.keyOf("12", "Mon"), "Mon");
  assert.equal(ChartTypes.keyOf(undefined, undefined), "");
});
