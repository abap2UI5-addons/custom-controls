// Tests for the Kanban control: app/webapp/cc/KanbanMath.js - which card
// lands in which column, where a moved row goes in the bound table, what a
// header counts and when the WIP limit is reached.
//
// What this cannot cover: the drag itself (SortableJS) and the rendering -
// those need a browser.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import test from "node:test";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");

function amd(file, dependencies = {}) {
  const source = readFileSync(join(ROOT, "app", "webapp", "cc", file), "utf8");
  let result;
  const sap = {
    ui: {
      define(names, factory) {
        result = factory(...names.map((name) => dependencies[name]));
      },
    },
  };
  // eslint-disable-next-line no-new-func
  new Function("sap", source)(sap);
  return result;
}

const M = amd("KanbanMath.js");

const COLUMNS = [
  { KEY: "A", TITLE: "Lead", LIMIT: 2 },
  { KEY: "B", TITLE: "Offer", LIMIT: 0 },
  { KEY: "C", TITLE: "Won", COLLAPSED: true },
];
const CARDS = [
  { KEY: "1", COLUMN: "A", TITLE: "one" },
  { KEY: "2", COLUMN: "B", TITLE: "two" },
  { KEY: "3", COLUMN: "A", TITLE: "three" },
  { KEY: "4", COLUMN: "X", TITLE: "nowhere" },
  { KEY: "5", COLUMN: "B", TITLE: "five" },
];
const KEYS = ["A", "B", "C"];
const keys = (rows) => rows.map((row) => `${row.KEY}${row.COLUMN}`).join(" ");

test("Kanban: a column per key, the first row wins, the title defaults to the key", () => {
  const cols = M.columns([{ KEY: "A", TITLE: "Lead", LIMIT: "3", COLLAPSED: "X" }, { KEY: "A" }, { KEY: "" }, { KEY: "B", LIMIT: -1 }]);
  assert.deepEqual(
    cols.map((c) => [c.key, c.title, c.limit, c.collapsed]),
    [
      ["A", "Lead", 3, true],
      ["B", "B", 0, false],
    ],
  );
});

test("Kanban: the board holds the cards of each column in the order of the rows", () => {
  const board = M.board(COLUMNS, [...CARDS, { KEY: "1", COLUMN: "B" }, { COLUMN: "A" }]);
  assert.deepEqual(
    board.map((c) => [c.key, c.cards.map((card) => card.key).join(","), c.count, c.load]),
    [
      ["A", "1,3", 2, "reached"],
      ["B", "2,5", 2, ""],
      ["C", "", 0, ""],
    ],
  );
  assert.equal(board[0].cards[1].row, 2);
});

test("Kanban: the WIP limit is reached at the limit and exceeded above it", () => {
  assert.equal(M.load(1, 2), "");
  assert.equal(M.load(2, 2), "reached");
  assert.equal(M.load(3, "2"), "exceeded");
  assert.equal(M.load(9, 0), "");
  assert.equal(M.countText(3, 4), "3 / 4");
  assert.equal(M.countText(3, ""), "3");
});

test("Kanban: a card moved to another column goes in front of the card at its new position", () => {
  const moved = M.move(CARDS, KEYS, "3", "B", 1);
  assert.deepEqual([moved.from, moved.to, moved.index], ["A", "B", 1]);
  assert.equal(keys(moved.rows), "1A 2B 4X 3B 5B");
  // the other rows are the same objects, the moved one a copy
  assert.equal(moved.rows[0], CARDS[0]);
  assert.notEqual(moved.rows[3], CARDS[2]);
  assert.equal(CARDS[2].COLUMN, "A");
});

test("Kanban: behind the last card of the column, at the end into an empty one", () => {
  assert.equal(keys(M.move(CARDS, KEYS, "1", "B", 9).rows), "2B 3A 4X 5B 1B");
  assert.equal(keys(M.move(CARDS, KEYS, "2", "A", 2).rows), "1A 3A 2A 4X 5B");
  const empty = M.move(CARDS, KEYS, "5", "C", 0);
  assert.equal(keys(empty.rows), "1A 2B 3A 4X 5C");
  assert.equal(empty.index, 0);
});

test("Kanban: reordered within a column, nothing for a drop where it was", () => {
  const up = M.move(CARDS, KEYS, "3", "A", 0);
  assert.equal(keys(up.rows), "3A 1A 2B 4X 5B");
  assert.deepEqual([up.from, up.to, up.index], ["A", "A", 0]);
  assert.equal(keys(M.move(CARDS, KEYS, "1", "A", 1).rows), "2B 3A 1A 4X 5B");
  assert.equal(M.move(CARDS, KEYS, "3", "A", 1), null);
  assert.equal(M.move(CARDS, KEYS, "4", "A", 0), null, "a card that is not shown");
  assert.equal(M.move(CARDS, KEYS, "1", "Z", 0), null, "a column that does not exist");
  assert.equal(M.move(CARDS, KEYS, "nope", "A", 0), null);
});

test("Kanban: the keyboard moves one step, skips a collapsed column, stops at an edge", () => {
  const board = M.board(COLUMNS, CARDS);
  assert.deepEqual(M.step(board, "3", "up"), { to: "A", index: 0 });
  assert.equal(M.step(board, "3", "down"), null);
  assert.deepEqual(M.step(board, "3", "right"), { to: "B", index: 1 });
  assert.equal(M.step(board, "1", "left"), null);
  assert.equal(M.step(board, "5", "right"), null, "C is collapsed");
  assert.deepEqual(M.step(M.board(COLUMNS, [{ KEY: "9", COLUMN: "B" }]), "9", "left"), { to: "A", index: 0 });
});

test("Kanban: a collapse is written back the way the row had it", () => {
  assert.equal(M.toggle(COLUMNS, "C")[2].COLLAPSED, false);
  assert.equal(M.toggle(COLUMNS, "A")[0].COLLAPSED, true);
  assert.equal(M.toggle([{ KEY: "A", COLLAPSED: "" }], "A")[0].COLLAPSED, "X");
  assert.equal(M.toggle([{ KEY: "A", COLLAPSED: "X" }], "A")[0].COLLAPSED, "");
  assert.equal(M.toggle(COLUMNS, "Z"), null);
  assert.equal(COLUMNS[2].COLLAPSED, true);
});

test("Kanban: tags, colours and the signature", () => {
  assert.deepEqual(M.tags(" hot, , EMEA "), ["hot", "EMEA"]);
  assert.equal(M.cssColor("var(--sapPositiveColor,#107e3e)"), "var(--sapPositiveColor,#107e3e)");
  assert.equal(M.cssColor("red;background:url(x)"), "");
  assert.equal(M.cards([{ KEY: "1", COLUMN: "A", COLOR: "red}" }], ["A"])[0].color, "");
  assert.equal(M.signature(COLUMNS, CARDS), M.signature(COLUMNS, CARDS.map((row) => ({ ...row }))));
  assert.notEqual(M.signature(COLUMNS, CARDS), M.signature(COLUMNS, M.move(CARDS, KEYS, "3", "A", 0).rows));
  assert.deepEqual(M.board(undefined, null), []);
});
