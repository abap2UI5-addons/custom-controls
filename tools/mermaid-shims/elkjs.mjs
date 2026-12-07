// In place of elkjs in lib/mermaid.js (see tools/libs.json): ELK is
// licensed EPL-2.0 or GPL-3.0, neither of which this repository ships.
// The Diagram control sets mermaid's layout to dagre (MIT) and keeps a
// diagram from asking for another; a diagram that still asks for an ELK
// layout gets this error instead of a drawing.
export default class ELK {
  layout() {
    return Promise.reject(new Error("The ELK layout is not part of this build - use the default layout (dagre)."));
  }
}
