# Contributing

Ready-to-use custom controls for abap2UI5 - signature pad, charts and more.

## Before you open a pull request

Run the local gates:

```sh
npm ci
npm run check
```

`npm run check` runs the gates below. CI runs four more: `npm run build`
(`npm run vendor`, then `npm run app2abap`) must leave `src/`, `app/webapp/`
and `LICENSES-THIRD-PARTY.txt` unchanged - it rewrites the tree, so it is not
part of `check`, though `npm test` compares the same files without writing
them. And `npm run check:702`: a scratch copy of `src/` in `build/702`,
downported and linted with `.github/abaplint/abap_702.jsonc` (`src/` is not
touched; it fetches the 7.02 dependencies and takes a minute). And
`npm run test:unit`: the ABAP Unit tests of the classes that compute, run in
the transpiled backend without an SAP system (a new test class goes into its
file list in `package.json`). And `npm run rename`: the namespace rename
check (see AGENTS.md, "Namespace rename"). If you changed
`app/webapp/cc/`, `tools/libs.json` or a library version, run `npm run build`
and commit the result - `src/01/` is generated, never edited.

## What the gates are

| Gate | What it proves |
| --- | --- |
| `npm run lint` | abaplint: syntax and style, resolved against the abap2UI5 core |
| `npm run check:cloud` | abaplint for ABAP Cloud: released APIs only (`.github/abaplint/abap_cloud.jsonc`) |
| `npm run check:abap2ui5` | [abap2UI5-linter](https://github.com/abap2UI5/linter): the app class and the view it builds, judged together — controls, members, bindings, the UI5 version floor |
| `npm test` | the Node tests under `tools/` - the controls' logic, and the generator: every class under `src/01/` is read back and compared with its source |
| `npm run check:js` | every control under `app/webapp/cc/` parses (`node --check`) |
| `npm run check:browser` | in headless Chromium: the ImageMapster overlay, the SignaturePad canvas, the RichTextEditor code view, the PdfDesigner canvas with pdfme read back from `src/01`, the ModelViewer with three.js read back from `src/01` (models with pictures loaded under a Content-Security-Policy that allows no request, the control drawn where the browser has WebGL 2), a DataGrid edit and paste from Excel (rows appended, undo and redo of a whole action), a DocPreview of a .docx and a picture, the Scheduler and the ProjectGantt with EventCalendar and dhtmlxGantt read back the same way (a real drag with the mouse reaches the bound rows), Formula with KaTeX read back from `src/01` in a frame whose policy allows fonts as `data:` URLs and nothing else (a hostile TeX reaches no link, picture or handler), DiffView with diff2html and jsdiff read back the same way under a policy without eval, ImageCrop with Cropper.js and Compressor.js read back the same way under a policy that allows pictures as `blob:` URLs only (a photo cut, turned and made smaller than its byte limit, a bound http URL not requested), FlowEditor with Drawflow read back the same way (steps moved, linked and removed with the keyboard and the mouse reach the bound rows), MindMap with Mind Elixir read back the same way (topics added, renamed and removed with the keyboard reach the rows, none of the stylesheet's pictures is requested), Terminal with xterm.js read back the same way (a command typed reaches the event, the answer is written under it in the colour of its state), Panorama with Pannellum read back the same way under a policy that allows no picture at all (hot spots as text, pressed with the mouse and Enter, a click on the photo picked, the note where there is no WebGL), Survey with the SurveyJS Form Library read back the same way (a form filled in reaches the answers as JSON and rows, what in a form would ask another host is left out, its HTML runs nothing), Diagram with mermaid read back the same way under a policy without style attributes (flowchart, sequence, pie and state diagrams drawn in the theme's colours, nodes pressed with the mouse and Enter, math through KaTeX, a hostile text runs nothing and requests no picture, a diagram that asks for ELK laid out by dagre), and the script the core serves for a control list loaded by a script tag - skipped when no Chromium is found |
| `npm run check:ui5` | not part of `check`: the Kanban and the OrgChart in a real OpenUI5, whose renderer patches the DOM - native drags with the mouse, a finger and the keyboard against the bound rows, the OrgChart from the keyboard. Needs OpenUI5 installed without recording it (`npm install --no-save @openui5/sap.ui.core @openui5/sap.m @openui5/themelib_sap_horizon`, or several versions in folders named in `UI5_DIRS`) and Playwright - skipped without them |

The abap2UI5-linter keeps a baseline in `abap2ui5lint-baseline.json`. Findings
recorded there are counted and never listed; a **new** finding fails the gate,
and an entry whose finding is gone is stale and fails too. So the file only ever
shrinks — fix something, then refresh it with:

```sh
npx abap2ui5lint --update-baseline
```

## Conventions

English for code, comments, commit messages and pull requests. Commit subjects
are written in the imperative and describe the outcome, not the mechanics. One
topic per pull request. The wider rules the whole ecosystem follows live in
[abap2UI5's CONVENTIONS.md](https://github.com/abap2UI5/abap2UI5/blob/main/.github/shared/CONVENTIONS.md).

## Views

Views are built with `z2ui5_cl_ui5_view_builder`, the generic builder in the
core's `src/02` — five verbs (`ele`, `tag`, `a`, `end`, `stringify`) that
translate a UI5 XML view one to one. Two things to know before editing a chain:

- `a( )` applies to the element the chain is pointing at, so give a control its
  attributes immediately after the `ele( )` or `tag( )` that opened it;
- an ABAP boolean goes into `b =`, never `v =`. Through `v =` an `abap_false`
  renders as an empty string, which UI5 reads as true.

The frozen `z2ui5_cl_xml_view` is gone from this repository. Do not reintroduce
it: it lives in abap2UI5-ext (the core's `src/99` until 1.151.0), outside the
released API, and the view gate can read nothing that is built with it.
