// A text as ABAP source: string literals a class hands back joined.
//
// Ported from abap2UI5's tools/app2abap/trans2abap.js (abapTextClass and what
// it uses). The limits are the ones documented there, and they come from real
// activation failures - do not loosen one without a system to try it on:
//
//   CHUNK               a literal holds at most 200 characters, counted after
//                       the escape, so no line of a class comes near the 255
//                       abapGit and the ABAP editor allow
//   STATEMENT_OPERANDS  a statement joins at most 80 operands; the 7.02 class
//                       scanner refuses a statement of several hundred
//                       (abap2UI5 #3074)
//   PART_LINES          a method holds at most 2000 lines of literals, then
//                       the next part_NN begins - no method grows with a file
//
// One limit is this repository's own: CLASS_PARTS. The largest text the core
// generates is about 250 kB; the largest library here is five times that. No
// limit on the size of a class is known, and none could be tried - nothing in
// this repository runs on an ABAP system - so a class stays at a size of the
// order that is known to activate and a longer text continues in a further
// class.
//
// What differs from the original: a tab and a carriage return are written as
// |\t| and |\r| like the line break is as |\n| - third-party CSS carries tabs,
// and abaplint's contains_tab refuses one inside a literal.
export const CHUNK = 200;
export const STATEMENT_OPERANDS = 80;
export const PART_LINES = 2000;
export const CLASS_PARTS = 2;
export const MAX_ABAP_LINE = 255;

// the characters written as a string template instead of inside a literal
const SPECIAL = { "\n": "\\n", "\t": "\\t", "\r": "\\r" };
// at most this many of them in one template
const SPECIAL_RUN = 40;

// What a generated class may carry: printable 7-bit ASCII and the three
// characters above. The first offending character, or null.
export function firstUnsupported(text) {
  // eslint-disable-next-line no-control-regex
  const hit = /[^\x20-\x7e\n\t\r]/u.exec(text);
  if (!hit) return null;
  const line = text.slice(0, hit.index).split("\n").length;
  return { char: hit[0], code: hit[0].codePointAt(0), line };
}

// A run of ordinary characters as the insides of backtick literals of at most
// CHUNK characters each - counted AFTER the escape: a backtick is written
// doubled, and a doubled backtick is never split across two literals (each
// half would close its literal instead).
function escapedChunks(segment) {
  const chunks = [];
  let chunk = "";
  for (const ch of segment) {
    const piece = ch === "`" ? "``" : ch;
    if (chunk.length + piece.length > CHUNK) {
      chunks.push(chunk);
      chunk = "";
    }
    chunk += piece;
  }
  if (chunk) chunks.push(chunk);
  return chunks;
}

/**
 * The text as lines of ABAP operands: every line is one backtick literal, one
 * string template of escapes, or a literal followed by such a template.
 *
 * @param {string} text
 * @returns {{ code: string, operands: number }[]}
 */
export function abapLiteralLines(text) {
  const bad = firstUnsupported(text);
  if (bad) {
    throw new Error(
      `line ${bad.line}: character ${JSON.stringify(bad.char)} (code ${bad.code}) cannot be written into an ABAP literal`,
    );
  }
  const lines = [];
  for (const run of text.match(/[\n\t\r]+|[^\n\t\r]+/g) ?? []) {
    if (!(run[0] in SPECIAL)) {
      for (const chunk of escapedChunks(run)) lines.push({ code: `\`${chunk}\``, operands: 1 });
      continue;
    }
    for (let i = 0; i < run.length; i += SPECIAL_RUN) {
      const template = `|${[...run.slice(i, i + SPECIAL_RUN)].map((ch) => SPECIAL[ch]).join("")}|`;
      const previous = lines[lines.length - 1];
      // behind the literal it follows, as long as that line carries only the
      // literal
      if (previous && previous.operands === 1 && previous.code.startsWith("`")) {
        previous.code += ` && ${template}`;
        previous.operands = 2;
      } else {
        lines.push({ code: template, operands: 1 });
      }
    }
  }
  return lines;
}

// The statements of one method that put `lines` into `result`.
function statements(lines) {
  const out = [];
  let statement = [];
  let operands = 0;
  for (const line of lines) {
    // `result = result && ...` is one operand of a continued statement
    const limit = out.length ? STATEMENT_OPERANDS - 1 : STATEMENT_OPERANDS;
    if (statement.length && operands + line.operands > limit) {
      out.push(statement);
      statement = [];
      operands = 0;
    }
    statement.push(line.code);
    operands += line.operands;
  }
  out.push(statement);
  return out
    .map((codes, i) => {
      const first = i === 0 ? "    result = " : "    result = result &&\n             ";
      return `${first}${codes.join(" &&\n             ")}.`;
    })
    .join("\n");
}

/**
 * The body of a method that returns `text` in `result`, for a text that fits
 * one method.
 *
 * @param {string} text
 * @returns {string | null} null when the text needs more than PART_LINES lines
 */
export function abapMethodBody(text) {
  const lines = abapLiteralLines(text);
  if (lines.length > PART_LINES) return null;
  return statements(lines.length ? lines : [{ code: "``", operands: 1 }]);
}

/**
 * The text cut into the pieces one class each can hold: every piece is the
 * list of its part methods' bodies.
 *
 * @param {string} text
 * @returns {string[][]} per class, the bodies of part_01, part_02, ...
 */
export function abapTextParts(text) {
  const lines = abapLiteralLines(text);
  const parts = [];
  for (let i = 0; i < lines.length; i += PART_LINES) {
    parts.push(statements(lines.slice(i, i + PART_LINES)));
  }
  if (!parts.length) parts.push("    result = ``.");
  const classes = [];
  for (let i = 0; i < parts.length; i += CLASS_PARTS) classes.push(parts.slice(i, i + CLASS_PARTS));
  return classes;
}

export const partName = (i) => `part_${String(i + 1).padStart(2, "0")}`;

// The comment block every generated class starts with.
export function abapHeader(lines) {
  const rule = `* ${"=".repeat(69)}`;
  return [
    rule,
    "* GENERATED FILE - DO NOT EDIT",
    ...lines.map((line) => `* ${line}`.trimEnd()),
    "* Generated by tools/app2abap.mjs. Change the sources and run",
    "* 'npm run build' to regenerate; CI fails any manual edit here.",
    rule,
  ].join("\n");
}

/**
 * A class whose get( ) hands back the text of its part methods joined.
 *
 * @param {string} className
 * @param {string[]} bodies the bodies of part_01, part_02, ...
 * @param {string[]} header comment lines
 * @returns {string}
 */
export function abapTextClass(className, bodies, header) {
  return assertLineLength(
    className,
    `${abapHeader(header)}
CLASS ${className} DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! @parameter result | the text of this class - see the header
    CLASS-METHODS get
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

${bodies
  .map(
    (_, i) => `    CLASS-METHODS ${partName(i)}
      RETURNING
        VALUE(result) TYPE string.
`,
  )
  .join("\n")}
ENDCLASS.


CLASS ${className} IMPLEMENTATION.

  METHOD get.

    result = ${bodies.map((_, i) => `${partName(i)}( )`).join(" &&\n             ")}.

  ENDMETHOD.

${bodies
  .map(
    (body, i) => `  METHOD ${partName(i)}.

${body}

  ENDMETHOD.
`,
  )
  .join("\n")}
ENDCLASS.
`,
  );
}

// abapGit refuses a line over 255 characters, and abaplint would only say so
// about the generated file, which nobody may edit - so the generator checks
// what it wrote and names itself.
export function assertLineLength(className, code) {
  code.split("\n").forEach((line, i) => {
    if (line.length > MAX_ABAP_LINE) {
      throw new Error(
        `tools/abap-text.mjs wrote line ${i + 1} of ${className} with ${line.length} characters, over ABAP's ${MAX_ABAP_LINE} - a generator bug, fix the generator, not the class`,
      );
    }
  });
  return code;
}

// The abapGit metadata of a class.
export function abapClassXml(className, description) {
  if (description.length > 60) {
    throw new Error(`${className}: the description '${description}' has more than 60 characters`);
  }
  return `﻿<?xml version="1.0" encoding="utf-8"?>
<abapGit version="v1.0.0" serializer="LCL_OBJECT_CLAS" serializer_version="v1.0.0">
 <asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">
  <asx:values>
   <VSEOCLASS>
    <CLSNAME>${className.toUpperCase()}</CLSNAME>
    <LANGU>E</LANGU>
    <DESCRIPT>${description}</DESCRIPT>
    <STATE>1</STATE>
    <CLSCCINCL>X</CLSCCINCL>
    <FIXPT>X</FIXPT>
    <UNICODE>X</UNICODE>
   </VSEOCLASS>
  </asx:values>
 </asx:abap>
</abapGit>
`;
}

// ---------------------------------------------------------------------------
// reading a generated class back - for the tests, which prove that what a
// class hands back is the text that went in
// ---------------------------------------------------------------------------

const UNESCAPE = { n: "\n", t: "\t", r: "\r" };

// The value of an expression of backtick literals and |\n| templates joined
// with &&; method calls in it are resolved through `call`.
function evaluate(expression, call) {
  let out = "";
  let i = 0;
  while (i < expression.length) {
    const ch = expression[i];
    if (ch === "`") {
      i += 1;
      for (;;) {
        if (i >= expression.length) throw new Error("unterminated literal");
        if (expression[i] === "`" && expression[i + 1] === "`") {
          out += "`";
          i += 2;
        } else if (expression[i] === "`") {
          i += 1;
          break;
        } else {
          out += expression[i];
          i += 1;
        }
      }
    } else if (ch === "|") {
      const end = expression.indexOf("|", i + 1);
      out += expression.slice(i + 1, end).replace(/\\(.)/g, (all, c) => {
        if (!(c in UNESCAPE)) throw new Error(`unknown escape \\${c}`);
        return UNESCAPE[c];
      });
      i = end + 1;
    } else if (/[a-z]/i.test(ch)) {
      const name = /^[a-z0-9_=>]+/i.exec(expression.slice(i))[0];
      const rest = expression.slice(i + name.length);
      const args = /^\(\s*\)/.exec(rest);
      if (!args) throw new Error(`cannot read '${expression.slice(i, i + 40)}'`);
      out += call(name);
      i += name.length + args[0].length;
    } else if (ch === "&" || ch === " " || ch === "\n") {
      i += 1;
    } else {
      throw new Error(`cannot read '${expression.slice(i, i + 40)}'`);
    }
  }
  return out;
}

/**
 * What a method of a generated class returns: every `result = ...` statement
 * of it evaluated, the way ABAP would. Only the statements this generator
 * writes are understood.
 *
 * @param {string} source the .clas.abap
 * @param {string} method
 * @param {(name: string) => string} [call] resolves a call of another class
 * @returns {string}
 */
export function abapMethodResult(source, method, call) {
  const match = new RegExp(`^  METHOD ${method}\\.\\n([\\s\\S]*?)^  ENDMETHOD\\.`, "m").exec(source);
  if (!match) throw new Error(`no method ${method}`);
  let result = "";
  // a statement ends with a period at the end of a line - inside a literal
  // the period is followed by more of the literal or its closing backtick
  for (const statement of match[1].split(/\.\n/)) {
    const text = statement.trim();
    if (!text) continue;
    const assign = /^result = ([\s\S]*)$/.exec(text);
    if (!assign) throw new Error(`${method}: cannot read '${text.slice(0, 40)}'`);
    let expression = assign[1];
    const continued = /^result &&/.test(expression);
    if (continued) expression = expression.slice("result &&".length);
    const value = evaluate(expression, (name) =>
      name.includes("=>")
        ? call(name)
        : abapMethodResult(source, name, call),
    );
    result = continued ? result + value : value;
  }
  return result;
}
