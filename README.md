# custom-controls

[![abap2UI5-addons](https://img.shields.io/badge/abap2UI5--addons-library-1873b4)](https://github.com/abap2UI5-addons)
[![ABAP](https://img.shields.io/badge/ABAP-Standard%20%E2%89%A5%207.50%20%7C%207.02-blue)](#installation)
[![abap2UI5](https://img.shields.io/badge/requires-abap2UI5-blue)](https://github.com/abap2UI5/abap2UI5)
[![License](https://img.shields.io/github/license/abap2UI5-addons/custom-controls)](LICENSE)
<br>
[![CI](https://img.shields.io/github/actions/workflow/status/abap2UI5-addons/custom-controls/ci.yaml?branch=main&label=CI)](https://github.com/abap2UI5-addons/custom-controls/actions/workflows/ci.yaml)
[![ABAP 7.02](https://img.shields.io/github/actions/workflow/status/abap2UI5-addons/custom-controls/ci-702.yaml?branch=main&label=ABAP%207.02)](https://github.com/abap2UI5-addons/custom-controls/actions/workflows/ci-702.yaml)
[![check-abap2UI5](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fabap2UI5-addons%2Fcustom-controls%2Fbadges%2Fcheck-abap2ui5.json)](https://github.com/abap2UI5-addons/custom-controls/actions/workflows/ci.yaml)
[![abap2UI5](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fabap2UI5-addons%2Fcustom-controls%2Fbadges%2Fabap2ui5.json)](https://github.com/abap2UI5-addons/custom-controls/actions/workflows/ci.yaml)

**Thirty ready-to-use custom controls for
[abap2UI5](https://github.com/abap2UI5/abap2UI5)** — signature pad, charts,
barcodes, a scanner that reads several barcodes at once, Excel export, form
validation, product tours, Font Awesome, animations, clickable image maps,
Markdown, a code editor, a rich text editor, a network status display, a
clock, a scan field, a gauge with a needle, a grid of boxes the user can
rearrange, a zoomable floor plan with routes and markers, a page to draw a PDF
form on, a screen wake lock, speech output, a heatmap, a document flow, a
Gantt chart, markup on photos and a warehouse hall in 3D. Each one is
a builder class
with one `render( )` method, for abap2UI5 developers who need a control UI5
does not bring along.

> Part of [abap2UI5-addons](https://github.com/abap2UI5-addons) - addons and apps for [abap2UI5](https://github.com/abap2UI5/abap2UI5), installed with [abapGit](https://abapgit.org).

## Why

The controls ship **outside the framework** and **entirely as ABAP**: the
JavaScript of every control and every third-party library a control wraps are
generated into ABAP classes, and the abap2UI5 core serves them through its one
HTTP endpoint. Install this repository and the controls are there - no BSP
application, no ICF node to activate, no CDN, and no pull request against the
framework to add one.

These controls replace the former repositories
`abap2UI5-addons/js-libraries-obsolet` and
`abap2UI5-addons/custom-controls-obsolet` (no longer on GitHub), which shipped the same JavaScript as ABAP string literals injected
into every view. Each control's JS file names the class it came from and lists
what changed. Favicon and MessageManager were not ported — abap2UI5 carries them
itself (the favicon through the frontend event `cs_event-set_favicon`, the
MessageManager as its own control `z2ui5.cc.MessageManager`).

## Installation

**Requirements**

- Standard ABAP 7.50 or higher
- NetWeaver 7.02 - 7.40: the branch `702`, downported automatically from
  `main` on every push - pull abap2UI5 from its `702` branch as well
- ABAP Cloud (SAP BTP ABAP environment, S/4HANA Cloud): supported - the
  repository is classes only, and CI checks them against ABAP Cloud
  (`.github/abaplint/abap_cloud.jsonc`)
- [abap2UI5](https://github.com/abap2UI5/abap2UI5) in a version that serves
  `?z2ui5-bundle=cci` from its endpoint and reserves the resource root
  `z2ui5_cci` (see [Troubleshooting](#troubleshooting) if a control stays
  blank)

**Steps** - with [abapGit](https://abapgit.org), in this order:

1. [abap2UI5](https://github.com/abap2UI5/abap2UI5)
2. this repository - ABAP classes only. Pick the branch:

   | Branch | What it is | Install it when |
   |---|---|---|
   | `main` | the sources, ABAP ≥ 7.50 | the default |
   | `702` | `main` downported to ABAP 7.02 | NetWeaver 7.02 - 7.40 |

   `702` is generated from `main` by CI - see [Branches](#branches).

Nothing else: no ICF node, no BSP, no internet access for the browser. The
package `src/01` is about 15 MB of generated classes (the libraries), so the
first pull takes a moment.

**Upgrading from an installation with the BSP `Z2UI5_CCI`** - the BSP
application `Z2UI5_CCI` and its two ICF nodes (`z2ui5_cci` under
`/sap/bc/ui5_ui5/sap/` and `/sap/bc/bsp/sap/`) are no longer part of the
repository. Update abap2UI5 first, then pull; abapGit offers to delete the BSP
and the nodes, or delete them by hand (SE80, SICF) - nothing loads from them
any more. The branch `local` is gone as well: `main` is what `local` was, see
[changelog.txt](changelog.txt).

**Upgrading from a pull before 2026-11-26** - four classes were renamed so
that every class name leaves room for a namespace rename (at most 25
characters). abapGit creates the new classes but does not delete the old ones:
change your apps to the new names, then delete the old classes by hand (SE24
or ADT), see [changelog.txt](changelog.txt):

| Old class | New class |
|---|---|
| `z2ui5_cl_cci_rich_text_editor` | `z2ui5_cl_cci_rich_text` |
| `z2ui5_cl_cci_barcode_scanner` | `z2ui5_cl_cci_barcode_scan` |
| `z2ui5_cl_cci_network_status` | `z2ui5_cl_cci_net_status` |
| `z2ui5_cl_cci_signature_pad` | `z2ui5_cl_cci_signature` |

**Start** - **`?app_start=z2ui5_cl_cci_sample_00`** — the overview app lists every
control and opens its sample.

## Usage

Every control has a builder class with one `render( )` method. Declare the
namespace once per view, then add controls like any other:

```abap
DATA(view) = z2ui5_cl_ui5_view_builder=>factory( ).

DATA(root) = view->ele( n  = `View`
                        ns = `mvc`
    )->a( n = `xmlns`     v = `sap.m`
    )->a( n = `xmlns:mvc` v = `sap.ui.core.mvc` ).

z2ui5_cl_cci=>xmlns( root ).             " declares xmlns:z2ui5_cci - once per view

DATA(page) = root->ele( `Page`
    )->a( n = `title` v = `Signature` ).

z2ui5_cl_cci_signature=>render(
    view   = page
    value  = client->_bind( signature )   " the base64 PNG arrives here
    height = `200px`
    change = client->_event( `SIGNED` ) ).

client->view_display( view->stringify( ) ).
```

That is all — properties bind, values are written back into your ABAP variables
and events arrive in `on_event` like for any built-in control.

## Features

Each control has a builder class `z2ui5_cl_cci_<name>` with one `render( )` method;
its demo app shows how to call it. Start a demo with `?app_start=<class>`, or
browse all of them from `z2ui5_cl_cci_sample_00`.

### SignaturePad

Canvas for mouse, finger or stylus; hands the stroke over as a base64 PNG.

- **JS library:** none
- **Demo app:** Signature Capture - [`z2ui5_cl_cci_sample_01`](src/00/z2ui5_cl_cci_sample_01.clas.abap)

<img width="769" height="597" alt="The SignaturePad sample" src="https://github.com/user-attachments/assets/8aa59505-c73e-4f56-8df9-71b127fea574" />

### ExportSpreadsheet

Exports the rows a table is bound to as .xlsx, in the browser.

- **JS library:** sap.ui.export, from UI5
- **Demo app:** Spreadsheet Export - [`z2ui5_cl_cci_sample_02`](src/00/z2ui5_cl_cci_sample_02.clas.abap)

<img width="1252" height="459" alt="The ExportSpreadsheet sample" src="https://github.com/user-attachments/assets/d56be5d4-f43c-4812-94f8-083e38d0fcc2" />

### Validator

Checks a form against rules declared in ABAP, without a roundtrip.

- **JS library:** none
- **Demo app:** Validator - [`z2ui5_cl_cci_sample_03`](src/00/z2ui5_cl_cci_sample_03.clas.abap)

<img width="1246" height="636" alt="The Validator sample" src="https://github.com/user-attachments/assets/c47560cc-503e-439e-a907-f2ff76790b70" />

### ChartJs

Chart.js canvas driven by a bound ABAP structure.

- **JS library:** Chart.js
- **Demo app:** Chart.js - [`z2ui5_cl_cci_sample_04`](src/00/z2ui5_cl_cci_sample_04.clas.abap)

<img width="1248" height="630" alt="The ChartJs sample" src="https://github.com/user-attachments/assets/7b20eb12-1823-4b25-a3ad-0dfcab95077a" />

### Barcode

Barcodes and QR codes with bwip-js, rendered in the browser.

- **JS library:** bwip-js
- **Demo app:** Barcode - [`z2ui5_cl_cci_sample_05`](src/00/z2ui5_cl_cci_sample_05.clas.abap)

<img width="1250" height="626" alt="The Barcode sample" src="https://github.com/user-attachments/assets/5dbed958-a00d-4b4d-9bc1-e36007e51e7c" />

### DriverJs

Product tours and spotlight highlights over your own controls.

- **JS library:** driver.js
- **Demo app:** driver.js - [`z2ui5_cl_cci_sample_06`](src/00/z2ui5_cl_cci_sample_06.clas.abap)

<img width="1244" height="565" alt="The DriverJs sample" src="https://github.com/user-attachments/assets/a32d6e9d-ac58-4152-8af0-8d191fc51598" />

### FontAwesome

Font Awesome as UI5 icons and as CSS classes.

- **JS library:** Font Awesome
- **Demo app:** Font Awesome - [`z2ui5_cl_cci_sample_07`](src/00/z2ui5_cl_cci_sample_07.clas.abap)

<img width="1248" height="507" alt="The FontAwesome sample" src="https://github.com/user-attachments/assets/1545f3d3-0c26-4797-aba9-d1a1de108d4c" />

### AnimateCss

Makes the animate.css class names work on any control.

- **JS library:** animate.css
- **Demo app:** animate.css - [`z2ui5_cl_cci_sample_08`](src/00/z2ui5_cl_cci_sample_08.clas.abap)

<img width="1253" height="623" alt="The AnimateCss sample" src="https://github.com/user-attachments/assets/b6969b85-73e6-4a27-a7e2-91d78d170b5f" />

### ImageMapster

Image map that highlights, selects and reports the region clicked.

- **JS library:** none
- **Demo app:** ImageMapster - [`z2ui5_cl_cci_sample_09`](src/00/z2ui5_cl_cci_sample_09.clas.abap)

<img width="1245" height="508" alt="The ImageMapster sample" src="https://github.com/user-attachments/assets/b42ba83a-ed4a-43eb-9d06-25f46a493804" />

### Markdown

Renders a bound Markdown string as HTML, sanitized by default.

- **JS library:** marked, DOMPurify
- **Demo app:** Markdown - [`z2ui5_cl_cci_sample_10`](src/00/z2ui5_cl_cci_sample_10.clas.abap)

<img width="900" height="508" alt="The Markdown sample" src="https://github.com/user-attachments/assets/3dd6fed0-2014-4eed-af9f-45d91bfc8e37" />

### CodeEditor

UI5's own sap.ui.codeeditor, reachable from a view - the editor on the left of the Markdown demo.

- **JS library:** sap.ui.codeeditor, from UI5
- **Demo app:** Markdown - [`z2ui5_cl_cci_sample_10`](src/00/z2ui5_cl_cci_sample_10.clas.abap)

### BarcodeScanner

Scans every barcode in the camera picture at once, into an ABAP table.

- **JS library:** zxing-wasm
- **Demo app:** BarcodeScanner - [`z2ui5_cl_cci_sample_11`](src/00/z2ui5_cl_cci_sample_11.clas.abap)

<img width="1250" height="900" alt="The BarcodeScanner sample" src="img/barcode-scanner.png" />

### RichTextEditor

WYSIWYG editor for HTML, bound two-way - on OpenUI5 as on SAPUI5.

- **JS library:** SunEditor, DOMPurify
- **Demo app:** Rich Text Editor - [`z2ui5_cl_cci_sample_12`](src/00/z2ui5_cl_cci_sample_12.clas.abap)

<img width="1250" height="730" alt="The RichTextEditor sample" src="img/rich-text-editor.png" />

### NetworkStatus

Online, offline or server not reachable - icon, signal bars and latency, measured in the browser.

- **JS library:** none
- **Demo app:** Network Status - [`z2ui5_cl_cci_sample_13`](src/00/z2ui5_cl_cci_sample_13.clas.abap)

<img width="1250" height="300" alt="The NetworkStatus sample" src="img/network-status.png" />

### Clock

Date and time ticking in the browser; a button underneath, so it fits an overflow menu.

- **JS library:** none
- **Demo app:** Clock - [`z2ui5_cl_cci_sample_14`](src/00/z2ui5_cl_cci_sample_14.clas.abap)

<img width="1250" height="280" alt="The Clock sample" src="img/clock.png" />

### ScanInput

Scan field that keeps the focus, selects on focus, beeps on Error, soft keyboard on and off.

- **JS library:** none
- **Demo app:** Scan Input - [`z2ui5_cl_cci_sample_15`](src/00/z2ui5_cl_cci_sample_15.clas.abap)

<img width="1250" height="320" alt="The ScanInput sample" src="img/scan-input.png" />

### Gauge

Round gauge with a scale, coloured zones and a needle on the bound value.

- **JS library:** canvas-gauges
- **Demo app:** Gauge - [`z2ui5_cl_cci_sample_16`](src/00/z2ui5_cl_cci_sample_16.clas.abap)

<img width="1250" height="450" alt="The Gauge sample" src="img/gauge.png" />

### GridStack

Boxes on a grid, shown or dragged and resized; positions go back into the table.

- **JS library:** gridstack.js
- **Demo app:** GridStack - [`z2ui5_cl_cci_sample_17`](src/00/z2ui5_cl_cci_sample_17.clas.abap)

<img width="1250" height="680" alt="The GridStack sample" src="img/grid-stack.png" />

### FloorPlan

Zoomable plan of boxes with a fill level; the closer the view, the more each one shows.

- **JS library:** none
- **Demo app:** FloorPlan - [`z2ui5_cl_cci_sample_18`](src/00/z2ui5_cl_cci_sample_18.clas.abap)

<img width="1250" height="600" alt="The FloorPlan sample" src="img/floor-plan.png" />

### PdfDesigner

A page to draw a form on: texts, tables, images and barcodes, moved and resized with the mouse.

- **JS library:** pdfme
- **Demo app:** PdfDesigner - [`z2ui5_cl_cci_sample_19`](src/00/z2ui5_cl_cci_sample_19.clas.abap)

<img width="1250" height="700" alt="The PdfDesigner sample" src="img/pdf-designer.png" />

### WakeLock

Keeps the screen of the device on while the view is shown - wall screens, forklift terminals.

- **JS library:** none
- **Demo app:** WakeLock - [`z2ui5_cl_cci_sample_20`](src/00/z2ui5_cl_cci_sample_20.clas.abap)

<img width="640" height="88" alt="The WakeLock sample" src="img/wake-lock.png" />

### Speech

The browser reads a bound text aloud, and writes what it understood back.

- **JS library:** none
- **Demo app:** Speech - [`z2ui5_cl_cci_sample_21`](src/00/z2ui5_cl_cci_sample_21.clas.abap)

<img width="900" height="216" alt="The Speech sample" src="img/speech.png" />

### Heatmap

A table of cells, each the darker the larger its value; a click reports row and column.

- **JS library:** none
- **Demo app:** Heatmap - [`z2ui5_cl_cci_sample_22`](src/00/z2ui5_cl_cci_sample_22.clas.abap)

<img width="1250" height="477" alt="The Heatmap sample" src="img/heatmap.png" />

### FloorPlan routes

Lines and markers on a FloorPlan, and the shortest way around its boxes worked out in ABAP.

- **JS library:** none
- **Demo app:** FloorPlan routes - [`z2ui5_cl_cci_sample_23`](src/00/z2ui5_cl_cci_sample_23.clas.abap)

<img width="1250" height="795" alt="Lines and markers on a FloorPlan" src="img/floor-plan-routes.png" />

### KeyPress

A key pressed while the focus is in one control - Delete in a list - and not while the user types in a field.

- **JS library:** none
- **Demo app:** KeyPress - [`z2ui5_cl_cci_sample_24`](src/00/z2ui5_cl_cci_sample_24.clas.abap)

### FloorPlan layout

Places for the boxes nobody measured, below the others, and an outline around every group.

- **JS library:** none
- **Demo app:** FloorPlan layout - [`z2ui5_cl_cci_sample_25`](src/00/z2ui5_cl_cci_sample_25.clas.abap)

<img width="420" height="606" alt="Boxes placed by z2ui5_cl_cci_floor_layout" src="img/floor-layout.png" />

### Bands and levels

A number as a colour of the theme by thresholds, and values ranked into terciles.

- **JS library:** none
- **Demo app:** bands and levels - [`z2ui5_cl_cci_sample_26`](src/00/z2ui5_cl_cci_sample_26.clas.abap)

<img width="1248" height="380" alt="States and terciles from z2ui5_cl_cci_band" src="img/band.png" />

### Chart.js configs

Stacked bars, bars with a line and a threshold, and a timeline built from typed tables.

- **JS library:** Chart.js
- **Demo app:** Chart.js configs - [`z2ui5_cl_cci_sample_27`](src/00/z2ui5_cl_cci_sample_27.clas.abap)

<img width="1020" height="340" alt="Stacked bars and bars with a threshold from z2ui5_cl_cci_chartjs_cfg" src="img/chartjs-cfg.png" />

### WorldMap

A map of the world with markers, routes between them and countries coloured by a value.

- **JS library:** jsvectormap
- **Demo app:** WorldMap - [`z2ui5_cl_cci_sample_28`](src/00/z2ui5_cl_cci_sample_28.clas.abap)

<img width="1248" height="530" alt="The WorldMap sample" src="img/world-map.png" />

### Chart.js plugins

Sankey, treemap, calendar heatmap, choropleth and bubbles on the world map, from typed tables.

- **JS library:** Chart.js and its plugins
- **Demo app:** Chart.js plugins - [`z2ui5_cl_cci_sample_29`](src/00/z2ui5_cl_cci_sample_29.clas.abap)

<img width="1280" height="960" alt="Sankey, treemap, calendar heatmap, choropleth and bubble map" src="img/chartjs-plugins.png" />

### MicroChart

A line, columns or a bullet chart small enough for a table cell, coloured by a state.

- **JS library:** none
- **Demo app:** MicroChart - [`z2ui5_cl_cci_sample_30`](src/00/z2ui5_cl_cci_sample_30.clas.abap)

<img width="1248" height="290" alt="The MicroChart sample" src="img/micro-chart.png" />

### FillLevel

A silo, a tank or a rack that fills up to a share, coloured by bands.

- **JS library:** none
- **Demo app:** FillLevel - [`z2ui5_cl_cci_sample_31`](src/00/z2ui5_cl_cci_sample_31.clas.abap)

<img width="980" height="200" alt="The FillLevel sample" src="img/fill-level.png" />

### DocFlow

Document flow from order to invoice as a graph laid out left to right; a click reports the document.

- **JS library:** Cytoscape.js, cytoscape-dagre
- **Demo app:** DocFlow - [`z2ui5_cl_cci_sample_32`](src/00/z2ui5_cl_cci_sample_32.clas.abap)

<img width="1248" height="176" alt="The DocFlow sample" src="img/doc-flow.png" />

### Gantt

Bars on a time axis per row - work centres, dock doors; dragged dates go back into the table.

- **JS library:** Frappe Gantt
- **Demo app:** Gantt - [`z2ui5_cl_cci_sample_33`](src/00/z2ui5_cl_cci_sample_33.clas.abap)

<img width="1248" height="380" alt="The Gantt sample" src="img/gantt.png" />

### ImageMarkup

Arrows, circles, boxes and text drawn on a photo; the result goes back as a PNG.

- **JS library:** Konva
- **Demo app:** ImageMarkup - [`z2ui5_cl_cci_sample_34`](src/00/z2ui5_cl_cci_sample_34.clas.abap)

<img width="1248" height="482" alt="The ImageMarkup sample" src="img/image-markup.png" />

### Hall3D

A warehouse hall in 3D - racks with a fill level, doors, forklifts and routes; a click reports the bay.

- **JS library:** three.js
- **Demo app:** Hall3D - [`z2ui5_cl_cci_sample_35`](src/00/z2ui5_cl_cci_sample_35.clas.abap)

<img width="760" height="410" alt="The Hall3D sample" src="img/hall-3d.png" />

## Binding a configuration structure

Five controls take a whole configuration as one property (Chart.js config,
driver.js steps, ImageMapster options, workbook columns, validation rules). Bind
those with `omit_initial = abap_true`:

```abap
config = client->_bind( val          = ms_chart
                        omit_initial = abap_true )
```

The controls turn the ABAP field names into the camelCase names the libraries
read (`border_width` → `borderWidth`), so no mapper is needed. `_bind( )` takes
no mapper any more: the `custom_mapper` of older apps was removed from abap2UI5
- drop it and bind with `omit_initial = abap_true`.

ABAP has no "unset" for a structure component: fields you never touched still
serialize as `""`, `0` or `false`, and `borderWidth: 0` draws no border.
`omit_initial` drops initial fields so the library's own defaults survive, while
the entries of an array - a `0` in a dataset, a row of a table - are kept. The
flip side: a field that *is* meaningfully zero, empty or false cannot be sent
this way; `omit_initial_paths` limits the omission to the fields it lists, and
the types of ChartJs (`ty_flag`) and Validator (`minimum`, `maximum`) carry
such values as text, where only the empty string is initial. The `ty_flag`
of ChartJs, DriverJs, ImageMapster and ExportSpreadsheet takes `cs_flag-false`,
`cs_flag-true` (or `abap_true`) or stays empty for the library's default.

The boolean parameters of the `render( )` methods are text too, so that a
binding fits: `true` or `false`. Neither ABAP boolean fits as it is —
`abap_true` arrives as `X`, and `abap_false` turns into an empty string, which
drops the attribute, so the control keeps its default (`editable =
abap_false` leaves a field editable). Pass an ABAP flag through
`z2ui5_cl_cci=>bool( )`.

`z2ui5_cl_cci_json_filter`, which the samples used before, is gone, and so is
`custom_filter` on `_bind( )`: bind with `omit_initial = abap_true` instead.

## Third-party libraries

Sixteen controls wrap a library that is not part of UI5 — Chart.js 4 (with
its plugins, among them chartjs-chart-geo 4 and the world atlas of
world-atlas 2), bwip-js 4, driver.js 1, Font Awesome 7, animate.css 4,
marked 18 and SunEditor 3 (each together with DOMPurify 3), zxing-wasm 3,
canvas-gauges 2, gridstack.js 14, pdfme 6, jsvectormap 1 (WorldMap),
Cytoscape.js 3 with cytoscape-dagre 4 (DocFlow), Frappe Gantt 1,
Konva 10 (ImageMarkup) and three.js (Hall3D).
Each control loads its library on
first use, cached per URL, so ten charts on a page fetch Chart.js once.

The other fifteen need nothing: SignaturePad, Validator, NetworkStatus, Clock,
ScanInput, WakeLock, Speech and KeyPress are self-contained, ExportSpreadsheet and
CodeEditor use libraries the UI5 distribution already carries, ImageMapster,
FloorPlan, MicroChart and FillLevel draw their own SVG, and Heatmap plain HTML.

**Everything ships with the repository.** Each library is generated into an
ABAP class of its own under `src/01` (`z2ui5_cl_cci_lib_*`, about 14 MB of
text in all - 7.3 MB of it pdfme, 1.25 MB the barcode reader's WebAssembly
module, 1.1 MB bwip-js, 0.85 MB SunEditor, 0.58 MB three.js, 0.48 MB
Cytoscape.js with dagre) and served by the abap2UI5
endpoint:

```
<endpoint>?z2ui5-bundle=cci&z2ui5-name=lib/chart.umd.js&z2ui5-version=<hash>
```

The browser never leaves the SAP system, the Content-Security-Policy needs no
third-party host, and one destination is enough behind SAP Build Work Zone or
any other proxy. Nothing in the repository spells a URL out:
`tools/libs.json` names the npm package, `tools/vendor.mjs` reads the file
from `node_modules` in the version of `package.json`, and the generated
`app/webapp/cc/LibUrls.js` holds, per library, the name it is served under
and the hash of its text. `Util.loadScript`/`loadStyle` turn a name into the
URL above - the address the controls themselves were loaded from, with those
three parameters set and every other one (`sap-client`, a proxy's own) kept.
The hash makes the URL immutable, so the core answers it with a far-future
cache lifetime, and a new library version is a new URL. A version bump is an
edit to `package.json` plus `npm run build`.

A single library can still be redirected per control with the `liburl` /
`cssurl` property - anything that is not one of the names in `LibUrls.js` is
loaded as the URL it is:

```abap
z2ui5_cl_cci_chartjs=>render( view = page config = … liburl = `https://my.host/libs/chart.umd.js` ).
```

What happens to a library on its way into a class:

- **JavaScript is reprinted** (terser, no compress, no mangle): comments and
  layout go, every character outside 7-bit ASCII becomes an escape, nothing
  else changes - the generator parses the print a second time and compares the
  two programs. The licence banners go with the comments; the licence texts
  are in [LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt), and the header
  of every generated class names its package, version and licence.
- **Stylesheets are the published files**, with a character outside 7-bit
  ASCII written as a CSS escape and the source-map comment removed. A
  stylesheet that would request anything - a relative `url( )`, an `@import` -
  is refused by the generator: served by the endpoint, it would resolve
  against the endpoint.
- **The WebAssembly module of the barcode reader** is the one binary among the
  libraries, and a class holds text. So it travels the way Font Awesome's
  fonts do, as base64 inside a text: `lib/zxing_reader_wasm.js`, written by
  `tools/embed-wasm.mjs`, registers it for the control, which decodes it -
  nothing is fetched at run time. `npm test` decodes it back and compares it
  with the original byte for byte.
- **The world atlas is data**, a JSON file (`kind: "json"` in
  `tools/libs.json`): `tools/embed-json.mjs` makes it a script that registers
  the parsed object under its name (`window.z2ui5_cci_data`), which ChartJs
  loads next to chartjs-chart-geo - a script tag can load it, the endpoint
  serves it like any other library, and nothing is fetched at run time.
- **pdfme is bundled first.** It is published as ES modules with a tree of
  dependencies, not as one file a script tag can load, so esbuild makes one
  script of `tools/pdfme-entry.mjs` - the canvas and the four kinds of
  element - and everything that imports (`kind: "bundle"` in
  `tools/libs.json`), minified; that script is then printed like every other.
  The licence texts of all packages in the bundle, and the notices their
  sources carry, are in [LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt).
- **A text becomes string literals** of at most 200 characters, joined in
  methods of at most 2000 lines; a library too large for one class continues
  in a second (`z2ui5_cl_cci_lib_bwip`, `..._bwip_2`; pdfme takes ten). `npm test` reads every
  generated class back and compares it with the text that went in.

Nothing else reaches outside the SAP system: the libraries carry no absolute
URL they load from, and none of them opens an XHR, a `fetch` or a script tag
of its own - with three exceptions that are never taken. zxing-wasm's reader
would fetch its WebAssembly module from jsDelivr, but BarcodeScanner hands it
the module as bytes instead. SunEditor carries the endpoints of its embed and
video plugins and an XHR for uploads, but RichTextEditor registers neither
plugin and sets no upload URL - an image goes into the text as a data URI.
And pdfme fetches what a template names by URL - a font, an image, a PDF to
draw on - and, for such a PDF, a worker and a WebAssembly module next to its
own file; PdfDesigner hands it a blank page, the built-in font and no image,
and the address the bundle would compute for the two is a host that does not
exist (`pdfme.invalid`).

**UI5 itself is a separate question and lives outside this repository.**
abap2UI5 bootstraps from `https://sdk.openui5.org/...` unless told otherwise,
so a system without internet access also has to point `cs_config-src` at a
local distribution - see `z2ui5_cl_ui5_user_exit` in the framework. That is
what serves `sap.ui.export` and `sap.ui.codeeditor` too.

One consequence worth knowing:

- **Font Awesome travels in one stylesheet, fonts included - twice.** The
  endpoint serves text, so the webfonts are base64 data URIs inside
  `lib/fontawesome.css`: once under Font Awesome's own families, for
  `class="fa-solid fa-heart"`, and once under a family per collection
  (`fa-solid-900`, ...), for `sap-icon://fa-solid/heart` - UI5 draws an icon
  by font family alone, and Font Awesome tells solid from regular by weight.
  About 0.8 MB, fetched once and kept. The icons themselves are put into the
  IconPool from a table generated out of the package's metadata
  (`app/webapp/cc/FontAwesomeIcons.js`); nothing is read from a font
  directory unless an app passes `fonturi`.

## Branches

`main` is where development happens. `702` is **generated from it on every
push**: `ci-702` downports `main` to ABAP 7.02 (`npm run auto_downport`),
force-pushes the result and lints it. Never develop on it - a commit made there
is gone with the next run. Install it with abapGit exactly like `main` (the
table is under [Installation](#installation)).

The branch `local` - the libraries vendored into the BSP - is obsolete:
`main` ships every library itself.

## Troubleshooting

| Symptom | Cause |
|---|---|
| control stays blank, a request for `…/z2ui5_cci/cc/<Name>.js` or `resources/…` fails | abap2UI5 is older than this repository needs: it does not load the controls through `?z2ui5-bundle=cci` yet - update it |
| `?z2ui5-bundle=cci&z2ui5-name=…` answers 404 | the class `z2ui5_cl_cci_bundle` is missing or inactive (pull again, activate), or the name is unknown: control names are case-sensitive (`ChartJs`), a library is `lib/<file>` |
| the control is there, its library is not (console: `could not load …z2ui5-name=lib%2F…`) | open that URL: 404 means the installed `src/01` is incomplete or older than the control modules - pull and activate the whole package |
| console: `the address of the abap2UI5 endpoint is not known` | the control modules were loaded some other way than through the endpoint (a copy of `cc/` served as files) - the libraries are found relative to the script the core answers with |

In the browser, `<endpoint>?z2ui5-bundle=cci&z2ui5-name=SignaturePad` must
answer with JavaScript - one script that preloads `z2ui5_cci/cc/SignaturePad`
and the modules it depends on - and
`<endpoint>?z2ui5-bundle=cci&z2ui5-name=lib/purify.js` with the library. That
separates a problem of this repository from a frontend problem, which look
identical from inside the app.

## Adding your own control

1. write `app/webapp/cc/<Name>.js`, extending `sap.ui.core.Control` under
   `z2ui5_cci.cc.<Name>`, with no dependency on `z2ui5/…` modules
2. wraps a third-party library? add it to `package.json` with an exact version
   and to `tools/libs.json` (with a short `id` - it names the generated
   class) - the control reads the library's name from `z2ui5_cci/cc/LibUrls`
   and loads it with `Util.loadScript`/`loadStyle`, never from a literal URL.
   A WebAssembly module the library compiles gets an entry of
   `"kind": "wasm"` of its own (see `zxingWasmBinary`)
3. run `npm run build` - regenerates `LibUrls.js`, the licence file and the
   classes under `src/01`
4. add a builder class `z2ui5_cl_cci_<name>` next to the others; its
   `render( )` hands the parameters to `z2ui5_cl_cci=>tag( )` as `key=value`
   strings, which drops the empty ones (`z2ui5_cl_cci=>ele( )` for a control
   with children such as layoutData). The values are written as they are, so
   a binding stays a binding - literal text from user input is escaped by the
   app with `z2ui5_cl_ui5_view_builder=>escape_literal( )`
5. add a sample and a row in `z2ui5_cl_cci_sample_00=>model_init( )`

A module under `app/webapp/cc` is exactly one `sap.ui.define([...], ...)`
call in a file named with letters and digits; the modules of this library it
depends on are read from the source, and the system serves them along. A
library file is served as `lib/<target>`, a name of letters, digits, `_` and
`.` that ends in `.js` or `.css` - the generator refuses anything else.

## Layout

| Path | What it is |
|---|---|
| `app/webapp/cc/*.js` | the controls — plain UI5, the single source of truth |
| `app/webapp/cc/MapShapes.js` | the image-map geometry, split out so it can be unit-tested |
| `app/webapp/cc/BarcodeCollector.js` | what BarcodeScanner keeps between frames, split out likewise |
| `app/webapp/cc/LibUrls.js` | **generated**: the name and the hash of every library |
| `app/webapp/cc/FontAwesomeIcons.js` | **generated**: the icons of Font Awesome Free and their code points, per IconPool collection |
| `tools/libs.json` | the third-party libraries — npm package, file, served name, class id |
| `tools/vendor.mjs` | reads the libraries from `node_modules`; writes `LibUrls.js` and the licence file |
| `tools/app2abap.mjs` | generates the classes under `src/01` |
| `tools/abap-text.mjs`, `tools/print.mjs` | a text as ABAP string literals; the terser print |
| `tools/embed-wasm.mjs` | carries a WebAssembly module as base64 inside a script |
| `tools/*.test.mjs` | unit tests — here, not under `app/`, where they would be generated into ABAP |
| `LICENSES-THIRD-PARTY.txt` | **generated**: the licence texts of the libraries |
| `src/z2ui5_cl_cci*.clas.abap` | the library and one view builder per control |
| `src/00/` | the overview app and the samples |
| `src/01/` | **generated**: `z2ui5_cl_cci_bundle` (what the core calls), the control modules, one class per library |

Every ABAP object of this repository lives in the `z2ui5_xx_cci` namespace
(`z2ui5_cl_cci`, `z2ui5_cl_cci_<control>`, `z2ui5_cl_cci_sample_NN`) — the same
one-token repository prefix the samples repository uses with `z2ui5_xx_smp`.
The frontend carries the same token: `z2ui5_cci` is the resourceRoot the
abap2UI5 frontend reserves, the bundle name in `?z2ui5-bundle=cci` and the UI5
module namespace `z2ui5_cci.cc`. It needs an abap2UI5 that serves that
bundle; older ones looked for a BSP `Z2UI5_CCI` and cannot resolve the
controls.

## Building something only your company needs?

This repository is for controls worth sharing. For a customer's **own**
frontend artefacts — an in-house reuse library, a corporate icon font, company
CSS — use
[abap2UI5-addons/customer-frontend-extension](https://github.com/abap2UI5-addons/customer-frontend-extension).
It has a reserved resourceRoot of its own (`z2ui5_ccc` instead of
`z2ui5_cci`) and still ships as a BSP application, so the two can be installed
side by side and neither needs a change to abap2UI5.

## Development

Run what CI runs:

```sh
npm ci
npm run check
```

CI runs abaplint against the abap2UI5 framework in both syntax versions,
syntax-checks every control, runs the Node tests and the browser check, and
fails if any generated artefact — the classes under `src/01`, `LibUrls.js`,
the licence file — has drifted from its source (`npm run build`).

## Contributing

Issues and pull requests are welcome - see [CONTRIBUTING.md](CONTRIBUTING.md)
and, for the rules of the code, [AGENTS.md](AGENTS.md). Security issues:
the [security policy](https://github.com/abap2UI5-addons/custom-controls/security/policy).

## License

MIT - see [LICENSE](LICENSE).
