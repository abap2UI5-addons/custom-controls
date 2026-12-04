// z2ui5_cci.cc.ChartTypes - what the chart types of the Chart.js plugins
// need beyond the configuration an ABAP structure can send.
//
// ChartJs hands Chart.js the bound configuration verbatim. Four chart types
// of plugins cannot be drawn from that alone:
//
//   sankey    colours per node are functions (colorFrom/colorTo), and the
//             names of the nodes are a map, not a table
//   treemap   the colour of a rectangle and its label are functions of the
//             rectangle; the tree is a table of { group, name, value }
//   matrix    the size of a cell is a function of the chart area, its colour
//             one of its value - the calendar heatmap
//   choropleth/bubbleMap
//             a country is a GeoJSON feature, which an app cannot send; it
//             sends a country code and a value, and the countries come from
//             the world atlas that ships with this repository
//   boxplot/violin
//             the plugin computes the quartiles from the raw values itself -
//             as text (which is how ABAP sends a number) it would sort them
//             as text, so they become numbers
//   funnel    the values become numbers too
//
// And one thing of plain bar charts: a floating bar ([from, to] - a step of
// a waterfall, a slot of a timeline) is labelled by the datalabels plugin
// with its length, signed - not with the pair.
//
// prepare( ) fills in exactly that, after ChartJs.normalize, and only where
// the app did not set the option itself - a chart of another type is not
// touched. A function never comes from ABAP, so nothing is overwritten.
//
// Pure functions: tools/chart-types.test.mjs runs them without a browser.
sap.ui.define(["z2ui5_cci/cc/GeoCountries"], (GeoCountries) => {
  "use strict";

  // a palette that reads on light and dark themes, the SAP Fiori qualitative
  // one; a series, a group or a node takes the next colour
  const PALETTE = [
    "#5899DA", "#E8743B", "#19A979", "#ED4A7B", "#945ECF", "#13A4B4",
    "#525DF4", "#BF399E", "#6C8893", "#EE6868", "#2F6497",
  ];

  // the key the world atlas is registered under, see tools/embed-json.mjs
  const ATLAS = "countries-110m.json";

  const num = (value) => {
    const n = typeof value === "number" ? value : Number.parseFloat(value);
    return Number.isFinite(n) ? n : 0;
  };

  const text = (value) => (value === undefined || value === null ? "" : String(value));

  // "#0a6ed1" or "#06c" with an opacity, for a colour that follows a value;
  // any other colour is returned as it is (no opacity, but still a colour)
  function withAlpha(color, alpha) {
    const match = /^#([0-9a-f]{3}|[0-9a-f]{6})$/i.exec(String(color || "").trim());
    if (!match) return color;
    let hex = match[1];
    if (hex.length === 3) hex = hex.split("").map((c) => c + c).join("");
    const [r, g, b] = [0, 2, 4].map((i) => Number.parseInt(hex.slice(i, i + 2), 16));
    return `rgba(${r}, ${g}, ${b}, ${Math.round(alpha * 1000) / 1000})`;
  }

  // a number as a label: whole numbers as they are, fractions with two digits
  const format = (value) =>
    Number.isInteger(value) ? String(value) : (Math.round(value * 100) / 100).toString();

  // Sets options.plugins.tooltip.callbacks.<name> unless the app set one.
  function tooltip(config, callbacks) {
    config.options = config.options || {};
    config.options.plugins = config.options.plugins || {};
    const plugin = (config.options.plugins.tooltip = config.options.plugins.tooltip || {});
    plugin.callbacks = plugin.callbacks || {};
    Object.entries(callbacks).forEach(([name, fn]) => {
      if (typeof plugin.callbacks[name] !== "function") plugin.callbacks[name] = fn;
    });
  }

  // --- sankey --------------------------------------------------------------

  function sankey(dataset) {
    dataset.data = (dataset.data || []).map((flow) => ({
      from: text(flow.from),
      to: text(flow.to),
      flow: num(flow.flow),
    }));
    // the nodes in order of appearance - a node without a colour of its own
    // takes the next of the palette
    const order = [];
    dataset.data.forEach((flow) => {
      [flow.from, flow.to].forEach((key) => {
        if (!order.includes(key)) order.push(key);
      });
    });
    const colors = {};
    const labels = {};
    (dataset.nodes || []).forEach((node) => {
      const key = text(node.key);
      if (node.color) colors[key] = String(node.color);
      if (node.text) labels[key] = String(node.text);
    });
    delete dataset.nodes;
    const colorOf = (key) => colors[key] || PALETTE[Math.max(order.indexOf(key), 0) % PALETTE.length];
    if (Object.keys(labels).length && !dataset.labels) dataset.labels = labels;
    if (typeof dataset.colorFrom !== "function") {
      dataset.colorFrom = (c) => colorOf(c.dataset.data[c.dataIndex].from);
    }
    if (typeof dataset.colorTo !== "function") {
      dataset.colorTo = (c) => colorOf(c.dataset.data[c.dataIndex].to);
    }
    if (!dataset.colorMode) dataset.colorMode = "gradient";
    return { colorOf };
  }

  // --- treemap -------------------------------------------------------------

  function treemap(dataset) {
    // the table arrives as `tree` (the field of the ABAP dataset); the
    // plugin from v5 on reads it from `data` and throws on a `tree`
    const source = dataset.tree || (Array.isArray(dataset.data) ? dataset.data : []);
    delete dataset.tree;
    // `parent` and `leaf` are what the plugin groups by: it writes the key
    // it grouped by into a field `group` of every group it builds, so a key
    // named `group` would turn every caption into the word "group"
    const rows = source.map((row) => ({
      group: text(row.group),
      name: text(row.name),
      value: num(row.value),
      color: text(row.color),
      parent: text(row.group),
      leaf: text(row.name),
    }));
    dataset.data = rows;
    const grouped = rows.some((row) => row.group !== "");
    if (!dataset.key) dataset.key = "value";
    if (!dataset.groups) dataset.groups = grouped ? ["parent", "leaf"] : ["leaf"];

    const groups = [];
    rows.forEach((row) => {
      if (!groups.includes(row.group)) groups.push(row.group);
    });
    const colorOfRow = (row) => row.color || PALETTE[Math.max(groups.indexOf(row.group), 0) % PALETTE.length];
    // a rectangle is a group the plugin built: { label, children } - a leaf
    // is the group of one row of the table, the other the group of a hall
    const isLeaf = (raw) => Boolean(raw) && (raw.isLeaf ?? raw.l === dataset.groups.length - 1);
    const rowOf = (raw) => {
      const data = (raw && raw._data) || {};
      return (Array.isArray(data.children) && data.children[0]) || data;
    };

    if (!dataset.backgroundColor) {
      dataset.backgroundColor = (ctx) => {
        if (ctx.type !== "data") return "transparent";
        if (!isLeaf(ctx.raw)) return withAlpha(colorOfRow({ group: rowOf(ctx.raw).group }), 0.15);
        return withAlpha(colorOfRow(rowOf(ctx.raw)), 0.85);
      };
    }
    if (dataset.borderWidth === undefined) dataset.borderWidth = 1;
    if (!dataset.borderColor) dataset.borderColor = "rgba(255, 255, 255, 0.9)";
    if (dataset.spacing === undefined) dataset.spacing = 1;
    dataset.labels = dataset.labels || {};
    if (dataset.labels.display === undefined) dataset.labels.display = true;
    if (!dataset.labels.color) dataset.labels.color = "#ffffff";
    if (typeof dataset.labels.formatter !== "function") {
      dataset.labels.formatter = (ctx) => {
        if (!isLeaf(ctx.raw)) return "";
        return [text(rowOf(ctx.raw).name), format(num(ctx.raw.v))];
      };
    }
    if (grouped) {
      dataset.captions = dataset.captions || {};
      if (dataset.captions.display === undefined) dataset.captions.display = true;
    }
    return { rows };
  }

  // --- matrix (calendar heatmap) -------------------------------------------

  function matrix(dataset, config) {
    dataset.data = (dataset.data || []).map((cell) => ({
      x: cell.x,
      y: cell.y,
      v: num(cell.v),
      d: text(cell.d),
    }));
    const max = dataset.data.reduce((top, cell) => Math.max(top, cell.v), 0);
    const base = dataset.valueColor || PALETTE[0];
    delete dataset.valueColor;
    const scales = (config.options && config.options.scales) || {};
    const count = (axis, key) => {
      const labels = scales[axis] && scales[axis].labels;
      if (Array.isArray(labels) && labels.length) return labels.length;
      return new Set(dataset.data.map((cell) => String(cell[key]))).size || 1;
    };
    const columns = count("x", "x");
    const rows = count("y", "y");

    if (!dataset.backgroundColor) {
      dataset.backgroundColor = (ctx) => {
        const cell = ctx.dataset.data[ctx.dataIndex];
        if (!cell) return "transparent";
        // an empty day is still a cell, lightly
        return withAlpha(base, max > 0 ? 0.08 + 0.92 * (cell.v / max) : 0.08);
      };
    }
    if (dataset.width === undefined) {
      dataset.width = ({ chart }) => Math.max(((chart.chartArea || {}).width || 0) / columns - 2, 1);
    }
    if (dataset.height === undefined) {
      dataset.height = ({ chart }) => Math.max(((chart.chartArea || {}).height || 0) / rows - 2, 1);
    }
    if (dataset.borderWidth === undefined) dataset.borderWidth = 0;
    tooltip(config, {
      title: () => "",
      label: (item) => {
        const cell = item.dataset.data[item.dataIndex] || {};
        const where = cell.d || `${cell.x} ${cell.y}`;
        return `${where}: ${format(num(cell.v))}`;
      },
    });
    return { max, columns, rows };
  }

  // --- boxplot, violin, funnel ---------------------------------------------

  // A box per label: its raw values as numbers, what is not a number left out.
  function boxplot(dataset) {
    dataset.data = (dataset.data || []).map((values) =>
      (Array.isArray(values) ? values : [])
        .map((value) => (typeof value === "number" ? value : Number.parseFloat(value)))
        .filter(Number.isFinite),
    );
    return { data: dataset.data };
  }

  function funnel(dataset) {
    dataset.data = (dataset.data || []).map(num);
    return { data: dataset.data };
  }

  // --- floating bars ---------------------------------------------------------

  // The pair of a floating bar - the entry itself or its x or y, depending
  // on which axis carries the values; null for any other entry.
  function spanOf(entry) {
    if (Array.isArray(entry)) return entry;
    if (entry && typeof entry === "object") {
      if (Array.isArray(entry.x)) return entry.x;
      if (Array.isArray(entry.y)) return entry.y;
    }
    return null;
  }

  // A floating bar labelled with its length, signed: +40, -15. Only where
  // the app set no formatter; only drawn when the datalabels plugin is there.
  function floatingBars(dataset) {
    if (!(dataset.data || []).some((entry) => spanOf(entry) && spanOf(entry).length === 2)) return null;
    dataset.datalabels = dataset.datalabels || {};
    if (typeof dataset.datalabels.formatter !== "function") {
      dataset.datalabels.formatter = (value) => {
        const span = spanOf(value);
        if (!span || span.length !== 2) return value;
        const length = num(span[1]) - num(span[0]);
        return length > 0 ? `+${format(length)}` : format(length);
      };
    }
    return { formatter: dataset.datalabels.formatter };
  }

  // --- geo -----------------------------------------------------------------

  // The countries of the world atlas as GeoJSON features, once per atlas.
  const featureCache = new WeakMap();
  function countries(atlas, topojson) {
    if (!atlas || !topojson) return [];
    if (featureCache.has(atlas)) return featureCache.get(atlas);
    const features = topojson.feature(atlas, atlas.objects.countries).features;
    featureCache.set(atlas, features);
    return features;
  }

  // The feature a key names: an ISO 3166 alpha-2 code (DE), the numeric code
  // of the atlas (276) or the name in the atlas (Germany).
  function featureIndex(features) {
    const index = new Map();
    features.forEach((feature) => {
      const name = text(feature.properties && feature.properties.name);
      if (feature.id !== undefined) index.set(text(feature.id), feature);
      if (name) index.set(name.toLowerCase(), feature);
    });
    return (key) => {
      const raw = text(key).trim();
      if (!raw) return undefined;
      const name = GeoCountries.nameOf(raw);
      return (
        (name && index.get(name.toLowerCase())) ||
        index.get(raw) ||
        index.get(raw.padStart(3, "0")) ||
        index.get(raw.toLowerCase())
      );
    };
  }

  function projection(config) {
    config.options = config.options || {};
    config.options.scales = config.options.scales || {};
    const scale = (config.options.scales.projection = config.options.scales.projection || {});
    if (!scale.axis) scale.axis = "x";
    if (!scale.projection) scale.projection = "equalEarth";
    return config.options.scales;
  }

  // A choropleth: one entry per country of the atlas, the ones the app sent
  // a value for first, in its order. A country without a value is drawn in
  // the colour of a missing value - the whole world is on the map.
  function choropleth(dataset, config, features) {
    const find = featureIndex(features);
    const used = new Set();
    const data = [];
    const labels = [];
    (dataset.dataGeo || dataset.data || []).forEach((row) => {
      const feature = find(row.key);
      if (!feature || used.has(feature)) return;
      used.add(feature);
      data.push({ feature, value: num(row.value), key: text(row.key) });
      labels.push(text(row.description) || text(feature.properties.name));
    });
    features.forEach((feature) => {
      if (used.has(feature)) return;
      data.push({ feature, value: Number.NaN, key: "" });
      labels.push(text(feature.properties.name));
    });
    delete dataset.dataGeo;
    dataset.data = data;
    if (!dataset.outline) dataset.outline = features;
    if (dataset.showOutline === undefined) dataset.showOutline = true;
    config.data.labels = labels;

    const scales = projection(config);
    const color = (scales.color = scales.color || {});
    if (!color.axis) color.axis = "x";
    if (!color.missing) color.missing = "rgba(0, 0, 0, 0.06)";
    if (color.quantize === undefined) color.quantize = 5;
    color.legend = color.legend || {};
    if (!color.legend.position) color.legend.position = "bottom-right";
    if (!color.legend.align) color.legend.align = "right";
    return { data, labels };
  }

  // A bubble map: a circle per point, on the outline of the countries.
  function bubbleMap(dataset, config, features) {
    const data = (dataset.dataGeo || dataset.data || []).map((row) => ({
      latitude: num(row.latitude),
      longitude: num(row.longitude),
      value: num(row.value),
      description: text(row.description),
      key: text(row.key),
    }));
    delete dataset.dataGeo;
    dataset.data = data;
    if (!dataset.outline) dataset.outline = features;
    if (dataset.showOutline === undefined) dataset.showOutline = true;
    if (!dataset.backgroundColor) dataset.backgroundColor = withAlpha(PALETTE[0], 0.6);
    if (!dataset.borderColor) dataset.borderColor = PALETTE[0];
    config.data.labels = data.map((point) => point.description || point.key);

    const scales = projection(config);
    const size = (scales.size = scales.size || {});
    if (!size.axis) size.axis = "x";
    if (!size.range) size.range = [3, 14];
    if (size.display === undefined) size.display = false;
    tooltip(config, {
      label: (item) => {
        const point = item.raw || {};
        return `${point.description || point.key}: ${format(num(point.value))}`;
      },
    });
    return { data };
  }

  /**
   * Fills in what the chart type needs and ABAP cannot send. `config` is
   * the normalized configuration and is changed in place.
   *
   * @param {object} config { type, data, options }
   * @param {{ atlas?: object, topojson?: object }} env the world atlas and
   *   ChartGeo.topojson, for the geo chart types
   * @returns {object} config
   */
  function prepare(config, env = {}) {
    if (!config || typeof config !== "object") return config;
    config.data = config.data || {};
    const type = config.type;
    (config.data.datasets || []).forEach((dataset) => {
      // a dataset may have a type of its own, as in a bar chart with a line
      const kind = dataset.type || type;
      if (kind === "sankey") sankey(dataset);
      else if (kind === "treemap") treemap(dataset);
      else if (kind === "matrix") matrix(dataset, config);
      else if (kind === "choropleth") choropleth(dataset, config, countries(env.atlas, env.topojson));
      else if (kind === "bubbleMap") bubbleMap(dataset, config, countries(env.atlas, env.topojson));
      else if (kind === "boxplot" || kind === "violin") boxplot(dataset);
      else if (kind === "funnel") funnel(dataset);
      else if (kind === "bar") floatingBars(dataset);
    });
    return config;
  }

  /** The chart types prepare( ) knows that draw on the world atlas. */
  const GEO_TYPES = ["choropleth", "bubbleMap"];

  /**
   * Whether a configuration draws on the world atlas.
   *
   * @param {object} config the normalized configuration
   */
  const needsAtlas = (config) =>
    Boolean(config) &&
    (GEO_TYPES.includes(config.type) ||
      ((config.data && config.data.datasets) || []).some((dataset) => GEO_TYPES.includes(dataset.type)));

  /**
   * What a click on an element reports as its label: the key the app gave
   * the point (a country code, a day), a node or a group of a treemap, the
   * flow of a sankey - else the label of the chart at that index.
   *
   * @param {object} raw the data entry Chart.js hands to the click
   * @param {string} label the label of the chart at the index
   */
  function keyOf(raw, label) {
    if (raw && typeof raw === "object") {
      if (raw.key) return String(raw.key);
      if (raw.d) return String(raw.d);
      if (raw._data) {
        // a rectangle of a treemap: the name of its row, else of its hall
        const row = raw.isLeaf && Array.isArray(raw._data.children) ? raw._data.children[0] : null;
        const name = (row && row.name) || raw._data.name || raw._data.label;
        if (name) return String(name);
      }
      if (raw.from !== undefined && raw.to !== undefined) return `${raw.from} -> ${raw.to}`;
    }
    return String(label ?? "");
  }

  return { ATLAS, PALETTE, countries, featureIndex, keyOf, needsAtlas, prepare, withAlpha };
});
