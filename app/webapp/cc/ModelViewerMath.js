// z2ui5_cci.cc.ModelViewerMath - what ModelViewer decides before three.js
// draws: which format a value is and its bytes, what a glTF needs that this
// repository does not ship, the rows of the parts table per name, which part
// a click on a mesh means, and where the camera stands to show the model.
//
// A value is one of
//   - a data: URL - data:model/gltf-binary;base64,... and the like
//   - base64 of the file, with the format said in `format`
//   - the text of the file: the JSON of a .gltf, an ASCII STL, an OBJ
//   - a URL of the same origin as the page (relative or absolute)
// and the format is the one `format` says, else the one the MIME type of the
// data URL or the ending of the URL names, else the one the bytes show.
//
// Pure: values in, plain objects out. tools/model-viewer.test.mjs checks it
// without a browser - or a graphics card.
sap.ui.define([], () => {
  "use strict";

  const num = (value, fallback = 0) => {
    const parsed = typeof value === "number" ? value : Number.parseFloat(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  };
  const text = (value) => String(value ?? "").trim();
  const flag = (value) => value === true || value === "X" || value === "true";

  const FORMATS = ["glb", "gltf", "stl", "obj"];

  // the names a format goes by: its own, a MIME type, the ending of a file
  const ALIASES = {
    glb: "glb",
    "model/gltf-binary": "glb",
    gltf: "gltf",
    "model/gltf+json": "gltf",
    stl: "stl",
    "model/stl": "stl",
    "model/x.stl-binary": "stl",
    "model/x.stl-ascii": "stl",
    "application/sla": "stl",
    "application/vnd.ms-pki.stl": "stl",
    obj: "obj",
    "model/obj": "obj",
  };

  /**
   * A format from what names it - `GLB`, `model/gltf-binary`, `pump.glb`,
   * `/models/pump.stl?v=2` - or "" for none of the four.
   */
  function formatOf(hint) {
    const value = text(hint).toLowerCase();
    if (!value) return "";
    if (ALIASES[value]) return ALIASES[value];
    const path = value.split(/[?#]/)[0];
    const ending = /\.([a-z0-9]+)$/.exec(path);
    return ending && FORMATS.includes(ending[1]) ? ending[1] : "";
  }

  const encoder = () => new TextEncoder();
  const decode = (bytes) => new TextDecoder().decode(bytes);

  /** Base64 (also with line breaks or URL-safe) as bytes; null if it is none. */
  function base64(value) {
    const clean = String(value ?? "")
      .replace(/\s+/g, "")
      .replace(/-/g, "+")
      .replace(/_/g, "/");
    if (!clean || !/^[A-Za-z0-9+/]+={0,2}$/.test(clean) || clean.length % 4 === 1) return null;
    try {
      const binary = atob(clean.padEnd(Math.ceil(clean.length / 4) * 4, "="));
      const bytes = new Uint8Array(binary.length);
      for (let i = 0; i < binary.length; i += 1) bytes[i] = binary.charCodeAt(i);
      return bytes;
    } catch (e) {
      return null;
    }
  }

  /**
   * A data: URL as { mime, bytes } - base64 or percent-encoded - or null.
   * Decoded here, not fetched: a fetch of a data: URL is what a
   * Content-Security-Policy with connect-src 'self' forbids.
   */
  function dataUrl(value) {
    const match = /^data:([^,]*?),(.*)$/is.exec(String(value ?? "").trim());
    if (!match) return null;
    const meta = match[1].split(";").map((part) => part.trim());
    const mime = (meta[0] || "text/plain").toLowerCase();
    if (meta.some((part) => part.toLowerCase() === "base64")) {
      const bytes = base64(match[2]);
      return bytes ? { mime, bytes } : null;
    }
    try {
      return { mime, bytes: encoder().encode(decodeURIComponent(match[2])) };
    } catch (e) {
      return null;
    }
  }

  // the first bytes of the text, without what leads it
  const head = (bytes, length = 256) => decode(bytes.subarray(0, Math.min(bytes.length, length))).replace(/^﻿/, "").trimStart();

  /** The format the bytes show; "" when they show none of the four. */
  function sniff(bytes) {
    if (!bytes || !bytes.length) return "";
    // "glTF", the magic of a GLB
    if (bytes.length >= 12 && bytes[0] === 0x67 && bytes[1] === 0x6c && bytes[2] === 0x54 && bytes[3] === 0x46) return "glb";
    // a binary STL: 80 bytes of header, the number of triangles, 50 bytes
    // each - many of them start their header with "solid" all the same
    if (bytes.length >= 84) {
      const count = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength).getUint32(80, true);
      if (84 + count * 50 === bytes.length) return "stl";
    }
    const start = head(bytes);
    if (start.startsWith("{")) return "gltf";
    if (/^solid\b/i.test(start)) return "stl";
    if (/^(#|v\s|vn\s|vt\s|o\s|g\s|f\s|mtllib\s|usemtl\s|s\s)/m.test(head(bytes, 4096))) return "obj";
    return "";
  }

  // a text in the shape of the file itself, not an encoding of it
  const looksLikeText = (value) => /^\s*(\{|solid\b|#|v\s|o\s|g\s|mtllib\s)/i.test(value);

  /**
   * What the control loads: { kind: "none" }, { kind: "url", url, format },
   * { kind: "bytes", bytes, format } or { kind: "error", message }.
   * `format` is the property; empty, the format is detected.
   */
  function source(value, format) {
    const raw = String(value ?? "");
    const trimmed = raw.trim();
    const given = formatOf(format);
    if (text(format) && !given) return { kind: "error", message: `unknown format "${text(format)}" - glb, gltf, stl or obj` };
    if (!trimmed) return { kind: "none" };

    let bytes;
    let hint = "";
    if (/^data:/i.test(trimmed)) {
      const parsed = dataUrl(trimmed);
      if (!parsed) return { kind: "error", message: "the data URL cannot be decoded" };
      bytes = parsed.bytes;
      hint = formatOf(parsed.mime);
    } else if (looksLikeText(trimmed)) {
      bytes = encoder().encode(raw);
    } else if (!/[.:?]/.test(trimmed) && /^[A-Za-z0-9+/=_\s-]+$/.test(trimmed)) {
      // base64 has no dot, colon or question mark - a URL of a file has
      bytes = base64(trimmed);
      if (!bytes) return { kind: "error", message: "the value is neither a URL nor valid base64" };
    } else {
      return { kind: "url", url: trimmed, format: given || formatOf(trimmed) };
    }
    const found = given || hint || sniff(bytes);
    if (!found) return { kind: "error", message: "the format of the model is not known - set format to glb, gltf, stl or obj" };
    return { kind: "bytes", bytes, format: found };
  }

  /** Whether a URL is of the origin of `base` (the page) - relative ones are. */
  function sameOrigin(url, base) {
    try {
      return new URL(url, base).origin === new URL(base).origin;
    } catch (e) {
      return false;
    }
  }

  /**
   * The JSON of a glTF: the first chunk of a GLB, the whole text of a .gltf.
   * { json } or { error }.
   */
  function gltfJson(bytes) {
    try {
      if (sniff(bytes) === "glb") {
        const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
        const version = view.getUint32(4, true);
        if (version < 2) return { error: `GLB version ${version} - glTF 2.0 is supported` };
        const length = view.getUint32(12, true);
        // "JSON"
        if (view.getUint32(16, true) !== 0x4e4f534a || 20 + length > bytes.length) return { error: "the GLB has no JSON chunk" };
        return { json: JSON.parse(decode(bytes.subarray(20, 20 + length))) };
      }
      return { json: JSON.parse(decode(bytes)) };
    } catch (e) {
      return { error: `the glTF cannot be read - ${e.message}` };
    }
  }

  // Draco decodes in a worker with WebAssembly, meshopt and Basis Universal
  // need a decoder this repository does not ship
  const DECODERS = {
    KHR_draco_mesh_compression: "Draco",
    EXT_meshopt_compression: "meshopt",
    KHR_meshopt_compression: "meshopt",
    KHR_texture_basisu: "Basis Universal (KTX2)",
  };

  /**
   * What stands in the way of a glTF: a version before 2.0, the compressions
   * that need a decoder (Draco even when only used - three.js then insists
   * on its loader; meshopt and Basis when required, else three.js takes the
   * fallback the file carries), and, for a model given as data, files it
   * refers to by a relative URI. A list of messages, empty when nothing does.
   */
  function gltfProblems(json, fromUrl) {
    const problems = [];
    const version = text(json?.asset?.version);
    if (!version || Number.parseFloat(version) < 2) problems.push(`glTF version ${version || "unknown"} - glTF 2.0 is supported`);
    const used = Array.isArray(json?.extensionsUsed) ? json.extensionsUsed : [];
    const required = Array.isArray(json?.extensionsRequired) ? json.extensionsRequired : [];
    Object.keys(DECODERS).forEach((name) => {
      const blocking = name === "KHR_draco_mesh_compression" ? used.includes(name) || required.includes(name) : required.includes(name);
      if (blocking) problems.push(`${DECODERS[name]} compression (${name}) needs a decoder that is not shipped - export the model without it`);
    });
    if (!fromUrl) {
      [...(Array.isArray(json?.buffers) ? json.buffers : []), ...(Array.isArray(json?.images) ? json.images : [])].forEach((entry) => {
        const uri = text(entry?.uri);
        if (uri && !/^data:/i.test(uri)) problems.push(`refers to the file "${uri}" - embed it (a GLB or data URIs) or load the model from a URL`);
      });
    }
    return problems;
  }

  /**
   * The rows of the parts table by NAME, the first row of a name winning:
   * { name, color, state, hidden, opacity, label, index }. A row without a
   * name is left out. OPACITY between 0 and 1 (exclusive) makes the part see
   * through; 0 - the initial value of ABAP - and 1 leave it solid, HIDDEN
   * takes it away.
   */
  function parts(rows) {
    const map = new Map();
    (Array.isArray(rows) ? rows : []).forEach((row, index) => {
      const name = text(row?.NAME);
      if (!name || map.has(name)) return;
      const opacity = num(row?.OPACITY, 1);
      map.set(name, {
        name,
        color: text(row?.COLOR),
        state: text(row?.STATE),
        hidden: flag(row?.HIDDEN),
        opacity: opacity > 0 && opacity < 1 ? opacity : 1,
        label: text(row?.LABEL),
        index,
      });
    });
    return map;
  }

  /** The row that styles a mesh: the nearest of it and its parents with one. */
  function styleOf(chain, map) {
    for (const name of chain || []) {
      const row = name && map.get(name);
      if (row) return row;
    }
    return null;
  }

  /**
   * The part a click on a mesh means. `chain` is the names of the mesh and
   * its parents, the mesh first, up to and without the root of the model.
   * The nearest that has a row in the parts table, else the nearest that has
   * a name at all; "" when none of them has one.
   */
  function partOf(chain, map) {
    const row = styleOf(chain, map);
    if (row) return row.name;
    return (chain || []).find((name) => Boolean(name)) || "";
  }

  /**
   * The part names the model contains, as rows for ABAP: [{ NAME, PARENT }]
   * in the order of the model, each name once; `entries` is [{ name, parent }]
   * of every node below the root.
   */
  function partNames(entries) {
    const seen = new Set();
    const out = [];
    (entries || []).forEach((entry) => {
      const name = text(entry?.name);
      if (!name || seen.has(name)) return;
      seen.add(name);
      out.push({ NAME: name, PARENT: text(entry?.parent) });
    });
    return out;
  }

  /** Names made unique the way GLTFLoader does it: a second "a" is "a_1". */
  function uniqueNames(names) {
    const used = new Map();
    return (names || []).map((value) => {
      const name = text(value);
      if (!name) return "";
      if (!used.has(name)) {
        used.set(name, 0);
        return name;
      }
      let count = used.get(name);
      let next;
      do {
        count += 1;
        next = `${name}_${count}`;
      } while (used.has(next));
      used.set(name, count);
      used.set(next, 0);
      return next;
    });
  }

  /**
   * The axis that is up in the file: the property if it says Y or Z, else Z
   * for an STL - what CAD programs write - and Y for the others, which glTF
   * prescribes and OBJ files mostly follow.
   */
  function upAxis(value, format) {
    const axis = text(value).toUpperCase();
    if (axis === "Y" || axis === "Z") return axis;
    return format === "stl" ? "Z" : "Y";
  }

  /**
   * Where the camera stands to show the whole model: its bounding box
   * { min: { x, y, z }, max: { x, y, z } } from in front, a little from the
   * right and from above, far enough for a vertical field of view of `fov`
   * degrees in a control of `aspect` (width / height). The sphere around
   * the box would fit whichever way the user turns it, and leave much of the
   * control empty - `margin` brings the camera closer than that. An empty
   * box is a unit cube.
   */
  function fit(box, fov = 40, aspect = 1.6, margin = 0.85) {
    const valid = ["x", "y", "z"].every((k) => Number.isFinite(box?.min?.[k]) && Number.isFinite(box?.max?.[k]) && box.max[k] >= box.min[k]);
    const min = valid ? box.min : { x: -0.5, y: -0.5, z: -0.5 };
    const max = valid ? box.max : { x: 0.5, y: 0.5, z: 0.5 };
    const center = { x: (min.x + max.x) / 2, y: (min.y + max.y) / 2, z: (min.z + max.z) / 2 };
    const radius = Math.max(Math.hypot(max.x - min.x, max.y - min.y, max.z - min.z) / 2, 1e-6);
    const half = ((fov / 2) * Math.PI) / 180;
    // the narrower of the two angles decides
    const halfX = Math.atan(Math.tan(half) * Math.max(aspect, 0.1));
    const distance = (radius / Math.sin(Math.min(half, halfX))) * margin;
    const polar = (65 * Math.PI) / 180;
    const azimuth = (30 * Math.PI) / 180;
    return {
      center,
      radius,
      distance,
      position: {
        x: center.x + distance * Math.sin(polar) * Math.sin(azimuth),
        y: center.y + distance * Math.cos(polar),
        z: center.z + distance * Math.sin(polar) * Math.cos(azimuth),
      },
      // close enough for a zoom into the model, far enough for a zoom out to
      // maxDistance
      near: radius / 100,
      far: distance * 5 + radius * 2,
      maxDistance: distance * 4,
      // the floor: just below the model, a square of a few times its size
      ground: min.y,
      groundSize: radius * 6,
    };
  }

  /**
   * Whether a picture can become a texture by createImageBitmap( ) of its
   * bytes - three's GLTFLoader asks the same: not before Safari 17 and
   * Firefox 98, whose image bitmaps it found wanting.
   */
  function imageBitmaps(userAgent, available) {
    if (!available) return false;
    const agent = String(userAgent ?? "");
    const safari = /^((?!chrome|android).)*safari/i.test(agent);
    const safariVersion = safari ? Number.parseInt((/Version\/(\d+)/.exec(agent) || [])[1] ?? "-1", 10) : -1;
    const firefox = /Firefox\/(\d+)\./.exec(agent);
    if (safari && safariVersion < 17) return false;
    if (firefox && Number.parseInt(firefox[1], 10) < 98) return false;
    return true;
  }

  /** The tooltip of a part: its label, else its name; the name below a label. */
  function tooltip(name, row) {
    const label = text(row?.label);
    return label && label !== name ? [label, name] : [text(name)].filter(Boolean);
  }

  return {
    FORMATS,
    base64,
    dataUrl,
    fit,
    flag,
    formatOf,
    gltfJson,
    gltfProblems,
    imageBitmaps,
    num,
    partNames,
    partOf,
    parts,
    sameOrigin,
    sniff,
    source,
    styleOf,
    tooltip,
    uniqueNames,
    upAxis,
  };
});
