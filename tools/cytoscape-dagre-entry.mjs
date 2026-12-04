// The dagre layout of Cytoscape.js for the control z2ui5_cci.cc.DocFlow:
// cytoscape-dagre (MIT) with the graph layout dagre (@dagrejs/dagre, MIT).
//
// cytoscape-dagre publishes a script that carries a copy of dagre; its
// sources import dagre as a package. tools/vendor.mjs bundles this entry
// with esbuild into lib/cytoscape_dagre.js (tools/libs.json, kind "bundle"),
// so the version of dagre is the one package.json pins and its licence is
// listed with the bundle. The package exports only its script, so the sources
// are reached by their path. Cytoscape.js itself is a library of its own
// (lib/cytoscape.js): DocFlow loads it first and hands it to register( ).
export { default as register } from "../node_modules/cytoscape-dagre/src/index.mjs";
