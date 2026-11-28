// What the control z2ui5_cci.cc.PdfDesigner needs of pdfme (https://pdfme.com,
// MIT): the canvas, and the kinds of element it lets the user draw.
//
// pdfme is published as ES modules with a tree of dependencies, not as one
// file a script tag can load. tools/vendor.mjs bundles this entry with
// esbuild into lib/pdfme.js (tools/libs.json, kind "bundle"), which sets the
// global the entry is named after there.
import { Designer } from "@pdfme/ui";
import { text, multiVariableText, table, line, rectangle, image, barcodes } from "@pdfme/schemas";

export { Designer, text, multiVariableText, table, line, rectangle, image, barcodes };
