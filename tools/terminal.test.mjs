// Tests for the Terminal control: app/webapp/cc/TerminalMath.js - the line
// the user edits before Enter (typing, the cursor keys, the history, a
// paste), and the text ABAP sends back as xterm.js writes it.
//
// What this cannot cover: xterm.js itself - tools/overlay-check types into
// a terminal in Chromium and writes what comes back.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("TerminalMath");
const P = "> ";

const type = (state, ...keys) => keys.reduce((r, k) => M.key(P, r.state, k), { state });

test("Terminal: typing, the cursor and Enter", () => {
  let r = type(M.line(), "s", "t", "o", "c", "k");
  assert.equal(r.state.text, "stock");
  assert.equal(r.write, "\r\x1b[K> stock");
  r = type(r.state, "\x1b[D", "\x1b[D");
  assert.equal(r.state.cursor, 3);
  r = M.key(P, r.state, "x");
  assert.equal(r.state.text, "stoxck");
  assert.equal(r.write, "\r\x1b[K> stoxck\x1b[2D");
  r = type(r.state, "\x7f", "\x1b[3~");
  assert.equal(r.state.text, "stok");
  r = type(r.state, "\x1b[H", "z", "\x1b[F", "!");
  assert.equal(r.state.text, "zstok!");
  r = M.key(P, r.state, "\r");
  assert.equal(r.command, "zstok!");
  assert.equal(r.state.text, "");
  assert.deepEqual(r.state.history, ["zstok!"]);
  assert.ok(r.write.endsWith("\r\n"));
});

test("Terminal: the history with the arrow keys, the line typed so far kept", () => {
  let state = M.line(["stock M-4711", "orders"]);
  let r = type(state, "d", "r");
  r = M.key(P, r.state, "\x1b[A");
  assert.equal(r.state.text, "orders");
  r = M.key(P, r.state, "\x1b[A");
  assert.equal(r.state.text, "stock M-4711");
  r = M.key(P, r.state, "\x1b[A");
  assert.equal(r.state.text, "stock M-4711", "stays at the oldest");
  r = type(r.state, "\x1b[B", "\x1b[B");
  assert.equal(r.state.text, "dr", "back to what was typed");
  // an empty command and a repeat do not go into the history
  state = M.line(["orders"]);
  r = M.key(P, state, "\r");
  assert.equal(r.command, "");
  assert.deepEqual(r.state.history, ["orders"]);
  r = type(r.state, "o", "r", "d", "e", "r", "s", "\r");
  assert.deepEqual(r.state.history, ["orders"]);
  const long = M.line(Array.from({ length: 150 }, (_, i) => `c${i}`));
  assert.equal(long.history.length, M.MAX_HISTORY);
});

test("Terminal: a paste up to its first line break, control characters dropped", () => {
  let r = M.key(P, M.line(), "help\x07 me");
  assert.equal(r.state.text, "help me");
  assert.equal(r.command, undefined);
  r = M.key(P, M.line(), "stock M-4711\r\nrm -rf /\r\n");
  assert.equal(r.command, "stock M-4711");
  assert.equal(r.state.text, "");
  // an escape sequence it does not know does nothing
  r = M.key(P, M.line(), "\x1b[15~");
  assert.equal(r.state.text, "");
  assert.equal(r.write, "");
  // the line has a limit
  r = M.key(P, M.line(), "x".repeat(M.MAX_LINE + 10));
  assert.equal(r.state.text.length, M.MAX_LINE);
});

test("Terminal: Ctrl+C cancels the line, Ctrl+U clears it, Ctrl+L the screen", () => {
  let r = type(M.line(["a"]), "x", "y");
  r = M.key(P, r.state, "\x03");
  assert.ok(r.cancel);
  assert.equal(r.state.text, "");
  assert.deepEqual(r.state.history, ["a"]);
  r = type(r.state, "x", "y", "\x15");
  assert.equal(r.state.text, "");
  assert.equal(M.key(P, r.state, "\x0c").clear, true);
});

test("Terminal: what ABAP sends - line feeds as new lines, colours kept, a limit", () => {
  assert.equal(M.output("a\nb\r\nc"), "a\r\nb\r\nc");
  assert.equal(M.output("\x1b[32mOK\x1b[0m"), "\x1b[32mOK\x1b[0m");
  assert.equal(M.output(null), "");
  const big = M.output("x".repeat(M.MAX_OUTPUT + 5));
  assert.ok(big.length < M.MAX_OUTPUT + 100 && /cut after/.test(big));
  assert.ok(M.endsLine("done\n"));
  assert.ok(M.endsLine(""));
  assert.ok(!M.endsLine("done"));
});

test("Terminal: letters beyond the basic plane count as one", () => {
  const r = type(M.line(), "😀", "a", "\x1b[D", "\x7f");
  assert.equal(r.state.text, "a");
  assert.equal(r.state.cursor, 0);
});

test("Terminal: the colour of a value state, also after a reset in the text", () => {
  assert.equal(M.colour("Not found", "Error"), "\x1b[31mNot found\x1b[0m");
  assert.equal(M.colour("ok", "success"), "\x1b[32mok\x1b[0m");
  assert.equal(M.colour("plain", "None"), "plain");
  assert.equal(M.colour("plain", ""), "plain");
  assert.equal(M.colour("", "Error"), "");
  assert.equal(M.colour("a\x1b[0mb", "Warning"), "\x1b[33ma\x1b[0m\x1b[33mb\x1b[0m");
});
