# web - the demos in the browser

**[abap2ui5-addons.github.io/custom-controls](https://abap2ui5-addons.github.io/custom-controls/)**

The overview `z2ui5_cl_cci_sample_00` and every demo of `../src/00`, running
fully in the browser: the abap2UI5 framework and this addon are transpiled
from ABAP to JavaScript with [abaplint/transpiler](https://github.com/abaplint/transpiler),
run on [open-abap](https://github.com/open-abap/open-abap-core) with
[sql.js](https://sql.js.org/) as the database, and are bundled with webpack
into a static site. No SAP system, no server. A demo the overview opens
starts in a new tab (`?app_start=<class>`), which boots the backend afresh.

The recipe is the one of [abap2UI5/browser-demo](https://github.com/abap2UI5/browser-demo)
and [app-pdf-forms](https://github.com/abap2UI5-addons/app-pdf-form-editor):
the framework comes as the npm package
[`@abap2ui5/node-runtime`](https://www.npmjs.com/package/@abap2ui5/node-runtime)
(downported ABAP, the transpiler and the library commits it was built with),
this addon is added as "your own apps".

```sh
cd web
npm ci
npm run build      # transpile (scripts/transpile.mjs) + webpack -> ./build
npm run serve      # http://localhost:8081/custom-controls/
npm test           # the overview and every demo in Chromium (scripts/smoke.mjs)
node scripts/smoke.mjs 03 17    # only these demos
```

| File | What it does |
| --- | --- |
| `scripts/transpile.mjs` | copies `../src` (without the unit tests), replaces the library classes `z2ui5_cl_cci_lib_*` by empty ones and writes their text next to the page as `cci/lib/<file>` instead - 17 MB the bundle does not carry twice - then transpiles framework and addon into `./output` |
| `app/web.mjs` | boots the transpiled backend, routes the frontend's `fetch` and its bundle `<script>`/`<link>` loads into it, one request at a time, sends a library file and the worker Ocr starts (with the URLs in its fragment) to `cci/lib/`, and `document.write`s the page the backend serves |
| `app/*-shim.*` | `crypto`, `zlib` and `process` for the browser |
| `pins.json` | the app the page opens on, and the UI5 release it boots (never the CDN's newest) |
| `scripts/smoke.mjs` | the gate before a deploy: a page renders, no script error, no failed request, no request to a host but the site's and UI5's, no abap2UI5 error popup; screenshots in `./build-smoke` |

Nothing here is generated into `src/` and nothing of `src/` changes for it:
a new demo in `src/00` is on the site with the next push to `main`. The
workflow is `.github/workflows/pages.yaml`; GitHub Pages must be switched on
once (Settings > Pages, source "GitHub Actions").

Raising the framework is a change of the `@abap2ui5/node-runtime` version in
`package.json`, with `@abaplint/transpiler-cli` moved to the transpiler the
package records (`abap2ui5.transpiler` of its `package.json`).
