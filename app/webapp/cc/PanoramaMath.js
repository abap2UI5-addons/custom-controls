// z2ui5_cci.cc.PanoramaMath - what the Panorama control decides around
// Pannellum: where the picture comes from (a data URL from ABAP, or a path
// of the same server - never another host), the hot spots ABAP binds, and
// the view as Pannellum takes it.
//
// Pure: no DOM, no library. tools/panorama.test.mjs checks it in Node.
sap.ui.define([], () => {
  "use strict";

  const DATA = /^data:(image\/(?:jpeg|png|webp));base64,([A-Za-z0-9+/]*={0,2})$/;
  const STATES = ["success", "warning", "error", "information"];

  const text = (value) => String(value ?? "").trim();
  const num = (value, fallback) => {
    const n = Number(value);
    return Number.isFinite(n) ? n : fallback;
  };

  /**
   * Where the picture comes from: a data URL of a JPEG, PNG or WebP
   * ({ kind: "data", type, base64 }), a URL of the same origin as the page
   * ({ kind: "url", url }), nothing ({ kind: "none" }) - or a URL of
   * another host, which is refused ({ kind: "refused" }): the picture would
   * be a request to another host.
   */
  function source(value, origin) {
    const raw = text(value);
    if (!raw) return { kind: "none" };
    const data = DATA.exec(raw);
    if (data) return { kind: "data", type: data[1], base64: data[2] };
    if (/^data:/i.test(raw)) return { kind: "refused", reason: "a data URL that is not a JPEG, PNG or WebP in base64" };
    let url;
    try {
      url = new URL(raw, `${origin}/`);
    } catch (e) {
      return { kind: "refused", reason: "not a URL" };
    }
    if (!/^https?:$/.test(url.protocol) || url.origin !== origin) {
      return { kind: "refused", reason: `another host (${url.protocol === "http:" || url.protocol === "https:" ? url.host : url.protocol})` };
    }
    return { kind: "url", url: url.href };
  }

  /** An angle in degrees as Pannellum's yaw: -180 to 180. */
  function yaw(value) {
    const n = ((num(value, 0) % 360) + 540) % 360 - 180;
    return Object.is(n, -0) ? 0 : n;
  }

  /** A pitch: -90 to 90. */
  function pitch(value) {
    return Math.min(90, Math.max(-90, num(value, 0)));
  }

  /** The field of view: 30 to 120 degrees, 100 when not given. */
  function hfov(value) {
    const n = num(value, 100);
    return Math.min(120, Math.max(30, n || 100));
  }

  /**
   * The hot spots from rows [{ KEY, PITCH, YAW, TEXT, STATE }]: with a key,
   * once, the angles in range, the class of the state. The text is handed
   * to Pannellum with escapeHTML on - it is shown as text.
   */
  function hotSpots(rows) {
    const seen = new Set();
    const out = [];
    (Array.isArray(rows) ? rows : []).forEach((row) => {
      const key = text(row?.KEY);
      if (!key || seen.has(key)) return;
      seen.add(key);
      const state = text(row.STATE).toLowerCase();
      out.push({
        id: key,
        pitch: pitch(row.PITCH),
        yaw: yaw(row.YAW),
        text: text(row.TEXT) || key,
        cssClass: `z2ui5CciPanoSpot${STATES.includes(state) ? ` z2ui5CciPanoSpot-${state}` : ""}`,
      });
    });
    return out;
  }

  /** The bytes of base64 text, without decoding it. */
  function bytesOf(base64) {
    const t = String(base64 ?? "");
    const pad = t.endsWith("==") ? 2 : t.endsWith("=") ? 1 : 0;
    return Math.max(0, Math.floor((t.length * 3) / 4) - pad);
  }

  /** Two views the same to a tenth of a degree - the written-back view is not drawn again. */
  function sameView(a, b) {
    return ["pitch", "yaw", "hfov"].every((k) => Math.abs(num(a?.[k], 0) - num(b?.[k], 0)) < 0.1);
  }

  /** An angle rounded to a tenth, for ABAP. */
  const round = (value) => Math.round(num(value, 0) * 10) / 10;

  return { bytesOf, hfov, hotSpots, pitch, round, sameView, source, yaw };
});
