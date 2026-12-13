// z2ui5_cci.cc.PdfDesigner - a page to draw a PDF form on: texts, lines,
// boxes, tables, images and barcodes, each at a place of its own, to be
// moved, resized, added and removed with the mouse. The canvas is the Designer of pdfme
// (https://pdfme.com, MIT), which ships with this repository as lib/pdfme.js.
//
// UI5 has nothing to lay a printed page out with. This control is the canvas
// of a form editor - the form itself, and what prints it, is the app's: the
// control knows a page and a list of elements, nothing of a PDF.
//
// `elements` is the bound table of the elements, one flat row each
// (z2ui5_cl_cci_pdf_designer=>ty_s_element). The control draws the rows, and
// when the user changed the drawing it writes the rows back into the bound
// table before `change` is raised - the ABAP handler reads its own table and
// finds what the user made. The control decides nothing about an element:
// which font a text has, which table of the data a table prints and what the
// printout looks like is ABAP's business. What it cannot draw - a line that
// is not horizontal, an element without a place, one of every page it only
// shows - goes back as it came, and so does every field of a row the user did
// not change. A click on an element raises `select` with the position of its
// row, so that an app can show the properties of what was clicked. An image is drawn from its bytes (IMAGE, a data URI) or as a
// grey box when the app has none for it; a barcode in its symbology (Code
// 128, EAN-13, QR, Data Matrix) of its text, with the values in the place of
// its placeholders. A REPEAT element is a tinted box: the elements of its
// block are drawn once, inside it - their y counts from its top. An angle
// turns an element, an opacity makes it see-through, a radius rounds a box.
//
// pdfme has its own description of a page (a "template"). toTemplate( ) and
// toRows( ) are the two directions between it and the rows; both are plain
// functions, exposed for tools/pdf-designer.test.mjs.
sap.ui.define(["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls"], (Control, Util, LibUrls) => {
  "use strict";

  // the variable lib/pdfme.js sets (tools/libs.json, `global`)
  const library = () => (typeof window === "undefined" ? undefined : window.z2ui5CciPdfme);

  // width and height in mm, portrait
  const FORMATS = {
    A3: [297, 420],
    A4: [210, 297],
    A5: [148, 210],
    LETTER: [215.9, 279.4],
    LEGAL: [215.9, 355.6],
  };

  const MM_PER_POINT = 25.4 / 72;
  const TABLE_SAMPLE_ROWS = 3;

  // the fields of a row, in the spelling of the ABAP structure
  // ID is ABAP's: the element a row was made of. A row drawn here has none.
  const FIELDS = [
    "ID", "TYPE", "NAME", "EVERY_PAGE", "X", "Y", "W", "H", "TEXT", "FONT", "SIZE",
    "COLOR", "ALIGN", "FILL", "SOURCE", "COLUMNS", "IMAGE",
    "SYMBOLOGY", "ANGLE", "OPACITY", "RADIUS", "BLOCK",
  ];

  // what an image shows that takes its bytes from the data: a grey square
  const NO_IMAGE =
    "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAAAAADhZOFXAAAADklEQVR4nGO4CwUMlDEAxbE3QUfnw0sAAAAASUVORK5CYII=";

  // a PNG, a JPEG or an SVG file - what the PDF classes print as an image
  const imageOf = (value) =>
    /^data:image\/(png|jpeg|svg\+xml);base64,/.test(String(value || "")) ? String(value) : "";
  const NUMBERS = new Set(["X", "Y", "W", "H", "SIZE", "ANGLE", "OPACITY", "RADIUS"]);

  // a REPEAT element on the canvas: the room of one block
  const BLOCK_FILL = "#eef4fb";
  const BLOCK_BORDER = "#5b8fd6";

  // the symbologies of a barcode and the elements of pdfme that draw them;
  // Data Matrix that is not GS1 data is a picture made with bwip-js
  const SYMBOLOGY_TO = { CODE128: "code128", EAN13: "ean13", QR: "qrcode", DATAMATRIX: "gs1datamatrix" };

  // Code 128 is a barcode without a symbology
  const SYMBOLOGY_FROM = { code128: "", ean13: "EAN13", qrcode: "QR", gs1datamatrix: "DATAMATRIX" };

  // an angle is counter-clockwise in the form, clockwise in pdfme
  const turn = (angle) => round((360 - (Number(angle) || 0) % 360) % 360);

  // The form turns an element around its x, y, pdfme around the centre of
  // its box: where pdfme's box is for the element to land where it prints,
  // and back
  const RAD = Math.PI / 180;
  function toTurned(x, y, w, h, angle) {
    const t = angle * RAD;
    const cx = x + (w / 2) * Math.cos(t) + (h / 2) * Math.sin(t);
    const cy = y - (w / 2) * Math.sin(t) + (h / 2) * Math.cos(t);
    return { x: round(cx - w / 2), y: round(cy - h / 2) };
  }
  function fromTurned(x, y, w, h, angle) {
    const t = angle * RAD;
    const cx = x + w / 2;
    const cy = y + h / 2;
    return { x: round(cx - (w / 2) * Math.cos(t) - (h / 2) * Math.sin(t)), y: round(cy + (w / 2) * Math.sin(t) - (h / 2) * Math.cos(t)) };
  }

  // Data Matrix of a text, as a PNG: where the library is not loaded (the
  // Node tests) or cannot encode it, the grey box of an image
  function matrixImage(text) {
    const lib = library();
    if (!lib || !lib.bwip || typeof document === "undefined") return NO_IMAGE;
    try {
      const canvas = document.createElement("canvas");
      lib.bwip.toCanvas(canvas, { bcid: "datamatrix", text: String(text || " "), scale: 4 });
      return canvas.toDataURL("image/png");
    } catch (e) {
      return NO_IMAGE;
    }
  }

  const round = (value) => Math.round((Number(value) || 0) * 100) / 100;

  // ABAP booleans arrive as true/false, as "X"/"" or not at all
  const bool = (value) => value === true || value === "X" || value === "true";

  // A row as the model has it: the keys upper or lower case, and a field with
  // an initial value left out. Out comes every field, upper case.
  function readRow(row) {
    const low = {};
    Object.entries(row || {}).forEach(([key, value]) => {
      low[String(key).toUpperCase()] = value;
    });
    const result = {};
    FIELDS.forEach((field) => {
      if (field === "EVERY_PAGE") result[field] = bool(low[field]);
      else if (NUMBERS.has(field)) result[field] = round(low[field]);
      else result[field] = String(low[field] ?? "");
    });
    return result;
  }

  const readRows = (rows) => (Array.isArray(rows) ? rows : []).map(readRow);

  // RRGGBB as ABAP keeps it <-> #rrggbb as CSS wants it
  const toCss = (color, fallback) =>
    /^[0-9a-fA-F]{6}$/.test(color) ? `#${color.toLowerCase()}` : fallback;
  const fromCss = (color) => {
    const hit = /^#?([0-9a-fA-F]{6})$/.exec(String(color || "").trim());
    return hit ? hit[1].toUpperCase() : "";
  };

  const ALIGN_TO = { L: "left", C: "center", R: "right" };
  const ALIGN_FROM = { left: "L", center: "C", right: "R" };

  // name|title|width|align per line - the columns of a table in one field
  function readColumns(text) {
    return String(text || "")
      .split("\n")
      .filter((line) => line.trim() !== "")
      .map((line) => {
        const [name, title, width, align] = line.split("|");
        return {
          name: (name || "").trim(),
          title: title ?? "",
          width: round(width),
          align: (align || "L").trim().toUpperCase() || "L",
        };
      });
  }

  const writeColumns = (columns) =>
    columns
      .map((c) => `${c.name}|${String(c.title).replace(/[|\n]/g, " ")}|${round(c.width)}|${c.align}`)
      .join("\n");

  // The share of the table's width each column takes, in percent: a column
  // without a width shares what the others leave, as the printout does.
  function columnShares(columns, tableWidth) {
    const fixed = columns.reduce((sum, c) => sum + (c.width > 0 ? c.width : 0), 0);
    const open = columns.filter((c) => !(c.width > 0)).length;
    const rest = Math.max(tableWidth - fixed, 0);
    const widths = columns.map((c) => (c.width > 0 ? c.width : open ? rest / open : 0));
    const total = widths.reduce((sum, w) => sum + w, 0) || 1;
    return widths.map((w) => (w * 100) / total);
  }

  // A text with the values in the place of its placeholders; a name without
  // a value stays as it is written
  const resolved = (text, values) =>
    String(text).replace(/\{([^{}]+)\}/g, (all, name) =>
      values.has(name.toUpperCase()) ? values.get(name.toUpperCase()) : all);

  // GS1 notation - (00)3401... - is drawn as the digits it carries: the
  // canvas shows where the bars are, the printout encodes GS1-128
  const barcodeContent = (text) => {
    const value = String(text);
    return /^\(\d+\)/.test(value) ? value.replace(/[()]/g, "") : value;
  };

  const placeholders = (text) => {
    const names = [];
    String(text).replace(/\{([^{}]+)\}/g, (all, name) => {
      if (!names.includes(name)) names.push(name);
      return all;
    });
    return names;
  };

  // The size of a format, portrait: one with a name, or a size of its own as
  // the PDF classes take it - width x height in mm, "80x62" for a label. What
  // is neither is A4.
  function sizeOf(format) {
    const name = String(format || "A4").toUpperCase();
    if (FORMATS[name]) return FORMATS[name];
    const own = /^(\d+(?:\.\d+)?)X(\d+(?:\.\d+)?)$/.exec(name);
    if (own && Number(own[1]) > 0 && Number(own[2]) > 0) return [Number(own[1]), Number(own[2])];
    return FORMATS.A4;
  }

  function pageOf(page) {
    const low = {};
    Object.entries(page || {}).forEach(([key, value]) => {
      low[String(key).toUpperCase()] = value;
    });
    const size = sizeOf(low.FORMAT);
    const landscape = String(low.ORIENTATION || "P").toUpperCase() === "L";
    return {
      width: landscape ? size[1] : size[0],
      height: landscape ? size[0] : size[1],
      padding: [
        round(low.MARGIN_TOP),
        round(low.MARGIN_RIGHT),
        round(low.MARGIN_BOTTOM),
        round(low.MARGIN_LEFT),
      ],
    };
  }

  // Can the canvas draw the row? An image has no bytes here, a line that is
  // not horizontal has no counterpart, and a flow element has no position.
  function drawable(row) {
    switch (row.TYPE) {
      case "TEXT":
      case "RECT":
      case "TABLE":
        return true;
      case "LINE":
        return row.H === 0;
      case "IMAGE":
      case "BARCODE":
      case "REPEAT":
        return true;
      default:
        return false;
    }
  }

  // where the blocks begin: the y of every REPEAT element by its name - an
  // element of a block is drawn that much lower than its y says
  function blockTops(rows) {
    const tops = new Map();
    rows.forEach((row) => {
      if (row.TYPE === "REPEAT" && row.NAME) tops.set(row.NAME.trim().toUpperCase(), row.Y);
    });
    return tops;
  }
  const offsetOf = (row, tops) => (row.BLOCK ? tops.get(row.BLOCK.trim().toUpperCase()) || 0 : 0);

  const TEXT_DEFAULTS = {
    verticalAlignment: "top",
    lineHeight: 1.25,
    characterSpacing: 0,
    backgroundColor: "",
  };

  function cellStyle(row, extra) {
    return {
      fontSize: row.SIZE > 0 ? row.SIZE : 10,
      alignment: "left",
      verticalAlignment: "middle",
      fontColor: toCss(row.COLOR, "#000000"),
      backgroundColor: "",
      lineHeight: 1,
      characterSpacing: 0,
      borderColor: "#999999",
      borderWidth: { top: 0.18, right: 0.18, bottom: 0.18, left: 0.18 },
      padding: { top: 1.2, right: 1, bottom: 1.2, left: 1 },
      ...extra,
    };
  }

  // One row as one element of the template. `key` finds the row again when
  // the template comes back: the canvas keeps what it does not know.
  function toSchema(row, key, name, page, values, offset = 0) {
    const base = {
      name,
      zkey: key,
      position: { x: row.X, y: round(row.Y + offset) },
      width: row.W,
      height: row.H,
    };
    if (row.ANGLE) base.rotate = turn(row.ANGLE);
    // the form's 0 is opaque, pdfme's 1
    if (row.OPACITY > 0 && row.OPACITY < 1) base.opacity = row.OPACITY;
    const contentWidth = page.width - page.padding[1] - page.padding[3];

    switch (row.TYPE) {
      case "TEXT": {
        const size = row.SIZE > 0 ? row.SIZE : 10;
        const text = {
          ...base,
          ...TEXT_DEFAULTS,
          width: row.W > 0 ? row.W : Math.max(page.width - page.padding[1] - row.X, 10),
          height: row.H > 0 ? row.H : round(size * 1.25 * MM_PER_POINT),
          fontSize: size,
          alignment: ALIGN_TO[row.ALIGN] || "left",
          fontColor: toCss(row.COLOR, "#000000"),
        };
        const names = placeholders(row.TEXT);
        if (names.length === 0) {
          return { ...text, type: "text", content: row.TEXT };
        }
        const content = {};
        names.forEach((n) => {
          content[n] = values.has(n.toUpperCase()) ? values.get(n.toUpperCase()) : `{${n}}`;
        });
        return {
          ...text,
          type: "multiVariableText",
          text: row.TEXT,
          variables: names,
          content: JSON.stringify(content),
        };
      }

      case "LINE":
        return {
          ...base,
          type: "line",
          width: row.W > 0 ? row.W : contentWidth,
          height: round(Math.max((row.SIZE > 0 ? row.SIZE : 0.5) * MM_PER_POINT, 0.1)),
          color: toCss(row.COLOR, "#000000"),
        };

      case "RECT":
        return {
          ...base,
          type: "rectangle",
          borderWidth: round(Math.max((row.SIZE > 0 ? row.SIZE : 0.5) * MM_PER_POINT, 0.1)),
          borderColor: toCss(row.COLOR, "#000000"),
          color: toCss(row.FILL, ""),
          radius: row.RADIUS > 0 ? row.RADIUS : 0,
        };

      case "REPEAT":
        // the room of one block, behind what is drawn in it
        return {
          ...base,
          type: "rectangle",
          width: row.W > 0 ? row.W : contentWidth,
          height: row.H > 0 ? row.H : 10,
          borderWidth: 0.3,
          borderColor: BLOCK_BORDER,
          color: BLOCK_FILL,
          radius: 0,
        };

      case "IMAGE":
        return {
          ...base,
          type: "image",
          width: row.W > 0 ? row.W : 40,
          height: row.H > 0 ? row.H : row.W > 0 ? row.W : 40,
          content: imageOf(row.IMAGE) || NO_IMAGE,
        };

      case "BARCODE": {
        const symbology = row.SYMBOLOGY.toUpperCase() || "CODE128";
        const text = resolved(row.TEXT, values);
        const square = symbology === "QR" || symbology === "DATAMATRIX";
        const size = { width: row.W > 0 ? row.W : square ? 25 : 50, height: row.H > 0 ? row.H : square ? 25 : 15 };
        // Data Matrix of GS1 data with a GTIN is pdfme's; any other is a picture
        if (symbology === "DATAMATRIX" && !/^\(01\)\d{8,14}/.test(text)) {
          return { ...base, ...size, type: "image", content: matrixImage(text) };
        }
        const type = SYMBOLOGY_TO[symbology] || "code128";
        return {
          ...base,
          ...size,
          type,
          content: (type === "code128" ? barcodeContent(text) : text) || " ",
          backgroundColor: "#ffffff",
          barColor: toCss(row.COLOR, "#000000"),
          textColor: toCss(row.COLOR, "#000000"),
          includetext: type !== "qrcode" && type !== "gs1datamatrix" && row.SIZE > 0,
        };
      }

      case "TABLE": {
        const columns = readColumns(row.COLUMNS);
        const width = row.W > 0 ? row.W : contentWidth;
        const alignment = {};
        columns.forEach((c, index) => {
          if (ALIGN_TO[c.align] && c.align !== "L") alignment[index] = ALIGN_TO[c.align];
        });
        const sample = columns.map((c) => `{${c.name}}`);
        return {
          ...base,
          type: "table",
          position: { x: row.W > 0 || row.X > 0 ? row.X : page.padding[3], y: row.Y },
          width,
          height: row.H > 0 ? row.H : 20,
          showHead: true,
          head: columns.map((c) => c.title),
          headWidthPercentages: columnShares(columns, width),
          content: JSON.stringify(Array.from({ length: TABLE_SAMPLE_ROWS }, () => sample)),
          tableStyles: { borderColor: "#999999", borderWidth: 0.18 },
          headStyles: cellStyle(row, { backgroundColor: "#e8e8e8" }),
          bodyStyles: cellStyle(row, { alternateBackgroundColor: "" }),
          columnStyles: { alignment },
        };
      }

      default:
        return null;
    }
  }

  // Every row the canvas can draw, with the element it is drawn as.
  function plan(format, rows, values) {
    const page = pageOf(format);
    const lookup = new Map();
    (Array.isArray(values) ? values : []).forEach((entry) => {
      const low = {};
      Object.entries(entry || {}).forEach(([key, value]) => {
        low[String(key).toUpperCase()] = value;
      });
      if (low.PATH) lookup.set(String(low.PATH).toUpperCase(), String(low.VALUE ?? ""));
    });

    const used = new Set();
    const unique = (wanted) => {
      let name = wanted;
      for (let n = 2; used.has(name); n += 1) name = `${wanted} (${n})`;
      used.add(name);
      return name;
    };

    const drawn = [];
    const all = readRows(rows);
    const tops = blockTops(all);
    all.forEach((row, index) => {
      if (!drawable(row)) return;
      // a row without a name is called after its kind on the canvas
      const name = unique(row.NAME || `${row.TYPE} ${index + 1}`);
      const offset = offsetOf(row, tops);
      const schema = toSchema(row, String(index), name, page, lookup, offset);
      if (schema && row.ANGLE) {
        schema.position = toTurned(schema.position.x, schema.position.y, schema.width, schema.height, row.ANGLE);
      }
      if (schema) drawn.push({ row, schema, named: row.NAME !== "", offset });
    });
    return { page, drawn };
  }

  // The rows as a template of pdfme: the page, what is on every page (shown,
  // not to be changed on the canvas) and what the canvas edits.
  function toTemplate(format, rows, values) {
    const { page, drawn } = plan(format, rows, values);
    return {
      basePdf: {
        ...page,
        staticSchema: drawn
          .filter((entry) => entry.row.EVERY_PAGE)
          .map((entry) => ({ ...entry.schema, readOnly: true })),
      },
      schemas: [drawn.filter((entry) => !entry.row.EVERY_PAGE).map((entry) => entry.schema)],
    };
  }

  const TYPE_FROM = {
    text: "TEXT",
    multiVariableText: "TEXT",
    line: "LINE",
    rectangle: "RECT",
    table: "TABLE",
    image: "IMAGE",
    code128: "BARCODE",
    ean13: "BARCODE",
    qrcode: "BARCODE",
    gs1datamatrix: "BARCODE",
  };

  // What an element of the template says, as the fields of a row.
  function fromSchema(schema, columnsBefore) {
    const type = TYPE_FROM[schema.type];
    const next = {
      TYPE: type,
      NAME: String(schema.name || ""),
      X: round(schema.position && schema.position.x),
      Y: round(schema.position && schema.position.y),
      W: round(schema.width),
      H: round(schema.height),
      ANGLE: turn(schema.rotate),
      OPACITY: schema.opacity > 0 && schema.opacity < 1 ? round(schema.opacity) : 0,
    };
    if (next.ANGLE) {
      const pivot = fromTurned(next.X, next.Y, next.W, next.H, next.ANGLE);
      next.X = pivot.x;
      next.Y = pivot.y;
    }

    switch (type) {
      case "TEXT":
        next.TEXT = schema.type === "multiVariableText" ? String(schema.text ?? "") : String(schema.content ?? "");
        next.SIZE = round(schema.fontSize);
        next.COLOR = fromCss(schema.fontColor);
        next.ALIGN = ALIGN_FROM[schema.alignment] || "L";
        break;

      case "LINE":
        next.H = 0;
        next.SIZE = round(schema.height / MM_PER_POINT);
        next.COLOR = fromCss(schema.color);
        break;

      case "RECT":
        next.SIZE = round((Number(schema.borderWidth) || 0) / MM_PER_POINT);
        next.COLOR = fromCss(schema.borderColor);
        next.FILL = fromCss(schema.color);
        next.RADIUS = round(schema.radius);
        break;

      case "IMAGE":
        // a picture the user put on the canvas; the grey box is none
        next.IMAGE = schema.content === NO_IMAGE ? "" : imageOf(schema.content);
        break;

      case "BARCODE":
        // what the canvas encodes is the text with its sample values: it
        // goes back only when the user typed another one
        next.TEXT = String(schema.content ?? "");
        next.COLOR = fromCss(schema.barColor);
        next.SYMBOLOGY = SYMBOLOGY_FROM[schema.type] || "";
        break;

      case "TABLE": {
        // the titles and the widths are the canvas's to change; which
        // component of a row a column prints is not
        const head = Array.isArray(schema.head) ? schema.head : [];
        const shares = Array.isArray(schema.headWidthPercentages) ? schema.headWidthPercentages : [];
        const alignment = (schema.columnStyles && schema.columnStyles.alignment) || {};
        next.COLUMNS = writeColumns(
          head.map((title, index) => ({
            name: (columnsBefore[index] && columnsBefore[index].name) || "",
            title: String(title ?? ""),
            width: round(((Number(shares[index]) || 0) * next.W) / 100),
            align: ALIGN_FROM[alignment[index]] || "L",
          })),
        );
        next.SIZE = round(schema.bodyStyles && schema.bodyStyles.fontSize);
        break;
      }

      default:
        break;
    }
    return next;
  }

  const EMPTY = readRow({});

  // The template back as rows. Every row keeps its place: a row the canvas
  // drew takes what the user changed of it, a row it could not draw stays as
  // it is, a row whose element is gone is gone, and what was drawn new comes
  // last.
  //
  // "What the user changed" is what the element says now and did not say
  // when it was made of the row: a row keeps its own spelling of everything
  // else - a size it left to the default, a column that shares the rest of
  // the width, a name it does not have.
  function toRows(template, format, rows, values) {
    const { drawn } = plan(format, rows, values);
    const sent = new Map(drawn.map((entry) => [entry.schema.zkey, entry]));
    const before = readRows(rows);
    const schemas = (template && Array.isArray(template.schemas) && template.schemas[0]) || [];

    const byKey = new Map();
    const added = [];
    schemas.forEach((schema) => {
      if (!TYPE_FROM[schema.type]) return;
      const entry = sent.get(schema.zkey);
      if (entry && !entry.row.EVERY_PAGE && !byKey.has(schema.zkey)) byKey.set(schema.zkey, schema);
      else added.push(schema);
    });

    const result = [];
    before.forEach((row, index) => {
      const key = String(index);
      const entry = sent.get(key);
      if (!entry || row.EVERY_PAGE) {
        result.push(row);
        return;
      }
      const schema = byKey.get(key);
      if (!schema) return;
      const columns = readColumns(row.COLUMNS);
      const now = fromSchema(schema, columns);
      const then = fromSchema(entry.schema, columns);
      const next = { ...row };
      Object.keys(now).forEach((field) => {
        if (now[field] !== then[field]) next[field] = now[field];
      });
      // an element of a block keeps its y from the top of the block
      if (now.Y !== then.Y && entry.offset) next.Y = round(now.Y - entry.offset);
      // the columns are one field of the row, and still each of them keeps
      // what the user did not change - as long as they are the same columns
      if (now.COLUMNS !== then.COLUMNS) {
        const nowColumns = readColumns(now.COLUMNS);
        const thenColumns = readColumns(then.COLUMNS);
        if (nowColumns.length === columns.length && thenColumns.length === columns.length) {
          next.COLUMNS = writeColumns(
            columns.map((column, at) => {
              const merged = { ...column };
              ["title", "width", "align"].forEach((part) => {
                if (nowColumns[at][part] !== thenColumns[at][part]) merged[part] = nowColumns[at][part];
              });
              return merged;
            }),
          );
        }
      }
      result.push(next);
    });
    added.forEach((schema) => {
      result.push({ ...EMPTY, ...fromSchema(schema, []) });
    });
    return result;
  }

  // The row an element of the canvas was made of: its position in `rows`,
  // counted from 0 - or -1 for one that is no row yet (drawn on the canvas, a
  // copy of another one) and for a name the canvas does not have. The canvas
  // names an element in its DOM by the name of its schema, which is unique
  // there; the key of the schema is the position of its row.
  function rowOf(template, rows, name) {
    const schemas = (template && Array.isArray(template.schemas) && template.schemas[0]) || [];
    const count = readRows(rows).length;
    const seen = new Set();
    for (const schema of schemas) {
      const key = String(schema.zkey === undefined ? "" : schema.zkey);
      // a copy carries the key of its original, which comes first
      const first = key !== "" && !seen.has(key);
      seen.add(key);
      if (schema.name !== name) continue;
      const index = /^\d+$/.test(key) ? Number(key) : -1;
      return first && index < count ? index : -1;
    }
    return -1;
  }

  // The name the canvas gives the element of a row - the other direction of
  // rowOf( ): empty for a position that is no row the canvas drew.
  function nameOf(template, index) {
    const schemas = (template && Array.isArray(template.schemas) && template.schemas[0]) || [];
    const schema = schemas.find((entry) => String(entry.zkey === undefined ? "" : entry.zkey) === String(index));
    return schema && typeof schema.name === "string" ? schema.name : "";
  }

  const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

  return Control.extend("z2ui5_cci.cc.PdfDesigner", {
    metadata: {
      properties: {
        // the page: FORMAT (A3, A4, A5, LETTER, LEGAL, or a size in mm as
        // 80x62), ORIENTATION (P, L)
        // and MARGIN_LEFT, _TOP, _RIGHT, _BOTTOM in mm
        page: { type: "object", defaultValue: null },
        // rows of { ID, TYPE, NAME, EVERY_PAGE, X, Y, W, H, TEXT, FONT, SIZE,
        // COLOR, ALIGN, FILL, SOURCE, COLUMNS }
        elements: { type: "object", defaultValue: null },
        // rows of { PATH, VALUE }: what a placeholder shows on the canvas
        values: { type: "object", defaultValue: null },
        // the position of the row whose element the canvas shows as
        // selected, counted from 0; -1 for none of the app's choosing. The
        // app's word only: the control does not write it, select says what
        // the user clicked
        selected: { type: "int", defaultValue: -1 },
        width: { type: "sap.ui.core.CSSSize", defaultValue: "100%" },
        height: { type: "sap.ui.core.CSSSize", defaultValue: "100%" },
        libUrl: { type: "string", defaultValue: LibUrls.pdfme },
      },
      events: {
        // the user changed the drawing; `elements` holds the new rows
        change: {},
        // the user clicked an element that is a row of `elements`: `index` is
        // the position of that row, counted from 0. An element drawn on the
        // canvas is a row only after `change`, and raises nothing before
        select: { parameters: { index: { type: "int" } } },
      },
    },

    setPage(value) {
      this.setProperty("page", value, true);
      this._refresh();
      return this;
    },

    setElements(value) {
      this.setProperty("elements", value, true);
      this._refresh();
      return this;
    },

    setSelected(value) {
      this.setProperty("selected", value, true);
      this._select();
      return this;
    },

    // Show the element of the row `selected` as selected. pdfme has no call
    // for that, and it selects on the mouse: the control hands it a press
    // and a release on the element, at its place. Not when the user has just
    // clicked that element - the app only says back what select told it, and
    // a press of the control's would end a drag the user has begun since.
    _select() {
      const index = this.getSelected();
      const container = this.getDomRef("canvas");
      if (!this._designer || !container || index < 0 || index === this._picked) return;
      let name = "";
      try {
        name = nameOf(this._designer.getTemplate(), index);
      } catch (e) {
        Util.logError("PdfDesigner: could not read the element to select", e);
      }
      if (!name) return;
      const element = [...container.querySelectorAll(".selectable")].find((node) => node.getAttribute("title") === name);
      if (!element) return;
      const box = element.getBoundingClientRect();
      const at = {
        bubbles: true,
        cancelable: true,
        view: window,
        button: 0,
        clientX: box.left + Math.min(box.width / 2, 8),
        clientY: box.top + box.height / 2,
      };
      this._selecting = true;
      try {
        element.dispatchEvent(new MouseEvent("mousedown", { ...at, buttons: 1 }));
        element.dispatchEvent(new MouseEvent("mouseup", { ...at, buttons: 0 }));
      } finally {
        this._selecting = false;
      }
      this._picked = index;
    },

    setValues(value) {
      this.setProperty("values", value, true);
      this._refresh();
      return this;
    },

    _template() {
      return toTemplate(this.getPage(), this.getElements(), this.getValues());
    },

    _stateNow() {
      return {
        page: pageOf(this.getPage()),
        rows: readRows(this.getElements()),
        values: this.getValues(),
      };
    },

    _draw() {
      this._drawing = true;
      try {
        this._designer.updateTemplate(this._template());
      } finally {
        this._drawing = false;
      }
      this._reselect();
    },

    // A new drawing has no selection: the row the app chose is selected
    // again, once pdfme has put the elements on the page.
    _reselect() {
      this._picked = undefined;
      clearTimeout(this._selectTimer);
      if (this.getSelected() < 0) return;
      this._selectTimer = setTimeout(() => {
        if (!Util.isDestroyed(this)) this._select();
      }, 150);
    },

    // The model changed: draw it again, unless it says what the canvas
    // already shows - then the selection and the zoom stay as they are.
    _refresh() {
      if (!this._designer) return;
      const state = this._stateNow();
      if (same(state, this._state)) return;
      this._state = state;
      this._draw();
    },

    _onChange(template) {
      if (this._drawing) return;
      const before = readRows(this.getElements());
      const rows = toRows(template, this.getPage(), this.getElements(), this.getValues());
      if (same(rows, before)) return;
      this._state = { page: pageOf(this.getPage()), rows, values: this.getValues() };
      this.setProperty("elements", rows, true);
      // the rows have new keys now - the canvas has to carry them, and what
      // it shows has to be what the rows say (an angle, a font it was given
      // and a row does not know)
      this._draw();
      // one event for a gesture, not one for every step of it
      clearTimeout(this._timer);
      this._timer = setTimeout(() => {
        if (!Util.isDestroyed(this)) this.fireChange();
      }, 300);
    },

    // A click or the end of a drag on an element: say which row it is. pdfme
    // has no event for its selection, and its DOM names an element by the
    // name of its schema (the title of .selectable). The rows are read after
    // the gesture has reached them - a drag ends in _onChange first.
    _onPointerUp(event) {
      const target = event && event.target;
      const element = target && typeof target.closest === "function" ? target.closest(".selectable") : null;
      // a press of the control's own is no click of the user
      if (!element || !this._designer || this._selecting) return;
      const name = element.getAttribute("title") || "";
      setTimeout(() => {
        if (Util.isDestroyed(this) || !this._designer) return;
        let index = -1;
        try {
          index = rowOf(this._designer.getTemplate(), this.getElements(), name);
        } catch (e) {
          Util.logError("PdfDesigner: could not read the selected element", e);
        }
        if (index < 0) return;
        // what the user picked is what the canvas shows: the app saying the
        // same back selects nothing again
        this._picked = index;
        this.fireSelect({ index });
      }, 0);
    },

    _destroyDesigner() {
      clearTimeout(this._timer);
      clearTimeout(this._selectTimer);
      if (!this._designer) return;
      try {
        this._designer.destroy();
      } catch (e) {
        Util.logError("PdfDesigner: could not destroy the canvas", e);
      }
      this._designer = null;
    },

    _create(lib) {
      const container = this.getDomRef("canvas");
      if (!container) return;
      this._state = this._stateNow();
      this._designer = new lib.Designer({
        domContainer: container,
        template: this._template(),
        // what a row can be - the names are what the canvas calls them
        plugins: {
          Text: lib.multiVariableText,
          "Plain text": lib.text,
          Table: lib.table,
          Line: lib.line,
          Box: lib.rectangle,
          Image: lib.image,
          Barcode: lib.barcodes.code128,
          "EAN-13": lib.barcodes.ean13,
          "QR code": lib.barcodes.qrcode,
          "Data Matrix (GS1)": lib.barcodes.gs1datamatrix,
        },
        options: { lang: "en", zoomLevel: 1, sidebarOpen: false },
      });
      this._designer.onChangeTemplate((template) => this._onChange(template));
      // the container is new with every rendering, and so is its listener
      container.addEventListener("mouseup", (event) => this._onPointerUp(event));
      this._reselect();
    },

    onAfterRendering() {
      // a re-render replaced the container - the old canvas points at a
      // detached node
      this._destroyDesigner();
      Util.loadScript(this.getLibUrl(), () => library() !== undefined)
        .then(() => {
          if (Util.isDestroyed(this) || !this.getDomRef() || this._designer) return;
          const lib = library();
          if (!lib) throw new Error("the script did not set z2ui5CciPdfme");
          this._create(lib);
        })
        .catch((e) => Util.logError("PdfDesigner: the canvas could not be created", e));
    },

    exit() {
      this._destroyDesigner();
    },

    renderer: {
      apiVersion: 2,
      render(rm, control) {
        rm.openStart("div", control);
        rm.style("width", control.getWidth());
        rm.style("height", control.getHeight());
        rm.style("position", "relative");
        rm.openEnd();
        rm.openStart("div", `${control.getId()}-canvas`);
        rm.style("width", "100%");
        rm.style("height", "100%");
        rm.openEnd();
        rm.close("div");
        rm.close("div");
      },
    },

    // for tools/pdf-designer.test.mjs
    readRows,
    readColumns,
    writeColumns,
    columnShares,
    pageOf,
    plan,
    toTemplate,
    toRows,
    rowOf,
    nameOf,
  });
});
