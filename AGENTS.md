# AGENTS.md

Single source of truth for agents working on **custom-controls**.

Ready-to-use custom controls for abap2UI5 - signature pad, charts and more.

## What this repository is

A **source** repository in the abap2UI5 ecosystem: humans and agents edit here,
and CI gates every change. It is installed with abapGit and depends on the
[abap2UI5](https://github.com/abap2UI5/abap2UI5) core at runtime.

## Layout

| Path | Contents |
| --- | --- |
| `src/` | One ABAP class per control — the view builder that emits its XML element, plus the types its configuration needs |
| `src/00/` | Samples (`z2ui5_cl_cci_sample_*`) |
| `src/01/` | **Generated**: `z2ui5_cl_cci_bundle` (what the core calls), `z2ui5_cl_cci_bundle_cc` (the JavaScript of every control), `z2ui5_cl_cci_lib_*` (one class per third-party library file) |
| `app/webapp/cc/` | The JavaScript sources of the controls; `LibUrls.js` and `FontAwesomeIcons.js` are generated |
| `tools/` | `vendor` (third-party libraries), `app2abap` (→ `src/01/`) and their tests |
| `LICENSES-THIRD-PARTY.txt` | **Generated**: the licence texts of the libraries |
| `web/` | The demos as a static site on GitHub Pages: abap2UI5 and `src/` transpiled to JavaScript and bundled, run in the browser - its own `package.json`, see `web/README.md` |

## How the browser gets the JavaScript

No BSP, no ICF node, no CDN: the abap2UI5 core serves everything through its
one endpoint, which is also what lets the addon run on ABAP Cloud and behind
one destination in SAP Build Work Zone. The core answers
`GET <endpoint>?z2ui5-bundle=cci&z2ui5-name=<name>` by calling two static
methods of `z2ui5_cl_cci_bundle` dynamically - this signature is a contract
with the core, do not change it here alone:

```abap
CLASS-METHODS hash IMPORTING name TYPE string RETURNING VALUE(result) TYPE string.
CLASS-METHODS get  IMPORTING name TYPE string RETURNING VALUE(result) TYPE string.
```

`hash` is the version of what `get` answers (lower-case hex, constants only -
the core calls it first to answer a conditional GET with 304) and is initial
for an unknown name, which the core answers with 404. The core picks the
Content-Type from the name: ending in `.css` is `text/css`, everything else
JavaScript. It decodes only `%2C` and `%2F` in `z2ui5-name`. Two kinds of
name:

- **A control list** - `ChartJs,Gauge`: module names under `app/webapp/cc`,
  comma separated, case-sensitive. `get` answers one script,
  `sap.ui.require.preload({...})` with function-valued entries (nothing is
  evaluated from a string), holding the named modules and the transitive
  closure of their `z2ui5_cci/cc/...` dependencies, each once. The table of
  dependencies is generated from the sources; ABAP resolves the closure at
  run time. Unknown names are skipped. `hash` is one digest over all control
  modules. The frontend asks without `z2ui5-version` and revalidates by ETag.
  Module ids stay `z2ui5_cci/cc/<Name>`.
- **A library file** - `lib/chart.umd.js`: exactly one entry of
  `tools/libs.json`. `get` answers its text, `hash` the digest of that text.
  `Util.js` asks with `z2ui5-version=<hash>`, which the core answers with
  `Cache-Control: immutable`.

The script of a control list also defines `z2ui5_cci/cc/Origin`, a module
that exists only there: `{ url }`, the address the script was loaded from.
`Util.loadScript`/`loadStyle` turn a library name from `LibUrls.js` into that
address with `z2ui5-bundle=cci`, `z2ui5-name=lib/<file>` and
`z2ui5-version=<hash>` set, every other parameter kept and the fragment
dropped. Anything that is not such a name - a `liburl`/`cssurl` an app
passes - is loaded as the URL it is. Origin is asked for lazily and never as
a dependency: where the modules were loaded some other way (the Node tests,
the browser check) there is none, and `Util` logs an error and rejects
instead of throwing.

## Generated code

`src/01/`, `app/webapp/cc/LibUrls.js`, `FontAwesomeIcons.js` and `LICENSES-THIRD-PARTY.txt` are
**generated** - never edit them. Change `app/webapp/cc/`, `tools/libs.json`
or a version in `package.json`, then run `npm run build` (`npm run vendor`,
then `npm run app2abap`) and commit what it writes.

- `tools/vendor.mjs` reads every library out of `node_modules` and turns it
  into the text the system serves: JavaScript as a terser print (no compress,
  no mangle, no comments, 7-bit ASCII - proven the same program by a second
  parse), a stylesheet as published with non-ASCII as CSS escapes, the one
  WebAssembly module as base64 in a script (`tools/embed-wasm.mjs`), any
  other binary file (kind `binary`, the gzipped language data of
  tesseract.js) the same way on `window.z2ui5_cci_binary`, a data
  file (kind `json`, the world atlas of chartjs-chart-geo) as a script that
  registers it under `window.z2ui5_cci_data` (`tools/embed-json.mjs`), Font
  Awesome's woff2 inline as data URIs, and so the woff2 a stylesheet names
  beside itself (`inlineFonts` of the entry - KaTeX's). A stylesheet that
  would request anything (a relative `url( )`, an `@import`) is refused; the
  `@font-face` rules of a web font it would load from another host are
  dropped by name (`dropFontFaces` of the entry - dhtmlx-gantt's Inter). A
  package without a licence file (`@event-calendar/build`) carries its
  licence as the `notice` of its entry. Licence texts of what a published file
  has compiled in (the nine libraries inside tesseract.js-core's WebAssembly)
  are kept under `tools/notices/` and named in `noticeFiles`; `license`
  replaces a licence a `package.json` states wrongly (`@tesseract.js-data/*`:
  MIT there, the data are Apache-2.0).
  A library that is published as ES modules and not as one file (pdfme) is an
  entry of kind `bundle`: esbuild makes one minified script of an entry file
  under `tools/` and everything it imports, which sets one global, and that
  script is printed like the others. Its licence block lists every package
  esbuild put into it. Bundling is why `npm run vendor` and the first test
  that reads the libraries take half a minute.
- Licences travel with the code, because abapGit installs `src/` only and
  `LICENSES-THIRD-PARTY.txt` never reaches a system: the header of the first
  class of every library carries the copyright notices and licence texts of
  what it serves (the package, what a bundle holds, the `notice` of its
  `tools/libs.json` entry), and the served file starts with a `/*! */`
  comment naming the package, its licence and its copyright lines.
  `tools/licences.test.mjs` holds both. Code a published file has built in
  under a licence of its own goes into the entry's `notice`.
- `tools/app2abap.mjs` writes the classes. `tools/abap-text.mjs` is the port
  of the core's `tools/app2abap/trans2abap.js` (`abapTextClass`): literals of
  at most 200 characters, statements of at most 80 operands, `part_NN`
  methods of at most 2000 lines - limits from real activation failures, do
  not loosen them. A library too large for two parts continues in a further
  class (`z2ui5_cl_cci_lib_<id>_<n>`) behind the same name - pdfme in ten.
- A library's class is named by the `id` of its entry in `tools/libs.json`:
  explicit, so it is stable, and at most 8 characters (6 for a split file, 5
  for one of ten classes or more) so that the class name keeps to 25. The generator refuses a name that is too
  long or taken. Never change an `id`.
- The generated classes pass the same abaplint configurations as the
  hand-written ones (Standard, ABAP Cloud, the 7.02 downport) - no rule is
  switched off for `src/01/`.

`tools/app2bsp.mjs` is gone from this repository. It used to be the same
file, byte for byte, as in customer-frontend-extension; that sibling keeps its
BSP and its `app2bsp`, and the two repositories no longer share the file.

Nothing in this repository runs on an ABAP system. What the tests prove
instead: every generated class is read back and compared with the text that
went in, and the generator's JavaScript reference of `hash`/`get`
(`serve( )` in `tools/app2abap.mjs`) is compared with the generated lookups.
The ABAP of the facade itself is only linted - change it with care.

## Dependencies

- [abap2UI5](https://github.com/abap2UI5/abap2UI5) — the framework

There is no version pin on any of them — abaplint resolves each from its `main`
branch. That is why `ci` also runs on a weekly schedule: a rename
upstream breaks this repository silently, and with no pull request open nothing
else would notice.

## Build and verify

```sh
npm ci
npm run check
```

`npm run check` runs abaplint (Standard and ABAP Cloud), the abap2UI5-linter,
the Node tests, a syntax check of the controls and the browser check. The
Node tests include the drift check: `src/01/`, `LibUrls.js` and the licence
file must be what `npm run build` writes. CI runs `npm run build` itself and
compares with git. See [CONTRIBUTING.md](CONTRIBUTING.md) for what each gate
proves and how the abap2UI5-linter baseline works.

`npm run check:ui5` is not part of `check` and not run by CI: it drives the
Kanban and the OrgChart in a real OpenUI5 with Playwright, and needs both
installed without recording them in `package.json` (see
`tools/ui5-check.mjs`) - it is skipped without them. Run it after a change
to how a control renders or handles input.

`npm run check:ocr` is not part of `check` either: it runs the Ocr control
against tesseract.js as read back from `src/01`, behind the endpoint's URL
shape, with a Content-Security-Policy and every other host unreachable, in
Chromium with Playwright (`tools/ocr-check.mjs`, skipped without it). Run it
after a change to `Ocr.js`, the tesseract entries or their versions.

## CI

The ABAP checks come from the shared CI template of abap2UI5-addons (reusable
workflows in
[rap-runtime](https://github.com/abap2UI5-addons/rap-runtime/blob/main/.github/ci/README.md),
pinned by commit in the `uses:` lines and moved by `bump-deps`); the
JavaScript checks are this repository's own jobs in the same workflow:

* `ci` - on every push to `main`, every pull request, weekly and by hand:
  * `check / abaplint (./abaplint.jsonc)` and
    `check / abaplint (.github/abaplint/abap_cloud.jsonc)` - Standard ABAP and
    ABAP Cloud
  * `check / abap2ui5lint` - the app classes and their views, render gate off
    (the UI5 metadata snapshot cannot know `z2ui5_cci.cc.SignaturePad`); on
    `main` the two README badges are published to the branch `badges`
  * `check / npm run check:702` - `.github/scripts/check-702.sh`, the same
    file as in admin-cockpit: a scratch copy of `src/` in `build/702`
    downported and linted with `abap_702.jsonc`, `src/` is never rewritten -
    the 7.02 gate of a pull request
  * `build` (`npm run build` leaves `src/`, `app/webapp/` and the licence
    file unchanged) and `js` (`node --check`, `npm test`,
    `npm run check:browser`)
* `ci-702` - on every push to `main` `npm run auto_downport` (against
  `.github/abaplint/abap_702.jsonc`), a force-push to the branch `702`, then
  abaplint on that branch. Never commit to `702` by hand.
* `pages` - on every pull request and push to `main`: `web/` builds the
  site (`npm run build` there: transpile with `@abap2ui5/node-runtime`,
  webpack) and opens the overview and every demo of `src/00` in Chromium
  (`npm test` there); only `main` deploys to GitHub Pages
* `bump-deps` (monthly; the template pin moves only with the
  `DEPS_TOKEN` secret)
* `build-namespace` - on every push to `main` and after `ci-702`: the
  `/Z2UI5/` variants of the delivery branches (`standard-#z2ui5#` from
  `main`, `702-#z2ui5#` from `702`, `cloud-#z2ui5#` from `main`), built by
  the rename below. Never commit to them by hand.

* `ci` also runs `check / rename`, the namespace rename check
  (`npm run rename`, see "Namespace rename" below); `build-rename` (manual)
  pushes a renamed branch `rename_<name>`

No sibling addon, so no `.github/deps.json`. The classes that compute
instead of emitting an element have ABAP Unit tests -
`z2ui5_cl_cci_floor_route`, `_floor_layout`, `_band`, `_chartjs_cfg`, `_gantt`
and `_payment_qr`
(a new one is added to the file list of `test:unit` in `package.json`):
`npm run test:unit` runs them in the transpiled backend
(`abap2ui5-unit` of `@abap2ui5/mcp-server`, no SAP system), as a step of the
`js` job, so there is still no `unit` job. The job names above are the required status checks of the branch
protection.

## Namespace rename

`npm run rename` (CI: `check / rename`) and the manual `build-rename`
workflow are abap2UI5's namespace rename - `.github/scripts/rename.mjs`, the
same file in every repository that has one. Every `z2ui5_` object becomes
`<name>_...` (a customer name such as `ZMYUI5`) or `/<ns>/...` (a registered
namespace), and so does every reference to abap2UI5, which is renamed along:
the branch `rename_<name>` runs on an abap2UI5 renamed with the same name by
its own `build-rename`. Not complete yet, and `package.json` `config` says
where - every run prints it:

- **The full 10 characters** of the core: every class name has at most 25
  characters (30 minus the 5 a 10-character name adds to `z2ui5`). Four
  were longer and were shortened on 2026-11-26 - a breaking change, see
  `changelog.txt`: `z2ui5_cl_cci_rich_text_editor` -> `z2ui5_cl_cci_rich_text`,
  `_barcode_scanner` -> `_barcode_scan`, `_network_status` -> `_net_status`,
  `_signature_pad` -> `_signature`. A new class keeps to 25 characters too.
- **`src/01` is renamed like every other class** - the generated classes
  keep to 25 characters too (`tools/app2abap.mjs` refuses a longer one). What
  stays is inside the JavaScript they carry: the resource root `z2ui5_cci`
  and the module ids `z2ui5_cci/cc/...`, which the abap2UI5 frontend
  reserves.
- **Three literals stay** (`renameLiterals`): `z2ui5_cl_cci=>c_ns` - that
  resource root - and two texts a demo shows. Every other literal that names a
  `z2ui5_` object fails the check - derive the name instead, as the overview
  `z2ui5_cl_cci_sample_00` derives its demo classes from its own name.

## Views

Views are built with **`z2ui5_cl_ui5_view_builder`**, the core's generic builder
in `src/02`: `ele` (add a child and descend), `tag` (add a child and stay), `a`
(set an attribute on the element the chain points at), `end` (ascend),
`stringify` (render from the root).

Three rules that are easy to get wrong:

1. **`a( )` targets the last child** once a node has children, so a control's
   attributes belong immediately after the `ele( )`/`tag( )` that opened it.
2. **An ABAP boolean goes into `b =`.** Through `v =` an `abap_false` renders as
   an empty string, and UI5 reads an empty string as true.
3. **The root declares its own namespaces.** The frozen builder collected them
   and wrote the `xmlns` attributes itself; this one does not, and a prefix that
   is used but not declared makes the whole view fail to parse — a blank screen,
   not a bad layout. An aggregation tag takes the namespace of *its own control*:
   under `<form:SimpleForm>` it is `<form:content>`, never `<content>`.

The frozen `z2ui5_cl_xml_view` is gone from here and must not come back. It sits
in abap2UI5-ext (the core's `src/99` until 1.151.0), outside the released API,
and the view gate can read nothing built with it.

## Conventions

- ABAP object names follow ``z2ui5_cl_cci_*``, enforced by `abaplint.jsonc`.
- A control depends on no module of the abap2UI5 frontend (`z2ui5/core/*`,
  `z2ui5/cc/*`): they are frontend-internal, and what the controls need lives
  in `app/webapp/cc/Util.js`. The one look at the frontend is
  `Util.fireWhenIdle` - whether a roundtrip is in flight, asked of
  `z2ui5/core/Context` through `sap.ui.require` when an event fires, never
  as a dependency, and the event goes out at once where it does not answer
  as expected. Do not add a second one.
- Never `RETURNING` together with `EXPORTING` or `CHANGING` in one method: bad style, and it
  does not compile before 7.40 - the downport leaves it as it is (`mix_returning` refuses it).
- English for code, comments, commit messages, pull requests and issues.
- All text files are LF-only (`.gitattributes`).
- The ecosystem-wide rules — workflow and npm-script naming, toolchain versions,
  which documentation files exist, commit style — live in
  [CONVENTIONS.md](https://github.com/abap2UI5/abap2UI5/blob/main/.github/shared/CONVENTIONS.md)
  and bind this repository too.
