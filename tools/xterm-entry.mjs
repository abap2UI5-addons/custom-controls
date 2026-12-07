// The entry esbuild bundles lib/xterm.js from (tools/libs.json, kind
// "bundle"): the Terminal of xterm.js and the FitAddon that sizes it to its
// box, in one script that sets z2ui5CciXterm. Not the published UMD build:
// it registers with an AMD define( ) when the page has one, and it is not
// minified.
export { Terminal } from "@xterm/xterm";
export { FitAddon } from "@xterm/addon-fit";
