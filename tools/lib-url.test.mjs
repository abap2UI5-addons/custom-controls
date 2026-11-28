// Tests for the loading half of app/webapp/cc/Util.js: how the name of a
// library that ships with this repository becomes a URL.
//
// The libraries are served by the abap2UI5 core, at the address the controls
// themselves were loaded from - which only the script the core answered with
// knows (z2ui5_cci/cc/Origin). The tests stand in for the three situations:
// Origin already executed, Origin preloaded but not required yet, and no
// Origin at all (this repository's own checks, a copy of cc/ served as
// files).
//
// Run: npm test
import assert from "node:assert/strict";
import test from "node:test";
import { loadUtil } from "./util-module.mjs";

const HASHES = { "lib/chart.umd.js": "0123456789abcdef", "lib/animate.css": "fedcba9876543210" };
const ORIGIN = "z2ui5_cci/cc/Origin";

// sap.ui.require as the loader offers it: a string asks for a module that
// has been executed, an array requires
function requireWith({ loaded, preloaded }) {
  return (what, resolve, reject) => {
    if (typeof what === "string") return what === ORIGIN ? loaded : undefined;
    assert.deepEqual(what, [ORIGIN]);
    if (preloaded) queueMicrotask(() => resolve(preloaded));
    else queueMicrotask(() => reject(new Error("404")));
    return undefined;
  };
}

function util(origin, how = "loaded") {
  globalThis.document = { baseURI: "https://host.example/sap/bc/z2ui5?sap-client=100" };
  return loadUtil({}, {
    libUrls: { hashes: HASHES },
    require: requireWith(origin === undefined ? {} : { [how]: { url: origin } }),
  });
}

// console.error while `fn` runs, as the list of what was logged
async function logged(fn) {
  const original = console.error;
  const lines = [];
  console.error = (...args) => lines.push(args.map(String).join(" "));
  try {
    await fn();
  } finally {
    console.error = original;
  }
  return lines;
}

test("a library name becomes the origin with bundle, name and version set", async () => {
  const Util = util("https://host.example/sap/bc/z2ui5?sap-client=100&z2ui5-bundle=cci&z2ui5-name=ChartJs%2CGauge");
  const url = new URL(await Util.libUrl("lib/chart.umd.js"));

  assert.equal(url.origin + url.pathname, "https://host.example/sap/bc/z2ui5");
  assert.deepEqual(Object.fromEntries(url.searchParams), {
    "sap-client": "100",
    "z2ui5-bundle": "cci",
    "z2ui5-name": "lib/chart.umd.js",
    "z2ui5-version": "0123456789abcdef",
  });
});

test("other parameters are kept, an old version is replaced, the fragment is dropped", async () => {
  const Util = util(
    "https://proxy.example/app/x?token=a%20b&z2ui5-bundle=cci&z2ui5-name=Gauge&z2ui5-version=aaaa&sap-language=DE#top",
  );
  const text = await Util.libUrl("lib/animate.css");
  const url = new URL(text);

  assert.ok(!text.includes("#"), text);
  assert.equal(url.searchParams.get("token"), "a b");
  assert.equal(url.searchParams.get("sap-language"), "DE");
  assert.deepEqual(url.searchParams.getAll("z2ui5-version"), ["fedcba9876543210"]);
  assert.deepEqual(url.searchParams.getAll("z2ui5-name"), ["lib/animate.css"]);
  assert.deepEqual(url.searchParams.getAll("z2ui5-bundle"), ["cci"]);
});

test("a relative origin is resolved against the page", async () => {
  const Util = util("/sap/bc/z2ui5?z2ui5-bundle=cci&z2ui5-name=Gauge");
  const url = new URL(await Util.libUrl("lib/animate.css"));
  assert.equal(url.origin + url.pathname, "https://host.example/sap/bc/z2ui5");
});

test("a URL an app overrides from ABAP is loaded as it is", async () => {
  const Util = util("https://host.example/sap/bc/z2ui5?z2ui5-bundle=cci");
  for (const own of [
    "https://cdn.example/chart.umd.js",
    "/sap/bc/bsp/sap/zlibs/chart.js?v=1#x",
    "../lib/chart.umd.js",
    "lib/unknown.js",
  ]) {
    assert.equal(await Util.libUrl(own), own);
  }
});

test("an origin that was preloaded but not required yet is required", async () => {
  const Util = util("https://host.example/sap/bc/z2ui5?z2ui5-bundle=cci&z2ui5-name=Gauge", "preloaded");
  const url = new URL(await Util.libUrl("lib/chart.umd.js"));
  assert.equal(url.searchParams.get("z2ui5-name"), "lib/chart.umd.js");
});

test("without an origin a library is not loaded: an error is logged, nothing throws", async () => {
  for (const env of [
    // the loader knows no such module
    { libUrls: { hashes: HASHES }, require: requireWith({}) },
    // no loader at all - a Node test, a plain page
    { libUrls: { hashes: HASHES } },
  ]) {
    const Util = loadUtil({}, env);
    let pending;
    const lines = await logged(async () => {
      assert.doesNotThrow(() => {
        pending = Util.loadScript("lib/chart.umd.js");
      });
      await assert.rejects(pending, /lib\/chart\.umd\.js cannot be loaded/);
    });
    assert.equal(lines.length, 1, lines.join("\n"));
    assert.match(lines[0], /Util\.libUrl/);

    // and an own URL still resolves without one
    assert.equal(await Util.libUrl("https://cdn.example/x.js"), "https://cdn.example/x.js");
  }
});

test("loadScript and loadStyle put the resolved URL on the tag, once per name", async () => {
  const Util = util("https://host.example/sap/bc/z2ui5?sap-client=100&z2ui5-bundle=cci&z2ui5-name=Gauge");
  const tags = [];
  globalThis.document.createElement = (name) => {
    const tag = {
      name,
      attributes: {},
      setAttribute(key, value) {
        this.attributes[key] = value;
      },
      addEventListener(event, handler) {
        if (event === "load") queueMicrotask(handler);
      },
    };
    tags.push(tag);
    return tag;
  };
  globalThis.document.head = { appendChild() {} };

  await Promise.all([Util.loadScript("lib/chart.umd.js"), Util.loadScript("lib/chart.umd.js")]);
  await Util.loadScripts(["lib/chart.umd.js", "https://cdn.example/plugin.js"]);
  await Util.loadStyle("lib/animate.css");

  assert.deepEqual(tags.map((tag) => tag.name), ["script", "script", "link"]);
  assert.match(tags[0].src, /[?&]z2ui5-name=lib%2Fchart\.umd\.js&z2ui5-version=0123456789abcdef$/);
  assert.equal(tags[1].src, "https://cdn.example/plugin.js");
  assert.match(tags[2].href, /[?&]z2ui5-name=lib%2Fanimate\.css&z2ui5-version=fedcba9876543210$/);
  // same origin: no integrity, no crossorigin
  for (const tag of tags) assert.deepEqual(tag.attributes, {});
});
