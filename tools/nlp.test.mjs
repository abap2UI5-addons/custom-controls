// Tests for the Nlp control: app/webapp/cc/NlpMath.js - the kinds and the
// patterns an app passes, the rows of entities and words, the pieces the
// text is drawn in and the comparison that keeps the control from firing
// for the rows ABAP sends back - run against compromise and its dates plugin
// of node_modules, loaded as the browser loads them: the UMD builds in a
// context of their own, setting `nlp` and `compromiseDates`.
//
// What this cannot cover: the drawing, the press on a mark and the
// roundtrip - the demo z2ui5_cl_cci_sample_55 on the web/ site does that.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import vm from "node:vm";
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const LIBS = JSON.parse(readFileSync(join(ROOT, "tools", "libs.json"), "utf8")).entries;
const M = loadModule("NlpMath");

// the file tools/libs.json vendors for an entry, out of node_modules
function build(key) {
  const entry = LIBS.find((e) => e.key === key);
  return readFileSync(join(ROOT, "node_modules", entry.package, entry.file), "utf8");
}

function compromise({ dates = true } = {}) {
  const context = {};
  context.self = context;
  context.globalThis = context;
  vm.createContext(context);
  vm.runInContext(build("compromise"), context);
  if (dates) {
    vm.runInContext(build("compromiseDates"), context);
    context.nlp.plugin(context.compromiseDates);
  }
  return context.nlp;
}

const nlp = compromise();
const ORDER =
  "Hello Mr. Brooks,\n\nplease deliver 20 pallets of concrete and 4 tons of sand to our site in Denver on Friday, January 15. " +
  "We agreed on a total of $4,500 with a 12% discount.\n\nCall me at (303) 555-0147 or write to jane.doe@example.com.\n\n" +
  "Best regards,\nJane Doe\nSummit Builders Inc.";
const ITEM = { NAME: "Item", MATCH: "[<qty>#Value] [<unit>(#Plural|#Unit)] of [<material>#Noun+]" };

const run = (text, options = {}) =>
  M.analyze(nlp, text, { kinds: M.kinds(""), today: "2026-12-20", timezone: "Europe/Berlin", ...options });
const of = (rows, kind) => rows.filter((r) => r.KIND === kind);

test("Nlp: the kinds from a comma separated list - any case, unknown ones left out, empty is all", () => {
  assert.deepEqual(M.kinds(" money, DATE ,nonsense"), ["Date", "Money"]);
  assert.deepEqual(M.kinds(""), M.KIND_NAMES);
  assert.deepEqual(M.kinds(undefined), M.KIND_NAMES);
  assert.deepEqual(M.kinds("nonsense"), []);
});

test("Nlp: the patterns of the app - a name of a word, a match, once each", () => {
  const { patterns, errors } = M.patterns([
    ITEM,
    { name: "Second", match: "#Noun" },
    { NAME: "Item", MATCH: "#Verb" },
    { NAME: "with space", MATCH: "#Noun" },
    { NAME: "Money", MATCH: "#Noun" },
    { NAME: "Empty", MATCH: "" },
    { NAME: "", MATCH: "" },
    null,
  ]);
  assert.deepEqual(
    patterns.map((p) => p.name),
    ["Item", "Second"],
  );
  assert.equal(patterns[0].match, ITEM.MATCH);
  assert.equal(errors.length, 3);
  assert.match(errors.join("\n"), /'with space' is not a word/);
  assert.match(errors.join("\n"), /'Money' is the name of a kind/);
  assert.match(errors.join("\n"), /'Empty' has no match/);
  assert.deepEqual(M.patterns("not a table"), { patterns: [], errors: [] });
});

test("Nlp: the entities of an order e-mail, with their place in the text", () => {
  const { entities, errors } = run(ORDER);
  assert.deepEqual(errors, []);
  const texts = (kind) => of(entities, kind).map((e) => e.TEXT);
  assert.deepEqual(texts("Person"), ["Mr. Brooks", "Jane Doe"]);
  assert.deepEqual(texts("Place"), ["Denver"]);
  assert.deepEqual(texts("Organization"), ["Summit Builders Inc"]);
  assert.deepEqual(texts("Money"), ["$4,500"]);
  assert.deepEqual(texts("Percent"), ["12%"]);
  assert.deepEqual(texts("Phone"), ["(303) 555-0147"]);
  assert.deepEqual(texts("Email"), ["jane.doe@example.com"]);
  // TEXT is the text at OFFSET, without the punctuation after it
  entities.forEach((e) => assert.equal(ORDER.slice(e.OFFSET, e.OFFSET + e.LENGTH), e.TEXT));
  // sorted by place, INDEX counted per kind
  assert.deepEqual(
    entities.map((e) => e.OFFSET),
    entities.map((e) => e.OFFSET).sort((a, b) => a - b),
  );
  assert.deepEqual(
    of(entities, "Person").map((e) => e.INDEX),
    [1, 2],
  );
  // every row has every field ABAP knows, and only those
  entities.forEach((e) => assert.deepEqual(Object.keys(e), M.ENTITY_KEYS));
});

test("Nlp: amounts, percentages and numbers carry their value; a number inside another kind is not one of its own", () => {
  const { entities } = run(ORDER);
  assert.equal(of(entities, "Money")[0].NUMBER, "4500");
  assert.equal(of(entities, "Money")[0].NORMAL, "$4500");
  assert.equal(of(entities, "Percent")[0].NUMBER, "12");
  assert.deepEqual(
    of(entities, "Number").map((e) => e.TEXT),
    ["20", "4"],
  );
  // the 15 of the date, the 4,500 of the amount, the digits of the phone
  // number are not numbers
  of(entities, "Number").forEach((n) => assert.ok(!entities.some((o) => o.KIND !== "Number" && n.OFFSET >= o.OFFSET && n.OFFSET < o.OFFSET + o.LENGTH)));
  assert.equal(M.numberText(2.4), "2.4");
  assert.equal(M.numberText(1e21), "1000000000000000000000");
  assert.equal(M.numberText(1e-7), "0.0000001");
  assert.equal(M.numberText(Number.NaN), "");
});

test("Nlp: a date as its first and last moment, counted from today, in the time zone given", () => {
  const { entities } = run("Please deliver it next Friday, or at the latest on January 15.");
  const dates = of(entities, "Date");
  assert.equal(dates.length, 2);
  assert.equal(dates[0].TEXT, "next Friday");
  assert.match(dates[0].START, /^2026-12-25T00:00:00\.000\+01:00$/);
  assert.match(dates[0].END, /^2026-12-25T23:59:59\.999\+01:00$/);
  assert.match(dates[1].START, /^2027-01-15/);
  // another today, another tomorrow
  const later = run("tomorrow", { today: "2027-03-01" });
  assert.match(of(later.entities, "Date")[0].START, /^2027-03-02/);
});

test("Nlp: without the dates plugin Date is an error, the other kinds still come", () => {
  const plain = compromise({ dates: false });
  const { entities, errors } = M.analyze(plain, ORDER, { kinds: M.kinds("") });
  assert.equal(of(entities, "Date").length, 0);
  assert.equal(of(entities, "Place").length, 1);
  assert.match(errors.join("\n"), /dates plugin/);
  // asked only for what needs no plugin: no error
  assert.deepEqual(M.analyze(plain, ORDER, { kinds: M.kinds("Place") }).errors, []);
});

test("Nlp: only the kinds asked for", () => {
  const { entities } = run(ORDER, { kinds: M.kinds("Place,Money") });
  assert.deepEqual([...new Set(entities.map((e) => e.KIND))].sort(), ["Money", "Place"]);
});

test("Nlp: a pattern gives a row per hit and a row per named group, with the INDEX of its hit", () => {
  const { entities } = run(ORDER, { patterns: M.patterns([ITEM]).patterns });
  assert.deepEqual(
    of(entities, "Item").map((e) => [e.TEXT, e.NUMBER, e.INDEX]),
    [
      ["20 pallets of concrete", "20", 1],
      ["4 tons of sand", "4", 2],
    ],
  );
  assert.deepEqual(
    ["qty", "unit", "material"].map((g) => of(entities, `Item.${g}`).map((e) => [e.TEXT, e.INDEX])),
    [
      [
        ["20", 1],
        ["4", 2],
      ],
      [
        ["pallets", 1],
        ["tons", 2],
      ],
      [
        ["concrete", 1],
        ["sand", 2],
      ],
    ],
  );
  assert.equal(of(entities, "Item.qty")[0].NUMBER, "20");
});

test("Nlp: a pattern that finds nothing gives no rows and no error", () => {
  const { entities, errors } = run(ORDER, { patterns: M.patterns([{ NAME: "Nothing", MATCH: "#Plural of #Plural of #Plural" }]).patterns });
  assert.equal(of(entities, "Nothing").length, 0);
  assert.deepEqual(errors, []);
});

test("Nlp: the words with their root, their tags and their sentence - only when asked for", () => {
  assert.deepEqual(run(ORDER).terms, []);
  const { terms } = run("We shipped 20 pallets. Thanks!", { terms: true });
  assert.deepEqual(
    terms.map((t) => [t.TEXT, t.ROOT, t.SENTENCE]),
    [
      ["We", "we", 1],
      ["shipped", "ship", 1],
      ["20", "20", 1],
      ["pallets", "pallet", 1],
      ["Thanks", "thank", 2],
    ],
  );
  assert.match(terms[3].TAGS, /\bPlural\b/);
  terms.forEach((t) => assert.deepEqual(Object.keys(t), M.TERM_KEYS));
});

test("Nlp: an empty text gives nothing, a text that is too long an error and nothing", () => {
  assert.deepEqual(run(""), { entities: [], terms: [], errors: [] });
  assert.deepEqual(run("   \n "), { entities: [], terms: [], errors: [] });
  const long = run("a ".repeat(M.MAX_LENGTH));
  assert.deepEqual(long.entities, []);
  assert.match(long.errors[0], /longer than 20000/);
});

test("Nlp: the pieces of the text - every character once, overlapping marks decided", () => {
  const { entities } = run(ORDER, { patterns: M.patterns([ITEM]).patterns });
  const pieces = M.pieces(ORDER, entities);
  assert.equal(pieces.map((p) => p.text).join(""), ORDER);
  const marked = pieces.filter((p) => p.entity).map((p) => `${p.entity.KIND}:${p.text}`);
  // the hit of the pattern wins over the number in it, its groups are not
  // marked
  assert.ok(marked.includes("Item:20 pallets of concrete"));
  assert.ok(!marked.some((m) => m.startsWith("Number:20") || m.startsWith("Item.")));
  assert.ok(marked.includes("Money:$4,500"));
  // rows that do not fit the text are left out
  assert.deepEqual(M.pieces("short", [{ KIND: "Place", OFFSET: 3, LENGTH: 10 }]), [{ text: "short", entity: null }]);
  assert.deepEqual(M.pieces("", entities), []);
});

test("Nlp: the rows ABAP sends back compare equal to the rows the control wrote", () => {
  const { entities } = run(ORDER);
  // as abap2UI5 sends them: the same names, numbers of type i as numbers,
  // strings as strings - or written by hand in lower case
  const back = JSON.parse(JSON.stringify(entities));
  assert.equal(M.canonical(back, M.ENTITY_KEYS), M.canonical(entities, M.ENTITY_KEYS));
  const lower = entities.map((e) => Object.fromEntries(Object.entries(e).map(([k, v]) => [k.toLowerCase(), String(v)])));
  assert.equal(M.canonical(lower, M.ENTITY_KEYS), M.canonical(entities, M.ENTITY_KEYS));
  back[0].TEXT = "changed";
  assert.notEqual(M.canonical(back, M.ENTITY_KEYS), M.canonical(entities, M.ENTITY_KEYS));
  assert.equal(M.canonical(null, M.ENTITY_KEYS), "[]");
  assert.equal(M.canonical([], M.ENTITY_KEYS), M.canonical(undefined, M.ENTITY_KEYS));
});

test("Nlp: a colour slot per kind - fixed for the kinds, in order for the patterns", () => {
  const slots = M.KIND_NAMES.map((k) => M.slot(k, []));
  assert.equal(new Set(slots).size, slots.length);
  slots.forEach((s) => assert.ok(s >= 1 && s <= 20));
  const first = M.slot("Item", ["Item", "Other"]);
  const second = M.slot("Other", ["Item", "Other"]);
  assert.notEqual(first, second);
  assert.ok(!slots.includes(first) && !slots.includes(second));
});
