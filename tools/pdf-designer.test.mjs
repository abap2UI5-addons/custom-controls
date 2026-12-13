// Tests for the pure part of z2ui5_cci.cc.PdfDesigner: the two directions
// between the rows of the bound table and the template of pdfme - what goes
// to the canvas, and what comes back when the user changed the drawing, and
// when they did not.
//
// The control is a UI5 AMD module, loaded through the same shim as in
// gauge.test.mjs: Control.extend hands the definition object back, which
// carries the functions.
//
// What this cannot cover: the canvas itself - that needs a browser, the
// library and a UI5 runtime.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import { test } from "node:test";
import { loadUtil } from "./util-module.mjs";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

function load() {
  const source = readFileSync(join(ROOT, "app", "webapp", "cc", "PdfDesigner.js"), "utf8");
  const stub = { extend: (name, definition) => ({ ...definition }) };
  let made;
  const sap = {
    ui: {
      define(names, factory) {
        made = factory(...names.map((name) => (name === "z2ui5_cci/cc/Util" ? loadUtil() : stub)));
      },
    },
  };
  // eslint-disable-next-line no-new-func
  new Function("sap", source)(sap);
  return made;
}

const { toTemplate, toRows, readRows, columnShares, pageOf, rowOf, nameOf } = load();

const PAGE = { FORMAT: "A4", ORIENTATION: "P", MARGIN_LEFT: 20, MARGIN_TOP: 25, MARGIN_RIGHT: 15, MARGIN_BOTTOM: 30 };
const VALUES = [{ PATH: "VBELN", VALUE: "80004711" }];
const ROWS = [
  { ID: "1", TYPE: "RECT", NAME: "Window", X: 20, Y: 45, W: 85, H: 40, COLOR: "BBBBBB" },
  { TYPE: "TEXT", NAME: "Sender", EVERY_PAGE: "X", X: 120, Y: 12, W: 70, H: 7, TEXT: "ACME", FONT: "Helvetica-Bold" },
  { TYPE: "TEXT", NAME: "Headline", X: 20, Y: 95, W: 170, H: 9, TEXT: "Delivery note {VBELN} {UNKNOWN}", SIZE: 16 },
  { TYPE: "TABLE", NAME: "Items", X: 20, Y: 110, W: 170, H: 30, SOURCE: "T_ITEMS", COLUMNS: "POSNR|Item|20|R\nARKTX|Description|0|L" },
  { TYPE: "CHART", NAME: "Chart", X: 20, Y: 10, W: 30, H: 10 },
  { TYPE: "TEXT", X: 20, Y: 150, W: 170, H: 6, TEXT: "Thank you." },
  { TYPE: "LINE", NAME: "Rule", X: 20, Y: 160, W: 170 },
  { TYPE: "LINE", NAME: "Upright", X: 20, Y: 160, H: 30 },
  { TYPE: "SPACE", H: 10 },
];

const template = () => toTemplate(PAGE, ROWS, VALUES);
const back = (changed) => toRows(changed, PAGE, ROWS, VALUES);
const clone = (value) => JSON.parse(JSON.stringify(value));

test("PdfDesigner: the page: format, orientation and margins as pdfme's padding", () => {
  assert.deepEqual(pageOf(PAGE), { width: 210, height: 297, padding: [25, 15, 30, 20] });
  assert.deepEqual(pageOf({ FORMAT: "A5", ORIENTATION: "L" }), { width: 210, height: 148, padding: [0, 0, 0, 0] });
  // lower-case keys and an unknown format
  assert.equal(pageOf({ format: "letter" }).width, 215.9);
  assert.equal(pageOf({ FORMAT: "B5" }).width, 210);
  // a size of its own, width x height in mm - a label - and turned like any other
  assert.deepEqual(pageOf({ FORMAT: "80x62" }), { width: 80, height: 62, padding: [0, 0, 0, 0] });
  assert.deepEqual(pageOf({ FORMAT: "105.5X148", ORIENTATION: "L" }), { width: 148, height: 105.5, padding: [0, 0, 0, 0] });
  // what is no size is A4, as every other format without a name
  for (const format of ["80x", "x62", "0x62", "80x62x10", "80 x 62", "-80x62"]) {
    assert.equal(pageOf({ FORMAT: format }).width, 210, format);
  }
});

test("PdfDesigner: what the canvas draws, and as what", () => {
  const made = template();
  assert.deepEqual(
    made.schemas[0].map((s) => [s.name, s.type, s.zkey]),
    [
      ["Window", "rectangle", "0"],
      ["Headline", "multiVariableText", "2"],
      ["Items", "table", "3"],
      ["TEXT 6", "text", "5"],
      ["Rule", "line", "6"],
    ],
  );
  // on every page: shown, not edited
  assert.deepEqual(made.basePdf.staticSchema.map((s) => [s.name, s.readOnly]), [["Sender", true]]);
  assert.deepEqual(made.basePdf.padding, [25, 15, 30, 20]);
});

test("PdfDesigner: a placeholder shows its sample value, an unknown one itself", () => {
  const headline = template().schemas[0][1];
  assert.equal(headline.text, "Delivery note {VBELN} {UNKNOWN}");
  assert.deepEqual(headline.variables, ["VBELN", "UNKNOWN"]);
  assert.deepEqual(JSON.parse(headline.content), { VBELN: "80004711", UNKNOWN: "{UNKNOWN}" });
  assert.equal(headline.fontSize, 16);
});

test("PdfDesigner: a table: titles, shares of the width, alignment, sample rows", () => {
  const table = template().schemas[0][2];
  assert.deepEqual(table.head, ["Item", "Description"]);
  // 20 of 170 mm, the rest for the column without a width
  assert.deepEqual(table.headWidthPercentages.map((p) => Math.round(p * 100) / 100), [11.76, 88.24]);
  assert.deepEqual(table.columnStyles.alignment, { 0: "right" });
  assert.deepEqual(JSON.parse(table.content)[0], ["{POSNR}", "{ARKTX}"]);
  assert.deepEqual(columnShares([{ width: 0 }, { width: 0 }], 100), [50, 50]);
});

test("PdfDesigner: nothing changed on the canvas: the rows come back as they are", () => {
  assert.deepEqual(back(template()), readRows(ROWS));
});

test("PdfDesigner: moved and resized: the position, and nothing else of the row", () => {
  const changed = clone(template());
  changed.schemas[0][1].position = { x: 30.004, y: 99.5 };
  changed.schemas[0][1].width = 150;
  const rows = back(changed);
  const expected = readRows(ROWS);
  expected[2] = { ...expected[2], X: 30, Y: 99.5, W: 150 };
  assert.deepEqual(rows, expected);
});

test("PdfDesigner: the text, its size, colour and alignment", () => {
  const changed = clone(template());
  Object.assign(changed.schemas[0][1], { text: "Order {VBELN}", fontSize: 12, fontColor: "#ff0000", alignment: "center" });
  Object.assign(changed.schemas[0][3], { content: "Thanks." });
  const rows = back(changed);
  assert.equal(rows[2].TEXT, "Order {VBELN}");
  assert.equal(rows[2].SIZE, 12);
  assert.equal(rows[2].COLOR, "FF0000");
  assert.equal(rows[2].ALIGN, "C");
  assert.equal(rows[5].TEXT, "Thanks.");
  // the row without a name still has none, whatever the canvas calls it
  assert.equal(rows[5].NAME, "");
});

test("PdfDesigner: renamed on the canvas", () => {
  const changed = clone(template());
  changed.schemas[0][3].name = "Closing";
  assert.equal(back(changed)[5].NAME, "Closing");
});

test("PdfDesigner: a table: a new title and a new width keep the components", () => {
  const changed = clone(template());
  changed.schemas[0][2].head = ["Pos", "Description"];
  let rows = back(changed);
  // the widths were not touched: the second column still shares the rest
  assert.equal(rows[3].COLUMNS, "POSNR|Pos|20|R\nARKTX|Description|0|L");

  changed.schemas[0][2].headWidthPercentages = [25, 75];
  rows = back(changed);
  assert.equal(rows[3].COLUMNS, "POSNR|Pos|42.5|R\nARKTX|Description|127.5|L");
  assert.equal(rows[3].SOURCE, "T_ITEMS");
});

test("PdfDesigner: the height the canvas gives a table is the height of the row", () => {
  const changed = clone(template());
  changed.schemas[0][2].height = 35.74;
  assert.equal(back(changed)[3].H, 35.74);
});

test("PdfDesigner: removed on the canvas: the row is gone, the others keep their place", () => {
  const changed = clone(template());
  changed.schemas[0].splice(0, 1);
  const rows = back(changed);
  assert.deepEqual(rows.map((r) => r.NAME), ["Sender", "Headline", "Items", "Chart", "", "Rule", "Upright", ""]);
});

test("PdfDesigner: drawn on the canvas: new rows at the end", () => {
  const changed = clone(template());
  changed.schemas[0].push(
    { name: "field1", type: "multiVariableText", position: { x: 10, y: 200 }, width: 45, height: 10, text: "Hello {NAME}", fontSize: 13, alignment: "right", fontColor: "#000000" },
    { name: "field2", type: "rectangle", position: { x: 10, y: 220 }, width: 40, height: 20, borderWidth: 1, borderColor: "#000000", color: "#eeeeee" },
    { name: "field3", type: "line", position: { x: 10, y: 250 }, width: 50, height: 0.2, color: "#000000" },
    { name: "field4", type: "table", position: { x: 20, y: 255 }, width: 100, height: 20, head: ["A", "B"], headWidthPercentages: [50, 50] },
    { name: "field5", type: "checkbox", position: { x: 0, y: 0 }, width: 10, height: 10 },
  );
  const rows = back(changed);
  assert.equal(rows.length, ROWS.length + 4);
  assert.deepEqual(rows[9], {
    ID: "", TYPE: "TEXT", NAME: "field1", EVERY_PAGE: false, X: 10, Y: 200, W: 45, H: 10, TEXT: "Hello {NAME}",
    FONT: "", SIZE: 13, COLOR: "000000", ALIGN: "R", FILL: "", SOURCE: "", COLUMNS: "", IMAGE: "",
    SYMBOLOGY: "", ANGLE: 0, OPACITY: 0, RADIUS: 0, BLOCK: "",
  });
  assert.equal(rows[10].TYPE, "RECT");
  assert.equal(rows[10].FILL, "EEEEEE");
  assert.equal(rows[10].SIZE, 2.83);
  assert.equal(rows[11].TYPE, "LINE");
  assert.equal(rows[11].H, 0);
  assert.equal(rows[11].SIZE, 0.57);
  assert.equal(rows[12].COLUMNS, "|A|50|L\n|B|50|L");
});

test("PdfDesigner: an image: its bytes, or a grey box for one that comes from the data", () => {
  const PNG = "data:image/png;base64,iVBORw0KGgo=";
  const rows = [
    { ID: "1", TYPE: "IMAGE", NAME: "Logo", X: 20, Y: 10, W: 30, H: 12, IMAGE: PNG },
    { ID: "2", TYPE: "IMAGE", NAME: "Photo", X: 60, Y: 10, W: 0, H: 0, SOURCE: "PHOTO" },
  ];
  const made = toTemplate(PAGE, rows, []);
  const [logo, photo] = made.schemas[0];
  assert.deepEqual([logo.type, logo.content, logo.width, logo.height], ["image", PNG, 30, 12]);
  // without a size: 40 mm square, to be dragged into shape
  assert.deepEqual([photo.type, photo.width, photo.height], ["image", 40, 40]);
  assert.match(photo.content, /^data:image\/png;base64,/);
  // nothing changed: the rows as they were - the grey box is no picture
  assert.deepEqual(toRows(made, PAGE, rows, []), readRows(rows));
  // moved, and a picture put on the box from the canvas
  const changed = clone(made);
  changed.schemas[0][0].position = { x: 25, y: 11 };
  changed.schemas[0][1].content = "data:image/jpeg;base64,/9j/4AAQ";
  const back2 = toRows(changed, PAGE, rows, []);
  assert.deepEqual([back2[0].X, back2[0].Y, back2[0].IMAGE], [25, 11, PNG]);
  assert.equal(back2[1].IMAGE, "data:image/jpeg;base64,/9j/4AAQ");
  assert.equal(back2[1].SOURCE, "PHOTO");
  // an SVG file is a picture as well; what is no picture is the grey box
  const SVG = "data:image/svg+xml;base64,PHN2Zy8+";
  const vector = toTemplate(PAGE, [{ ID: "1", TYPE: "IMAGE", NAME: "Logo", X: 20, Y: 10, W: 30, H: 12, IMAGE: SVG }], []);
  assert.equal(vector.schemas[0][0].content, SVG);
  assert.equal(toRows(vector, PAGE, [{ ID: "1", TYPE: "IMAGE", NAME: "Logo", X: 20, Y: 10, W: 30, H: 12, IMAGE: SVG }], [])[0].IMAGE, SVG);
  const other = toTemplate(PAGE, [{ ID: "1", TYPE: "IMAGE", NAME: "Logo", X: 20, Y: 10, W: 30, H: 12, IMAGE: "data:text/html;base64,PGI+" }], []);
  assert.match(other.schemas[0][0].content, /^data:image\/png;base64,/);
});

test("PdfDesigner: a barcode: Code 128 of the text with its values, GS1 as its digits", () => {
  const rows = [
    { ID: "1", TYPE: "BARCODE", NAME: "List", X: 130, Y: 12, W: 60, H: 16, TEXT: "{VBELN}", SIZE: 8, COLOR: "003366" },
    { ID: "2", TYPE: "BARCODE", NAME: "SSCC", X: 10, Y: 150, W: 0, H: 0, TEXT: "(00){SSCC}" },
  ];
  const values = [{ PATH: "VBELN", VALUE: "80004711" }, { PATH: "SSCC", VALUE: "340123450000000018" }];
  const made = toTemplate(PAGE, rows, values);
  const [list, sscc] = made.schemas[0];
  assert.deepEqual([list.type, list.content, list.barColor, list.includetext], ["code128", "80004711", "#003366", true]);
  assert.deepEqual([sscc.content, sscc.width, sscc.height, sscc.includetext], ["00340123450000000018", 50, 15, false]);
  // the placeholders stay: the canvas shows the values, the row keeps its text
  assert.deepEqual(toRows(made, PAGE, rows, values), readRows(rows));
  const changed = clone(made);
  changed.schemas[0][0].height = 20;
  const back2 = toRows(changed, PAGE, rows, values);
  assert.deepEqual([back2[0].H, back2[0].TEXT], [20, "{VBELN}"]);
});

test("PdfDesigner: a copy on the canvas carries the key of its original: it is a new row", () => {
  const changed = clone(template());
  changed.schemas[0].push({ ...changed.schemas[0][0], name: "Window copy", position: { x: 100, y: 200 } });
  const rows = back(changed);
  assert.equal(rows.length, ROWS.length + 1);
  assert.equal(rows[0].X, 20);
  assert.equal(rows[9].NAME, "Window copy");
  assert.equal(rows[9].X, 100);
  // ABAP finds an element by the id of its row: the copy has none
  assert.equal(rows[0].ID, "1");
  assert.equal(rows[9].ID, "");
});

test("PdfDesigner: the row of a clicked element: its position, and none for what is no row yet", () => {
  const drawn = template();
  // the canvas names an element by the name of its schema
  const nameOf = (index) => drawn.schemas[0].find((schema) => schema.zkey === String(index)).name;
  assert.equal(rowOf(drawn, ROWS, nameOf(0)), 0);
  assert.equal(rowOf(drawn, ROWS, nameOf(2)), 2);
  assert.equal(rowOf(drawn, ROWS, nameOf(3)), 3);
  assert.equal(rowOf(drawn, ROWS, nameOf(6)), 6);
  // a name the canvas does not have, and no canvas at all
  assert.equal(rowOf(drawn, ROWS, "Nothing of that name"), -1);
  assert.equal(rowOf(undefined, ROWS, nameOf(0)), -1);

  // drawn on the canvas, or a copy that carries the key of its original:
  // rows only after the change that makes them some
  const changed = clone(drawn);
  changed.schemas[0].push({ ...changed.schemas[0][0], name: "Window copy" });
  changed.schemas[0].push({ name: "Fresh", type: "text", position: { x: 1, y: 1 }, width: 10, height: 5 });
  assert.equal(rowOf(changed, ROWS, "Window copy"), -1);
  assert.equal(rowOf(changed, ROWS, "Fresh"), -1);
  assert.equal(rowOf(changed, ROWS, nameOf(0)), 0);
});

test("PdfDesigner: the element of a row: its name on the canvas, and none for what was not drawn", () => {
  const drawn = template();
  // there and back: the name of a row is the name its click is found by
  [0, 2, 3, 6].forEach((index) => {
    const name = nameOf(drawn, index);
    assert.notEqual(name, "");
    assert.equal(rowOf(drawn, ROWS, name), index);
  });
  // a row the canvas cannot draw, a position that is none, no canvas
  assert.equal(nameOf(drawn, 4), "");
  assert.equal(nameOf(drawn, 99), "");
  assert.equal(nameOf(drawn, -1), "");
  assert.equal(nameOf(undefined, 0), "");
});

test("PdfDesigner: the rows as the model has them: lower case, initial fields left out", () => {
  const rows = readRows([{ type: "TEXT", x: "12.345", every_page: "" }]);
  assert.equal(rows[0].TYPE, "TEXT");
  assert.equal(rows[0].X, 12.35);
  assert.equal(rows[0].EVERY_PAGE, false);
  assert.equal(rows[0].TEXT, "");
});

test("PdfDesigner: the symbology of a barcode: EAN-13, QR, Data Matrix", () => {
  const rows = [
    { ID: "1", TYPE: "BARCODE", NAME: "EAN", X: 10, Y: 10, TEXT: "{EAN}", SYMBOLOGY: "EAN13", SIZE: 8 },
    { ID: "2", TYPE: "BARCODE", NAME: "QR", X: 10, Y: 40, TEXT: "https://abap2ui5.github.io", SYMBOLOGY: "QR", SIZE: 8 },
    { ID: "3", TYPE: "BARCODE", NAME: "GS1", X: 10, Y: 70, TEXT: "(01)04012345123456", SYMBOLOGY: "DATAMATRIX" },
    { ID: "4", TYPE: "BARCODE", NAME: "DM", X: 10, Y: 100, TEXT: "A-12-03", SYMBOLOGY: "DATAMATRIX" },
  ];
  const values = [{ PATH: "EAN", VALUE: "4006381333931" }];
  const [ean, qr, gs1, dm] = toTemplate(PAGE, rows, values).schemas[0];
  assert.deepEqual([ean.type, ean.content, ean.includetext], ["ean13", "4006381333931", true]);
  // a square symbol is square, and has no text below it
  assert.deepEqual([qr.type, qr.width, qr.height, qr.includetext], ["qrcode", 25, 25, false]);
  assert.deepEqual([gs1.type, gs1.content], ["gs1datamatrix", "(01)04012345123456"]);
  // pdfme has no Data Matrix of any other data: a picture of it - without
  // the library (here) the grey box
  assert.equal(dm.type, "image");
  // nothing changed: the rows come back as they are, symbology and all
  assert.deepEqual(toRows(toTemplate(PAGE, rows, values), PAGE, rows, values), readRows(rows));
  // a QR code drawn on the canvas is a barcode row with its symbology
  const changed = clone(toTemplate(PAGE, rows, values));
  changed.schemas[0].push({ ...qr, zkey: undefined, name: "QR 2", position: { x: 100, y: 100 } });
  const added = toRows(changed, PAGE, rows, values).pop();
  assert.deepEqual([added.TYPE, added.SYMBOLOGY], ["BARCODE", "QR"]);
});

test("PdfDesigner: a block: a tinted box, its elements inside it, their y from its top", () => {
  const rows = [
    { ID: "1", TYPE: "REPEAT", NAME: "Item", X: 20, Y: 100, W: 170, H: 12, SOURCE: "T_ITEMS" },
    { ID: "2", TYPE: "TEXT", NAME: "Pos", X: 20, Y: 2, W: 20, H: 6, TEXT: "{POSNR}", BLOCK: "item" },
  ];
  const made = toTemplate(PAGE, rows, []);
  const [block, pos] = made.schemas[0];
  assert.deepEqual([block.type, block.color, block.height], ["rectangle", "#eef4fb", 12]);
  assert.equal(pos.position.y, 102);
  assert.deepEqual(toRows(made, PAGE, rows, []), readRows(rows));
  // moved on the canvas: the row's y is again from the top of the block
  const changed = clone(made);
  changed.schemas[0][1].position = { x: 25, y: 105 };
  const back2 = toRows(changed, PAGE, rows, []);
  assert.deepEqual([back2[1].X, back2[1].Y, back2[1].BLOCK], [25, 5, "item"]);
  assert.equal(back2[0].TYPE, "REPEAT");
});

test("PdfDesigner: turned, see-through, rounded", () => {
  const rows = [
    { ID: "1", TYPE: "TEXT", NAME: "Draft", X: 40, Y: 200, W: 120, H: 20, TEXT: "DRAFT", ANGLE: 45, OPACITY: 0.2 },
    { ID: "2", TYPE: "RECT", NAME: "Card", X: 20, Y: 20, W: 80, H: 40, RADIUS: 4 },
  ];
  const made = toTemplate(PAGE, rows, []);
  const [draft, card] = made.schemas[0];
  // counter-clockwise in the form, clockwise in pdfme
  assert.deepEqual([draft.rotate, draft.opacity], [315, 0.2]);
  assert.equal(card.radius, 4);
  assert.equal(card.rotate, undefined);
  assert.deepEqual(toRows(made, PAGE, rows, []), readRows(rows));
  const changed = clone(made);
  changed.schemas[0][0].rotate = 270;
  changed.schemas[0][1].radius = 2;
  const back2 = toRows(changed, PAGE, rows, []);
  assert.deepEqual([back2[0].ANGLE, back2[0].OPACITY, back2[1].RADIUS], [90, 0.2, 2]);
  // turned around its x, y as the form turns it: a quarter turn of a box
  // 120 x 20 at 40 / 200 is pdfme's box of the same size around the centre
  // 50 / 140 - and the place it comes back as is the place it went out as
  const turned = toTemplate(PAGE, [{ ...rows[0], ANGLE: 90 }], []).schemas[0][0];
  assert.deepEqual([turned.position.x, turned.position.y, turned.rotate], [-10, 130, 270]);
  assert.deepEqual(toRows(clone({ schemas: [[turned]] }), PAGE, [{ ...rows[0], ANGLE: 90 }], []).map((r) => [r.X, r.Y]), [[40, 200]]);
});
