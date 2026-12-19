// z2ui5_cci.cc.MicroChartMath - the geometry of a MicroChart.
//
// Everything is computed in a box of 100 x 100 units that the SVG stretches
// over the control (preserveAspectRatio none, strokes that do not scale), so
// the chart fills a table cell of any width. Pure functions of plain values:
// tools/micro-chart-world-map.test.mjs checks them without a browser.
sap.ui.define(["z2ui5_cci/cc/Bands"], (Bands) => {
  "use strict";

  const SIZE = 100;
  // room at the edges, so that a stroke and the dot of the last value are
  // not cut off
  const PAD = 6;

  const { num, limitOf } = Bands;

  /**
   * The values of the chart: a bound table of rows { VALUE, LABEL, STATE,
   * COLOR }, an array of numbers, or a comma separated text "3,5,2".
   */
  function values(input) {
    let list = input;
    if (typeof list === "string") list = list.split(/[,;\s]+/).filter((part) => part !== "");
    if (!Array.isArray(list)) return [];
    return list
      .map((entry) => {
        if (entry !== null && typeof entry === "object") {
          return {
            value: num(entry.VALUE ?? entry.value, Number.NaN),
            label: String(entry.LABEL ?? entry.label ?? ""),
            state: String(entry.STATE ?? entry.state ?? ""),
            color: String(entry.COLOR ?? entry.color ?? ""),
          };
        }
        return { value: num(entry, Number.NaN), label: "", state: "", color: "" };
      })
      .filter((entry) => Number.isFinite(entry.value));
  }

  /** The ends of the scale: min/max when set, else the data (and 0 for bars). */
  function range(list, min, max, withZero = false) {
    const numbers = list.map((entry) => entry.value);
    let low = limitOf(min) ?? (numbers.length ? Math.min(...numbers) : 0);
    let high = limitOf(max) ?? (numbers.length ? Math.max(...numbers) : 0);
    if (withZero) {
      if (limitOf(min) === undefined) low = Math.min(low, 0);
      if (limitOf(max) === undefined) high = Math.max(high, 0);
    }
    if (!(high > low)) high = low + 1;
    return { low, high };
  }

  // a value -> y in the box, the top is 0
  const yOf = (value, scale) =>
    PAD + (SIZE - 2 * PAD) * (1 - (value - scale.low) / (scale.high - scale.low));

  /**
   * A line: the points of the polyline, the area under it and the last
   * point. One value is a flat line.
   */
  function line(list, min, max) {
    const scale = range(list, min, max);
    const count = list.length;
    const xOf = (i) => (count > 1 ? PAD + ((SIZE - 2 * PAD) * i) / (count - 1) : SIZE / 2);
    const points = list.map((entry, i) => [round(xOf(i)), round(yOf(entry.value, scale))]);
    if (count === 1) points.unshift([PAD, points[0][1]]);
    const base = round(yOf(Math.max(scale.low, Math.min(0, scale.high)), scale));
    const area = points.length
      ? `${points.map((p) => p.join(",")).join(" ")} ${points[points.length - 1][0]},${base} ${points[0][0]},${base}`
      : "";
    return { points, area, last: points[points.length - 1] || null, scale };
  }

  /**
   * Columns: one per value from the zero line (or the low end of the scale)
   * up or down, with a gap of a fifth of their width between them.
   */
  function bars(list, min, max) {
    const scale = range(list, min, max, true);
    const count = list.length;
    const slot = count ? SIZE / count : SIZE;
    const gap = Math.min(slot * 0.2, 4);
    const zero = yOf(Math.min(Math.max(0, scale.low), scale.high), scale);
    return list.map((entry, i) => {
      const top = yOf(Math.min(Math.max(entry.value, scale.low), scale.high), scale);
      return {
        x: round(i * slot + gap / 2),
        width: round(Math.max(slot - gap, 0.5)),
        y: round(Math.min(top, zero)),
        height: round(Math.max(Math.abs(zero - top), 0.5)),
        entry,
      };
    });
  }

  /**
   * A bullet chart, from left to right: the bands as quiet backgrounds, the
   * actual value as a bar, the target as a mark across it. The scale runs
   * from min (else 0) to max (else the largest of actual, target and the
   * bands, plus a tenth).
   */
  function bullet(actual, target, bands, min, max) {
    const value = num(actual);
    const goal = limitOf(target);
    const list = Bands.normalize(bands);
    const low = limitOf(min) ?? Math.min(0, value);
    const candidates = [value, goal ?? value, ...list.map((band) => band.upto)];
    let high = limitOf(max) ?? Math.max(...candidates) * 1.1;
    if (!(high > low)) high = low + 1;
    const xOf = (v) => round(((Math.min(Math.max(v, low), high) - low) / (high - low)) * SIZE);
    let from = low;
    const ranges = list.map((band) => {
      const range = { x: xOf(from), width: round(Math.max(xOf(band.upto) - xOf(from), 0)), state: band.state };
      from = band.upto;
      return range;
    });
    return {
      ranges,
      // from the zero line (or the low end) to the value
      bar: {
        x: Math.min(xOf(Math.max(low, 0)), xOf(value)),
        width: round(Math.abs(xOf(value) - xOf(Math.max(low, 0)))),
      },
      target: goal === undefined ? null : xOf(goal),
      scale: { low, high },
    };
  }

  function round(value) {
    return Math.round(value * 100) / 100;
  }

  /** A number as the chart shows it next to itself. */
  const format = (value) =>
    Number.isInteger(value) ? String(value) : String(Math.round(value * 100) / 100);

  return { PAD, SIZE, bars, bullet, format, line, range, values };
});
