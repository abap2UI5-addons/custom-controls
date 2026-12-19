// z2ui5_cci.cc.WorldMapMath - the bound ABAP tables of a WorldMap as the
// options of jsvectormap.
//
// Pure functions of plain rows: the markers and lines, the bands of the
// choropleth with their colours and the legend, the text of a tooltip.
// tools/micro-chart-world-map.test.mjs checks them without a browser.
sap.ui.define(["z2ui5_cci/cc/StateColors"], (StateColors) => {
  "use strict";

  // ABAP sends numbers, but a packed number may arrive as a string and an
  // initial value does not arrive at all (omit_initial drops it).
  const num = (value, fallback = 0) => {
    const parsed = typeof value === "number" ? value : Number.parseFloat(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  };
  const text = (value) => (value === undefined || value === null ? "" : String(value));
  // a limit travels as text so that 0 survives: empty is "from the data"
  const limitOf = (value) => {
    if (value === undefined || value === null || String(value).trim() === "") return undefined;
    const n = Number(value);
    return Number.isFinite(n) ? n : undefined;
  };
  const flag = (value) => value === true || value === "X" || value === "true";

  // a number for a legend or a tooltip: whole numbers as they are, else at
  // most two decimals
  const format = (value) =>
    Number.isInteger(value) ? String(value) : String(Math.round(value * 100) / 100);

  const DEFAULTS = {
    marker: "#0070f2",
    markerSize: 6,
    line: "#5b738b",
    lineWidth: 2,
    low: "#d1efff",
    high: "#0057d2",
  };

  /**
   * The markers as jsvectormap takes them. A marker without a valid
   * position is left out; its `name` is the KEY, because jsvectormap finds
   * the two ends of a line by that name - the tooltip shows NAME instead.
   *
   * @returns {{ config: object[], rows: object[] }} config for jsvectormap,
   *   rows the markers in the same order with what the control needs
   */
  function markers(rows, colorOf = StateColors.resolved) {
    const config = [];
    const kept = [];
    (rows || []).forEach((row) => {
      const lat = num(row && row.LAT, Number.NaN);
      const lon = num(row && row.LON, Number.NaN);
      if (!Number.isFinite(lat) || !Number.isFinite(lon)) return;
      if (Math.abs(lat) > 90 || Math.abs(lon) > 180) return;
      const key = text(row.KEY) || `${lat},${lon}`;
      const fill = StateColors.pick(row.COLOR, row.STATE, DEFAULTS.marker, colorOf);
      const r = num(row.SIZE, 0) > 0 ? num(row.SIZE) : DEFAULTS.markerSize;
      config.push({
        name: key,
        coords: [lat, lon],
        style: { initial: { fill, r, stroke: "#ffffff", strokeWidth: 2, strokeOpacity: 0.9 } },
      });
      kept.push({
        key,
        name: text(row.NAME) || key,
        tooltip: text(row.TOOLTIP),
      });
    });
    return { config, rows: kept };
  }

  /**
   * The lines between two markers, by their KEY. A line whose end is no
   * marker is left out - jsvectormap would skip it anyway, silently.
   */
  function lines(rows, markerKeys, colorOf = StateColors.resolved) {
    const known = new Set(markerKeys || []);
    return (rows || [])
      .filter((row) => row && known.has(text(row.FROM)) && known.has(text(row.TO)) && text(row.FROM) !== text(row.TO))
      .map((row) => {
        const style = {
          stroke: StateColors.pick(row.COLOR, row.STATE, DEFAULTS.line, colorOf),
          strokeWidth: num(row.WIDTH, 0) > 0 ? num(row.WIDTH) : DEFAULTS.lineWidth,
          strokeLinecap: "round",
        };
        const dash = text(row.DASH).trim();
        if (dash) style.strokeDasharray = dash;
        // the CSS of jsvectormap moves the dashes of a line along it
        if (flag(row.ANIMATE)) {
          style.animation = true;
          if (!dash) style.strokeDasharray = "6 3 6";
        }
        return { from: text(row.FROM), to: text(row.TO), style };
      });
  }

  // "#0057d2" -> [0, 87, 210]; anything else -> null
  function rgb(color) {
    const match = /^#([0-9a-f]{3}|[0-9a-f]{6})$/i.exec(String(color || "").trim());
    if (!match) return null;
    let hex = match[1];
    if (hex.length === 3) hex = hex.split("").map((c) => c + c).join("");
    return [0, 2, 4].map((i) => Number.parseInt(hex.slice(i, i + 2), 16));
  }

  /** The colour at `share` (0 to 1) between two hex colours. */
  function mix(low, high, share) {
    const a = rgb(low) || rgb(DEFAULTS.low);
    const b = rgb(high) || rgb(DEFAULTS.high);
    const t = Math.min(Math.max(share, 0), 1);
    const part = (i) => Math.round(a[i] + (b[i] - a[i]) * t).toString(16).padStart(2, "0");
    return `#${part(0)}${part(1)}${part(2)}`;
  }

  /**
   * The bands of the choropleth: `steps` intervals of equal width from the
   * smallest to the largest value (or min/max when the app sets them), each
   * with a colour from `low` to `high` and a label "from - to".
   */
  function bands(values, steps, min, max, low, high) {
    const finite = (values || []).filter(Number.isFinite);
    if (!finite.length) return [];
    const from = limitOf(min) ?? Math.min(...finite);
    let to = limitOf(max) ?? Math.max(...finite);
    if (!(to > from)) to = from;
    const count = to > from ? Math.min(Math.max(Math.round(num(steps, 5)) || 5, 1), 12) : 1;
    const width = (to - from) / count;
    const result = [];
    for (let i = 0; i < count; i += 1) {
      const start = from + width * i;
      const end = i === count - 1 ? to : from + width * (i + 1);
      result.push({
        from: start,
        to: end,
        color: mix(low, high, count === 1 ? 1 : i / (count - 1)),
        label: count === 1 ? format(start) : `${format(start)} – ${format(end)}`,
      });
    }
    return result;
  }

  /** The band a value falls in; values outside go to the first or last. */
  function bandOf(value, list) {
    if (!list.length) return null;
    const found = list.find((band) => value <= band.to);
    return found || list[list.length - 1];
  }

  /**
   * The regions of the choropleth: the fill of each country and the series
   * jsvectormap draws the legend from. A region with a COLOR of its own (or
   * a STATE) keeps it and is not counted into the bands.
   *
   * @returns {{ fills: object, legend: {label, color}[], info: object }}
   *   fills: code -> colour; info: code -> { value, tooltip, hasValue }
   */
  function regions(rows, options = {}, colorOf = StateColors.resolved) {
    const list = (rows || [])
      .map((row) => ({
        code: text(row && row.CODE).trim().toUpperCase(),
        value: num(row && row.VALUE, Number.NaN),
        color: StateColors.pick(row && row.COLOR, row && row.STATE, "", colorOf),
        tooltip: text(row && row.TOOLTIP),
      }))
      .filter((row) => row.code);
    const scaled = list.filter((row) => !row.color && Number.isFinite(row.value));
    const legend = bands(
      scaled.map((row) => row.value),
      options.steps,
      options.min,
      options.max,
      options.low,
      options.high,
    );
    const fills = {};
    const info = {};
    list.forEach((row) => {
      const band = row.color ? null : Number.isFinite(row.value) ? bandOf(row.value, legend) : null;
      const fill = row.color || (band && band.color);
      if (fill) fills[row.code] = fill;
      info[row.code] = { value: row.value, tooltip: row.tooltip, hasValue: Number.isFinite(row.value) };
    });
    return { fills, legend: legend.map(({ label, color }) => ({ label, color })), info };
  }

  /** The text of a region's tooltip: its own, else "name: value". */
  function regionTooltip(name, entry) {
    if (!entry) return name;
    if (entry.tooltip) return entry.tooltip;
    return entry.hasValue ? `${name}: ${format(entry.value)}` : name;
  }

  return { DEFAULTS, bandOf, bands, format, lines, markers, mix, num, regionTooltip, regions };
});
