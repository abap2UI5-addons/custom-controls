// Tests for the DocPreview control: app/webapp/cc/DocPreviewMath.js - what a
// file is by its MIME type and its name, a data: URL and plain base64, the
// size, the text of a file in its encoding, the links a document may keep.
//
// What this cannot cover: docx-preview, Viewer.js and the browser's PDF
// viewer - tools/overlay-check.html draws a .docx, an SVG, a gallery, a
// JSON and a PDF in a browser.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("DocPreviewMath");

test("DocPreview: the kind from the MIME type, else from the name", () => {
  assert.equal(M.kind(M.DOCX, ""), "docx");
  assert.equal(M.kind("", "Report.DOCX"), "docx");
  assert.equal(M.kind("application/octet-stream", "note.docx"), "docx", "octet-stream says nothing");
  assert.equal(M.kind("image/png", ""), "image");
  assert.equal(M.kind("IMAGE/JPEG; q=1", ""), "image");
  assert.equal(M.kind("", "photo.jpg"), "image");
  assert.equal(M.kind("", "logo.svg"), "image");
  assert.equal(M.kind("image/tiff", "scan.tif"), "other", "a picture the browser cannot draw");
  assert.equal(M.kind("application/pdf", "x.bin"), "pdf");
  assert.equal(M.kind("", "invoice.pdf"), "pdf");
  assert.equal(M.kind("text/csv", ""), "text");
  assert.equal(M.kind("", "data.json"), "text");
  assert.equal(M.kind("application/xml", ""), "text");
  assert.equal(M.kind("application/vnd.api+json", ""), "text");
  assert.equal(M.kind("text/html", ""), "text", "HTML is shown as its source");
  assert.equal(M.kind("application/msword", "old.doc"), "other");
  assert.equal(M.kind("", "dump.bin"), "other");
  assert.equal(M.kind("", ""), "other");
});

test("DocPreview: the MIME type - the app's, the data URL's, the name's", () => {
  assert.equal(M.mimeOf("text/plain", "a.json", "image/png"), "text/plain");
  assert.equal(M.mimeOf("", "a.json", "image/png"), "image/png");
  assert.equal(M.mimeOf("", "a.json", ""), "application/json");
  assert.equal(M.mimeOf("application/octet-stream", "a.json", ""), "application/json");
  assert.equal(M.mimeOf("", "", ""), "application/octet-stream");
  assert.equal(M.extension("archive.tar.GZ"), "gz");
  assert.equal(M.extension("README"), "");
});

test("DocPreview: a data: URL, base64 with line breaks, URL-safe base64", () => {
  assert.deepEqual(M.parse("data:image/png;base64,iVBORw0KGgo="), { mime: "image/png", base64: "iVBORw0KGgo=" });
  assert.deepEqual(M.parse("data:text/plain;charset=utf-8;base64,aGk="), { mime: "text/plain", base64: "aGk=" });
  assert.deepEqual(M.parse("aGVs\nbG8="), { mime: "", base64: "aGVsbG8=" });
  assert.deepEqual(M.parse("aGVsbG8"), { mime: "", base64: "aGVsbG8=" }, "padding is added");
  assert.deepEqual(M.parse("-_8"), { mime: "", base64: "+/8=" }, "the URL-safe alphabet");
  assert.deepEqual(M.parse("data:text/csv,a%3Bb%0A1%3B2"), { mime: "text/csv", base64: Buffer.from("a;b\n1;2").toString("base64") });
  assert.deepEqual(M.parse("data:text/plain,100% sure"), { mime: "text/plain", base64: Buffer.from("100% sure").toString("base64") }, "a % that starts no escape");
  assert.deepEqual(M.parse("data:image/svg+xml;utf8,<svg xmlns='a'/>").mime, "image/svg+xml");
  assert.equal(M.parse(""), null);
  assert.equal(M.parse("not base64!"), null);
  assert.equal(M.parse("data:image/png;base64,***"), null);
  assert.equal(M.parse("abcde"), null, "a length base64 never has");
});

test("DocPreview: sizes and bytes", () => {
  assert.equal(M.size(""), 0);
  assert.equal(M.size("aGk="), 2);
  assert.equal(M.size("aGVsbG8="), 5);
  assert.equal(M.size(Buffer.alloc(3000).toString("base64")), 3000);
  assert.equal(M.humanSize(512), "512 B");
  assert.equal(M.humanSize(1536), "1.5 KB");
  assert.equal(M.humanSize(20 * 1024), "20 KB");
  assert.equal(M.humanSize(3.5 * 1024 * 1024), "3.5 MB");
  assert.deepEqual([...M.bytes("AQID")], [1, 2, 3]);
  assert.equal(M.fromText("\u00e4"), "w6Q=");
  assert.equal(M.dataUrl("image/png", "AAAA"), "data:image/png;base64,AAAA");
});

test("DocPreview: a text in UTF-8, with a byte order mark, UTF-16 or windows-1252", () => {
  assert.equal(M.decodeText(new Uint8Array([0xc3, 0xa4, 0x41])), "\u00e4A");
  assert.equal(M.decodeText(new Uint8Array([0xef, 0xbb, 0xbf, 0x41])), "A");
  assert.equal(M.decodeText(new Uint8Array([0xff, 0xfe, 0x41, 0x00])), "A");
  assert.equal(M.decodeText(new Uint8Array([0xfe, 0xff, 0x00, 0x41])), "A");
  assert.equal(M.decodeText(new Uint8Array([0x4d, 0xfc, 0x6c, 0x6c, 0x80])), "M\u00fcll\u20ac", "Excel's CSV on a German Windows");
  assert.equal(M.pretty('{"a":[1,2]}', "application/json"), '{\n  "a": [\n    1,\n    2\n  ]\n}');
  assert.equal(M.pretty("{broken", "application/json"), "{broken");
  assert.equal(M.pretty('{"a":1}', "text/plain"), '{"a":1}');
});

test("DocPreview: the links a document keeps", () => {
  assert.equal(M.safeHref("https://example.com/a"), "https://example.com/a");
  assert.equal(M.safeHref("HTTP://example.com"), "HTTP://example.com");
  assert.equal(M.safeHref("mailto:a@b.c"), "mailto:a@b.c");
  assert.equal(M.safeHref("#_Toc1"), "#_Toc1");
  assert.equal(M.safeHref("javascript:alert(1)"), "");
  assert.equal(M.safeHref(" java\tscript:alert(1)"), "");
  assert.equal(M.safeHref("data:text/html,<b>"), "");
  assert.equal(M.safeHref("file:///c:/x"), "");
  assert.equal(M.safeHref(""), "");
});

test("DocPreview: the name of a download", () => {
  assert.equal(M.downloadName("a/b:c.txt", "text/plain"), "a_b_c.txt");
  assert.equal(M.downloadName("", "application/pdf"), "file.pdf");
  assert.equal(M.downloadName("", "application/x-whatever"), "file");
});

test("DocPreview: a gallery takes the pictures of its rows", () => {
  const png = "iVBORw0KGgo=";
  const { images, skipped } = M.gallery([
    { NAME: "front.png", VALUE: png },
    { NAME: "side", MIME: "image/jpeg", VALUE: `data:image/jpeg;base64,${png}` },
    { NAME: "notes.txt", VALUE: "aGk=" },
    { NAME: "empty.png", VALUE: "" },
    { VALUE: `data:image/gif;base64,${png}` },
  ]);
  assert.deepEqual(
    images.map((image) => [image.name, image.mime]),
    [
      ["front.png", "image/png"],
      ["side", "image/jpeg"],
      ["#5", "image/gif"],
    ],
  );
  assert.deepEqual(skipped, ["notes.txt", "empty.png"]);
  assert.deepEqual(M.gallery(null), { images: [], skipped: [] });
});
