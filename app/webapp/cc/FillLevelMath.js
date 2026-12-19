// z2ui5_cci.cc.FillLevelMath - the geometry of a FillLevel.
//
// A shape in a box of 100 x 150 units: the outline, the area inside it that
// fills up, and - for a rack - the shelves. The fill is the share of `max`
// the value stands for, 0 to 1, drawn from the bottom. Pure functions:
// tools/bands-fill-level.test.mjs checks them without a browser.
sap.ui.define(["z2ui5_cci/cc/Bands"], (Bands) => {
  "use strict";

  const WIDTH = 100;
  const HEIGHT = 150;

  /** The share of max the value stands for, 0 to 1 - and the percentage, unclamped. */
  function share(value, max) {
    const top = Bands.num(max, 100) > 0 ? Bands.num(max, 100) : 100;
    const percent = (Bands.num(value) / top) * 100;
    return { share: Math.min(Math.max(percent / 100, 0), 1), percent };
  }

  /**
   * The outline of a shape and the box its content fills, from `top` to
   * `bottom` inside it.
   *
   *   silo  a cylinder with a roof and a cone below - bulk goods
   *   tank  a cylinder with rounded ends - liquids
   *   rack  a frame of `levels` shelves - pallets, bins
   */
  function shape(kind, levels = 4) {
    if (kind === "tank") {
      return {
        kind,
        outline: "M15,22 C15,6 85,6 85,22 L85,128 C85,144 15,144 15,128 Z",
        top: 10,
        bottom: 140,
        left: 15,
        right: 85,
      };
    }
    if (kind === "rack") {
      const count = Math.min(Math.max(Math.round(Bands.num(levels, 4)) || 4, 1), 12);
      const top = 8;
      const bottom = 142;
      const step = (bottom - top) / count;
      // the boards, bottom first: each level is the room above a board
      const shelves = [];
      for (let i = 0; i < count; i += 1) {
        const floor = bottom - step * i;
        shelves.push({ floor: round(floor), ceiling: round(floor - step) });
      }
      return {
        kind,
        outline: `M8,${top} L92,${top} L92,${bottom} L8,${bottom} Z`,
        top,
        bottom,
        left: 8,
        right: 92,
        shelves,
      };
    }
    // silo
    return {
      kind: "silo",
      outline: "M50,4 L84,20 L84,112 L56,140 L44,140 L16,112 L16,20 Z",
      top: 4,
      bottom: 140,
      left: 16,
      right: 84,
    };
  }

  /**
   * What is filled in a rack: per shelf, bottom first, how much of its width
   * - full shelves, then one in part, then empty ones. A rack of four at 60 %
   * is two full shelves and one at 40 %.
   */
  function rackFill(fill, levels) {
    const count = levels.length;
    const filled = fill * count;
    return levels.map((level, i) => {
      const part = Math.min(Math.max(filled - i, 0), 1);
      return { ...level, part: round(part) };
    });
  }

  /** The height of the content of a silo or a tank, from its bottom. */
  function contentHeight(fill, geometry) {
    return round((geometry.bottom - geometry.top) * fill);
  }

  function round(value) {
    return Math.round(value * 100) / 100;
  }

  /** The percentage as the control writes it: 62 %, 7.5 %. */
  const format = (percent) =>
    `${Number.isInteger(percent) ? percent : Math.round(percent * 10) / 10} %`;

  return { HEIGHT, WIDTH, contentHeight, format, rackFill, shape, share };
});
