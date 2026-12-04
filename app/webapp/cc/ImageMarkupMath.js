// z2ui5_cci.cc.ImageMarkupMath - the arithmetic of the ImageMarkup control:
// where the picture sits in the control, which shape a drag makes, how large
// the exported picture is.
//
// Pure: numbers in, plain objects out. tools/image-markup.test.mjs checks it
// without a browser.
sap.ui.define([], () => {
  "use strict";

  const TOOLS = ["arrow", "ellipse", "rect", "pen", "text"];

  /** A tool name as the control knows it; anything else is the arrow. */
  function tool(value) {
    const name = String(value ?? "").trim().toLowerCase();
    if (name === "circle") return "ellipse";
    if (name === "rectangle" || name === "box") return "rect";
    if (name === "freehand" || name === "line") return "pen";
    return TOOLS.includes(name) ? name : "arrow";
  }

  /**
   * The picture (w x h) shown whole and centred in an area (aw x ah), never
   * larger than it is: { scale, x, y }.
   */
  function fit(w, h, aw, ah) {
    if (!(w > 0) || !(h > 0) || !(aw > 0) || !(ah > 0)) return { scale: 1, x: 0, y: 0 };
    const scale = Math.min(aw / w, ah / h, 1);
    return { scale, x: (aw - w * scale) / 2, y: (ah - h * scale) / 2 };
  }

  /**
   * The shape a drag from a to b draws, in the coordinates of the picture,
   * or null when the drag was too short to mean one (`min`, in the same
   * units). The pen and the text are not made here.
   */
  function shape(name, a, b, min = 3) {
    const dx = b.x - a.x;
    const dy = b.y - a.y;
    if (Math.hypot(dx, dy) < min) return null;
    switch (tool(name)) {
      case "ellipse":
        return {
          kind: "ellipse",
          x: a.x + dx / 2,
          y: a.y + dy / 2,
          radiusX: Math.abs(dx) / 2,
          radiusY: Math.abs(dy) / 2,
        };
      case "rect":
        return {
          kind: "rect",
          x: Math.min(a.x, b.x),
          y: Math.min(a.y, b.y),
          width: Math.abs(dx),
          height: Math.abs(dy),
        };
      default:
        return { kind: "arrow", points: [a.x, a.y, b.x, b.y] };
    }
  }

  /**
   * The size of the exported picture: the picture's own, at most `max`
   * pixels wide (0 = no limit), and never less than 1 x 1.
   */
  function exportSize(w, h, max) {
    const width = Math.max(Math.round(w), 1);
    const height = Math.max(Math.round(h), 1);
    if (!(max > 0) || width <= max) return { width, height, ratio: 1 };
    const ratio = max / width;
    return { width: max, height: Math.max(Math.round(height * ratio), 1), ratio };
  }

  /** A comma separated list of colours, the empty ones left out. */
  function colours(value) {
    return String(value ?? "")
      .split(",")
      .map((entry) => entry.trim())
      .filter(Boolean);
  }

  /** Whether a value is a picture inlined as a data URL. */
  const isImageData = (value) => /^data:image\//i.test(String(value ?? ""));

  return { TOOLS, colours, exportSize, fit, isImageData, shape, tool };
});
