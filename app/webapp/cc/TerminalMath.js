// z2ui5_cci.cc.TerminalMath - what the Terminal control decides around
// xterm.js: the line the user edits before Enter (xterm.js draws, it does
// not edit), its history, and the text ABAP sends back.
//
// xterm.js hands over what the keyboard sends - a letter, "\r" for Enter,
// "\x1b[D" for the left arrow, a whole text when something is pasted. key( )
// turns that into the line as it is now, what to write to show it, and the
// command when Enter was pressed.
//
// Pure: no DOM, no library. tools/terminal.test.mjs checks it in Node.
sap.ui.define([], () => {
  "use strict";

  const MAX_LINE = 4096;
  const MAX_HISTORY = 100;
  // what one roundtrip may write: more is cut, with a note
  const MAX_OUTPUT = 1024 * 1024;

  const KEYS = {
    "\r": "enter",
    "\n": "enter",
    "\x7f": "backspace",
    "\b": "backspace",
    "\x1b[3~": "delete",
    "\x1b[D": "left",
    "\x1bOD": "left",
    "\x1b[C": "right",
    "\x1bOC": "right",
    "\x1b[A": "up",
    "\x1bOA": "up",
    "\x1b[B": "down",
    "\x1bOB": "down",
    "\x1b[H": "home",
    "\x1bOH": "home",
    "\x1b[1~": "home",
    "\x01": "home",
    "\x1b[F": "end",
    "\x1bOF": "end",
    "\x1b[4~": "end",
    "\x05": "end",
    "\x03": "cancel",
    "\x15": "clear",
    "\x0c": "screen",
  };

  /** A new line: empty, with the history given (oldest first). */
  function line(history = []) {
    return { text: "", cursor: 0, history: history.slice(-MAX_HISTORY), index: -1, draft: "" };
  }

  // what the user may type into the line: no control characters
  const printable = (text) => Array.from(text).filter((c) => c >= " " && c !== "\x7f");

  /** What shows the line: back to its start, the prompt, the text, the cursor where it is. */
  function draw(prompt, state) {
    const back = Array.from(state.text).length - state.cursor;
    return `\r\x1b[K${prompt}${state.text}${back > 0 ? `\x1b[${back}D` : ""}`;
  }

  /**
   * The line after `data` from xterm.js. Returns { state, write, command,
   * cancel, clear }: the line now, what to write to the terminal, the
   * command when Enter was pressed (the text, also when empty - undefined
   * else), cancel after Ctrl+C, clear after Ctrl+L.
   */
  function key(prompt, state, data) {
    const s = { ...state, history: state.history.slice() };
    const chars = Array.from(s.text);
    const result = { state: s, write: "", command: undefined, cancel: false, clear: false };
    const name = KEYS[data];
    const redraw = () => {
      s.text = chars.join("");
      result.write = draw(prompt, s);
    };
    if (!name) {
      // typed or pasted text: up to the first line break, which submits
      const breakAt = data.search(/[\r\n]/);
      const text = printable(breakAt < 0 ? data : data.slice(0, breakAt));
      const room = Math.max(0, MAX_LINE - chars.length);
      if (data.startsWith("\x1b") && breakAt < 0) return result;
      chars.splice(s.cursor, 0, ...text.slice(0, room));
      s.cursor += Math.min(text.length, room);
      redraw();
      if (breakAt >= 0) return submit(s, result);
      return result;
    }
    switch (name) {
      case "enter":
        return submit(s, result);
      case "backspace":
        if (s.cursor > 0) {
          chars.splice(s.cursor - 1, 1);
          s.cursor -= 1;
          redraw();
        }
        return result;
      case "delete":
        if (s.cursor < chars.length) {
          chars.splice(s.cursor, 1);
          redraw();
        }
        return result;
      case "left":
        if (s.cursor > 0) {
          s.cursor -= 1;
          result.write = "\x1b[D";
        }
        return result;
      case "right":
        if (s.cursor < chars.length) {
          s.cursor += 1;
          result.write = "\x1b[C";
        }
        return result;
      case "home":
        s.cursor = 0;
        redraw();
        return result;
      case "end":
        s.cursor = chars.length;
        redraw();
        return result;
      case "up":
      case "down": {
        if (!s.history.length) return result;
        if (s.index < 0) {
          if (name === "down") return result;
          s.draft = s.text;
          s.index = s.history.length - 1;
        } else if (name === "up") {
          s.index = Math.max(0, s.index - 1);
        } else if (s.index >= s.history.length - 1) {
          s.index = -1;
        } else {
          s.index += 1;
        }
        const text = s.index < 0 ? s.draft : s.history[s.index];
        chars.splice(0, chars.length, ...Array.from(text));
        s.cursor = chars.length;
        redraw();
        return result;
      }
      case "cancel":
        result.write = "^C\r\n";
        result.cancel = true;
        result.state = { ...line(s.history) };
        return result;
      case "clear":
        chars.splice(0, chars.length);
        s.cursor = 0;
        redraw();
        return result;
      case "screen":
        result.clear = true;
        return result;
      default:
        return result;
    }
  }

  // Enter: the command, into the history unless empty or the same as the last
  function submit(s, result) {
    const command = s.text;
    const history = s.history.slice();
    if (command.trim() && history[history.length - 1] !== command) history.push(command);
    result.command = command;
    result.write += "\r\n";
    result.state = line(history);
    return result;
  }

  /**
   * The text ABAP sends as xterm.js writes it: a lone line feed as a new
   * line, at most MAX_OUTPUT characters. Escape sequences stay - colours,
   * bold - they are drawn, not run.
   */
  function output(value) {
    let text = String(value ?? "");
    let cut = "";
    if (text.length > MAX_OUTPUT) {
      text = text.slice(0, MAX_OUTPUT);
      cut = `\r\n\x1b[2m... cut after ${MAX_OUTPUT} characters\x1b[0m`;
    }
    return text.replace(/\r?\n/g, "\r\n") + cut;
  }

  // the value states as the colours of xterm.js, which the control sets
  // from the theme: red, green, yellow, blue
  const STATES = { error: "31", success: "32", warning: "33", information: "34" };

  /** The text in the colour of a value state; None or anything else: as it is. */
  function colour(text, state) {
    const code = STATES[String(state ?? "").trim().toLowerCase()];
    if (!code || !text) return text;
    // the colour again after every reset in the text
    return `\x1b[${code}m${text.replace(/\x1b\[0?m/g, `$&\x1b[${code}m`)}\x1b[0m`;
  }

  /** Whether text ends a line - else the prompt goes on a line of its own. */
  function endsLine(text) {
    return !text || /\n$/.test(text);
  }

  return { MAX_HISTORY, MAX_LINE, MAX_OUTPUT, colour, draw, endsLine, key, line, output };
});
