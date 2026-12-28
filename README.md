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

**Ready-to-use custom controls for [abap2UI5](https://github.com/abap2UI5/abap2UI5)**
— signature pad, charts, barcodes and a multi-barcode scanner, Excel export,
form validation, product tours, Font Awesome, Markdown, a rich text editor, a
gauge, a floor plan, a world map, a document flow, a Gantt chart, photo markup,
a warehouse hall in 3D, a Kanban board, an org chart, a scheduler, a project
plan, a data grid, a document preview, a 3D model viewer, text recognition (OCR),
text analysis (people, places, dates and amounts in an English text) and more. Each one is
a builder class with one `render( )` method.

**Live demo: [abap2ui5-addons.github.io/custom-controls](https://abap2ui5-addons.github.io/custom-controls/)**
— every control and its demo, click through them in your browser. abap2UI5
and this addon are transpiled from ABAP to JavaScript and run inside the tab:
no SAP system, no server ([web/](web/README.md)).

> Part of [abap2UI5-addons](https://github.com/abap2UI5-addons) - addons and apps for [abap2UI5](https://github.com/abap2UI5/abap2UI5), installed with [abapGit](https://abapgit.org).

## Why

The controls ship **outside the framework** and **entirely as ABAP**: the
JavaScript of every control and of every library it wraps is generated into
ABAP classes and served through the one abap2UI5 endpoint - no BSP, no ICF
node, no CDN, no change to abap2UI5.

## Installation

Requirements:

- Standard ABAP 7.50 or higher, or ABAP Cloud
- NetWeaver 7.02 - 7.40: the branch `702` (abap2UI5 from its `702` branch too)
- an [abap2UI5](https://github.com/abap2UI5/abap2UI5) that serves
  `?z2ui5-bundle=cci` (see [Troubleshooting](#troubleshooting))

Install with [abapGit](https://abapgit.org): first abap2UI5, then this
repository - `main`, or `702` for NetWeaver 7.02 - 7.40. Nothing else is needed;
the package `src/01` holds about 40 MB of generated library classes.

Start with **`?app_start=z2ui5_cl_cci_sample_00`** - the overview lists every
control and opens its demo.

Upgrading from an older pull: the BSP `Z2UI5_CCI` and its ICF nodes are gone,
and four classes were renamed on 2026-11-26 - abapGit does not delete the old
objects, see [changelog.txt](changelog.txt).

| Old class | New class |
|---|---|
| `z2ui5_cl_cci_rich_text_editor` | `z2ui5_cl_cci_rich_text` |
| `z2ui5_cl_cci_barcode_scanner` | `z2ui5_cl_cci_barcode_scan` |
| `z2ui5_cl_cci_network_status` | `z2ui5_cl_cci_net_status` |
| `z2ui5_cl_cci_signature_pad` | `z2ui5_cl_cci_signature` |

## Usage

Declare the namespace once per view, then call the builder of a control:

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

Properties bind, values are written back into your ABAP variables, and events
arrive like those of any built-in control.

## Features

Each control is a builder class with one `render( )` method; its demo app shows
how to call it. The licence of each library is given in brackets; the full
texts are in [LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt). Start a demo with `?app_start=<class>`, or
browse all of them from `z2ui5_cl_cci_sample_00`.

### SignaturePad

Canvas for mouse, finger or stylus; hands the stroke over as a base64 PNG.

- **Class:** [`z2ui5_cl_cci_signature`](src/z2ui5_cl_cci_signature.clas.abap)
- **JS library:** none
- **Demo app:** Signature Capture - [`z2ui5_cl_cci_sample_01`](src/00/z2ui5_cl_cci_sample_01.clas.abap)

<img width="769" height="597" alt="The SignaturePad sample" src="https://github.com/user-attachments/assets/8aa59505-c73e-4f56-8df9-71b127fea574" />

### ExportSpreadsheet

Exports the rows a table is bound to as .xlsx, in the browser.

- **Class:** [`z2ui5_cl_cci_spreadsheet`](src/z2ui5_cl_cci_spreadsheet.clas.abap)
- **JS library:** sap.ui.export, comes with UI5
- **Demo app:** Spreadsheet Export - [`z2ui5_cl_cci_sample_02`](src/00/z2ui5_cl_cci_sample_02.clas.abap)

<img width="1252" height="459" alt="The ExportSpreadsheet sample" src="https://github.com/user-attachments/assets/d56be5d4-f43c-4812-94f8-083e38d0fcc2" />

### Validator

Checks a form against rules declared in ABAP, without a roundtrip.

- **Class:** [`z2ui5_cl_cci_validator`](src/z2ui5_cl_cci_validator.clas.abap)
- **JS library:** none
- **Demo app:** Validator - [`z2ui5_cl_cci_sample_03`](src/00/z2ui5_cl_cci_sample_03.clas.abap)

<img width="1246" height="636" alt="The Validator sample" src="https://github.com/user-attachments/assets/c47560cc-503e-439e-a907-f2ff76790b70" />

### ChartJs

Chart.js canvas driven by a bound ABAP structure.

- **Class:** [`z2ui5_cl_cci_chartjs`](src/z2ui5_cl_cci_chartjs.clas.abap)
- **JS library:** Chart.js (MIT)
- **Demo app:** Chart.js - [`z2ui5_cl_cci_sample_04`](src/00/z2ui5_cl_cci_sample_04.clas.abap)

<img width="1248" height="630" alt="The ChartJs sample" src="https://github.com/user-attachments/assets/7b20eb12-1823-4b25-a3ad-0dfcab95077a" />

### Barcode

Barcodes and QR codes with bwip-js, rendered in the browser.

- **Class:** [`z2ui5_cl_cci_barcode`](src/z2ui5_cl_cci_barcode.clas.abap)
- **JS library:** bwip-js (MIT)
- **Demo app:** Barcode - [`z2ui5_cl_cci_sample_05`](src/00/z2ui5_cl_cci_sample_05.clas.abap)

<img width="1250" height="626" alt="The Barcode sample" src="https://github.com/user-attachments/assets/5dbed958-a00d-4b4d-9bc1-e36007e51e7c" />

### DriverJs

Product tours and spotlight highlights over your own controls.

- **Class:** [`z2ui5_cl_cci_driverjs`](src/z2ui5_cl_cci_driverjs.clas.abap)
- **JS library:** driver.js (MIT)
- **Demo app:** driver.js - [`z2ui5_cl_cci_sample_06`](src/00/z2ui5_cl_cci_sample_06.clas.abap)

<img width="1244" height="565" alt="The DriverJs sample" src="https://github.com/user-attachments/assets/a32d6e9d-ac58-4152-8af0-8d191fc51598" />

### FontAwesome

Font Awesome as UI5 icons and as CSS classes.

- **Class:** [`z2ui5_cl_cci_font_awesome`](src/z2ui5_cl_cci_font_awesome.clas.abap)
- **JS library:** Font Awesome Free (icons CC BY 4.0, fonts SIL OFL 1.1, code MIT)
- **Demo app:** Font Awesome - [`z2ui5_cl_cci_sample_07`](src/00/z2ui5_cl_cci_sample_07.clas.abap)

<img width="1248" height="507" alt="The FontAwesome sample" src="https://github.com/user-attachments/assets/1545f3d3-0c26-4797-aba9-d1a1de108d4c" />

### AnimateCss

Makes the animate.css class names work on any control.

- **Class:** [`z2ui5_cl_cci_animate_css`](src/z2ui5_cl_cci_animate_css.clas.abap)
- **JS library:** animate.css (MIT)
- **Demo app:** animate.css - [`z2ui5_cl_cci_sample_08`](src/00/z2ui5_cl_cci_sample_08.clas.abap)

<img width="1253" height="623" alt="The AnimateCss sample" src="https://github.com/user-attachments/assets/b6969b85-73e6-4a27-a7e2-91d78d170b5f" />

### ImageMapster

Image map that highlights, selects and reports the region clicked.

- **Class:** [`z2ui5_cl_cci_imagemapster`](src/z2ui5_cl_cci_imagemapster.clas.abap)
- **JS library:** none
- **Demo app:** ImageMapster - [`z2ui5_cl_cci_sample_09`](src/00/z2ui5_cl_cci_sample_09.clas.abap)

<img width="1245" height="508" alt="The ImageMapster sample" src="https://github.com/user-attachments/assets/b42ba83a-ed4a-43eb-9d06-25f46a493804" />

### Markdown

Renders a bound Markdown string as HTML, sanitized by default.

- **Class:** [`z2ui5_cl_cci_markdown`](src/z2ui5_cl_cci_markdown.clas.abap)
- **JS library:** marked (MIT), DOMPurify (MPL-2.0 or Apache-2.0)
- **Demo app:** Markdown - [`z2ui5_cl_cci_sample_10`](src/00/z2ui5_cl_cci_sample_10.clas.abap)

<img width="900" height="508" alt="The Markdown sample" src="https://github.com/user-attachments/assets/3dd6fed0-2014-4eed-af9f-45d91bfc8e37" />

### CodeEditor

UI5's own sap.ui.codeeditor, reachable from a view - the editor on the left of the Markdown demo.

- **Class:** [`z2ui5_cl_cci_code_editor`](src/z2ui5_cl_cci_code_editor.clas.abap)
- **JS library:** sap.ui.codeeditor, comes with UI5
- **Demo app:** Markdown - [`z2ui5_cl_cci_sample_10`](src/00/z2ui5_cl_cci_sample_10.clas.abap)

<img width="704" height="352" alt="The CodeEditor in the Markdown sample" src="img/code-editor.png" />

### BarcodeScanner

Scans every barcode in the camera picture at once, into an ABAP table.

- **Class:** [`z2ui5_cl_cci_barcode_scan`](src/z2ui5_cl_cci_barcode_scan.clas.abap)
- **JS library:** zxing-wasm (MIT)
- **Demo app:** BarcodeScanner - [`z2ui5_cl_cci_sample_11`](src/00/z2ui5_cl_cci_sample_11.clas.abap)

<img width="1250" height="900" alt="The BarcodeScanner sample" src="img/barcode-scanner.png" />

### RichTextEditor

WYSIWYG editor for HTML, bound two-way - on OpenUI5 as on SAPUI5.

- **Class:** [`z2ui5_cl_cci_rich_text`](src/z2ui5_cl_cci_rich_text.clas.abap)
- **JS library:** SunEditor (MIT), DOMPurify (MPL-2.0 or Apache-2.0)
- **Demo app:** Rich Text Editor - [`z2ui5_cl_cci_sample_12`](src/00/z2ui5_cl_cci_sample_12.clas.abap)

<img width="1250" height="730" alt="The RichTextEditor sample" src="img/rich-text-editor.png" />

### NetworkStatus

Online, offline or server not reachable - icon, signal bars and latency, measured in the browser.

- **Class:** [`z2ui5_cl_cci_net_status`](src/z2ui5_cl_cci_net_status.clas.abap)
- **JS library:** none
- **Demo app:** Network Status - [`z2ui5_cl_cci_sample_13`](src/00/z2ui5_cl_cci_sample_13.clas.abap)

<img width="1250" height="300" alt="The NetworkStatus sample" src="img/network-status.png" />

### Clock

Date and time ticking in the browser; a button underneath, so it fits an overflow menu.

- **Class:** [`z2ui5_cl_cci_clock`](src/z2ui5_cl_cci_clock.clas.abap)
- **JS library:** none
- **Demo app:** Clock - [`z2ui5_cl_cci_sample_14`](src/00/z2ui5_cl_cci_sample_14.clas.abap)

<img width="1250" height="280" alt="The Clock sample" src="img/clock.png" />

### ScanInput

Scan field that keeps the focus, selects on focus, beeps on Error, soft keyboard on and off.

- **Class:** [`z2ui5_cl_cci_scan_input`](src/z2ui5_cl_cci_scan_input.clas.abap)
- **JS library:** none
- **Demo app:** Scan Input - [`z2ui5_cl_cci_sample_15`](src/00/z2ui5_cl_cci_sample_15.clas.abap)

<img width="1250" height="320" alt="The ScanInput sample" src="img/scan-input.png" />

### Gauge

Round gauge with a scale, coloured zones and a needle on the bound value.

- **Class:** [`z2ui5_cl_cci_gauge`](src/z2ui5_cl_cci_gauge.clas.abap)
- **JS library:** canvas-gauges (MIT)
- **Demo app:** Gauge - [`z2ui5_cl_cci_sample_16`](src/00/z2ui5_cl_cci_sample_16.clas.abap)

<img width="1250" height="450" alt="The Gauge sample" src="img/gauge.png" />

### GridStack

Boxes on a grid, shown or dragged and resized; positions go back into the table.

- **Class:** [`z2ui5_cl_cci_gridstack`](src/z2ui5_cl_cci_gridstack.clas.abap)
- **JS library:** gridstack.js (MIT)
- **Demo app:** GridStack - [`z2ui5_cl_cci_sample_17`](src/00/z2ui5_cl_cci_sample_17.clas.abap)

<img width="1250" height="680" alt="The GridStack sample" src="img/grid-stack.png" />

### FloorPlan

Zoomable plan of boxes with a fill level; the closer the view, the more each one shows.

- **Class:** [`z2ui5_cl_cci_floor_plan`](src/z2ui5_cl_cci_floor_plan.clas.abap)
- **JS library:** none
- **Demo app:** FloorPlan - [`z2ui5_cl_cci_sample_18`](src/00/z2ui5_cl_cci_sample_18.clas.abap)

<img width="1250" height="600" alt="The FloorPlan sample" src="img/floor-plan.png" />

### PdfDesigner

A page to draw a form on: texts, tables, images and barcodes, moved and resized with the mouse.

- **Class:** [`z2ui5_cl_cci_pdf_designer`](src/z2ui5_cl_cci_pdf_designer.clas.abap)
- **JS library:** pdfme (MIT; the packages bundled with it are in LICENSES-THIRD-PARTY.txt)
- **Demo app:** PdfDesigner - [`z2ui5_cl_cci_sample_19`](src/00/z2ui5_cl_cci_sample_19.clas.abap)

<img width="1250" height="700" alt="The PdfDesigner sample" src="img/pdf-designer.png" />

### WakeLock

Keeps the screen of the device on while the view is shown - wall screens, forklift terminals.

- **Class:** [`z2ui5_cl_cci_wake_lock`](src/z2ui5_cl_cci_wake_lock.clas.abap)
- **JS library:** none
- **Demo app:** WakeLock - [`z2ui5_cl_cci_sample_20`](src/00/z2ui5_cl_cci_sample_20.clas.abap)

<img width="640" height="88" alt="The WakeLock sample" src="img/wake-lock.png" />

### Speech

The browser reads a bound text aloud, and writes what it understood back.

> **Listening leaves the system.** Speech recognition is the browser's Web
> Speech API: Chrome and Edge send the audio to a service of their vendor
> (Google, Microsoft) to recognise it - it needs internet access, and what is
> said leaves the building. This happens inside the browser, not in a request
> of the control, so no Content-Security-Policy stops it. Check it with your
> data protection rules before you switch `listen` on; reading aloud uses the
> voices of the device and stays local.

- **Class:** [`z2ui5_cl_cci_speech`](src/z2ui5_cl_cci_speech.clas.abap)
- **JS library:** none
- **Demo app:** Speech - [`z2ui5_cl_cci_sample_21`](src/00/z2ui5_cl_cci_sample_21.clas.abap)

<img width="900" height="216" alt="The Speech sample" src="img/speech.png" />

### Heatmap

A table of cells, each the darker the larger its value; a click reports row and column.

- **Class:** [`z2ui5_cl_cci_heatmap`](src/z2ui5_cl_cci_heatmap.clas.abap)
- **JS library:** none
- **Demo app:** Heatmap - [`z2ui5_cl_cci_sample_22`](src/00/z2ui5_cl_cci_sample_22.clas.abap)

<img width="1250" height="477" alt="The Heatmap sample" src="img/heatmap.png" />

### FloorPlan routes

Lines and markers on a FloorPlan, and the shortest way around its boxes worked out in ABAP.

- **Class:** [`z2ui5_cl_cci_floor_route`](src/z2ui5_cl_cci_floor_route.clas.abap)
- **JS library:** none
- **Demo app:** FloorPlan routes - [`z2ui5_cl_cci_sample_23`](src/00/z2ui5_cl_cci_sample_23.clas.abap)

<img width="1250" height="795" alt="Lines and markers on a FloorPlan" src="img/floor-plan-routes.png" />

### KeyPress

A key pressed while the focus is in one control - Delete in a list - and not while the user types in a field.

- **Class:** [`z2ui5_cl_cci_key_press`](src/z2ui5_cl_cci_key_press.clas.abap)
- **JS library:** none
- **Demo app:** KeyPress - [`z2ui5_cl_cci_sample_24`](src/00/z2ui5_cl_cci_sample_24.clas.abap)

### FloorPlan layout

Places for the boxes nobody measured, below the others, and an outline around every group.

- **Class:** [`z2ui5_cl_cci_floor_layout`](src/z2ui5_cl_cci_floor_layout.clas.abap)
- **JS library:** none
- **Demo app:** FloorPlan layout - [`z2ui5_cl_cci_sample_25`](src/00/z2ui5_cl_cci_sample_25.clas.abap)

<img width="420" height="606" alt="Boxes placed by z2ui5_cl_cci_floor_layout" src="img/floor-layout.png" />

### Bands and levels

A number as a colour of the theme by thresholds, and values ranked into terciles.

- **Class:** [`z2ui5_cl_cci_band`](src/z2ui5_cl_cci_band.clas.abap)
- **JS library:** none
- **Demo app:** bands and levels - [`z2ui5_cl_cci_sample_26`](src/00/z2ui5_cl_cci_sample_26.clas.abap)

<img width="1248" height="380" alt="States and terciles from z2ui5_cl_cci_band" src="img/band.png" />

### Chart.js configs

Stacked bars, bars with a line and a threshold, and a timeline built from typed tables.

- **Class:** [`z2ui5_cl_cci_chartjs_cfg`](src/z2ui5_cl_cci_chartjs_cfg.clas.abap)
- **JS library:** Chart.js (MIT)
- **Demo app:** Chart.js configs - [`z2ui5_cl_cci_sample_27`](src/00/z2ui5_cl_cci_sample_27.clas.abap)

<img width="1020" height="340" alt="Stacked bars and bars with a threshold from z2ui5_cl_cci_chartjs_cfg" src="img/chartjs-cfg.png" />

### WorldMap

A map of the world with markers, routes between them and countries coloured by a value.

- **Class:** [`z2ui5_cl_cci_world_map`](src/z2ui5_cl_cci_world_map.clas.abap)
- **JS library:** jsvectormap (MIT)
- **Demo app:** WorldMap - [`z2ui5_cl_cci_sample_28`](src/00/z2ui5_cl_cci_sample_28.clas.abap)

<img width="1248" height="530" alt="The WorldMap sample" src="img/world-map.png" />

### Chart.js plugins

Sankey, treemap, calendar heatmap, choropleth and bubbles on the world map, from typed tables.

- **Class:** [`z2ui5_cl_cci_chartjs_cfg`](src/z2ui5_cl_cci_chartjs_cfg.clas.abap)
- **JS library:** Chart.js and its plugins (MIT), world-atlas (ISC)
- **Demo app:** Chart.js plugins - [`z2ui5_cl_cci_sample_29`](src/00/z2ui5_cl_cci_sample_29.clas.abap)

<img width="1280" height="960" alt="Sankey, treemap, calendar heatmap, choropleth and bubble map" src="img/chartjs-plugins.png" />

### MicroChart

A line, columns or a bullet chart small enough for a table cell, coloured by a state.

- **Class:** [`z2ui5_cl_cci_micro_chart`](src/z2ui5_cl_cci_micro_chart.clas.abap)
- **JS library:** none
- **Demo app:** MicroChart - [`z2ui5_cl_cci_sample_30`](src/00/z2ui5_cl_cci_sample_30.clas.abap)

<img width="1248" height="290" alt="The MicroChart sample" src="img/micro-chart.png" />

### FillLevel

A silo, a tank or a rack that fills up to a share, coloured by bands.

- **Class:** [`z2ui5_cl_cci_fill_level`](src/z2ui5_cl_cci_fill_level.clas.abap)
- **JS library:** none
- **Demo app:** FillLevel - [`z2ui5_cl_cci_sample_31`](src/00/z2ui5_cl_cci_sample_31.clas.abap)

<img width="980" height="200" alt="The FillLevel sample" src="img/fill-level.png" />

### DocFlow

Document flow from order to invoice as a graph laid out left to right; a click reports the document.

- **Class:** [`z2ui5_cl_cci_doc_flow`](src/z2ui5_cl_cci_doc_flow.clas.abap)
- **JS library:** Cytoscape.js, cytoscape-dagre (MIT)
- **Demo app:** DocFlow - [`z2ui5_cl_cci_sample_32`](src/00/z2ui5_cl_cci_sample_32.clas.abap)

<img width="1248" height="176" alt="The DocFlow sample" src="img/doc-flow.png" />

### Gantt

Bars on a time axis per row - work centres, dock doors; dragged dates go back into the table.

- **Class:** [`z2ui5_cl_cci_gantt`](src/z2ui5_cl_cci_gantt.clas.abap)
- **JS library:** Frappe Gantt (MIT)
- **Demo app:** Gantt - [`z2ui5_cl_cci_sample_33`](src/00/z2ui5_cl_cci_sample_33.clas.abap)

<img width="1248" height="380" alt="The Gantt sample" src="img/gantt.png" />

### ImageMarkup

Arrows, circles, boxes and text drawn on a photo; the result goes back as a PNG.

- **Class:** [`z2ui5_cl_cci_image_markup`](src/z2ui5_cl_cci_image_markup.clas.abap)
- **JS library:** Konva (MIT)
- **Demo app:** ImageMarkup - [`z2ui5_cl_cci_sample_34`](src/00/z2ui5_cl_cci_sample_34.clas.abap)

<img width="1248" height="482" alt="The ImageMarkup sample" src="img/image-markup.png" />

### Hall3D

A warehouse hall in 3D - racks with a fill level, doors, forklifts and routes; a click reports the bay.

- **Class:** [`z2ui5_cl_cci_hall_3d`](src/z2ui5_cl_cci_hall_3d.clas.abap)
- **JS library:** three.js (MIT)
- **Demo app:** Hall3D - [`z2ui5_cl_cci_sample_35`](src/00/z2ui5_cl_cci_sample_35.clas.abap)

<img width="760" height="410" alt="The Hall3D sample" src="img/hall-3d.png" />

### Chart.js finance and quality

Waterfall, control chart, Pareto, burn-down, box plot and funnel, built from typed tables.

- **Class:** [`z2ui5_cl_cci_chartjs_cfg`](src/z2ui5_cl_cci_chartjs_cfg.clas.abap)
- **JS library:** Chart.js, chartjs-chart-boxplot, chartjs-chart-funnel (MIT)
- **Demo app:** Chart.js finance and quality - [`z2ui5_cl_cci_sample_36`](src/00/z2ui5_cl_cci_sample_36.clas.abap)

<img width="1280" height="1062" alt="Waterfall, control chart, Pareto, burn-down, box plot and funnel" src="img/chartjs-finance.png" />

### PaymentQr

The EPC QR code (GiroCode) and the Swiss QR-bill code built and checked in ABAP - IBAN, references, character set, length - and drawn by the Barcode control.

- **Class:** [`z2ui5_cl_cci_payment_qr`](src/z2ui5_cl_cci_payment_qr.clas.abap)
- **JS library:** bwip-js (MIT)
- **Demo app:** PaymentQr - [`z2ui5_cl_cci_sample_37`](src/00/z2ui5_cl_cci_sample_37.clas.abap)

<img width="1280" height="905" alt="A Swiss QR-bill code with its form and payload" src="img/payment-qr.png" />

### Kanban

A board of columns with cards dragged from one to the next, with WIP limits; the new order goes back into the table.

- **Class:** [`z2ui5_cl_cci_kanban`](src/z2ui5_cl_cci_kanban.clas.abap)
- **JS library:** SortableJS (MIT)
- **Demo app:** Kanban - [`z2ui5_cl_cci_sample_38`](src/00/z2ui5_cl_cci_sample_38.clas.abap)

<img width="1248" height="608" alt="The Kanban sample" src="img/kanban.png" />

### OrgChart

An organisation chart laid out top down - photos or initials, vacancies, teams folded with a click or a key; a click reports the person.

- **Class:** [`z2ui5_cl_cci_org_chart`](src/z2ui5_cl_cci_org_chart.clas.abap)
- **JS library:** Cytoscape.js, cytoscape-dagre (MIT)
- **Demo app:** OrgChart - [`z2ui5_cl_cci_sample_39`](src/00/z2ui5_cl_cci_sample_39.clas.abap)

<img width="1248" height="628" alt="The OrgChart sample" src="img/org-chart.png" />

### Scheduler

Entries on a timeline per resource - technicians, rooms, machines - dragged and stretched, a free range selected to create one.

- **Class:** [`z2ui5_cl_cci_scheduler`](src/z2ui5_cl_cci_scheduler.clas.abap)
- **JS library:** EventCalendar (MIT)
- **Demo app:** Scheduler - [`z2ui5_cl_cci_sample_40`](src/00/z2ui5_cl_cci_sample_40.clas.abap)

<img width="1248" height="461" alt="The Scheduler sample" src="img/scheduler.png" />

### ProjectGantt

A project plan with phases, tasks, milestones and their dependencies; dragged dates, progress and new links go back into the tables.

- **Class:** [`z2ui5_cl_cci_proj_gantt`](src/z2ui5_cl_cci_proj_gantt.clas.abap)
- **JS library:** dhtmlxGantt Community Edition (MIT)
- **Demo app:** ProjectGantt - [`z2ui5_cl_cci_sample_41`](src/00/z2ui5_cl_cci_sample_41.clas.abap)

<img width="1248" height="669" alt="The ProjectGantt sample" src="img/project-gantt.png" />

### DataGrid

Cells to type into and paste into from Excel, grouped with sums, undo and redo; every change goes back into the table.

- **Class:** [`z2ui5_cl_cci_data_grid`](src/z2ui5_cl_cci_data_grid.clas.abap)
- **JS library:** Tabulator (MIT)
- **Demo app:** DataGrid - [`z2ui5_cl_cci_sample_42`](src/00/z2ui5_cl_cci_sample_42.clas.abap)

<img width="1248" height="689" alt="The DataGrid sample" src="img/data-grid.png" />

### DocPreview

An attachment shown without download - Word, pictures, text, CSV, JSON, PDF.

- **Class:** [`z2ui5_cl_cci_doc_preview`](src/z2ui5_cl_cci_doc_preview.clas.abap)
- **JS library:** docx-preview (Apache-2.0), JSZip (MIT), Viewer.js (MIT)
- **Demo app:** DocPreview - [`z2ui5_cl_cci_sample_43`](src/00/z2ui5_cl_cci_sample_43.clas.abap)

<img width="1248" height="625" alt="The DocPreview sample" src="img/doc-preview.png" />

### ModelViewer

A 3D model of a product or a spare part - glTF, STL or OBJ - turned, parts coloured by a state or hidden; a click reports the part.

- **Class:** [`z2ui5_cl_cci_model_viewer`](src/z2ui5_cl_cci_model_viewer.clas.abap)
- **JS library:** three.js (MIT)
- **Demo app:** ModelViewer - [`z2ui5_cl_cci_sample_44`](src/00/z2ui5_cl_cci_sample_44.clas.abap)

<img width="1248" height="616" alt="The ModelViewer sample" src="img/model-viewer.png" />

### Formula

A formula written in TeX - an order quantity, a price rule, a tolerance - drawn in the theme's text colour; a TeX that cannot be read is shown with its message and reported.

- **Class:** [`z2ui5_cl_cci_formula`](src/z2ui5_cl_cci_formula.clas.abap)
- **JS library:** KaTeX (MIT; its fonts SIL OFL 1.1), DOMPurify (MPL-2.0 or Apache-2.0)
- **Demo app:** Formula - [`z2ui5_cl_cci_sample_45`](src/00/z2ui5_cl_cci_sample_45.clas.abap)

<img width="1248" height="830" alt="The Formula sample" src="img/formula.png" />

### DiffView

What changed between two texts - versions of a contract, a long text, a source - or in a unified diff, side by side or inline; the lines added and deleted go back into ABAP.

- **Class:** [`z2ui5_cl_cci_diff_view`](src/z2ui5_cl_cci_diff_view.clas.abap)
- **JS library:** diff2html (MIT), jsdiff (BSD-3-Clause), Hogan.js (Apache-2.0), DOMPurify (MPL-2.0 or Apache-2.0)
- **Demo app:** DiffView - [`z2ui5_cl_cci_sample_46`](src/00/z2ui5_cl_cci_sample_46.clas.abap)

<img width="1248" height="519" alt="The DiffView sample" src="img/diff-view.png" />

### ImageCrop

A photo picked or taken with the camera of a phone, cut to a frame of a fixed or free aspect ratio, turned if needed and made at most so many pixels and bytes - written back as a data URL, for a damage report, a badge, a meter reading.

- **Class:** [`z2ui5_cl_cci_image_crop`](src/z2ui5_cl_cci_image_crop.clas.abap)
- **JS library:** Cropper.js (MIT), Compressor.js (MIT)
- **Demo app:** ImageCrop - [`z2ui5_cl_cci_sample_47`](src/00/z2ui5_cl_cci_sample_47.clas.abap)

<img width="1248" height="887" alt="The ImageCrop sample" src="img/image-crop.png" />

### FlowEditor

Steps and the links between them, moved and linked by the user - an approval workflow, the operations of a routing, an onboarding process; the steps and links go back into ABAP after every change.

- **Class:** [`z2ui5_cl_cci_flow_editor`](src/z2ui5_cl_cci_flow_editor.clas.abap)
- **JS library:** Drawflow (MIT), DOMPurify (MPL-2.0 or Apache-2.0)
- **Demo app:** FlowEditor - [`z2ui5_cl_cci_sample_48`](src/00/z2ui5_cl_cci_sample_48.clas.abap)

<img width="1248" height="900" alt="The FlowEditor sample" src="img/flow-editor.png" />

### MindMap

A mind map of topics bound as flat rows - the causes of a quality problem, the work of a kick-off; topics added, renamed, moved, folded and removed with the mouse or the keyboard go back into ABAP.

- **Class:** [`z2ui5_cl_cci_mind_map`](src/z2ui5_cl_cci_mind_map.clas.abap)
- **JS library:** Mind Elixir (MIT)
- **Demo app:** MindMap - [`z2ui5_cl_cci_sample_49`](src/00/z2ui5_cl_cci_sample_49.clas.abap)

<img width="1248" height="649" alt="The MindMap sample" src="img/mind-map.png" />

### Terminal

A command line whose commands ABAP answers - a support console, a scanner dialogue: the user types a command, ABAP adds the text of its answer in the same roundtrip, coloured by a value state.

- **Class:** [`z2ui5_cl_cci_terminal`](src/z2ui5_cl_cci_terminal.clas.abap)
- **JS library:** xterm.js with its FitAddon (MIT)
- **Demo app:** Terminal - [`z2ui5_cl_cci_sample_50`](src/00/z2ui5_cl_cci_sample_50.clas.abap)

<img width="1248" height="520" alt="The Terminal sample" src="img/terminal.png" />

### Panorama

A 360-degree photo turned and zoomed with the mouse, a finger or the keyboard - a rack inspection, a site walk, a room before a handover - with hot spots from a table that mark findings; pressing one or clicking the photo goes back into ABAP. It needs WebGL and says so where there is none.

- **Class:** [`z2ui5_cl_cci_panorama`](src/z2ui5_cl_cci_panorama.clas.abap)
- **JS library:** Pannellum (MIT)
- **Demo app:** Panorama - [`z2ui5_cl_cci_sample_51`](src/00/z2ui5_cl_cci_sample_51.clas.abap)

<img width="1248" height="900" alt="The Panorama sample" src="img/panorama.png" />

### Survey

A questionnaire written as SurveyJS JSON in ABAP - a supplier self-assessment, a customer survey, a checklist: pages, questions of every kind, validation, questions shown only when they apply; the answers go back into ABAP as JSON and as rows. Only the free Form Library: no Survey Creator.

- **Class:** [`z2ui5_cl_cci_survey`](src/z2ui5_cl_cci_survey.clas.abap)
- **JS library:** SurveyJS Form Library - survey-core with Signature Pad, survey-js-ui with Preact (MIT), DOMPurify (MPL-2.0 or Apache-2.0)
- **Demo app:** Survey - [`z2ui5_cl_cci_sample_52`](src/00/z2ui5_cl_cci_sample_52.clas.abap)

<img width="1248" height="900" alt="The Survey sample" src="img/survey.png" />

### Diagram

A diagram written as mermaid text in ABAP - the order-to-cash process, the states of a document, the EDI messages with a customer, a project plan, a pie: drawn in the colours and the font of the UI5 theme. A press on a node of a flowchart, a class, a state or an entity raises nodePress with its key; a text that is no diagram is shown with its message and raises error. Labels are text (securityLevel strict), a click directive is not run, a picture of another host is not loaded, and the text cannot change the theme or the security settings. Laid out by dagre: mermaid's ELK layout is not shipped.

- **Class:** [`z2ui5_cl_cci_diagram`](src/z2ui5_cl_cci_diagram.clas.abap)
- **JS library:** mermaid (MIT) with d3 (ISC), chevrotain (Apache-2.0), d3-sankey and d3 1.x/2.x parts (BSD-3-Clause), DOMPurify (MPL-2.0 or Apache-2.0) and other MIT packages - all listed in [LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt); $$ math $$ in a label with the KaTeX of Formula
- **Demo app:** Diagram - [`z2ui5_cl_cci_sample_53`](src/00/z2ui5_cl_cci_sample_53.clas.abap)

<img width="1248" height="551" alt="The Diagram sample" src="img/diagram.png" />

### Ocr

Reads the printed text of a photo - a type plate, a delivery note, a label - into a bound string. On a phone the button opens the camera.

> **Recognised in the browser.** tesseract.js runs Tesseract OCR as
> WebAssembly in a Web Worker; no picture is sent anywhere. Engine and
> language data ship with this library and come from the abap2UI5 endpoint:
> the first picture loads about 8 MB for English (4.5 MB compressed), German
> adds 1.8 MB - the browser keeps them. A picture takes about half a second
> on a desktop, more on a phone. Printed text only: handwriting is not read.

- **Class:** [`z2ui5_cl_cci_ocr`](src/z2ui5_cl_cci_ocr.clas.abap)
- **JS library:** tesseract.js (Apache-2.0) with Tesseract, Leptonica and the image libraries it is built with; the language data of tessdata_best (Apache-2.0). This software is based in part on the work of the Independent JPEG Group.
- **Demo app:** Ocr - [`z2ui5_cl_cci_sample_54`](src/00/z2ui5_cl_cci_sample_54.clas.abap)

<img width="1250" height="900" alt="The Ocr sample" src="img/ocr.png" />

### Nlp

What is in an English text - an order that comes in as an e-mail, a note on a service order, a complaint: people, places, organisations, dates, amounts, percentages, phone numbers, e-mail addresses, URLs and the patterns of your app, marked in the text and written back as rows ABAP reads.

```abap
z2ui5_cl_cci_nlp=>render( view     = box
                          value    = client->_bind( mv_text )
                          entities = client->_bind( mt_entity )    " z2ui5_cl_cci_nlp=>ty_t_entity
                          patterns = client->_bind( mt_pattern )   " z2ui5_cl_cci_nlp=>ty_t_pattern
                          analyzed = client->_event( `ANALYZED` ) ).
```

A row has the kind, the text, its normal form, its place in the text, the
value of an amount, a percentage or a number (`$4,500` -> `4500`) and, for a
date, its first and last moment as ISO 8601 - "next Friday" counted from
`today`, which is the browser's unless you pass one. A pattern is a match in
[the syntax of compromise](https://compromise.cool/): name `Item`, match
`[<qty>#Value] #Plural of [<material>#Noun+]` gives a row `Item` for
`20 pallets of concrete` and rows `Item.qty` and `Item.material` for its
named groups, with the index of their hit. `terms`, bound where it is
wanted, is every word with its root (pallets: pallet, shipped: ship) and its
tags. `analyzed` fires when the rows hold something new - the rows ABAP sends
back fire nothing - and `entityPress` when a mark is pressed.

> **English, by rules, in the browser.** compromise reads English with rules
> and word lists, not with a language model: it is quick (an e-mail in a few
> hundredths of a second, a page of 400 words in a tenth to a third on a desktop),
> gives the same answer every time and asks no server - the
> text never leaves the browser. It is not always right - a name it does not
> know, an unusual sentence - and a text in another language gives little. A
> range reads as compromise reads it: "by Friday" ends on the Thursday.

- **Class:** [`z2ui5_cl_cci_nlp`](src/z2ui5_cl_cci_nlp.clas.abap)
- **JS library:** compromise (MIT) with efrt and suffix-thumb (MIT); compromise-dates (MIT) with spacetime and spacetime-holiday (Apache-2.0)
- **Demo app:** Nlp - [`z2ui5_cl_cci_sample_55`](src/00/z2ui5_cl_cci_sample_55.clas.abap)

<img width="1000" height="782" alt="The Nlp sample: the three texts from the buttons on top, a mark pressed, the draft ABAP filled, a text of its own typed and marked" src="img/nlp.gif" />

### Scene3D

A 3D scene from ABAP tables: whatever is built of boxes and cylinders - a production line, a machine and its parts, a truck at a dock. Every row is one solid with its place, size and colour; parts of one group are hovered, pressed and moved together, and labels float above a place. A part whose row changes glides to where it is now - the exploded view of an assembly is a changed table - and a group travels along the points of a path, once or in a loop, without a roundtrip per frame. Turned, zoomed and panned with the mouse or two fingers; `partpress` and `labelpress` report the group and the label.

Where [Hall3D](#hall3d) knows what a warehouse is - racks, levels, doors, routes - Scene3D knows nothing: it draws what the table says.

- **Class:** [`z2ui5_cl_cci_scene_3d`](src/z2ui5_cl_cci_scene_3d.clas.abap)
- **JS library:** three.js (MIT)
- **Demo app:** Scene3D - [`z2ui5_cl_cci_sample_56`](src/00/z2ui5_cl_cci_sample_56.clas.abap)

<img width="760" height="560" alt="The Scene3D sample: a filling line with a tank, a filler, a conveyor and a palletiser, and a pump taken apart" src="img/scene-3d.png" />

### CargoLoad

A load floor in 3D that the user loads by hand: the floor of a truck, a container, a pallet or a shelf as a grid of cells, and the items of a table on it or on the dock beside it. An item is dragged onto the floor, to another place, onto another item or back - with the mouse, a finger or the keyboard (Tab, the arrow keys, T to turn, Delete to unload). The place is written into the bound table and `change` says what happened; a drop that is not allowed puts the item back and `reject` says why: outside the floor, the place taken, the payload exceeded, nothing below that carries it. A dot marks the centre of mass.

The rules are in ABAP as well: `refusal( )` checks a place the way the control does - the table that comes back is input -, `balance( )` gives the weight, the load on the two ends, the centre of mass and the covered share of the floor, and `plan( )` loads what waits, from the front or balanced around the middle.

- **Class:** [`z2ui5_cl_cci_cargo_load`](src/z2ui5_cl_cci_cargo_load.clas.abap)
- **JS library:** three.js (MIT)
- **Demo app:** CargoLoad - [`z2ui5_cl_cci_sample_57`](src/00/z2ui5_cl_cci_sample_57.clas.abap)

<img width="760" height="521" alt="The CargoLoad sample: a trailer loaded with nine pallets around its middle, three more waiting on the dock" src="img/cargo-load.png" />

### ImageInspect

A picture inspected in the browser: the control looks at the pixels of a photo, an upload or a drawing, frames what it finds, writes the findings into a bound table and raises `inspect`. The picture stays in the browser; ABAP gets the rows and decides what they mean. Two modes: `compare` finds where the picture differs from a reference - a scratch, a missing screw - and `count` finds the things of one colour and tells the ones that carry a mark of another colour - cartons on a table and the red stickers on the damaged ones.

> **Arithmetic on pixels, not a trained model.** It needs an even light, the
> same view as the reference and things that stand apart; it says where a
> picture differs, not what it shows. A picture of another origin may not be
> read by the browser - the control then raises `error`.

- **Class:** [`z2ui5_cl_cci_img_inspect`](src/z2ui5_cl_cci_img_inspect.clas.abap)
- **JS library:** none - a canvas and its pixels
- **Demo app:** ImageInspect - [`z2ui5_cl_cci_sample_58`](src/00/z2ui5_cl_cci_sample_58.clas.abap)

<img width="760" height="290" alt="The ImageInspect sample: a scratched flange with the region framed, and six cartons counted, one of them marked" src="img/image-inspect.png" />

### ExcelBridge

For an app in the task pane of an Excel add-in: writes a bound table into the workbook - as an Excel table, at a cell, the selection or a new sheet - and reads the user's selection into a bound table; reports every new selection if asked. Strings stay text, numbers numbers, ISO dates become Excel dates; more than `maxcells` cells (at most 100000) are refused. Office.js is the add-in's host page's: in a plain browser the control is an invisible placeholder and write and read fire `onerror`.

- **Class:** [`z2ui5_cl_cci_excel_bridge`](src/z2ui5_cl_cci_excel_bridge.clas.abap)
- **JS library:** none - Office.js comes with the add-in
- **Demo app:** none here - the add-in and its demo `z2ui5_cl_xl_demo` are [abap2UI5-addons/embed-excel](https://github.com/abap2UI5-addons/embed-excel)

Moved here from abap2UI5 (`z2ui5.cc.ExcelBridge`) on 2026-12-12: same
attributes and events, the namespace is `z2ui5_cci.cc`.

### NativeBridgeScan

A scan button for an app inside the abap2UI5 native mobile shell: the device's own scanner, through the bridge the shell injects, into a bound string. Outside the shell an invisible placeholder - `showinbrowser` draws the button anyway, and a press fires `onerror`. In a browser, scan with the camera through BarcodeScanner.

- **Class:** [`z2ui5_cl_cci_native_scan`](src/z2ui5_cl_cci_native_scan.clas.abap)
- **JS library:** none - the bridge comes with the shell
- **Demo app:** none here - the shell and its demo `z2ui5_cl_mobile_poc` are [abap2UI5-addons/embed-mobile](https://github.com/abap2UI5-addons/embed-mobile)

Moved here from abap2UI5 (`z2ui5.cc.NativeBridgeScan`) on 2026-12-12: same
attributes and events, the namespace is `z2ui5_cci.cc`.

## Binding a configuration structure

ChartJs, DriverJs, ImageMapster, ExportSpreadsheet and Validator take a whole
configuration as one structure. Bind it with `omit_initial = abap_true`, so
that the library keeps its defaults for the fields you leave empty:

```abap
config = client->_bind( val          = ms_chart
                        omit_initial = abap_true )
```

The controls turn ABAP field names into camelCase (`border_width` →
`borderWidth`). An option that has to be sent as false is a `ty_flag`: set it
to `cs_flag-false`. Boolean parameters of `render( )` are text (`true`,
`false`); pass an ABAP flag through `z2ui5_cl_cci=>bool( )`.

The other way round, a boolean parameter of an event (`collapsed` of
OrgChart's `toggle`, `selected` of FloorPlan's `itemPress`, `allDay` of
Scheduler's `select`) reaches `client->get_event_arg( )` as an ABAP flag:
compare it with `abap_true`, not with the text `true`.

## Third-party libraries

Every library ships with the repository: it is generated into an ABAP class
under `src/01` (`z2ui5_cl_cci_lib_*`) and served by the abap2UI5 endpoint as
`<endpoint>?z2ui5-bundle=cci&z2ui5-name=lib/<file>&z2ui5-version=<hash>`. The
browser never leaves the SAP system, and a control loads its library once, on
first use. `liburl` / `cssurl` load a library from another URL instead. The
licences are in [LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt).

Most controls need nothing beyond a Content-Security-Policy of `'self'`. The
exceptions: BarcodeScanner and Ocr compile WebAssembly (`script-src
'wasm-unsafe-eval'` - for Ocr in the policy the endpoint's answers carry,
since its worker is loaded from there; it needs no `blob:` and no `data:`); DocPreview draws a Word file with inline styles
(`style-src 'unsafe-inline'`), pictures as `data:` URLs (`img-src data:`) and
a PDF in a frame of a `blob:` URL (`frame-src blob:`); ProjectGantt's
stylesheet carries its icon font as a `data:` URL (`font-src data:`), as
Font Awesome does, and so does Formula's: KaTeX's fonts. ImageCrop shows the
picture through `blob:` URLs, never as a `data:` URL, and Compressor.js reads
it back the same way (`img-src blob:`). Panorama decodes its photo itself
and hands it to WebGL: it needs no exception, not even for pictures.
Survey needs none either, unless a form has a signature pad or a file
question: they show their picture as a `data:` URL (`img-src data:`).
Diagram needs none: mermaid sets style attributes while it draws, which
the control sets through the CSSOM instead, and its stylesheet goes into the
page as a constructed stylesheet - no `style-src 'unsafe-inline'`.

UI5 itself is not part of this: a system without internet access points
abap2UI5's `cs_config-src` at a local UI5 (see `z2ui5_cl_ui5_user_exit`).

## Branches

`main` is where development happens. `702` is generated from it by CI on every
push (downported to ABAP 7.02) - never commit to it.

## Troubleshooting

| Symptom | Cause |
|---|---|
| a control stays blank, a request for `…/z2ui5_cci/cc/<Name>.js` fails | abap2UI5 is too old to serve `?z2ui5-bundle=cci` - update it |
| `?z2ui5-bundle=cci&z2ui5-name=…` answers 404 | `z2ui5_cl_cci_bundle` is missing or inactive, or the name is wrong (case-sensitive) |
| the control loads, its library does not | `src/01` is incomplete - pull and activate the whole package |

`<endpoint>?z2ui5-bundle=cci&z2ui5-name=SignaturePad` must answer with
JavaScript - that separates a problem of this repository from one of the app.

## Adding your own control

1. write `app/webapp/cc/<Name>.js` (a `sap.ui.core.Control` under `z2ui5_cci.cc.<Name>`)
2. a third-party library goes into `package.json` and `tools/libs.json`
3. `npm run build` regenerates `LibUrls.js`, the licence file and `src/01`
4. add a builder class `z2ui5_cl_cci_<name>` with a `render( )` method - at
   most 25 characters, so that the namespace rename still fits (see
   [AGENTS.md](AGENTS.md#namespace-rename))
5. add a sample, a row in `z2ui5_cl_cci_sample_00` and an entry under
   [Features](#features)

## Layout

| Path | What it is |
|---|---|
| `src/` | one builder class per control |
| `src/00/` | the overview app and the samples |
| `src/01/` | **generated**: the control modules and one class per library |
| `app/webapp/cc/` | the JavaScript of the controls |
| `tools/` | the generators and the Node tests |

## Building something only your company needs?

Use
[customer-frontend-extension](https://github.com/abap2UI5-addons/customer-frontend-extension)
for in-house controls, icons or CSS - it installs side by side with this one.

## Development

```sh
npm ci
npm run check
```

See [CONTRIBUTING.md](CONTRIBUTING.md) and [AGENTS.md](AGENTS.md).

## Contributing

Issues and pull requests are welcome - see [CONTRIBUTING.md](CONTRIBUTING.md).
Security issues: the [security policy](https://github.com/abap2UI5-addons/custom-controls/security/policy).

## License

MIT - see [LICENSE](LICENSE).
