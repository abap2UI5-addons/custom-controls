// The boot of the custom controls as a static page - the approach of
// abap2UI5/browser-demo (MIT), with this addon and its demos in the place of
// the samples.
//
// output/ is written by scripts/transpile.mjs: the framework of
// @abap2ui5/node-runtime and the addon, in one transpile. init.mjs loads
// every transpiled module with a sequential await import(), which keeps the
// class registration order; webpack still produces a single bundle
// (dynamicImportMode: "eager").
import {initializeABAP} from "../output/init.mjs";
import pins from "../pins.json";

// Boot sequence:
// 1. initialize the transpiled ABAP backend (sql.js database + abap runtime)
// 2. route fetch() calls addressed to this page into the transpiled backend
// 3. GET the frontend HTML from the backend (the same page a real server
//    serves) and document.write it.
// Nothing leaves the browser except the UI5 bootstrap from its CDN, and
// nothing is kept: the database lives in memory, a reload starts empty.

// The page opens on the overview of the demos: without an app in the URL the
// frontend would show the framework's start page, so name it before the
// frontend reads the URL. A demo the overview launches opens in a new tab
// with its own ?app_start=, and that tab boots the backend afresh.
if (!new URLSearchParams(window.location.search).has("app_start")) {
  const url = new URL(window.location.href);
  url.searchParams.set("app_start", pins.app);
  window.history.replaceState(null, "", url);
}

await initializeABAP();

// ---- backend fetch: routes a browser fetch into the transpiled ABAP backend ----
// Takes the same argument shapes the Fetch API does - (url, init) AND a single
// Request instance - because that is what actually reaches us, see the
// FetchInterceptor note at the override below.
//
// One request at a time. The transpiled backend is ABAP: it keeps the
// request it is serving in static state, and its kernel calls are async
// functions - two requests that overlap interleave at every await and
// answer with each other's state. That is not hypothetical here: a view
// with a control of this addon makes the frontend load the core's custom
// controls (?z2ui5-bundle=cc) and this addon's (?z2ui5-bundle=cci) at the
// same moment, and the cc script that came back registered nothing - "the
// custom controls this view uses could not be loaded" on every demo. A
// server runs one ABAP session per request; the queue is that, in a tab.
let backendQueue = Promise.resolve();

function backendFetch(input, options = {}) {
  const run = backendQueue.then(() => backendRequest(input, options));
  backendQueue = run.catch(() => {});
  return run;
}

async function backendRequest(input, options) {
  const request = await readRequest(input, options);
  const url = request.url;
  let status = 200;
  let body = Buffer.alloc(0);
  const headers = new Map();

  // Fake of the express response object used by CL_EXPRESS_ICF_SHIM: headers
  // arrive one append() per field, then the shim chains .status(..).send(..)
  // with a Buffer.
  const res = {
    append: (name, value) => {
      headers.set(String(name).toLowerCase(), String(value));
    },
    status: (code) => {
      status = Number(code);
      return res;
    },
    send: (data) => {
      body = Buffer.from(data);
    },
  };

  const req = {
    // The shim reads req.body.toString("hex"), so this must be a real Buffer
    // (empty for GET/HEAD - Server.endSession sends a body-less HEAD).
    body: request.body,
    method: request.method,
    // express lowercases request header names; the shim iterates them as-is.
    headers: request.headers,
    path: new URL(url, window.location.href).pathname,
    url,
  };

  await abap.Classes["CL_EXPRESS_ICF_SHIM"].run({req, res, class: "ZCL_SICF"});

  // A REAL Response, not a hand-rolled look-alike. The FetchInterceptor below
  // hands whatever this returns to its onResponse hooks, and those call
  // .clone() on it - a duck-typed object with ok/status/text/json survives
  // only for as long as nobody registers a hook. Response also gives the
  // frontend the Headers contract (case-insensitive get, null when absent)
  // for free, which is all the hand-rolled map ever provided.
  // 204/205/304 must be constructed body-less - the ETag path answers 304.
  const hasBody = status !== 204 && status !== 205 && status !== 304;
  return new Response(hasBody ? body : null, {
    status,
    headers: Object.fromEntries(headers),
  });
}

// Read a fetch() call - in either argument shape - down to the four fields
// the ICF shim needs. A Request carries method, headers and body itself, so
// an init object is only consulted for the (url, init) shape.
async function readRequest(input, options) {
  if (isRequest(input)) {
    return {
      url: input.url,
      method: input.method,
      // Headers already lowercases the field names it iterates.
      headers: Object.fromEntries(input.headers),
      // Resolves to an empty buffer for a body-less request (GET/HEAD).
      body: Buffer.from(await input.arrayBuffer()),
    };
  }
  // init.headers takes every shape the Fetch API does - a plain object, an
  // array of pairs or a Headers instance, whose fields Object.entries( )
  // does not see. Headers reads all three and lowercases the names.
  const headers = Object.fromEntries(new Headers(options.headers || {}));
  return {
    url: String(input),
    method: options.method || "GET",
    headers,
    body: Buffer.from(options.body || ""),
  };
}

function isRequest(input) {
  return typeof Request !== "undefined" && input instanceof Request;
}

// ---- fetch override: only intercept requests addressed to "this page" ----
// The frontend uses window.location.href as backend URL (checkLocal mode).
// Compare origin + pathname instead of the full href: the hash changes at
// runtime (SET_PUSH_STATE / History control), while sql-wasm.wasm (different
// pathname) and the UI5 CDN (different origin) must reach the network.
//
// The first argument is every shape the Fetch API accepts - a string, a URL,
// AND a Request. The Request shape is not theoretical: OpenUI5 1.152 ships
// sap/ui/performance/FetchInterceptor, which wraps whatever globalThis.fetch
// is when it loads (this override) and calls it as fetch(new Request(...)) -
// "always construct a Request from the arguments", so the init object is
// folded in and never reaches us separately. This page boots UI5 from the
// cachebuster URL, i.e. always the newest release: on the day the CDN flipped
// to 1.152 every backend POST stopped matching a string-or-URL-only test,
// fell through to the network and came back as the static server's 404
// "Cannot POST /" - a page that boots, renders nothing and answers no button.
// The commit that was deployed did not change; the CDN did. That is why the
// browser smoke gate exists.
const nativeFetch = globalThis.fetch.bind(globalThis);

// The frontend names its endpoint without the trailing slash a project page
// on GitHub Pages has (/custom-controls/ -> /custom-controls), so the two paths are compared
// without it.
const pagePath = (pathname) => pathname.replace(/\/+$/, "");

function backendTarget(href) {
  try {
    const target = new URL(href, window.location.href);
    return target.origin === window.location.origin
        && pagePath(target.pathname) === pagePath(window.location.pathname)
      ? target
      : null;
  } catch {
    return null;
  }
}

function isBackendUrl(input) {
  const href = isRequest(input) ? input.url
    : (typeof input === "string" || input instanceof URL) ? String(input)
    : null;
  return href !== null && backendTarget(href) !== null;
}

// The ICF service /sap/public/ping, which NetworkStatus asks every few
// seconds whether the server is reachable. Here the server is this tab, so
// it answers as SICF does - a static host would answer 404, which the
// control reads as reachable too, but every ping a failed request.
function isPing(input) {
  const href = isRequest(input) ? input.url : String(input);
  try {
    const target = new URL(href, window.location.href);
    return target.origin === window.location.origin && target.pathname === "/sap/public/ping";
  } catch {
    return false;
  }
}

globalThis.fetch = (input, options) =>
  isPing(input) ? Promise.resolve(new Response("Server reached.", {status: 200, headers: {"content-type": "text/plain"}}))
    : isBackendUrl(input) ? backendFetch(input, options)
      : nativeFetch(input, options);

// ---- script override: the bundles the frontend loads with a <script> ----
// From abap2UI5 1.151 on the page no longer carries the frontend: its
// component asks this node for it with a script element
// (<page>?z2ui5-bundle=<build hash>, and =cc / =devtools on demand). A script
// element is not a fetch( ), and a static host has no such URL - so the one
// property those loaders set, script.src, answers a bundle URL from the
// transpiled backend, handed to the element as a blob URL. Every other
// script (UI5 from its CDN) is left alone.
//
// The controls of custom-controls (?z2ui5-bundle=cci) come from the
// backend like the others - all but a library file one of them loads
// (z2ui5-name=lib/...): the backend has its class empty, and the file is
// next to the page (cci/lib/..., written by scripts/transpile.mjs). A
// stylesheet among them is loaded by a <link> - see the override after this
// one.
function libraryFile(target) {
  if (target.searchParams.get("z2ui5-bundle") !== "cci") return null;
  const name = target.searchParams.get("z2ui5-name") || "";
  if (!/^lib\/[A-Za-z0-9_.]+$/.test(name)) return null;
  return new URL(`cci/${name}`, new URL("./", window.location.href)).href;
}

// The URL of a bundle, as the backend is asked for it - or null for every
// other script. The custom controls bundle is asked for next to the frontend
// bundle, by the URL of the script that is running: here that is the blob URL
// the frontend bundle was handed over as, so its query is put on the page's
// own URL again.
function bundleTarget(value) {
  const query = value.indexOf("?z2ui5-bundle");
  if (query === -1) return null;
  if (value.startsWith("blob:")) return new URL(value.slice(query), window.location.href);
  return backendTarget(value);
}

const scriptSrc = Object.getOwnPropertyDescriptor(HTMLScriptElement.prototype, "src");
const linkHref = Object.getOwnPropertyDescriptor(HTMLLinkElement.prototype, "href");

// Util.loadStyle of custom-controls puts a library stylesheet (driver.css,
// suneditor.css, ...) on a <link>: its href is the same kind of bundle URL,
// and it is sent next to the page the same way. Every other link is left
// alone.
Object.defineProperty(HTMLLinkElement.prototype, "href", {
  ...linkHref,
  set(value) {
    const target = bundleTarget(String(value));
    const file = target === null ? null : libraryFile(target);
    linkHref.set.call(this, file === null ? value : file);
  },
});
Object.defineProperty(HTMLScriptElement.prototype, "src", {
  ...scriptSrc,
  set(value) {
    const target = bundleTarget(String(value));
    if (target === null) {
      scriptSrc.set.call(this, value);
      return;
    }
    const file = libraryFile(target);
    if (file !== null) {
      scriptSrc.set.call(this, file);
      return;
    }
    backendFetch(target.href, {method: "GET"})
      .then((response) => {
        if (!response.ok) throw new Error("status " + response.status);
        return response.text();
      })
      .then((text) => {
        const blob = new Blob([text], {type: "text/javascript"});
        scriptSrc.set.call(this, URL.createObjectURL(blob));
      })
      .catch((error) => {
        console.error("abap2UI5: bundle " + target.search + " failed: " + (error?.message || error));
        this.dispatchEvent(new Event("error"));
      });
  },
});

// ---- worker override: Ocr's Web Worker ----
// The Ocr control starts a Web Worker from a library file
// (?z2ui5-bundle=cci&z2ui5-name=lib/tesseract_worker.js) and hands it the
// URLs of the engine and the language data, of the same kind, as JSON in
// the URL's fragment. A worker is neither a <script> nor a fetch( ): its
// URL and the ones in its fragment are sent next to the page the same way.
const staticLibraryUrl = (value) => {
  const target = bundleTarget(String(value));
  return target === null ? null : libraryFile(target);
};
const withStaticUrls = (value) =>
  typeof value === "string" ? staticLibraryUrl(value) ?? value
    : value && typeof value === "object"
      ? Object.fromEntries(Object.entries(value).map(([key, inner]) => [key, withStaticUrls(inner)]))
      : value;
const NativeWorker = window.Worker;
window.Worker = class extends NativeWorker {
  constructor(url, options) {
    const text = String(url);
    const hash = text.indexOf("#");
    const file = staticLibraryUrl(hash < 0 ? text : text.slice(0, hash));
    if (file === null) {
      super(url, options);
      return;
    }
    let fragment = hash < 0 ? "" : text.slice(hash + 1);
    try {
      fragment = encodeURIComponent(JSON.stringify(withStaticUrls(JSON.parse(decodeURIComponent(fragment)))));
    } catch {
      // not JSON - passed on as it is
    }
    super(fragment ? `${file}#${fragment}` : file, options);
  }
};

// ---- boot: GET the frontend from the transpiled backend, replace the document ----
try {
  console.log("abap2UI5: backend initialized, booting frontend");
  const response = await backendFetch(window.location.href, {method: "GET"});
  let html = await response.text();
  if (!response.ok) {
    throw new Error("backend GET failed with status " + response.status + ": " + html);
  }

  // The backend CSP meta targets server-served pages (no unsafe-eval /
  // wasm-unsafe-eval). Written into this document it would take effect and
  // block the already-running wasm/eval-based runtime, without adding any
  // protection - there is no network backend in this demo. Strip it.
  html = html.replace(/<meta http-equiv="Content-Security-Policy"[\s\S]*?\/>/i, "");

  // The hint that announces the frontend bundle would be a real request for
  // a URL only the override above can answer.
  html = html.replace(/<link[^>]*\brel="preload"[^>]*z2ui5-bundle[^>]*>/gi, "");

  // UI5's ResizeHandler (and only it) still registers a window "unload"
  // listener, which Chrome's unload deprecation rejects with a console
  // violation ("Permissions policy violation: unload is not allowed in this
  // document"). Rewrite window-level unload listeners to the recommended
  // "pagehide" before the UI5 bootstrap runs - same cleanup moment, no
  // violation. Must be inline in the written HTML: this module's scope does
  // not survive into UI5's synchronous bootstrap parsing order otherwise.
  const unloadShim =
    "<script>(function () {" +
    "var add = window.addEventListener.bind(window);" +
    "var remove = window.removeEventListener.bind(window);" +
    "window.addEventListener = function (type, listener, options) {" +
    "return add(type === 'unload' ? 'pagehide' : type, listener, options);" +
    "};" +
    "window.removeEventListener = function (type, listener, options) {" +
    "return remove(type === 'unload' ? 'pagehide' : type, listener, options);" +
    "};" +
    "})();</" + "script>";
  // Match the REAL bootstrap tag, which is the one that also carries the
  // data-sap-ui-* attributes. `id="sap-ui-bootstrap"` alone is not enough any
  // more: the framework's developer tools print the string
  //   '  (no <script id="sap-ui-bootstrap"> on this page -'
  // when they cannot find the element, and that literal travels INSIDE the
  // preload of the first script block - earlier in the HTML than the real tag.
  // A regex matching it inserted this shim, `</script>` and all, into the
  // middle of the framework's own JavaScript: the script element ended there,
  // the rest of it was parsed as HTML, onInitComponent was never defined, and
  // UI5's data-sap-ui-oninit called a function that did not exist. The page
  // then sits at a bootstrap element that never runs - which is exactly what
  // the browser smoke reported and what no other check could see.
  const BOOTSTRAP_TAG = /<script[^>]*\bid="sap-ui-bootstrap"[^>]*\bdata-sap-ui-/i;
  if (!BOOTSTRAP_TAG.test(html)) {
    // never ship a silently unshimmed page: a miss here used to corrupt the
    // document instead of leaving it alone
    throw new Error("web.mjs: no sap-ui-bootstrap script tag found in the backend HTML");
  }
  html = html.replace(BOOTSTRAP_TAG, unloadShim + "$&");

  // Boot exactly the UI5 release pinned in pins.json, never the CDN's
  // cachebuster URL the backend writes by default: that URL is always the
  // NEWEST release, so the published page would change whenever the CDN
  // does. Same tag-matching rule as the shim: only the real bootstrap tag,
  // the one carrying data-sap-ui-* attributes.
  const UI5_SRC = `https://sdk.openui5.org/${pins.ui5}/resources/sap-ui-core.js`;
  const BOOTSTRAP_OPEN_TAG = /<script[^>]*\bid="sap-ui-bootstrap"[^>]*\bdata-sap-ui-[^>]*>/i;
  let srcPinned = false;
  html = html.replace(BOOTSTRAP_OPEN_TAG, (tag) => tag.replace(/\bsrc="[^"]*"/i, () => {
    srcPinned = true;
    return `src="${UI5_SRC}"`;
  }));
  if (!srcPinned) {
    // a page that silently boots the newest UI5 again is the very drift
    // the pin exists to stop - fail as loudly as the shim does
    throw new Error("web.mjs: no src attribute on the sap-ui-bootstrap script tag to pin to UI5 " + pins.ui5);
  }

  // document.open() is a no-op while the initial document is still being
  // parsed - wait until the loader page finished parsing.
  if (document.readyState === "loading") {
    await new Promise((resolve) =>
      document.addEventListener("DOMContentLoaded", resolve, {once: true}));
  }

  // The window (fetch override, abap runtime, sql.js instance) survives the
  // document replacement; the written page boots UI5 from the CDN and runs
  // onInitComponent with the preload of all frontend modules.
  document.open();
  document.write(html);
  document.close();
} catch (error) {
  console.error(error);
  document.body.textContent = "abap2UI5 boot failed: " + (error?.message || error);
}
