// In place of KaTeX in lib/mermaid.js (see tools/mermaid-entry.mjs): the
// KaTeX this repository ships as lib/katex.js, which the Diagram control
// loads before it draws a diagram with $$ math $$ in a label. Mermaid asks
// it for MathML, which needs neither KaTeX's stylesheet nor its fonts.
export default {
  renderToString(...args) {
    if (!window.katex) throw new Error("KaTeX is not loaded");
    return window.katex.renderToString(...args);
  },
};
