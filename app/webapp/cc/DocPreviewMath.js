// z2ui5_cci.cc.DocPreviewMath - what a file is, from its MIME type and its
// name, and its content out of a data: URL or plain base64.
//
// Pure: texts in, plain objects out. tools/doc-preview.test.mjs checks it
// without a browser - the kinds, the data URLs, the sizes, the links of a
// document that are let through.
sap.ui.define([], () => {
  "use strict";

  const text = (value) => String(value ?? "").trim();

  const DOCX = "application/vnd.openxmlformats-officedocument.wordprocessingml.document";

  // the extensions DocPreview knows, with the MIME type a file of that name
  // is shown as when the app sends none
  const EXTENSIONS = {
    docx: DOCX,
    png: "image/png",
    jpg: "image/jpeg",
    jpeg: "image/jpeg",
    jfif: "image/jpeg",
    gif: "image/gif",
    webp: "image/webp",
    svg: "image/svg+xml",
    bmp: "image/bmp",
    pdf: "application/pdf",
    txt: "text/plain",
    log: "text/plain",
    md: "text/markdown",
    csv: "text/csv",
    tsv: "text/tab-separated-values",
    xml: "application/xml",
    json: "application/json",
    html: "text/html",
    htm: "text/html",
  };

  // the pictures a browser draws in an <img>
  const IMAGES = ["image/png", "image/jpeg", "image/gif", "image/webp", "image/svg+xml", "image/bmp"];

  // texts that are not text/*
  const TEXTS = ["application/json", "application/xml", "application/csv", "application/x-yaml", "application/yaml"];

  /** The extension of a file name, lower case, without the dot. */
  function extension(fileName) {
    const match = /\.([A-Za-z0-9]+)$/.exec(text(fileName));
    return match ? match[1].toLowerCase() : "";
  }

  /** A MIME type without its parameters, lower case. */
  function baseMime(mime) {
    return text(mime).split(";")[0].trim().toLowerCase();
  }

  /**
   * The MIME type of a file: the app's, else the one of the data URL, else
   * the one its name says; application/octet-stream says nothing and is
   * passed over.
   */
  function mimeOf(mime, fileName, dataMime) {
    const own = baseMime(mime);
    if (own && own !== "application/octet-stream") return own;
    const data = baseMime(dataMime);
    if (data && data !== "application/octet-stream") return data;
    return EXTENSIONS[extension(fileName)] || own || data || "application/octet-stream";
  }

  /**
   * What DocPreview does with a file: docx, image, pdf, text or other.
   * HTML is text: it is shown as its source, never rendered.
   */
  function kind(mime, fileName) {
    const type = mimeOf(mime, fileName);
    if (type === DOCX) return "docx";
    if (IMAGES.includes(type)) return "image";
    if (type === "application/pdf") return "pdf";
    if (type.startsWith("text/") || TEXTS.includes(type) || /\+(json|xml)$/.test(type)) return "text";
    return "other";
  }

  /**
   * The content of a value: a data: URL - base64 or percent-encoded - or
   * plain base64, line breaks and blanks allowed. { mime, base64 } with the
   * content as base64 either way; null for a value that is neither.
   */
  function parse(value) {
    const raw = text(value);
    if (!raw) return null;
    const data = /^data:([^,]*),(.*)$/is.exec(raw);
    if (data) {
      const meta = data[1].split(";").map((part) => part.trim());
      const isBase64 = meta.slice(1).some((part) => part.toLowerCase() === "base64");
      const mime = baseMime(meta[0]);
      if (isBase64) {
        const b64 = data[2].replace(/\s+/g, "");
        return isBase64Text(b64) ? { mime, base64: normalize(b64) } : null;
      }
      // percent-encoded, or written as it is (a % that starts no escape)
      let decoded;
      try {
        decoded = decodeURIComponent(data[2]);
      } catch (e) {
        decoded = data[2];
      }
      return { mime, base64: fromText(decoded) };
    }
    const b64 = raw.replace(/\s+/g, "");
    return isBase64Text(b64) ? { mime: "", base64: normalize(b64) } : null;
  }

  /** Whether a text is base64 - also the URL-safe alphabet, padding optional. */
  function isBase64Text(value) {
    return /^[A-Za-z0-9+/_-]*={0,2}$/.test(value) && value.replace(/=+$/, "").length % 4 !== 1;
  }

  /** base64 in the standard alphabet, padded. */
  function normalize(value) {
    const plain = value.replace(/-/g, "+").replace(/_/g, "/").replace(/=+$/, "");
    return plain + "=".repeat((4 - (plain.length % 4)) % 4);
  }

  /** The number of bytes base64 stands for. */
  function size(base64) {
    const b64 = text(base64).replace(/\s+/g, "");
    if (!b64) return 0;
    const padding = b64.endsWith("==") ? 2 : b64.endsWith("=") ? 1 : 0;
    return Math.max(Math.floor((b64.length * 3) / 4) - padding, 0);
  }

  /** A size for the eye: 512 B, 12.3 KB, 4.5 MB. */
  function humanSize(bytes) {
    const n = Number(bytes) || 0;
    if (n < 1024) return `${n} B`;
    if (n < 1024 * 1024) return `${(n / 1024).toFixed(n < 10 * 1024 ? 1 : 0)} KB`;
    return `${(n / 1024 / 1024).toFixed(1)} MB`;
  }

  /** base64 as bytes. */
  function bytes(base64) {
    const binary = atob(base64);
    const out = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i += 1) out[i] = binary.charCodeAt(i);
    return out;
  }

  /** A text as base64 of its UTF-8. */
  function fromText(value) {
    const utf8 = new TextEncoder().encode(value);
    let binary = "";
    utf8.forEach((byte) => {
      binary += String.fromCharCode(byte);
    });
    return btoa(binary);
  }

  /**
   * The bytes of a text file as text: UTF-8 (a byte order mark dropped),
   * UTF-16 with its byte order mark, and windows-1252 for bytes that are no
   * UTF-8 - what Excel writes for a CSV on a German Windows.
   */
  function decodeText(data) {
    const view = data instanceof Uint8Array ? data : new Uint8Array(data);
    if (view[0] === 0xff && view[1] === 0xfe) return new TextDecoder("utf-16le").decode(view.subarray(2));
    if (view[0] === 0xfe && view[1] === 0xff) return new TextDecoder("utf-16be").decode(view.subarray(2));
    const start = view[0] === 0xef && view[1] === 0xbb && view[2] === 0xbf ? 3 : 0;
    try {
      return new TextDecoder("utf-8", { fatal: true }).decode(view.subarray(start));
    } catch (e) {
      return new TextDecoder("windows-1252").decode(view);
    }
  }

  /** JSON indented for the eye; any other text as it is. */
  function pretty(value, mime) {
    const type = baseMime(mime);
    if (type !== "application/json" && !type.endsWith("+json")) return value;
    try {
      return JSON.stringify(JSON.parse(value), null, 2);
    } catch (e) {
      return value;
    }
  }

  /**
   * A link of a document as it may stay: http, https, mailto and an anchor
   * in the document; "" for anything else - javascript:, data:, file:.
   */
  function safeHref(href) {
    const raw = text(href);
    if (!raw) return "";
    if (raw.startsWith("#")) return raw;
    // what a browser ignores before the scheme
    const plain = raw.replace(/[\u0000-\u0020\u007f-\u009f]/g, "").toLowerCase();
    return /^(https?:|mailto:)/.test(plain) ? raw : "";
  }

  /** The name a download is saved under. */
  function downloadName(fileName, mime) {
    const own = text(fileName).replace(/[\\/:*?"<>|\u0000-\u001f]/g, "_");
    if (own) return own;
    const ext = Object.keys(EXTENSIONS).find((key) => EXTENSIONS[key] === baseMime(mime));
    return ext ? `file.${ext}` : "file";
  }

  /**
   * The rows of a gallery ([{ NAME, MIME, VALUE }]) as the pictures it
   * shows: { name, mime, base64 }. A row that is no picture or has no
   * content is left out and named in `skipped`.
   */
  function gallery(rows) {
    const images = [];
    const skipped = [];
    (Array.isArray(rows) ? rows : []).forEach((row, i) => {
      const name = text(row?.NAME) || `#${i + 1}`;
      const content = parse(row?.VALUE);
      const mime = content ? mimeOf(row?.MIME, row?.NAME, content.mime) : "";
      if (!content || !content.base64 || kind(mime) !== "image") {
        skipped.push(name);
        return;
      }
      images.push({ name, mime, base64: content.base64 });
    });
    return { images, skipped };
  }

  /** A data: URL of base64 content. */
  const dataUrl = (mime, base64) => `data:${mime};base64,${base64}`;

  return {
    baseMime,
    bytes,
    dataUrl,
    decodeText,
    downloadName,
    extension,
    fromText,
    gallery,
    humanSize,
    isBase64Text,
    kind,
    mimeOf,
    parse,
    pretty,
    safeHref,
    size,
    DOCX,
  };
});
