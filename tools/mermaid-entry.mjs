// The entry esbuild bundles lib/mermaid.js from (tools/libs.json, kind
// "bundle"): mermaid is published as ES modules that load each kind of
// diagram as a chunk of its own, which a script tag cannot. The script sets
// z2ui5CciMermaid; the Diagram control takes its default, the mermaid API.
//
// KaTeX is replaced (the libs.json 'alias') by tools/mermaid-shims/katex.mjs,
// which uses the KaTeX this repository already ships - the Diagram control
// loads it when a label holds $$ math $$. The ELK layout (elkjs) stays in:
// it is the default layout of mermaid 12.
export { default } from "mermaid";
