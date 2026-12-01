// z2ui5_cci.cc.KeyPress - a key pressed while the focus is in one part of the
// page: Delete in a list, Enter in a form, F2 on a table.
//
// abap2UI5 binds a key for the whole page (the frontend action
// KEYBOARD_SHORTCUT), which is right for Ctrl+S and wrong for a key that
// means something only where the focus is: Delete bound for the page is
// taken from every input field. This control listens for a key inside one
// control - `within`, the id of a list, a table, a panel - and raises `press`
// only when the focus is there, and by default not while the user types in a
// field.
//
// It draws nothing. `keys` is a list of keys, comma separated, each as the
// browser names it (KeyboardEvent.key: Delete, Enter, F2, a, ArrowDown) with
// its modifiers before it: Ctrl+Enter, Shift+Delete. The parameter `key` of
// `press` is the entry of the list that matched, as it was written.
sap.ui.define(["sap/ui/core/Control", "z2ui5_cci/cc/Util"], (Control, Util) => {
  "use strict";

  const MODIFIERS = ["ctrl", "shift", "alt", "meta"];
  const ALIASES = { control: "ctrl", cmd: "meta", command: "meta", option: "alt", del: "delete", esc: "escape", space: " " };

  // "Ctrl+Delete, f2" -> [{ text: "Ctrl+Delete", key: "delete", ctrl: true, ... }, ...].
  // An entry without a key - modifiers only, or nothing - is left out. The
  // key "+" is written as the last part: "Ctrl++".
  function parseKeys(value) {
    const result = [];
    String(value === undefined || value === null ? "" : value)
      .split(",")
      .forEach((entry) => {
        const text = entry.trim();
        if (!text) return;
        const plus = text === "+" || text.endsWith("++");
        const parts = text
          .split("+")
          .map((part) => part.trim().toLowerCase())
          .filter((part) => part !== "")
          .map((part) => (Object.prototype.hasOwnProperty.call(ALIASES, part) ? ALIASES[part] : part));
        const keys = parts.filter((part) => !MODIFIERS.includes(part));
        if (plus) keys.push("+");
        if (keys.length === 0) return;
        const spec = { text, key: keys[keys.length - 1] };
        MODIFIERS.forEach((modifier) => {
          spec[modifier] = parts.includes(modifier);
        });
        result.push(spec);
      });
    return result;
  }

  // The entry of the list a keydown is, or undefined. The modifiers have to
  // be the same ones: Delete is not Shift+Delete.
  function match(specs, event) {
    const key = String((event && event.key) || "").toLowerCase();
    if (!key) return undefined;
    return specs.find(
      (spec) =>
        spec.key === key &&
        spec.ctrl === !!event.ctrlKey &&
        spec.shift === !!event.shiftKey &&
        spec.alt === !!event.altKey &&
        spec.meta === !!event.metaKey,
    );
  }

  // The user is typing: an input field, a text area, a select, or anything
  // the browser lets them edit.
  function isField(target) {
    if (!target || typeof target.closest !== "function") return false;
    return !!target.closest('input, textarea, select, [contenteditable=""], [contenteditable="true"]');
  }

  return Control.extend("z2ui5_cci.cc.KeyPress", {
    metadata: {
      properties: {
        // the keys, comma separated: Delete, Ctrl+Enter, F2
        keys: { type: "string", defaultValue: "" },
        // the id of the control the focus has to be in; empty: the whole page
        within: { type: "string", defaultValue: "" },
        // also while the user types in a field
        inputs: { type: "boolean", defaultValue: false },
      },
      events: {
        // one of the keys was pressed; `key` is its entry in `keys`
        press: { parameters: { key: { type: "string" } } },
      },
    },

    init() {
      this._onKeyDown = (event) => this._handle(event);
      document.addEventListener("keydown", this._onKeyDown);
    },

    exit() {
      document.removeEventListener("keydown", this._onKeyDown);
    },

    _handle(event) {
      if (Util.isDestroyed(this)) return;
      const spec = match(parseKeys(this.getKeys()), event);
      if (!spec) return;
      const target = event.target;
      if (!this.getInputs() && isField(target)) return;
      const within = this.getWithin();
      if (within) {
        // resolved at the keystroke: the view may have been drawn anew since
        const control = Util.resolveControl(this, within);
        const dom = control && control.getDomRef && control.getDomRef();
        if (!dom || !target || !dom.contains(target)) return;
      }
      // the key is the app's here: not the browser's too (Backspace would
      // leave the page in an old browser, Space would scroll it)
      event.preventDefault();
      this.firePress({ key: spec.text });
    },

    renderer: {
      apiVersion: 2,
      render(rm, control) {
        // a place in the DOM and nothing to see
        rm.openStart("span", control);
        rm.style("display", "none");
        rm.openEnd();
        rm.close("span");
      },
    },

    // for tools/key-press.test.mjs
    parseKeys,
    match,
    isField,
  });
});
