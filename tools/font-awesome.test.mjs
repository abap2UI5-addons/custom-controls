// Tests for FontAwesome.js: that the icons which ship with the repository are
// put into the IconPool, which font directory an app's own collections are
// registered with, and when the stylesheet is skipped.
//
// The UI5 constructor runs init( ) first and applies the settings afterwards,
// and sap.ui.core.IconPool keeps the FIRST registration of a collection. So
// registering too early pins the default font directory for good. The stubs
// below reproduce exactly those two facts.
import { readFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import assert from "node:assert/strict";
import test from "node:test";

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const CSS = "lib/fontawesome.css";

function load() {
  const pool = new Map();
  const styles = [];
  const icons = [];
  const IconPool = {
    addIcon(name, collection, info) {
      icons.push({ name, collection, ...info });
    },
    registerFont(config) {
      // IconPool warns and keeps what is there
      if (!pool.has(config.collectionName)) pool.set(config.collectionName, config.fontURI);
    },
  };

  // a ManagedObject in miniature: defaults, init( ), then the settings
  // through their setters, in the order given
  function Control() {}
  Control.prototype.applySettings = function applySettings(settings = {}) {
    for (const [name, value] of Object.entries(settings)) {
      this[`set${name.charAt(0).toUpperCase()}${name.slice(1)}`](value);
    }
    return this;
  };
  Control.extend = (name, def) => {
    const properties = def.metadata.properties;
    function Sub(settings) {
      this._props = Object.fromEntries(Object.entries(properties).map(([k, v]) => [k, v.defaultValue]));
      this.init?.();
      this.applySettings(settings);
    }
    Sub.prototype = Object.create(Control.prototype);
    Sub.prototype.setProperty = function setProperty(name, value) {
      this._props[name] = value;
    };
    for (const key of Object.keys(properties)) {
      const cap = key.charAt(0).toUpperCase() + key.slice(1);
      Sub.prototype[`get${cap}`] = function get() {
        return this._props[key];
      };
      Sub.prototype[`set${cap}`] = function set(value) {
        this.setProperty(key, value);
        return this;
      };
    }
    Object.assign(Sub.prototype, def);
    return Sub;
  };

  const Util = {
    toList: (val) => String(val || "").split(",").map((s) => s.trim()).filter(Boolean),
    logError: () => {},
    loadStyle: (url) => {
      styles.push(url);
      return Promise.resolve();
    },
  };
  const LibUrls = { fontAwesomeCss: CSS };
  const Icons = {
    "fa-solid": { family: "fa-solid-900", icons: "heart:f004,home:f015,house:f015" },
    "fa-regular": { family: "fa-regular-400", icons: "heart:f004" },
    "fa-brands": { family: "fa-brands-400", icons: "github:f09b" },
  };

  const source = readFileSync(join(ROOT, "app", "webapp", "cc", "FontAwesome.js"), "utf8");
  let FontAwesome;
  const sap = {
    ui: {
      define(names, factory) {
        const deps = {
          "sap/ui/core/Control": Control,
          "sap/ui/core/IconPool": IconPool,
          "z2ui5_cci/cc/Util": Util,
          "z2ui5_cci/cc/LibUrls": LibUrls,
          "z2ui5_cci/cc/FontAwesomeIcons": Icons,
        };
        FontAwesome = factory(...names.map((name) => deps[name]));
      },
    },
  };
  // eslint-disable-next-line no-new-func
  new Function("sap", source)(sap);
  return { FontAwesome, pool, styles, icons };
}

test("without settings the icons that ship are put into the pool, each with the family of its collection", () => {
  const { FontAwesome, pool, icons, styles } = load();
  new FontAwesome();
  assert.deepEqual(
    icons.map((icon) => `${icon.collection}/${icon.name} ${icon.fontFamily} ${icon.content}`),
    [
      "fa-solid/heart fa-solid-900 f004",
      "fa-solid/home fa-solid-900 f015",
      "fa-solid/house fa-solid-900 f015",
      "fa-regular/heart fa-regular-400 f004",
      "fa-brands/github fa-brands-400 f09b",
    ],
  );
  // nothing is registered with a font directory...
  assert.equal(pool.size, 0);
  // ...the fonts are in the stylesheet, which is asked for at once
  assert.deepEqual(styles, [CSS]);
});

test("a second control, and a re-render, add nothing twice", () => {
  const { FontAwesome, icons } = load();
  new FontAwesome().onAfterRendering();
  new FontAwesome();
  assert.equal(icons.length, 5);
});

test("collections narrows what is added", () => {
  const { FontAwesome, icons } = load();
  new FontAwesome({ collections: "fa-brands" });
  assert.deepEqual(icons.map((icon) => icon.name), ["github"]);
});

test("a collection without a font here adds nothing and loads no stylesheet for it", () => {
  const { FontAwesome, icons, styles } = load();
  new FontAwesome({ collections: "fa-light", cssUrl: " " });
  assert.deepEqual(icons, []);
  assert.deepEqual(styles, []);
});

test("the fonts are loaded for the icons even when the class names are switched off", () => {
  const { FontAwesome, styles } = load();
  new FontAwesome({ cssUrl: " " }).onAfterRendering();
  assert.deepEqual(styles, [CSS]);
});

test("an app's fontUri is the one the collections are registered with, and nothing built in is added", () => {
  const { FontAwesome, pool, icons } = load();
  new FontAwesome({ fontUri: "/sap/bc/bsp/sap/zfonts/", collections: "fa-solid" });
  assert.deepEqual([...pool.entries()], [["fa-solid", "/sap/bc/bsp/sap/zfonts/"]]);
  assert.deepEqual(icons, []);
});

test("an app's fontUri without collections registers all nine", () => {
  const { FontAwesome, pool } = load();
  new FontAwesome({ fontUri: "/fonts/" });
  assert.equal(pool.size, 9);
});

test("with an app's fontUri a cssUrl of a single space skips the stylesheet", () => {
  const { FontAwesome, styles } = load();
  new FontAwesome({ fontUri: "/fonts/", cssUrl: " " }).onAfterRendering();
  assert.deepEqual(styles, []);
});
