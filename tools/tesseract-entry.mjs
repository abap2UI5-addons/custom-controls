// SPIKE (claude/spike-tesseract-ocr) - not a control yet.
// The main-thread part of tesseract.js (https://github.com/naptha/tesseract.js,
// Apache-2.0), bundled from its sources rather than taken as dist/tesseract.min.js
// so that esbuild lists every package it holds for the licence file.
export { createWorker, OEM, PSM } from "tesseract.js/src/index.js";
