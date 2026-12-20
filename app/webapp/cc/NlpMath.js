// z2ui5_cci.cc.NlpMath - what the Nlp control decides around compromise:
// which kinds of entity a text is searched for, the patterns of the app, the
// entities and the words of a text as rows ABAP reads without parsing
// anything, and the pieces the text is drawn in.
//
// Pure: no DOM, no library of its own - compromise is handed in as `nlp`.
// tools/nlp.test.mjs runs it in Node against the compromise of
// node_modules, loaded the way the browser loads it.
sap.ui.define([], () => {
  "use strict";

  // a longer text is not analysed: compromise is fast, but a whole document
  // on every change would hold up the page
  const MAX_LENGTH = 20000;
  // at most this many patterns of the app, and this long each
  const MAX_PATTERNS = 50;
  const MAX_PATTERN_LENGTH = 500;

  // The kinds compromise finds by itself, in the order a text is marked:
  // where two overlap, the earlier one wins. `method` is the method of a
  // compromise document that finds them; `numeric`: the row carries the
  // number in it.
  const KINDS = [
    { kind: "Date", method: "dates" },
    { kind: "Money", method: "money", numeric: true },
    { kind: "Percent", method: "percentages", numeric: true },
    { kind: "Email", method: "emails" },
    { kind: "Url", method: "urls" },
    { kind: "Phone", method: "phoneNumbers" },
    { kind: "Person", method: "people" },
    { kind: "Organization", method: "organizations" },
    { kind: "Place", method: "places" },
    { kind: "Number", method: "numbers", numeric: true },
  ];
  const KIND_NAMES = KINDS.map((k) => k.kind);

  // the fields of an entity row and of a word row, as ABAP names them
  const ENTITY_KEYS = ["KIND", "TEXT", "NORMAL", "OFFSET", "LENGTH", "NUMBER", "START", "END", "INDEX"];
  const TERM_KEYS = ["TEXT", "NORMAL", "ROOT", "TAGS", "SENTENCE", "OFFSET", "LENGTH"];

  // a pattern name: a word, as it ends up in the KIND of its rows
  const NAME = /^[A-Za-z][A-Za-z0-9_]{0,39}$/;

  /** The field of a row ABAP sent (NAME) or a hand-written one (name). */
  const field = (row, key) => (row ? (row[key] ?? row[key.toLowerCase()]) : undefined);

  /**
   * The kinds to look for, from a comma separated list - `Date,Money`, any
   * case; unknown names are left out. Empty: every kind.
   */
  function kinds(text) {
    const asked = String(text ?? "")
      .split(",")
      .map((k) => k.trim().toLowerCase())
      .filter(Boolean);
    if (!asked.length) return KIND_NAMES.slice();
    return KIND_NAMES.filter((k) => asked.includes(k.toLowerCase()));
  }

  /**
   * The patterns of the app, from rows [{ NAME, MATCH }]: a match in the
   * syntax of compromise (`#Value #Plural of #Noun+`). Rows without a valid
   * name or a match are left out, a name used twice counts once.
   * Returns { patterns: [{ name, match }], errors: [message] }.
   */
  function patterns(rows) {
    const out = [];
    const errors = [];
    if (!Array.isArray(rows)) return { patterns: out, errors };
    rows.forEach((row, i) => {
      const name = String(field(row, "NAME") ?? "").trim();
      const match = String(field(row, "MATCH") ?? "").trim();
      if (!name && !match) return;
      if (!NAME.test(name)) {
        errors.push(`pattern ${i + 1}: the name '${name}' is not a word of letters, digits and _`);
        return;
      }
      if (KIND_NAMES.includes(name)) {
        errors.push(`pattern ${i + 1}: '${name}' is the name of a kind of its own`);
        return;
      }
      if (!match) {
        errors.push(`pattern ${i + 1}: '${name}' has no match`);
        return;
      }
      if (match.length > MAX_PATTERN_LENGTH) {
        errors.push(`pattern ${i + 1}: '${name}' is longer than ${MAX_PATTERN_LENGTH} characters`);
        return;
      }
      if (out.some((p) => p.name === name)) return;
      if (out.length >= MAX_PATTERNS) {
        errors.push(`at most ${MAX_PATTERNS} patterns, '${name}' and those after it are left out`);
        return;
      }
      out.push({ name, match });
    });
    return { patterns: out, errors };
  }

  /** The span of a match of compromise in the text: from its first word to its last, without the punctuation around them. */
  function span(json) {
    const terms = (json && json.terms) || [];
    if (!terms.length || !terms[0].offset) return null;
    const first = terms[0].offset;
    const last = terms[terms.length - 1].offset;
    const end = last.start + last.length;
    return end > first.start ? { offset: first.start, length: end - first.start } : null;
  }

  const overlaps = (a, b) => a.OFFSET < b.OFFSET + b.LENGTH && b.OFFSET < a.OFFSET + a.LENGTH;
  const inside = (inner, outer) => inner.OFFSET >= outer.OFFSET && inner.OFFSET + inner.LENGTH <= outer.OFFSET + outer.LENGTH;

  /** A number as ABAP reads it into a packed or decfloat field: digits, a point, a minus in front. */
  function numberText(value) {
    if (typeof value !== "number" || !Number.isFinite(value)) return "";
    const text = String(value);
    if (!/e/i.test(text)) return text;
    // 1e21 and above: the integer written out; 1e-7 and below: as decimals
    if (Number.isInteger(value)) return BigInt(value).toString();
    return value.toFixed(20).replace(/\.?0+$/, "");
  }

  function row(kind, text, json, normal) {
    const where = span(json);
    if (!where) return null;
    return {
      KIND: kind,
      TEXT: text.slice(where.offset, where.offset + where.length),
      // compromise's normal text keeps the punctuation after the last word
      NORMAL: String(normal ?? "")
        .trim()
        .replace(/[.,;:!?]+$/, ""),
      OFFSET: where.offset,
      LENGTH: where.length,
      NUMBER: "",
      START: "",
      END: "",
      INDEX: 0,
    };
  }

  /** The matches of a view of compromise as JSON, each with its words' offsets and its normal text. */
  const jsonOf = (view) => view.json({ offset: true, normal: true, terms: { offset: true } });

  /**
   * The text analysed by compromise (`nlp`, with the dates plugin when
   * Date is asked for). options: kinds (list of kinds()), patterns (of
   * patterns()), today (YYYY-MM-DD, empty: today), timezone (IANA, empty:
   * compromise's), terms (the words too).
   * Returns { entities, terms, errors }.
   */
  function analyze(nlp, value, options = {}) {
    const text = String(value ?? "");
    const errors = [];
    if (text.length > MAX_LENGTH) {
      return { entities: [], terms: [], errors: [`the text is longer than ${MAX_LENGTH} characters and is not analysed`] };
    }
    if (!text.trim()) return { entities: [], terms: [], errors };
    const asked = options.kinds || KIND_NAMES;
    const doc = nlp(text);

    // every number of the text with its value, for the rows that carry one
    const numbers = [];
    jsonOf(doc.numbers()).forEach((json) => {
      const where = span(json);
      const num = json.number && json.number.num;
      if (where && typeof num === "number") numbers.push({ OFFSET: where.offset, LENGTH: where.length, num });
    });
    const firstNumber = (entity) => {
      const hit = numbers.find((n) => overlaps(n, entity));
      return hit ? numberText(hit.num) : "";
    };

    let entities = [];
    KINDS.forEach(({ kind, method, numeric }) => {
      if (!asked.includes(kind)) return;
      if (typeof doc[method] !== "function") {
        errors.push(kind === "Date" ? "Date: the dates plugin of compromise is not loaded" : `${kind}: compromise has no ${method}( )`);
        return;
      }
      let view;
      let dates = [];
      try {
        if (kind === "Date") {
          const opts = {};
          if (options.today) opts.today = options.today;
          if (options.timezone) opts.timezone = options.timezone;
          view = doc.dates(opts);
          dates = view.get();
        } else {
          view = doc[method]();
        }
      } catch (e) {
        errors.push(`${kind}: ${e && e.message ? e.message : e}`);
        return;
      }
      jsonOf(view).forEach((json, i) => {
        const entity = row(kind, text, json, json.normal);
        if (!entity) return;
        if (numeric) entity.NUMBER = firstNumber(entity);
        if (kind === "Date" && dates[i]) {
          entity.START = String(dates[i].start ?? "");
          entity.END = String(dates[i].end ?? "");
        }
        entities.push(entity);
      });
    });

    // a number that is part of a date, an amount, a phone number - it is
    // that, not a number of its own
    entities = entities.filter((e) => e.KIND !== "Number" || !entities.some((o) => o.KIND !== "Number" && overlaps(e, o)));

    (options.patterns || []).forEach(({ name, match }) => {
      let view;
      try {
        view = doc.match(match);
      } catch (e) {
        errors.push(`${name}: ${e && e.message ? e.message : e}`);
        return;
      }
      const hits = [];
      jsonOf(view).forEach((json) => {
        const entity = row(name, text, json, json.normal);
        if (!entity) return;
        entity.NUMBER = firstNumber(entity);
        hits.push(entity);
        entities.push(entity);
      });
      // the named groups of the match - [<qty>#Value] - as rows of their
      // own, KIND pattern.group, with the INDEX of the hit they are part of
      let groups = {};
      try {
        groups = view.groups() || {};
      } catch (e) {
        groups = {};
      }
      Object.keys(groups).forEach((group) => {
        if (!NAME.test(group)) return;
        jsonOf(groups[group]).forEach((json) => {
          const entity = row(`${name}.${group}`, text, json, json.normal);
          if (!entity) return;
          const hit = hits.find((h) => inside(entity, h));
          if (!hit) return;
          entity.NUMBER = firstNumber(entity);
          entity._hit = hit;
          entities.push(entity);
        });
      });
    });

    // the same kind at the same place once
    const seen = new Set();
    entities = entities.filter((e) => {
      const key = `${e.KIND}\u0000${e.OFFSET}\u0000${e.LENGTH}`;
      if (seen.has(key)) return false;
      seen.add(key);
      return true;
    });

    entities.sort((a, b) => a.OFFSET - b.OFFSET || b.LENGTH - a.LENGTH || a.KIND.localeCompare(b.KIND));
    // INDEX: the first, second, ... entity of its kind; a group row the
    // INDEX of its hit
    const counts = {};
    entities.forEach((e) => {
      if (e._hit) return;
      counts[e.KIND] = (counts[e.KIND] || 0) + 1;
      e.INDEX = counts[e.KIND];
    });
    entities.forEach((e) => {
      if (!e._hit) return;
      e.INDEX = e._hit.INDEX;
      delete e._hit;
    });

    const terms = [];
    if (options.terms) {
      if (typeof doc.compute === "function") doc.compute("root");
      doc.json({ offset: true, terms: { offset: true } }).forEach((sentence, s) => {
        (sentence.terms || []).forEach((term) => {
          if (!term.offset) return;
          terms.push({
            TEXT: String(term.text ?? ""),
            NORMAL: String(term.normal ?? ""),
            ROOT: String(term.root || term.normal || ""),
            TAGS: (term.tags || []).join(" "),
            SENTENCE: s + 1,
            OFFSET: term.offset.start,
            LENGTH: term.offset.length,
          });
        });
      });
    }

    return { entities, terms, errors };
  }

  /**
   * The text in pieces to draw: [{ text, entity }] - entity the row a piece
   * is marked with, or null. Where marks overlap, a pattern wins over a kind
   * of compromise, the kinds win in the order of KINDS, and a longer mark
   * over a shorter one. The groups of a pattern are not marked.
   */
  function pieces(value, entities) {
    const text = String(value ?? "");
    const rank = (e) => {
      const i = KIND_NAMES.indexOf(e.KIND);
      return i < 0 ? -1 : i;
    };
    const marks = [];
    (entities || [])
      .filter((e) => e && !String(e.KIND).includes(".") && e.LENGTH > 0)
      .slice()
      .sort((a, b) => rank(a) - rank(b) || b.LENGTH - a.LENGTH || a.OFFSET - b.OFFSET)
      .forEach((e) => {
        if (e.OFFSET < 0 || e.OFFSET + e.LENGTH > text.length) return;
        if (!marks.some((m) => overlaps(m, e))) marks.push(e);
      });
    marks.sort((a, b) => a.OFFSET - b.OFFSET);
    const out = [];
    let at = 0;
    marks.forEach((m) => {
      if (m.OFFSET > at) out.push({ text: text.slice(at, m.OFFSET), entity: null });
      out.push({ text: text.slice(m.OFFSET, m.OFFSET + m.LENGTH), entity: m });
      at = m.OFFSET + m.LENGTH;
    });
    if (at < text.length) out.push({ text: text.slice(at), entity: null });
    return out;
  }

  /**
   * Rows reduced to the given fields as text, as JSON - the same for what
   * the control computed and for what ABAP sent back of it, whatever the
   * case of the keys and whether a number came as a number or a text.
   */
  function canonical(rows, keys) {
    if (!Array.isArray(rows)) return "[]";
    return JSON.stringify(rows.map((r) => keys.map((k) => String(field(r, k) ?? ""))));
  }

  // The colour slot of the theme's legend colours (1 to 20) for each kind,
  // picked so that kinds next to each other in a text look apart: Date
  // yellow, Money green, Percent pink, Email dark red, Url dark blue, Phone
  // blue, Person teal, Organization purple, Place magenta, Number grey. The
  // patterns take the rest, in their order.
  const SLOTS = { Date: 1, Money: 8, Percent: 3, Email: 4, Url: 16, Phone: 6, Person: 7, Organization: 10, Place: 5, Number: 9 };
  const PATTERN_SLOTS = [2, 15, 18, 13, 17, 20, 12, 14, 19, 11];

  /** The colour slot (1 to 20) of a kind: fixed for the kinds of compromise, the patterns in their order. */
  function slot(kind, patternNames) {
    if (SLOTS[kind]) return SLOTS[kind];
    const p = (patternNames || []).indexOf(kind);
    return PATTERN_SLOTS[(p < 0 ? 0 : p) % PATTERN_SLOTS.length];
  }

  return {
    ENTITY_KEYS,
    KIND_NAMES,
    MAX_LENGTH,
    MAX_PATTERNS,
    TERM_KEYS,
    analyze,
    canonical,
    kinds,
    numberText,
    patterns,
    pieces,
    slot,
  };
});
