// What the control z2ui5_cci.cc.PdfDesigner needs of pdfme (https://pdfme.com,
// MIT): the canvas, and the kinds of element it lets the user draw.
//
// pdfme is published as ES modules with a tree of dependencies, not as one
// file a script tag can load. tools/vendor.mjs bundles this entry with
// esbuild into lib/pdfme.js (tools/libs.json, kind "bundle"), which sets the
// global the entry is named after there.
import { Designer } from "@pdfme/ui";
import { text, multiVariableText, table, line, rectangle, image, barcodes } from "@pdfme/schemas";
// the encoder pdfme draws its barcodes with: Data Matrix that is not GS1
// data, which pdfme has no element for, is drawn as a picture of it
import * as bwip from "bwip-js";

export { Designer, text, multiVariableText, table, line, rectangle, image, barcodes, bwip };
