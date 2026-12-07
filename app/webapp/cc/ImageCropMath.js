// z2ui5_cci.cc.ImageCropMath - what the ImageCrop control decides around
// Cropper.js and Compressor.js: the aspect ratio an app asks for, how large
// the cut-out is drawn, the steps that bring a picture under a maximum size,
// which bound data URL is a picture, and where the selection may go.
//
// Pure: no DOM, no library. tools/image-crop.test.mjs checks it in Node.
sap.ui.define([], () => {
  "use strict";

  // the types a picture is written back in; anything else is JPEG
  const TYPES = ["image/jpeg", "image/png", "image/webp"];
  // the types a bound data URL may have to be shown
  const SHOWN = /^data:(image\/(?:png|jpeg|webp|gif|bmp));base64,([A-Za-z0-9+/]*={0,2})$/;

  /**
   * An aspect ratio as an app writes it - `1`, `1.5`, `4:3`, `16/9` - as a
   * number; empty, 0 or anything else is NaN: free.
   */
  function ratio(value) {
    const text = String(value ?? "").trim();
    if (!text) return NaN;
    const parts = text.split(/\s*[:/]\s*/);
    const n = parts.length === 2 ? Number(parts[0]) / Number(parts[1]) : Number(text);
    return Number.isFinite(n) && n > 0 ? n : NaN;
  }

  /** The type the picture is written in: one of TYPES, JPEG else. */
  function type(value) {
    const text = String(value ?? "").trim().toLowerCase();
    if (text === "jpg" || text === "jpeg") return "image/jpeg";
    if (text === "png" || text === "webp") return `image/${text}`;
    return TYPES.includes(text) ? text : "image/jpeg";
  }

  /** A quality between 0.1 and 1; anything else is 0.85. */
  function quality(value) {
    const n = Number(value);
    return Number.isFinite(n) && n > 0 ? Math.min(1, Math.max(0.1, n)) : 0.85;
  }

  /**
   * The pixels of the cut-out: the selection as large as it is in the
   * picture (`scale` is how much the picture is shown larger than it is),
   * at most maxWidth x maxHeight (0: no limit), the ratio kept, at least 1.
   */
  function outputSize(width, height, scale, maxWidth = 0, maxHeight = 0) {
    const s = Number(scale) > 0 ? Number(scale) : 1;
    let w = Math.max(1, Number(width) / s);
    let h = Math.max(1, Number(height) / s);
    const limits = [];
    if (Number(maxWidth) > 0) limits.push(Number(maxWidth) / w);
    if (Number(maxHeight) > 0) limits.push(Number(maxHeight) / h);
    const f = Math.min(1, ...limits);
    w = Math.max(1, Math.round(w * f));
    h = Math.max(1, Math.round(h * f));
    return { width: w, height: h };
  }

  /**
   * The attempts that bring a picture under maxBytes: first the quality
   * asked for, then lower qualities down to 0.4 (not for PNG, which has
   * none), then each time 80 % of the width and height at the lowest
   * quality - at most 12 attempts, never below 64 pixels. Without a limit
   * there is one attempt.
   *
   * @returns {{ quality: number, width: number, height: number }[]}
   */
  function attempts({ width, height, quality: q = 0.85, mimeType = "image/jpeg", maxBytes = 0 }) {
    const first = { quality: quality(q), width, height };
    if (!(Number(maxBytes) > 0)) return [first];
    const out = [first];
    if (mimeType !== "image/png") {
      [0.75, 0.6, 0.5, 0.4].filter((value) => value < first.quality).forEach((value) => out.push({ quality: value, width, height }));
    }
    const last = out[out.length - 1].quality;
    let w = width;
    let h = height;
    while (out.length < 12) {
      w = Math.round(w * 0.8);
      h = Math.round(h * 0.8);
      if (w < 64 || h < 64) break;
      out.push({ quality: last, width: w, height: h });
    }
    return out;
  }

  /**
   * A bound value as a picture to show: { type, base64 } of a data URL of
   * an image in base64, null for anything else - an http(s) URL above all,
   * which is never requested.
   */
  function picture(value) {
    const match = SHOWN.exec(String(value ?? "").trim());
    return match ? { type: match[1], base64: match[2] } : null;
  }

  /** The bytes of base64 text, without decoding it. */
  function bytesOf(base64) {
    const text = String(base64 ?? "");
    const pad = text.endsWith("==") ? 2 : text.endsWith("=") ? 1 : 0;
    return Math.max(0, Math.floor((text.length * 3) / 4) - pad);
  }

  /**
   * Whether a selection (x, y, width, height) lies inside the picture as it
   * is shown (a rectangle in the same coordinates), with half a pixel of
   * play for rounding.
   */
  function inside(selection, image) {
    const e = 0.5;
    return (
      selection.x >= image.x - e &&
      selection.y >= image.y - e &&
      selection.x + selection.width <= image.x + image.width + e &&
      selection.y + selection.height <= image.y + image.height + e
    );
  }

  /** The largest selection of `ratio` (NaN: the whole) centred in the picture, at `coverage` of it. */
  function centred(image, r, coverage = 0.9) {
    let width = image.width * coverage;
    let height = image.height * coverage;
    if (Number.isFinite(r) && r > 0) {
      if (width / height > r) width = height * r;
      else height = width / r;
    }
    return { x: image.x + (image.width - width) / 2, y: image.y + (image.height - height) / 2, width, height };
  }

  /**
   * Where the picture is shown, in the coordinates of the selection: the
   * box the browser gives cropper-image (turned, its bounding box) less the
   * corner of cropper-canvas - Cropper.js transforms around the centre, so
   * the matrix alone does not place it - and how much larger than its
   * pixels it is drawn, from the transform [a, b, c, d, e, f].
   */
  function shown(imageRect, canvasRect, transform) {
    const [a, b] = transform;
    return {
      x: imageRect.left - canvasRect.left,
      y: imageRect.top - canvasRect.top,
      width: imageRect.width,
      height: imageRect.height,
      scale: Math.hypot(a, b) || 1,
    };
  }

  return { TYPES, attempts, bytesOf, centred, inside, outputSize, picture, quality, ratio, shown, type };
});
