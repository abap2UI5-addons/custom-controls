// The entry of lib/diff2html.js (tools/libs.json, kind bundle): what the
// control DiffView takes from diff2html and from jsdiff, as one script that
// sets z2ui5CciDiff2Html.
//
// diff2html draws a unified diff as HTML (side by side or line by line); it
// does not compute one. jsdiff (the package diff), which diff2html already
// carries for the changes inside a line, makes the unified diff of two texts
// - so two texts cost no second library. The published UMD builds are not
// used: they register with an AMD define( ) when a page has one, and the
// diff of two texts is not in them.
export { parse, html } from "diff2html";
export { createTwoFilesPatch } from "diff";
