// z2ui5_cci.cc.DiffViewMath - what the DiffView control decides around
// diff2html: which unified diff to draw (the one bound, or the one of the two
// texts), the options of diff2html, and what the diff adds and deletes.
//
// Pure: the unified diff of two texts is made by jsdiff's
// createTwoFilesPatch, handed in, so that this module needs no library.
// tools/diff-view.test.mjs checks it in Node, with the jsdiff of node_modules.
sap.ui.define([], () => {
  "use strict";

  // the layouts of the property layout -> diff2html's outputFormat
  const LAYOUTS = { SideBySide: "side-by-side", Inline: "line-by-line" };

  // more lines than this, and the diff of two texts is not made: jsdiff
  // compares line by line in time quadratic in the changes, and a browser
  // that hangs is worse than a message
  const MAX_LINES = 20000;

  /** A file name as a header line of a unified diff takes it: one line. */
  function name(value, fallback) {
    const text = String(value ?? "").replace(/[\r\n\t]+/g, " ").trim();
    return text || fallback;
  }

  const lines = (text) => (text ? String(text).split("\n").length : 0);

  /**
   * The unified diff to draw. `diff` wins when it is not empty; else the
   * diff of `oldValue` and `newValue`, made by `twoFiles` (jsdiff's
   * createTwoFilesPatch). `context` is the number of unchanged lines around
   * a change, a negative number the whole text. Line ends are made \n
   * first, so that a text from Windows does not differ in every line.
   *
   * @returns {{ diff: string, error: string }}
   */
  function unified({ diff = "", oldValue = "", newValue = "", oldName = "", newName = "", context = 3 } = {}, twoFiles) {
    const given = String(diff ?? "");
    if (given.trim()) return { diff: given.replace(/\r\n?/g, "\n"), error: "" };
    const before = String(oldValue ?? "").replace(/\r\n?/g, "\n");
    const after = String(newValue ?? "").replace(/\r\n?/g, "\n");
    if (lines(before) > MAX_LINES || lines(after) > MAX_LINES) {
      return { diff: "", error: `A text has more than ${MAX_LINES} lines - pass a unified diff made elsewhere.` };
    }
    if (before === after) return { diff: "", error: "" };
    const n = Number(context);
    const around = Number.isFinite(n) && n >= 0 ? Math.floor(n) : Number.MAX_SAFE_INTEGER;
    return {
      diff: twoFiles(name(oldName, "before"), name(newName, "after"), before, after, "", "", { context: around }),
      error: "",
    };
  }

  /** The options of Diff2Html.html( ). */
  function options({ layout = "SideBySide", wordLevel = true } = {}) {
    return {
      outputFormat: LAYOUTS[layout] || LAYOUTS.SideBySide,
      drawFileList: false,
      matching: "lines",
      diffStyle: wordLevel ? "word" : "char",
      renderNothingWhenEmpty: false,
      // the colours come from the UI5 theme through diff2html's light
      // variables (DiffView's stylesheet), dark themes included
      colorScheme: "light",
    };
  }

  /**
   * What the files of Diff2Html.parse( ) add and delete, in lines, and how
   * many files they are.
   */
  function stats(files) {
    let added = 0;
    let deleted = 0;
    (Array.isArray(files) ? files : []).forEach((file) => {
      added += Number(file.addedLines) || 0;
      deleted += Number(file.deletedLines) || 0;
    });
    return { added, deleted, files: Array.isArray(files) ? files.length : 0 };
  }

  return { LAYOUTS, MAX_LINES, name, options, stats, unified };
});
