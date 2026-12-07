// z2ui5_cci.cc.DiagramMath - what the Diagram control decides around
// mermaid: the colours of the UI5 theme as mermaid's theme variables, what
// of mermaid's SVG may stay (nothing that would request anything from
// another host), and which node of a diagram was pressed.
//
// Pure: no DOM, no library. tools/diagram.test.mjs checks it in Node.
sap.ui.define([], () => {
  "use strict";

  // mermaid's theme "base" from the UI5 theme: [mermaid variable, UI5
  // parameter, fallback]. mermaid computes shades of them, so they are
  // handed over resolved (ThemeColor.resolve), not as var( ).
  const COLOURS = [
    ["background", "--sapGroup_ContentBackground", "#ffffff"],
    ["primaryColor", "--sapInformationBackground", "#f5faff"],
    ["primaryBorderColor", "--sapInformativeColor", "#0a6ed1"],
    ["primaryTextColor", "--sapTextColor", "#32363a"],
    ["secondaryColor", "--sapSuccessBackground", "#f1fdf6"],
    ["secondaryBorderColor", "--sapPositiveColor", "#107e3e"],
    ["secondaryTextColor", "--sapTextColor", "#32363a"],
    ["tertiaryColor", "--sapNeutralBackground", "#f4f4f4"],
    ["tertiaryBorderColor", "--sapNeutralBorderColor", "#6a6d70"],
    ["tertiaryTextColor", "--sapTextColor", "#32363a"],
    ["lineColor", "--sapContent_ForegroundBorderColor", "#89919a"],
    ["textColor", "--sapTextColor", "#32363a"],
    ["noteBkgColor", "--sapWarningBackground", "#fef7f1"],
    ["noteBorderColor", "--sapCriticalColor", "#e9730c"],
    ["noteTextColor", "--sapTextColor", "#32363a"],
    ["errorBkgColor", "--sapErrorBackground", "#ffebeb"],
    ["errorTextColor", "--sapNegativeTextColor", "#bb0000"],
    // what mermaid would otherwise derive from the above with its own hues
    ["mainBkg", "--sapInformationBackground", "#f5faff"],
    ["nodeBorder", "--sapInformativeColor", "#0a6ed1"],
    ["clusterBkg", "--sapNeutralBackground", "#f4f4f4"],
    ["clusterBorder", "--sapNeutralBorderColor", "#6a6d70"],
    ["edgeLabelBackground", "--sapGroup_ContentBackground", "#ffffff"],
    ["taskBkgColor", "--sapInformationBackground", "#f5faff"],
    ["taskBorderColor", "--sapInformativeColor", "#0a6ed1"],
    ["taskTextColor", "--sapTextColor", "#32363a"],
    ["taskTextOutsideColor", "--sapTextColor", "#32363a"],
    ["activeTaskBkgColor", "--sapSuccessBackground", "#f1fdf6"],
    ["activeTaskBorderColor", "--sapPositiveColor", "#107e3e"],
    ["doneTaskBkgColor", "--sapNeutralBackground", "#f4f4f4"],
    ["doneTaskBorderColor", "--sapNeutralBorderColor", "#6a6d70"],
    ["critBkgColor", "--sapErrorBackground", "#ffebeb"],
    ["critBorderColor", "--sapNegativeColor", "#bb0000"],
    ["gridColor", "--sapList_BorderColor", "#e5e5e5"],
    ["todayLineColor", "--sapCriticalColor", "#e9730c"],
  ];
  // pie slices, the series of a chart, the sections of a timeline, ...
  const SERIES = Array.from({ length: 10 }, (v, i) => `--sapChart_OrderedColor_${i + 1}`);
  const SERIES_FALLBACK = ["#5899da", "#e8743b", "#19a979", "#ed4a7b", "#945ecf", "#13a4b4", "#525df4", "#bf399e", "#6c8893", "#ee6868"];

  /**
   * mermaid's themeVariables, with resolve(name, fallback) turning a UI5
   * theme parameter into a colour and font the browser computed.
   */
  function themeVariables(resolve, font) {
    const out = { fontFamily: font, fontSize: "14px" };
    COLOURS.forEach(([name, parameter, fallback]) => {
      out[name] = resolve(parameter, fallback);
    });
    SERIES.forEach((parameter, i) => {
      const colour = resolve(parameter, SERIES_FALLBACK[i]);
      out[`pie${i + 1}`] = colour;
      out[`cScale${i}`] = colour;
    });
    out.pieStrokeColor = out.background;
    out.pieOuterStrokeColor = out.lineColor;
    return out;
  }

  /** Whether a label holds $$ math $$ - then KaTeX is loaded first. */
  const hasMath = (source) => /\$\$(.*?)\$\$/.test(String(source ?? ""));

  /**
   * Whether a link or a picture of the SVG may stay: a fragment of the SVG
   * itself (#...) always; a picture only from the page's own origin; a link
   * also to http(s) and mailto, which is opened by the user, not requested.
   */
  function urlAllowed(value, origin, kind) {
    const text = String(value ?? "").trim();
    if (!text || text.startsWith("#")) return true;
    let url;
    try {
      url = new URL(text, `${origin}/`);
    } catch (e) {
      return false;
    }
    if (kind === "link") return /^(https?|mailto):$/.test(url.protocol);
    return /^https?:$/.test(url.protocol) && url.origin === origin;
  }

  /**
   * The CSS of mermaid's SVG without anything that would load: no @import,
   * no url( ) but one to a fragment of the SVG (a gradient, a marker).
   */
  function cleanCss(css) {
    return String(css ?? "")
      .replace(/@import[^;]*;?/gi, "")
      .replace(/url\(\s*(['"]?)(?!#)[^)]*\1\s*\)/gi, "none");
  }

  /**
   * The key of a node from the id mermaid gives its element
   * (<svg id>-flowchart-A-0, <svg id>-classId-Order-3, ...): "A", "Order".
   * Empty when the id is not one of a node, and for the start, end, fork
   * and choice marks of a state diagram (classes: the node's class
   * attribute; a real state has statediagram-state).
   */
  function nodeKey(domId, svgId, classes) {
    const prefix = `${svgId}-`;
    const id = String(domId ?? "");
    if (!id.startsWith(prefix)) return "";
    const match = /^(flowchart|classId|state|entity|node|mindmap|requirement|block)-(.+)-\d+$/.exec(id.slice(prefix.length));
    if (!match) return "";
    if (match[1] === "state" && classes !== undefined && !/\bstatediagram-state\b/.test(String(classes))) return "";
    return match[2];
  }

  return { cleanCss, hasMath, nodeKey, themeVariables, urlAllowed };
});
