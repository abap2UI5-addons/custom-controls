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

**Thirty-seven ready-to-use custom controls for
[abap2UI5](https://github.com/abap2UI5/abap2UI5)** — signature pad, charts,
barcodes, a scanner that reads several barcodes at once, Excel export, form
validation, product tours, Font Awesome, animations, clickable image maps,
Markdown, a code editor, a rich text editor, a network status display, a
clock, a scan field, a gauge with a needle, a grid of boxes the user can
rearrange, a zoomable floor plan with routes and markers, a page to draw a PDF
form on, a screen wake lock, speech output, a heatmap, a document flow, a
Gantt chart, markup on photos, a warehouse hall in 3D, a Kanban board and an
organisation chart. Each one is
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

| Control | What it does | Builder | Sample |
|---|---|---|---|
| SignaturePad | sign with mouse, finger or stylus → base64 PNG | `z2ui5_cl_cci_signature` | `..._sample_01` |
| ExportSpreadsheet | export a table's rows as `.xlsx`, in the browser | `z2ui5_cl_cci_spreadsheet` | `..._sample_02` |
| Validator | check a form against ABAP rules without a roundtrip | `z2ui5_cl_cci_validator` | `..._sample_03` |
| ChartJs | [Chart.js](https://www.chartjs.org) charts from a bound structure | `z2ui5_cl_cci_chartjs` | `..._sample_04` |
| Barcode | barcodes and QR codes with [bwip-js](https://bwip-js.metafloor.com) | `z2ui5_cl_cci_barcode` | `..._sample_05` |
| DriverJs | product tours and spotlights with [driver.js](https://driverjs.com) | `z2ui5_cl_cci_driverjs` | `..._sample_06` |
| FontAwesome | [Font Awesome](https://fontawesome.com) as UI5 icons and CSS classes | `z2ui5_cl_cci_font_awesome` | `..._sample_07` |
| AnimateCss | [animate.css](https://animate.style) class names on any control | `z2ui5_cl_cci_animate_css` | `..._sample_08` |
| ImageMapster | clickable, highlighting regions on an image | `z2ui5_cl_cci_imagemapster` | `..._sample_09` |
| Markdown | Markdown from ABAP as HTML, with [marked](https://marked.js.org) | `z2ui5_cl_cci_markdown` | `..._sample_10` |
| CodeEditor | UI5's own `sap.ui.codeeditor`, reachable from a view | `z2ui5_cl_cci_code_editor` | inside `..._sample_10` |
| BarcodeScanner | every barcode in the camera picture at once → an ABAP table, or identical labels counted, with [zxing-wasm](https://github.com/Sec-ant/zxing-wasm) | `z2ui5_cl_cci_barcode_scan` | `..._sample_11` |
| RichTextEditor | a WYSIWYG editor for HTML with [SunEditor](https://github.com/JiHong88/SunEditor) — on OpenUI5 too | `z2ui5_cl_cci_rich_text` | `..._sample_12` |
| NetworkStatus | online, offline or server not reachable — icon, signal bars, latency, measured in the browser | `z2ui5_cl_cci_net_status` | `..._sample_13` |
| Clock | date and time ticking in the browser, fits an overflow menu | `z2ui5_cl_cci_clock` | `..._sample_14` |
| ScanInput | a scan field that keeps the focus, selects on focus, beeps and vibrates on Error, soft keyboard on and off | `z2ui5_cl_cci_scan_input` | `..._sample_15` |
| Gauge | a round gauge with a scale, coloured zones and a needle on the bound value, with [canvas-gauges](https://canvas-gauges.com) | `z2ui5_cl_cci_gauge` | `..._sample_16` |
| GridStack | boxes on a grid, shown or dragged and resized by the user, positions written back into the ABAP table, with [gridstack.js](https://gridstackjs.com) | `z2ui5_cl_cci_gridstack` | `..._sample_17` |
| FloorPlan | a zoomable plan of boxes with a state and a fill level — a storage hall, a shop floor — that shows more of each box the closer the view | `z2ui5_cl_cci_floor_plan` | `..._sample_18` |
| PdfDesigner | a page to draw a form on — texts, lines, boxes, tables, images and barcodes, moved and resized with the mouse, written back into the ABAP table — with [pdfme](https://pdfme.com) | `z2ui5_cl_cci_pdf_designer` | `..._sample_19` |
| WakeLock | keeps the screen of the device on while the view is shown - a wall screen, a forklift terminal | `z2ui5_cl_cci_wake_lock` | `..._sample_20` |
| Speech | the browser reads a bound text aloud, and writes back what it understood | `z2ui5_cl_cci_speech` | `..._sample_21` |
| Heatmap | a table of cells, each the darker the larger its value; a click reports row and column | `z2ui5_cl_cci_heatmap` | `..._sample_22` |
| FloorPlan routes | lines and markers on a FloorPlan, and the shortest way around its boxes worked out in ABAP | `z2ui5_cl_cci_floor_route` | `..._sample_23` |
| KeyPress | a key pressed while the focus is in one control — Delete in a list, Enter in a form — and not while the user types in a field | `z2ui5_cl_cci_key_press` | `..._sample_24` |
| FloorPlan layout | places for the boxes nobody measured, below the others, and an outline around every group | `z2ui5_cl_cci_floor_layout` | `..._sample_25` |
| Bands and levels | a number as a colour of the theme by thresholds or bands, values ranked into terciles | `z2ui5_cl_cci_band` | `..._sample_26` |
| Chart.js configs | stacked bars, bars and lines with a threshold, a timeline - a `ty_chart` from typed tables | `z2ui5_cl_cci_chartjs_cfg` | `..._sample_27` |
| WorldMap | markers, lines between them and countries coloured by a value with a legend on a zoomable map of the world, with [jsvectormap](https://github.com/themustafaomar/jsvectormap); a click on a marker or a country reports its key | `z2ui5_cl_cci_world_map` | `..._sample_28` |
| Chart.js plugins | sankey, treemap, calendar heatmap, choropleth and bubbles on a world map - Chart.js with [chartjs-chart-sankey](https://github.com/kurkle/chartjs-chart-sankey), [-treemap](https://github.com/kurkle/chartjs-chart-treemap), [-matrix](https://github.com/kurkle/chartjs-chart-matrix) and [-geo](https://github.com/sgratzl/chartjs-chart-geo) | `z2ui5_cl_cci_chartjs_cfg` | `..._sample_29` |
| MicroChart | a line, columns or a bullet chart small enough for a table cell, coloured by a state | `z2ui5_cl_cci_micro_chart` | `..._sample_30` |
| FillLevel | a silo, a tank or a rack filled up to a percentage, coloured by the bands of `z2ui5_cl_cci_band` | `z2ui5_cl_cci_fill_level` | `..._sample_31` |
| DocFlow | a document flow - order, delivery, warehouse tasks, handling unit, goods issue, invoice - laid out left to right with [Cytoscape.js](https://js.cytoscape.org) and dagre; a click reports the document | `z2ui5_cl_cci_doc_flow` | `..._sample_32` |
| Gantt | bars on a time axis, several per row - production orders per work centre, trucks per dock door; dragged dates and progress go back into the table, with [Frappe Gantt](https://frappe.io/gantt) | `z2ui5_cl_cci_gantt` | `..._sample_33` |
| ImageMarkup | arrows, ellipses, rectangles, freehand and text drawn on a photo, sent back as a PNG, with [Konva](https://konvajs.org) | `z2ui5_cl_cci_image_markup` | `..._sample_34` |
| Hall3D | a warehouse hall in 3D - racks with a fill level, doors, forklifts, routes - with [three.js](https://threejs.org); a click reports the bay | `z2ui5_cl_cci_hall_3d` | `..._sample_35` |
| Chart.js finance and quality | waterfall, control chart, Pareto, burn-down, box plot and funnel from typed tables - with [chartjs-chart-boxplot](https://github.com/sgratzl/chartjs-chart-boxplot) and [chartjs-chart-funnel](https://github.com/sgratzl/chartjs-chart-funnel) | `z2ui5_cl_cci_chartjs_cfg` | `..._sample_36` |
| PaymentQr | the EPC QR code (GiroCode) and the Swiss QR-bill code built and checked in ABAP, drawn by the Barcode control | `z2ui5_cl_cci_payment_qr` | `..._sample_37` |
| Kanban | a board of columns with cards dragged from one to the next or up and down, with WIP limits; the new order goes back into the table, with [SortableJS](https://sortablejs.github.io/Sortable/) | `z2ui5_cl_cci_kanban` | `..._sample_38` |
| OrgChart | an organisation chart laid out top down - photos or initials, vacancies, teams folded with a click - with [Cytoscape.js](https://js.cytoscape.org) and dagre; a click reports the person | `z2ui5_cl_cci_org_chart` | `..._sample_39` |
| ModelViewer | a 3D model of a product or a spare part - glTF, STL or OBJ - turned and zoomed, parts coloured by a state, hidden or see-through, with [three.js](https://threejs.org); a click reports the part | `z2ui5_cl_cci_model_viewer` | `..._sample_44` |
| DataGrid | cells to type into and paste into from Excel, like a spreadsheet - planning values, price lists; every edit goes back into the bound table, with [Tabulator](https://tabulator.info) | `z2ui5_cl_cci_data_grid` | `..._sample_42` |
| DocPreview | an attachment shown without a download - a Word document with [docx-preview](https://github.com/VolodymyrBaydalka/docxjs), pictures with zoom and a gallery with [Viewer.js](https://fengyuanchen.github.io/viewerjs), a PDF, a text | `z2ui5_cl_cci_doc_preview` | `..._sample_43` |
| Scheduler | entries on resources over time - service orders per technician, room bookings - in timeline, week, month and list views; dragged, stretched and newly selected entries go back to ABAP, with [EventCalendar](https://github.com/vkurko/calendar) | `z2ui5_cl_cci_scheduler` | `..._sample_40` |
| ProjectGantt | a project plan - phases, tasks, milestones and their FS/SS/FF/SF links in a grid and on a time axis; dragged dates, progress and new links go back into the tables, with [dhtmlxGantt](https://github.com/DHTMLX/gantt) (Community Edition) | `z2ui5_cl_cci_proj_gantt` | `..._sample_41` |

Sample classes are `z2ui5_cl_cci_sample_NN` — start any of them directly with
`?app_start=…`, or browse them from `z2ui5_cl_cci_sample_00`, which lists one
row per demo along with the third-party library each control needs. CodeEditor
has no row there because it has no demo of its own: it is the editor on the
left of the Markdown demo.

### SignaturePad

`value` (base64 PNG, bind two-way), `width`, `height`, `linewidth`, `linecolor`,
`editable` · event `change`.

The value is published on pointer-up, not per mouse move. To clear the pad, set
the bound variable to empty.

<img width="769" height="597" alt="The SignaturePad sample" src="https://github.com/user-attachments/assets/8aa59505-c73e-4f56-8df9-71b127fea574" />

### ExportSpreadsheet

`tableid`, `columns` (a `ty_t_column` table), `filename`, `sheetname`, `text`,
`icon`, `type`, `tooltip`, `enabled`, `status` · event `exported`.

Reads the bound table in the browser, so the data makes no second trip to the
backend. Bind `columns` with `omit_initial = abap_true`; the control turns the
field names into camelCase itself. `display_unit`, `auto_scale`,
`display_timezone` and `utc` are `ty_flag` (`cs_flag-false` switches them
off), `scale` is text so that `0` decimals is sent. Needs SAPUI5 — under OpenUI5 `sap.ui.export` is missing and the button
renders disabled.

<img width="1252" height="459" alt="The ExportSpreadsheet sample" src="https://github.com/user-attachments/assets/d56be5d4-f43c-4812-94f8-083e38d0fcc2" />

### Validator

`rules` (a `ty_t_rule` table), `trigger`, `valid`, `errors` · event `validated`.

Rule fields: `field`, `type` (`number`/`integer`), `format` (`email`/`date`),
`pattern`, `required`, `minlength`, `maxlength`, `minimum`, `maximum`,
`message`. No external library — works without internet access. `minimum` and
`maximum` are text: empty means no limit, so a limit of `0` is checked too
(bind the rules with `omit_initial = abap_true`).

`required` fails an empty text, an unticked CheckBox or RadioButton, a Switch
that is off, and a MultiComboBox or MultiInput with nothing selected — for
those two the selected keys / tokens are the value, not the typed text.

`trigger` runs the check when it changes to a value above 0. A view rebuilt by
`view_display` (after a navigation back, say) does not run the last check
again: the value a new control is built with counts only when the previous
control at the same binding did not already have it. The same holds for
DriverJs.

<img width="1246" height="636" alt="The Validator sample" src="https://github.com/user-attachments/assets/c47560cc-503e-439e-a907-f2ff76790b70" />

### ChartJs

`config` (a `ty_chart` structure), `width`, `height`, `plugins`, `liburl` ·
event `elementpress`.

`config` is the Chart.js configuration verbatim, so anything the Chart.js docs
describe works from ABAP. Change the structure and the chart updates in
place — the framework pushes the changed model on its own. `plugins` takes the
names from
`z2ui5_cl_cci_chartjs=>cs_plugin` (`datalabels`, `autocolors`, `deferred`,
`annotation`, `venn`, `wordcloud`, `sankey`, `treemap`, `matrix`, `geo`,
`boxplot`, `funnel`). A
plugin is handed to the one chart that names it, so labels or colours asked
for by one chart do not appear on the others. The exceptions touch Chart.js'
page-wide registry because Chart.js offers no other way: `annotation` (its
element types; it draws nothing on a chart without annotations) and the chart
types `venn`, `wordcloud`, `sankey`, `treemap`, `matrix`, `choropleth`,
`bubbleMap`, `boxplot`, `violin` and `funnel`.

The chart types of the four last plugins need functions where ABAP has data -
the colour of a rectangle, the size of a cell - so the control fills those in
(`ChartTypes.js`): a sankey's flows come as `data_flow` with `nodes` for their
names and colours, a treemap's table as `tree` (`group`, `name`, `value`,
`color`), a calendar's cells as `data_matrix`, the countries and places of a
map as `data_geo`. `geo` brings the world (Natural Earth 1:110m, as TopoJSON
from [world-atlas](https://github.com/topojson/world-atlas)) along as a
library file; a country is named by its ISO code (`DE`), its numeric code or
its name. A click reports the key of what was hit - the country code, the
day, the bin - as `label`.

Bind `config` with `omit_initial = abap_true` and nothing else: the control
turns the ABAP field names into the camelCase names Chart.js reads
(`border_width` → `borderWidth`). An option whose Chart.js default is true —
`responsive`, `legend-display`, `tooltip-enabled`, `ticks-display`, … — is a
`ty_flag`: set it to `cs_flag-false` to switch it off (`omit_initial` would
drop an `abap_false`, and Chart.js would fall back to true), `cs_flag-true` or
`abap_true` to switch it on, leave it empty for the default. Fractions
(`line-tension`, `datalabels-opacity`) are `ty_fraction`, dash patterns
(`border_dash`, `tick_border_dash`, `dash`) a `ty_dash` table of segment
lengths, and the numbers where `0` or a fraction counts (`ticks-step_size`,
`suggested_min`, `suggested_max`, the tension animation's `from` and `to`) a
`ty_number` text. `maintain_aspect_ratio = cs_flag-false` lets the chart fill
the height of the control; a dataset's `data_span` holds floating bars
(`x` from and to, `y` the row) and is sent as its `data`.

**`z2ui5_cl_cci_chartjs_cfg`** fills a `ty_chart` from typed tables for three
charts that come up again and again: `stacked_bar( labels series )`,
`bar_line( labels bars lines thresholds )` - the thresholds horizontal lines of
the `annotation` plugin, which the chart is then rendered with - and
`timeline( rows series axis_min axis_max )`, bars from an hour to an hour. The
result is a `ty_chart` like any other (sample 27). Five more for the plugins
(sample 29) - render the chart with the plugin named in brackets:

| Method | From | Plugin |
|---|---|---|
| `sankey( flows nodes )` | `from`, `to`, `value` - and a name and a colour per node | `sankey` |
| `treemap( items )` | `group`, `name`, `value`, `color` - a box per group | `treemap` |
| `calendar_heatmap( days color )` | `date`, `value` - weeks from Monday, a cell per day | `matrix` |
| `geo_choropleth( values label scheme )` | `code` (ISO 3166 alpha-2), `value`, `text` | `geo` |
| `geo_bubbles( points label color )` | `key`, `name`, `latitude`, `longitude`, `value` | `geo` |

```abap
s_sales = z2ui5_cl_cci_chartjs_cfg=>geo_choropleth( values = VALUE #( ( code = `DE` value = 1250 )
                                                                     ( code = `FR` value = 860 ) ) ).
z2ui5_cl_cci_chartjs=>render( view    = page
                              config  = client->_bind( val = s_sales omit_initial = abap_true )
                              plugins = z2ui5_cl_cci_chartjs=>cs_plugin-geo ).
```

Six more for controlling and quality - waterfall, control chart, Pareto,
burn-down, box plot, funnel - are described under
[Chart.js finance and quality](#chartjs-finance-and-quality) (sample 36).

<img width="1248" height="630" alt="The ChartJs sample" src="https://github.com/user-attachments/assets/7b20eb12-1823-4b25-a3ad-0dfcab95077a" />

### Barcode

`bcid`, `text`, `alttext`, `scale`, `height`, `includetext`, `textalign`,
`rotate`, `backgroundcolor`, `options`, `renderas` (`canvas`/`svg`), `liburl`,
`barwidth` (width of a linear symbol in millimetres) · event `error`.

`z2ui5_cl_cci_barcode=>get_types( )` returns a handful of symbologies with
values that encode cleanly. Leave `height` empty for 2D codes — a fixed height
squashes a QR code.

<img width="1250" height="626" alt="The Barcode sample" src="https://github.com/user-attachments/assets/5dbed958-a00d-4b4d-9bc1-e36007e51e7c" />

### BarcodeScanner

`codes` (a `ty_t_code` table, bind two-way), `mode`, `formats`, `expected`,
`text`, `icon`, `type`, `enabled`, `title`, `facingmode`, `deviceid`, `liburl`,
`wasmurl` · events `scanned` (with `count`), `error` (with `message`).

A button that opens the camera. Every frame is read with
[zxing-wasm](https://github.com/Sec-ant/zxing-wasm) — ZXing-C++ compiled to
WebAssembly, the engine SAPUI5's own `sap.ndc` scanner runs too — so **all**
codes in the picture are found at once, outlined live and collected. A label
carrying material, batch and quantity as three codes is taken in one scan
instead of three. `sap.ndc.BarcodeScannerButton` returns one code per scan
(and needs SAPUI5); even its `multiScan` mode returns just the code the user
taps.

```abap
z2ui5_cl_cci_barcode_scan=>render(
    view     = page
    codes    = client->_bind( t_code )    " TYPE z2ui5_cl_cci_barcode_scan=>ty_t_code
    formats  = `EAN13,Code128,DataMatrix` " optional - empty reads every format
    expected = `3`                        " optional - complete at 3 codes, without OK
    text     = `Scan`
    scanned  = client->_event( `SCANNED` ) ).
```

When `scanned` arrives, `t_code` holds one row per distinct code — `text`,
`format` (`EAN13`, `Code128`, `QRCode`, `DataMatrix`, …) and `count`, which is
1 unless you count labels (below). A code only counts once it was read in two
frames, which keeps a one-off misread of a worn 1D code out of the result.
Without `expected` the user collects until pressing OK; Cancel leaves the table
untouched. `formats` takes zxing-wasm's names or groups (`AllLinear`,
`AllMatrix`, `AllRetail`, …); naming only what is on the label is faster and
rules out misreads, and a misspelt name is reported through `error`.

**Counting identical labels.** Twelve cartons of one article carry twelve
labels with the same EAN, and a scan of distinct codes returns that EAN once.
With `mode = z2ui5_cl_cci_barcode_scan=>cs_mode-count` a code is taken as
often as it is in the picture at once — the scan tells two cartons apart by
where their labels sit — and comes back as one row per code, with the number
of labels in `count`:

```abap
z2ui5_cl_cci_barcode_scan=>render(
    view     = page
    codes    = client->_bind( t_code )
    mode     = z2ui5_cl_cci_barcode_scan=>cs_mode-count
    formats  = `EAN13`
    expected = `12`                       " optional - complete at 12 labels, all codes together
    text     = `Count`
    scanned  = client->_event( `SCANNED` ) ).
```

A pallet with two articles comes back as two rows, and the event parameter
`count` is all labels together. What makes it reliable, and what it cannot do:

- **All labels have to be in one picture.** The count of a code is the most
  copies one frame showed — confirmed, like a code, by a second frame — and
  never a sum over frames: the camera moves, and a label seen in two frames is
  still one label. A frame that misses a label takes nothing back. For the
  sides of a pallet, scan each side and add the counts up in ABAP.
- **Equal 1D codes one above the other need some room.** The reader takes two
  equal linear codes that are closer than about half their width, vertically,
  for one symbol. Cartons on a pallet are much further apart than that; labels
  printed densely on one sheet are not. QR codes and DataMatrix have no such
  limit, and neither do codes side by side.

Two things the page has to allow:

- **The camera needs a secure connection.** Browsers offer it on `https://`
  (and `localhost`) only.
- **WebAssembly needs `'wasm-unsafe-eval'`** in the `script-src` of the
  Content-Security-Policy. It allows compiling WebAssembly and nothing else —
  JavaScript `eval` stays blocked. abap2UI5's default policy carries it from
  [abap2UI5/abap2UI5#2810](https://github.com/abap2UI5/abap2UI5/pull/2810) on;
  an older installation, or an exit that writes its own policy, adds it.
  Without it the dialog says so. The reader and its WebAssembly module ship
  with this repository and come from the abap2UI5 endpoint - no other host has
  to be allowed:

```abap
METHOD z2ui5_if_ui5_exit~set_config_http_get.

    " an abap2UI5 whose default does not carry it yet
    IF cs_config-content_security_policy NS `'wasm-unsafe-eval'`.
      REPLACE `script-src ` IN cs_config-content_security_policy
         WITH `script-src 'wasm-unsafe-eval' `.
    ENDIF.

ENDMETHOD.
```

`z2ui5_cl_cci_sample_11` shows a test label with four codes and a test pallet
of six cartons of two articles, drawn by the Barcode control: open it on a
second screen and point a phone at it, in either mode.

<img width="1250" height="900" alt="The BarcodeScanner sample" src="img/barcode-scanner.png" />

### DriverJs

`config` (a `ty_s_config` structure), `highlight`, `mode`, `trigger`,
`customcss`, `allowhtml`, `liburl`, `cssurl`, `purifyurl` · events
`highlighted`, `done`.

Bind `config` and `highlight` with `omit_initial = abap_true` and nothing
else: the control turns the field names into camelCase itself. `animate`,
`allow_close` and `allow_keyboard_control` default to true in driver.js and
are `ty_flag` (`cs_flag-false` switches them off); `stage_padding`,
`stage_radius` and `popover_offset` are text, so that `0` is sent.

A step's `element` is the **control id from your view**, not a CSS selector; it
is resolved in the frontend, so a step may point into a nested view or a dialog.

The popover texts (title, description, progress and button texts) are **plain
text** — escaped, because driver.js writes them into the page as HTML. Pass
``allowhtml = `true` `` for simple markup; it is then sanitized with DOMPurify
(loaded from `purifyurl`) and never inserted as it stands.

Raising `trigger` starts the tour. A view rebuilt by `view_display` does not
start the last tour again — the value a new control is built with counts only
when the previous control at the same binding did not already have it. To
start a tour in the roundtrip that first shows the view, raise `trigger` to a
value it has not had yet in that browser tab.

<img width="1244" height="565" alt="The DriverJs sample" src="https://github.com/user-attachments/assets/a32d6e9d-ac58-4152-8af0-8d191fc51598" />

### FontAwesome

`fonturi`, `collections`, `cssurl`.

One element in the view and Font Awesome is available two ways: as UI5 icons
(`sap-icon://fa-solid/heart` in any icon property) and as its own CSS classes
(`class="fa-brands fa-github"`). Both work out of the box for the collections
of Font Awesome Free - `fa-solid`, `fa-regular`, `fa-brands`: the fonts and
the table of the icons ship with this repository (see
[Third-party libraries](#third-party-libraries)), an icon answers to its name
and to its aliases (`house`, `home`). Fonts of your own - Font Awesome Pro,
another version - come from `fonturi`: a directory holding `<family>.woff2`
and the metadata JSON `<family>.json`; then nothing built in is registered.
`cssurl = z2ui5_cl_cci_font_awesome=>c_no_css` skips the class names (the
fonts of the built-in icons are still loaded - they are in the stylesheet).

<img width="1248" height="507" alt="The FontAwesome sample" src="https://github.com/user-attachments/assets/1545f3d3-0c26-4797-aba9-d1a1de108d4c" />

### AnimateCss

`duration`, `delay`, `repeat`, `cssurl`.

Put `animate__animated animate__bounce` into a control's `class` attribute and it
animates. The class names are constants on `z2ui5_cl_cci_animate_css`
(`cs_base`, `cs_attention-*`, `cs_entrance-*`, `cs_exit-*`, `cs_modifier-*`).
`duration`/`delay`/`repeat` retune every animation on the page at once. With
several AnimateCss controls on the page the one rendered last wins; when it
goes, the settings of the one before it come back, and when the last one goes,
the page's own values (or animate.css' defaults) do.

<img width="1253" height="623" alt="The AnimateCss sample" src="https://github.com/user-attachments/assets/b6969b85-73e6-4a27-a7e2-91d78d170b5f" />

### ImageMapster

`src`, `areas` (a `ty_t_area` table), `config`, `selectedkeys` (bind two-way),
`width`, `height` · event `areapress`.

Turns a floor plan or a machine drawing into an input control: regions highlight,
the selection is written back into the model and a click raises a backend event
carrying the region key. Colours are hex **without** a leading `#`.

Bind `areas` and `config` with `omit_initial = abap_true`; the control turns
the field names of `config` into camelCase itself. The options that default to
true — `fill`, `fade`, `highlight`, `is_selectable`, `is_deselectable`, the
`fill`/`stroke`/`fade` of a render state and an area's `isselectable` — are
`ty_flag`: `cs_flag-false` switches them off.

The regions are an **SVG overlay** whose `viewBox` is the image's natural pixel
space — the same space the HTML image map `coords` are written in — so the
browser scales them with the image. No library, nothing to resize, and every
region is a real focusable element, so the map is keyboard reachable.

It used to be the jquery.imagemapster plugin drawing on a canvas, which was the
only reason anything in this repository needed jQuery. Three parameters survive
that change as **no-ops**, kept so callers that pass them still compile:
`liburl` and `autoresize` on `render( )`, and `scale_map` in `ty_s_config`.

<img width="1245" height="508" alt="The ImageMapster sample" src="https://github.com/user-attachments/assets/b42ba83a-ed4a-43eb-9d06-25f46a493804" />

### Markdown

`value` (the Markdown source), `sanitize`, `breaks`, `gfm`, `width`, `height`,
`liburl`, `purifyurl` · event `linkpress`.

UI5 has no Markdown control. `sap.m.FormattedText` takes HTML and whitelists
only a few tags, so anything with a heading, a table and a code block has to be
assembled as HTML in ABAP — bind a Markdown string instead. Useful for long
texts, release notes, help pages and LLM answers, which come out of every model
as Markdown already.

Bind the same attribute to a `TextArea` and to this control and the preview
follows every keystroke without a roundtrip.

The rendered HTML goes through [DOMPurify](https://github.com/cure53/DOMPurify)
unless `sanitize` is set to `false`. Leave it on for anything a user typed or a
model produced: Markdown carries raw HTML through, and unsanitized that HTML
runs with the user's session. Besides scripts, the sanitizer drops forms,
buttons, `select`/`textarea` and `<style>` - a fake logon form or a stylesheet
that restyles the whole page has no business in a rendered text. A link whose
href starts with `#` does not navigate — it raises `linkpress` with the href,
which is how a help text links into the app it documents. Every other link opens in a new tab.

<img width="900" height="508" alt="The Markdown sample" src="https://github.com/user-attachments/assets/3dd6fed0-2014-4eed-af9f-45d91bfc8e37" />

### RichTextEditor

`value` (the HTML, bind two-way), `editable`, `width`, `height`, `placeholder`,
`toolbar`, `language`, `sanitize`, `liburl`, `cssurl`, `purifyurl`, `langurl` ·
event `change`.

UI5's own `sap.ui.richtexteditor.RichTextEditor` ships with SAPUI5 only, and
abap2UI5 bootstraps OpenUI5 unless told otherwise — where that control does not
exist and the view fails to load. This one runs on both, with
[SunEditor](https://github.com/JiHong88/SunEditor) 3 (MIT):

```abap
z2ui5_cl_cci_rich_text=>render(
    view   = page
    value  = client->_bind( mv_html )
    height = `20rem`
    change = client->_event( `TEXT_CHANGED` ) ).
```

The model follows the typing without a roundtrip, and is brought fully up to
date when the editor loses focus — which happens before a button elsewhere can
start one. `change` fires on that blur, and only when the text changed. A value
ABAP sets is shown and not rewritten: SunEditor normalizes what it is given
(plain text gains a `<p>`), and the app gets back what it sent until somebody
actually edits it.

- **Sanitizing.** The HTML goes through
  [DOMPurify](https://github.com/cure53/DOMPurify) on its way into the editor
  and on its way back, unless `sanitize` is `false`. Leave it on: the text ends
  up in some other page one day, and what comes in may have been typed by
  somebody else. Forms, buttons, `select`/`textarea` and `<style>` are dropped
  as well, as in Markdown.
- **Toolbar.** Button groups separated by `|`, buttons by `,`, named as
  SunEditor names them: `undo,redo|bold,italic|link`. Empty is the full toolbar
  — formats, fonts, colours, alignment, lists, table, link, image, full screen
  and the HTML source view; `z2ui5_cl_cci_rich_text=>cs_toolbar` has two
  smaller ones. Nothing that talks to a server is offered: no video, embeds,
  math, galleries or uploads.
- **Images** go into the HTML as data URIs, so they travel with the text on
  every roundtrip. Give texts that should stay small a toolbar without `image`.
- **Language** follows the UI5 language; SunEditor ships 24 besides English.
- **Theme.** The editor, its toolbar and its pop-ups take their colours and
  font from the UI5 theme — Horizon, its dark variant and the high-contrast
  themes.
- **CSP.** SunEditor and its stylesheet come from the abap2UI5 endpoint, so
  the policy needs no further host, and nothing needs `'unsafe-eval'`.

<img width="1250" height="730" alt="The RichTextEditor sample" src="img/rich-text-editor.png" />

### NetworkStatus

`status`, `latency`, `quality` (written by the control — bind them to read the
state in ABAP), `ping`, `pingurl`, `pinginterval`, `pingtimeout`, `iconsize`,
`showtext`, `showquality`, `showdetails`, `textonline`, `textunreachable`,
`textoffline`, `class` · event `change`.

A green, orange or red icon for online, server not reachable and offline,
optionally with the text, four signal bars and the details (latency, HTTP
status of the ping, network type). It is all decided in the browser:

- **offline** — the browser has no network (`navigator.onLine`)
- **unreachable** — a network, but the ping got no answer within
  `pingtimeout` (default 3000 ms)
- **online** — the ping answered; an HTTP error still counts, the server is
  there, and the details name the status

The ping goes to `/sap/public/ping` every 5 seconds by default — an ICF
service without logon, session or ABAP roundtrip; activate it in `SICF`. Any
other URL of the same origin works too, and `ping = 'false'` leaves it at the
browser's own online flag. Hidden tabs do not ping, and every instance with
the same settings shares one ping, however many a page shows.

```abap
z2ui5_cl_cci_net_status=>render(
    view     = toolbar
    iconsize = `1.25rem`
    class    = `sapUiSmallMarginBegin` ).
```

`change` fires when the status changes. A roundtrip event bound there fires
when the browser goes offline too, and that roundtrip cannot reach the server —
binding `status` and reading it on the next roundtrip is usually what an app
wants.

<img width="1250" height="300" alt="The NetworkStatus sample" src="img/network-status.png" />

### Clock

`format` (`datetime`, `date`, `time`, `shorttime`), `locale` (default: the UI5
language), `icon`, `type`, `enabled`, `width`, `tooltip`, `class`, `priority`.

The browser's date and time, updated every second without a roundtrip. The
control is an `sap.m.Button` underneath (transparent by default), so it can
sit in an `OverflowToolbar` and move into its overflow menu like any other
button — `priority` adds the `OverflowToolbarLayoutData`:

```abap
z2ui5_cl_cci_clock=>render(
    view     = toolbar
    icon     = `sap-icon://history`
    priority = `AlwaysOverflow` ).
```

The time is written into the button's text in the DOM, not set as a property:
a property change makes the toolbar lay itself out again, and that would close
an open overflow menu every second.

<img width="1250" height="280" alt="The Clock sample" src="img/clock.png" />

### ScanInput

`keepfocus`, `selectonfocus`, `beeponerror`, `beeponsuccess`,
`vibrateonerror`, `keyboard`
(bind two-way), `inputmode`, `showkeyboardtoggle`, `keyboardtoggletooltip`,
`uppercase`,
and of `sap.m.Input`: `id`, `value`, `valuestate`, `valuestatetext`,
`showvaluestatemessage`, `placeholder`, `enabled`, `editable`, `visible`,
`width`, `maxlength`, `type`, `class` · events `submit` (Enter - the suffix
a barcode scanner sends), `change`, `keyboardchange`.

An `sap.m.Input` for scanning, everything in the browser:

- **`keepfocus`** - after every response that touches the field (its
  rendering, any property the model writes), after a popup closed (dialog,
  popover, the busy indicator) and when the focus fell to the page, the focus
  goes back into the field - no `SET_FOCUS` per roundtrip. It never takes the
  focus from another text field, an iframe or an open popup, never while text
  is selected on the page, and never goes into a hidden, disabled or read-only
  field.
- **A focus sequence over several fields** - bind `keepfocus` of every field
  to a flag of its own and switch the flags in ABAP: the field whose flag
  turns on while it is on screen takes the focus, also from the field the
  scan was just made in. That is the one case in which the focus is taken
  from another text field - the backend moved on to the next step. An open
  popup, a hidden or a disabled field still make it wait. A field that is
  created with `keepfocus` on claims nothing and gets the focus the polite
  way.
- **`selectonfocus`** - the content is selected when the field gets the
  focus, so the next scan replaces it.
- **`uppercase`** - what is typed, scanned or pasted becomes capital letters
  in the field itself, so `value`, `submit` and `change` carry them. One
  character for one: a letter whose capital form is two characters (the
  German sharp s) is kept, as ABAP's `TRANSLATE ... TO UPPER CASE` keeps it.
  A value the model writes is shown as it is, and a password field is left
  alone.
- **`beeponerror`**, **`vibrateonerror`** - when `valuestate` turns to
  `Error`: a short beep (WebAudio, no audio file) and `navigator.vibrate`. A
  second wrong scan leaves the state at `Error`, so the first model update
  after a `submit` or `change` counts too. Browsers allow sound and vibration
  only after the user tapped or typed on the page; before that, and where
  the API is missing (vibration on iOS), the control stays silent.
- **`beeponsuccess`** - the other tone: short, high and clean when
  `valuestate` turns to `Success`, so a scan that was taken is heard without
  a look at the screen. The same rules apply - a field that stays at
  `Success` gets the tone from the first model update after a `submit` or
  `change`, and a roundtrip nobody scanned for makes no sound.
- **`keyboard`** - the soft keyboard: on, the field takes `inputmode`
  (`numeric`, `text`, ... - empty for the browser's default); off, the HTML
  inputmode `none` keeps it down while the scanner still types. Switched
  without re-rendering. `showkeyboardtoggle = 'true'` draws a keyboard icon at
  the end of the field that switches it; bound two-way, ABAP reads the switch
  with the next roundtrip.

```abap
z2ui5_cl_cci_scan_input=>render(
    view               = form
    id                 = `ZINPUT`
    value              = client->_bind( scan )
    valuestate         = |\{= $\{{ client->_bind_path( has_error ) }\} ? 'Error' : 'Success' \}|
    inputmode          = `numeric`
    keyboard           = client->_bind( keyboard )
    showkeyboardtoggle = `true`
    keepfocus          = `true`
    selectonfocus      = `true`
    beeponerror        = `true`
    vibrateonerror     = `true`
    submit             = client->_event( `SCAN` ) ).
```

The control decides nothing: whether a scan is wrong is the app's
`valuestate`. It extends `sap.m.Input` directly, not the frontend's
`z2ui5.cc.InputExt`, so it does not depend on the abap2UI5 frontend release
installed next to it; the HTML inputmode is implemented the same way.

<img width="1250" height="320" alt="The ScanInput sample" src="img/scan-input.png" />

### Gauge

`value` (bind), `minvalue`, `maxvalue`, `title`, `units`, `width`, `height`
(px), `startangle`, `ticksangle`, `tickinterval`, `minorticks`, `highlights`
(bind of a `ty_t_highlight` table), `valuebox`, `decimals`, `animation`,
`options`, `liburl`.

A dial with a needle. Bind `value` and the needle travels to every new value —
one set in ABAP, or one another control on the page writes into the same
variable, without a roundtrip and without the gauge being drawn again:

```abap
t_zone = VALUE #( ( low = 0  high = 60  color = `#2b7d2b` )
                  ( low = 60 high = 80  color = `#e9730c` )
                  ( low = 80 high = 100 color = `#bb0000` ) ).

z2ui5_cl_cci_gauge=>render(
    view         = page
    value        = client->_bind( value )
    title        = `Utilization`
    units        = `%`
    tickinterval = `10`
    highlights   = client->_bind( t_zone ) ).
```

The scale is `minvalue` to `maxvalue` with a labelled tick every
`tickinterval`. The library spreads the labels evenly, so an interval that
does not divide the range is rounded to the nearest number of steps. A zone is
cut to the scale. `startangle` and `ticksangle` shape the dial: `90` and `180`
give a half dial.

Whatever else canvas-gauges can draw — needle shape, plate colours, borders —
goes into `options`, a structure bound with `omit_initial = abap_true` — the
control turns its field names into camelCase — whose fields win over the
parameters above. An option that defaults to true is switched off by a string
field set to `false`. canvas-gauges is small, has no dependencies and
is no longer developed: the version is pinned like every other library here,
and it ships with the repository.

<img width="1250" height="450" alt="The Gauge sample" src="img/gauge.png" />

### GridStack

`items` (bind of a `ty_t_item` table), `columns`, `rows`, `cellheight`,
`margin`, `editable`, `float`, `width`, `liburl`, `cssurl` · events `change`
(`$parameters>/ids`), `itempress` (`$parameters>/id`).

Boxes on a grid. Every row of the table is one box: `id`, `x`, `y`, `w`, `h`
in grid cells, `text`, `info`, `state` (a value of `cs_state`: the semantic
colours of the theme), `color`, `selected`, `locked`.

```abap
z2ui5_cl_cci_gridstack=>render(
    view      = page
    items     = client->_bind( t_item )
    columns   = `12`
    rows      = `4`
    editable  = client->_bind( editable )
    change    = client->_event( val = `MOVED`   arg = `${$parameters>/ids}` )
    itempress = client->_event( val = `PRESSED` arg = `${$parameters>/id}` ) ).
```

- **`editable` off** (the default) - a picture. A click on a box raises
  `itempress` with its id; what a click means is the app's decision, e.g.
  setting `selected` on that row.
- **`editable` on** - the user drags and resizes the boxes. They snap to the
  grid, do not overlap and, with `rows` set, stay inside it; a `locked` box
  stays where it is. After every move the control writes the new `x`, `y`, `w`
  and `h` into the bound table and raises `change` with the ids of the boxes
  that moved - the handler reads its own table. A box the library only pushed
  aside and put back is not reported.

A change of the table in ABAP updates the boxes in place. A row without an id,
or with an id another row has, is not shown and named in the browser console.
The texts are written as text, never as markup.

The width of a cell follows the width of the control, its height is
`cellheight`. With `float` switched off the boxes move up to close a gap, the
way a dashboard arranges itself; for a layout in which the position is the
message, leave it on.

<img width="1250" height="680" alt="The GridStack sample" src="img/grid-stack.png" />

### FloorPlan

`items` (bind of a `ty_t_item` table), `areas` (bind of a `ty_t_area` table),
`selectedkeys` (bind), `highlightkeys`, `fitkeys`, `selectionmode`,
`showcontrols`, `zoomable`, `width`, `height`, `lines` (bind of a `ty_t_line`
table), `markers` (bind of a `ty_t_marker` table) · events `itempress`
(`$parameters>/key`, `/selected`, `/keys`) and `markerpress`
(`$parameters>/key`).

A plan seen from above that the user zooms and pans. Every row of the table is
one box at a fixed place: `key`, `x`, `y`, `width`, `height` in plan units,
`fill` (the filled share, 0 to 1), `dir`, `state` (a value of `cs_state`: the
semantic colours of the theme), `color`, `blocked`, `disabled`, and three lines
of text -
`title`, `text`, `info`. An area is an outline behind the boxes with its
`title` in the corner: a hall, a zone.

```abap
z2ui5_cl_cci_floor_plan=>render(
    view          = page
    items         = client->_bind( t_item )
    areas         = client->_bind( t_area )
    selectedkeys  = client->_bind( selected )
    highlightkeys = client->_bind( highlight )
    fitkeys       = client->_bind( fit )
    height        = `70vh`
    itempress     = client->_event( val = `LANE` arg = `${$parameters>/key}` ) ).
```

The plan units are yours - metres, millimetres, grid cells; `x` grows to the
right and `y` downwards. The plan has no height of its own, so give it one.

- **Zoom and pan** - the wheel zooms at the pointer, a drag pans, two fingers
  pinch; the buttons in the corner and `+`, `-`, `0` and the arrow keys do the
  same. The view cannot leave the plan.
- **A fixed picture** - `zoomable = 'false'` switches all of that off: the
  whole plan, no wheel, no drag, no pinch, no keys and no buttons, and the
  page scrolls as usual. A click still selects, and a finger that slipped a
  little still counts as a tap. For a plan small enough to be read as it is -
  one drawer, one shelf. `fitkeys` still moves the view from ABAP.
- **Level of detail** - how much text a box shows depends on how many pixels it
  has: zoomed out none, closer the `title`, closer still `text` and `info`. A
  tall, narrow box turns its text. Send all three lines once; hovering a box
  shows them at any zoom.
- **Fill level** - a bar in the colour of the state. It fills along the longer
  side, from the bottom or from the left, unless `dir` (a value of `cs_dir`)
  names the direction - a lane that is filled from the back wall, for instance.
- **Selection** - a click selects a box, writes `selectedkeys` and raises
  `itempress`. `selectionmode` is `Single` (the default), `Multi` or `None`,
  which only reports the click.
- **Not every box** - an item with `disabled` takes no click: no `itempress`
  and no selection, and no pointer cursor. It is drawn like the others, so say
  it with `blocked` or a colour.
- **From ABAP** - `highlightkeys` dims every box it does not name. `fitkeys`
  flies the viewport to the boxes it names whenever its value changes, and
  back to the whole plan when it is cleared.

A change of the table draws the plan again and leaves zoom and position where
the user put them - a refresh every minute does not throw anybody back to the
overview. Items are reached with the pointer; the keyboard moves the view, so
put a list next to the plan when the selection has to work without a mouse.
A few hundred boxes are what it is made for: each one is an SVG element, so
draw lanes or bins, not every pallet in them.

<img width="1250" height="600" alt="The FloorPlan sample" src="img/floor-plan.png" />

#### Lines and markers

Two more tables are drawn above the boxes, both optional:

- **`lines`** - a way through the hall, a move from one lane to another. A line
  runs along its `points` (a table of `x`, `y`) when there are at least two,
  else straight from `from` to `to` (item keys, taken at their centre), else
  from (`x1`, `y1`) to (`x2`, `y2`). `state` or `color` paint it, `width` is in
  pixels, `dashed` and `arrow` say how it looks, `title` is a word at its
  middle. A line takes no click.
- **`markers`** - what is AT a place and moves: a forklift, "you are here". A
  dot of a fixed size at the centre of the item `at` names, else at (`x`, `y`),
  with `text` inside (one or two characters) and `title` beside it. A click
  raises `markerpress`; `disabled` switches that off.

Both keep their size in pixels at every zoom and follow the plan when it is
zoomed and panned. A change of either table redraws only that layer - boxes,
viewport and selection stay - so a marker can move every few seconds.

**`z2ui5_cl_cci_floor_route=>shortest( )`** works a way out in ABAP: from an
item or a point to an item or a point, around every box of the plan, as the
`points` of a line and as a `distance` in plan units - so the backend can
compare ways (which forklift is nearest) and not only draw them.

```abap
DATA(route) = z2ui5_cl_cci_floor_route=>shortest(
    items      = t_item
    areas      = t_area
    from_point = VALUE #( x = forklift-x y = forklift-y )
    to         = `205`          " an item key
    cell       = 1 ).           " about the width of what drives, in plan units

IF route-found = abap_true.
  t_line = VALUE #( ( key = `ROUTE` points = route-points arrow = abap_true
                      title = |{ route-distance DECIMALS = 0 } m| ) ).
ENDIF.
```

The plan is laid out as a grid of `cell`-sized squares and searched breadth
first; the corners of the way are then pulled straight wherever nothing stands
in between. Every item is an obstacle, grown by half a cell: a gap narrower
than one cell is closed, an aisle needs about two cells. A wall is an item
(`blocked`, `disabled`). Where the plan has areas, no way leaves the rectangle
around them. A point at (0, 0) counts as not given. The class has ABAP Unit
tests (`npm run test:unit`); it has not run on an ABAP system.

<img width="1250" height="795" alt="Lines and markers on a FloorPlan" src="img/floor-plan-routes.png" />

**`z2ui5_cl_cci_floor_layout`** places what has no place yet. `flow( )` keeps
the boxes that are `placed` and puts the others below them - in the order
given, a block of rows per `group`, at most `per_row` a row, `gap`, `row_gap`
and `group_gap` between them. `areas( )` gives one outline per group: the
rectangle around its boxes plus `margin`, and `title_space` more on top.

```abap
DATA(boxes) = z2ui5_cl_cci_floor_layout=>flow( boxes = boxes per_row = 30 ).
t_area = z2ui5_cl_cci_floor_layout=>areas( boxes = boxes margin = 2 ).
```

**`z2ui5_cl_cci_band`** turns a number into a value of `cs_state`:
`state( val warning error low_is_bad )` by two thresholds,
`state_by_bands( val bands above )` by bands ascending (a fill level that is a
warning nearly empty and an error above full), and `levels( values levels )`
ranks values into equal parts - terciles by default, values of 0 left out.
Both classes have ABAP Unit tests (`npm run test:unit`).

### PdfDesigner

`page` (bind of a `ty_s_page` structure), `elements` (bind of a `ty_t_element`
table), `values` (bind of a `ty_t_value` table), `width`, `height`, `liburl` ·
event `change`.

A page to lay a printed form out on. Every row of the table is one element at
a place of its own — a text, a line, a box, a table, an image or a barcode —
and the user moves it,
drags its corners, changes its text, draws a new one or removes it. The canvas
is the Designer of pdfme.

```abap
s_page = VALUE #( format = `A4` orientation = `P` margin_left = 20 margin_top = 20 ).

t_element = VALUE #(
  ( type = z2ui5_cl_cci_pdf_designer=>cs_type-text
    name = `Headline`
    x    = 20  y = 95  w = 170  h = 9
    text = `Delivery note {VBELN}`
    size = 16 ) ).

z2ui5_cl_cci_pdf_designer=>render(
    view     = splitter
    page     = client->_bind( s_page )
    elements = client->_bind( t_element )
    values   = client->_bind( t_value )
    change   = client->_event( `CHANGE` ) ).
```

Places and sizes are millimetres from the upper left corner of the page;
`size` is points — the font size of a text or a table, the width of a line or
of the border of a box. `color` and `fill` are `RRGGBB`. The page is `A3`,
`A4`, `A5`, `LETTER` or `LEGAL`, portrait (`P`) or landscape (`L`).

- **Back into the table** - when the user changed the drawing, the control
  writes the rows back into the bound table and raises `change`, once for a
  gesture: the handler reads its own table. A row keeps every field the user
  did not touch - a width it left to the default stays empty - and its `id`,
  which is yours: whatever tells the app which of its own objects a row is. A
  row drawn on the canvas has none and comes last.
- **Placeholders** - a name in braces in a text, `{VBELN}`, shows the `value`
  of the row of `values` whose `path` it is, and itself when there is none.
  The text that goes back is the one with the braces.
- **A table** has its columns in one field, a line each:
  `name|title|width|align`. The name is yours; the title and the width (mm, `0`
  shares what is left) are the canvas's to change, `align` is `L`, `C` or `R`.
  It is drawn with three rows of placeholders.
- **Images and barcodes** - an image shows the bytes of its `image`, a data
  URI (`data:image/png;base64,...`), or a grey square when there are none; a
  picture the user puts on it on the canvas comes back in `image`. A barcode
  is drawn as Code 128 of its `text` with the values in its placeholders -
  GS1 data, `(00){SSCC}`, as its digits - and with the text below the bars
  when `size` is set.
- **What it does not draw goes back as it came**: a row of a type that is not
  in `cs_type`, a line that is not horizontal, and `font` and `source`, which
  the canvas does not read. A row with `every_page` is shown and cannot be
  changed there.
- **What was clicked** - `select = client->_event( val = `SELECT` arg = `${$parameters>/index}` )`
  is raised by a click on an element that is a row of the table, with the
  position of that row, counted from 0 - for an app that shows the
  properties of the element next to the canvas. An element the user has just
  drawn is a row after `change`, and raises nothing before.
- **What the app selects** - `selected = client->_bind( mv_row )` is the
  position of the row whose element the canvas shows as selected, counted
  from 0 (-1 for none): the other direction of `select`, for a list of the
  elements next to the canvas. The control reads it and never writes it.
- **From ABAP** - change the table or the page and the canvas draws it again;
  rows that say what it already shows leave selection and zoom alone.

The control knows a page and a list of elements, nothing of a PDF: what turns
the rows into a file is the app's. The canvas draws every text in one font, so
it shows where things are, not what the printout looks like to the pixel. And
it is large - pdfme with what it brings along (React, Ant Design, a PDF
library) is 7.3 MB of script, ten ABAP classes, loaded when the first canvas
is drawn and kept by the browser from then on. The canvas takes the size of
what it sits in: give that a height.

<img width="1250" height="700" alt="The PdfDesigner sample" src="img/pdf-designer.png" />

## Two things to know

### WakeLock

`active` (default true), `status` (bind; the control writes a value of
`cs_status`) · event `change` (`$parameters>/status`).

Keeps the screen of the device on while the view is shown: a wall screen
nobody touches, a terminal on a forklift, a hand-held scanner between two
scans. The control shows nothing and asks the browser for a screen wake lock.

```abap
z2ui5_cl_cci_wake_lock=>render( view   = page
                                status = client->_bind( wake_status ) ).
```

The browser takes the lock away whenever the page is hidden, and the control
asks again when it comes back. It needs https, and the browser may refuse -
in battery saving mode, or where it has no Screen Wake Lock API. `status` then
reads `denied` or `unsupported` and nothing else happens; `active`, `released`
are the two states of a working lock. What decides is tested
(`tools/wake-lock.test.mjs`); whether a given device grants the lock is only
seen on that device.

### Speech

`text` (bind), `trigger` (bind of an integer), `lang`, `rate`, `pitch`,
`volume`, `enabled`, `listen` (bind two-way), `heard` (bind), `status` (bind),
`canlisten` (bind) · events `onresult` (`$parameters>/text`, `/confidence`)
and `onerror` (`$parameters>/reason`).

The browser reads a text aloud, and listens. The control shows nothing.

```abap
instruction = `Bin 12-04-03, six pieces.`.
speak       = speak + 1.          " raise the trigger: the text is said

z2ui5_cl_cci_speech=>render( view    = page
                             text    = client->_bind( instruction )
                             trigger = client->_bind( speak )
                             lang    = `en-US` ).
```

- **Speaking** uses the voices of the device and needs no network. A new text
  replaces the one being said. A view that is rebuilt does not repeat the last
  text. Browsers stay silent until the user touched the page once.
- **Listening** - set `listen`; the control writes what it understood into
  `heard`, fires `onresult` and sets `listen` back. Chrome and Safari can,
  Firefox cannot - `canlisten` says which, so an app shows its microphone
  button only then. Chrome sends the audio to a service of its vendor: it
  needs a network and the sound leaves the building. Good for a few words, not
  a replacement for an industrial voice system.

### Heatmap

`rows`, `columns` (binds of `ty_t_axis` tables), `cells` (bind of a
`ty_t_cell` table), `min`, `max`, `color`, `showvalues`, `width`,
`cellheight` · event `cellpress` (`$parameters>/row`, `/column`, `/value`).

A table of cells, each the darker the larger its value: the load by weekday
and hour, the picks per aisle and shift. `rows` and `columns` are the axes in
the order they are drawn, `cells` holds one row per crossing that has a value
(`row`, `column`, `value`, optionally `text` and `color`). A crossing without
a cell stays empty and takes no click.

```abap
z2ui5_cl_cci_heatmap=>render(
    view      = page
    rows      = client->_bind( t_weekday )
    columns   = client->_bind( t_hour )
    cells     = client->_bind( t_load )
    cellpress = client->_event( val   = `CELL`
                                t_arg = VALUE #( ( `${$parameters>/row}` )
                                                 ( `${$parameters>/column}` ) ) ) ).
```

The scale runs from the smallest to the largest value, or from `min` to `max`
- set both to give two heatmaps the same scale. No library: a cell has one
colour (the theme's, `color`, or its own) and the value sets its opacity, so
the heatmap follows the theme. Bind the tables without `omit_initial` - a
value of 0 is a value.

<img width="1250" height="477" alt="The Heatmap sample" src="img/heatmap.png" />

### WorldMap

`markers` (bind of `ty_t_marker`), `lines` (`ty_t_line`), `regions`
(`ty_t_region`), `map`, `focus`, `legendtitle`, `steps`, `min`, `max`,
`colorlow`, `colorhigh`, `regioncolor`, `curvature`, `zoombuttons`,
`zoomonscroll`, `width`, `height` · events `markerpress`
(`$parameters>/key`, `/name`) and `regionpress` (`/code`, `/name`, `/value`).

A map of the world with [jsvectormap](https://github.com/themustafaomar/jsvectormap):
markers at a latitude and longitude (`key`, `name`, `state` or `color`, `size`,
`tooltip`), lines from marker to marker (`state` or `color`, `width`, `dash`,
`animate`), and countries by their ISO code - coloured by `value` in `steps`
shades from `colorlow` to `colorhigh` with a legend, or by a `state` of their
own. Zoom with the buttons or the mouse wheel, pan by dragging; `focus` zooms
onto a list of countries (`cs_focus-europe`), `map` picks the projection
(`cs_map-world`, Miller, or `cs_map-world_merc`). jsvectormap has no map of
Europe of its own - `focus` stands in. A new `markers` or `regions` table
recolours the map and keeps the zoom.

```abap
z2ui5_cl_cci_world_map=>render(
    view        = page
    markers     = client->_bind( t_marker )
    lines       = client->_bind( t_line )
    regions     = client->_bind( t_region )
    legendtitle = `Sales (kEUR)`
    markerpress = client->_event( val = `MARKER`
                                  arg = `${$parameters>/key}` ) ).
```

### MicroChart

`type` (`cs_type-line`, `bar`, `bullet`), `values` (bind of `ty_t_value`,
or `3,5,2`), `actual`, `target`, `bands`, `min`, `max`, `state`, `color`,
`showvalue`, `unit`, `width` (100%), `height` (2rem) · event `press`.

A chart for a table cell, in plain SVG: a line with its last value as a dot
and a number, columns (a row of `ty_t_value` may carry a `state` of its own -
a bad shift red), or a bullet chart - the bar of `actual`, the mark of
`target` and the bands of a `z2ui5_cl_cci_band=>ty_t_band` table behind them,
the bar coloured by the band it ends in. Bind it in a table template with a
relative path (`` values = `{TREND}` ``).

```abap
z2ui5_cl_cci_micro_chart=>render( view   = cells
                                  type   = z2ui5_cl_cci_micro_chart=>cs_type-bullet
                                  actual = `{ACTUAL}`
                                  target = `{TARGET}`
                                  bands  = `{BANDS}` ).
```

### FillLevel

`value`, `max` (100), `shape` (`cs_shape-silo`, `tank`, `rack`), `levels`
(the shelves of a rack), `label`, `bands`, `above`, `warning`, `error`,
`lowisbad`, `state`, `color`, `showvalue`, `animate`, `width`, `height` ·
event `press`.

A silo, a tank or a rack filled up to `value` of `max`, in plain SVG. The
colour follows the rules of `z2ui5_cl_cci_band`: `state` if set, else the
band of `bands` the percentage is in, else the thresholds `warning` and
`error` - the same state an ObjectStatus next to it gets from
`z2ui5_cl_cci_band=>state_by_bands( )` in ABAP. A new value fills or empties
the shape smoothly.

```abap
z2ui5_cl_cci_fill_level=>render( view  = box
                                 value = `{VALUE}`
                                 shape = z2ui5_cl_cci_fill_level=>cs_shape-silo
                                 label = `{NAME}`
                                 bands = client->_bind( t_band ) ).
```

### KeyPress

`keys`, `within`, `inputs`, event `press`.

A key pressed while the focus is in one part of the page: Delete in a list,
Enter in a form, F2 on a table. abap2UI5 binds a key for the whole page
(`cs_event-keyboard_shortcut`) — right for Ctrl+S, wrong for a key that means
something only where the focus is, because a key bound for the page is taken
from every input field. This control listens inside one control:

```abap
z2ui5_cl_cci_key_press=>render(
    view   = page
    keys   = `Delete`
    within = `parts`
    press  = client->_event( `DELETE` ) ).
```

- **`keys`** — comma separated, each as the browser names it
  (`KeyboardEvent.key`) with its modifiers before it: `Delete`, `Ctrl+Enter`,
  `F2`, `Shift+ArrowDown`. The modifiers have to be the same ones: `Delete` is
  not Shift+Delete. The parameter `key` of `press` is the entry that matched.
- **`within`** — the id of the control the focus has to be in, as it is
  written in the view. Without one the key counts on the whole page.
- **`inputs`** — by default a key is left alone while the user types in an
  input field, a text area or a select; `true` takes it there too.

The control draws nothing and loads no library; put it anywhere in the view.
A key it raises `press` for does not reach the browser's own handling.

### DocFlow

`nodes` (bind of a `ty_t_node` table), `edges` (bind of a `ty_t_edge` table),
`selectedkey`, `direction` (`cs_direction`), `showcontrols`, `width`,
`height` · event `nodepress` (`$parameters>/key`).

A document flow: one box per document, one arrow per link, laid out by
[dagre](https://github.com/dagrejs/dagre) from left to right (or top down).
A node shows a short `icon` text and its `type`, a `title`, a `subtitle` and
the colour of its `state` (or its own `color`) as a stripe; `disabled` draws
it pale and without a click. An edge has a `label`, a state and `dashed` for
what has not happened yet. An edge whose ends are not both nodes is left out.
The user zooms, pans and fits the graph with the buttons in the corner.

```abap
z2ui5_cl_cci_doc_flow=>render(
    view      = page
    nodes     = client->_bind( t_node )
    edges     = client->_bind( t_edge )
    nodepress = client->_event( val = `NODE`
                                arg = `${$parameters>/key}` ) ).
```

Drawn on a canvas with Cytoscape.js and cytoscape-dagre; the colours are
read from the theme when the graph is drawn.

### Gantt

`tasks` (bind of a `ty_t_task` table), `rows` (bind of a `ty_t_row` table),
`viewmode` (`cs_view_mode`: Hour, Quarter Day, Half Day, Day, Week, Month),
`editable`, `progresseditable`, `popup`, `scrollto`, `snapat`, `barheight`,
`columnwidth`, `rowheaderwidth`, `language`, `width` · events `taskpress`
(`/key`), `datechange` (`/key`, `/start`, `/end`), `progresschange`
(`/key`, `/progress`).

Bars on a time axis. A task has a `start` and an `end` as text -
`date( )` writes `2026-12-04`, `datetime( )` `2026-12-04 06:30` - a
`progress`, a `state` or `color`, a `css_class` and the comma separated keys
it `depends` on (an arrow from each). With a `rows` table every task names
its `row` and the bars of a row share one line, with the row's `text` and
`info` in a column on the left: the operations of the production orders per
work centre, the trucks per dock door in slots of an hour. Without it every
task is a line of its own.

```abap
z2ui5_cl_cci_gantt=>render(
    view       = page
    tasks      = client->_bind( t_task )
    rows       = client->_bind( t_row )
    viewmode   = z2ui5_cl_cci_gantt=>cs_view_mode-hour
    datechange = client->_event( val = `MOVED`
                                 arg = `${$parameters>/key}` ) ).
```

A bar that is dragged or stretched is written back into the bound table in
the shape its dates came in - `to_date( )` and `to_time( )` read them - and
`datechange` is raised once, when the mouse is released. An end without a
time is the whole of that day, an end with a time the moment the task ends.
Drawn as SVG with Frappe Gantt 1.2; a task's name and the popup are text,
never HTML.

### ImageMarkup

`src` (a picture as a data URL or a URL of the same origin), `value` (bind
two-way: the picture with the marks as a PNG data URL), `tool` (`cs_tool`:
arrow, ellipse, rect, pen, text), `color`, `colors`, `strokewidth`,
`fontsize`, `showtoolbar`, `editable`, `maxexportwidth`, `width`, `height` ·
event `change` (`$parameters>/value`).

Marks on a photo: an arrow at the crushed carton, a circle around the torn
label, a word. The toolbar has the tools, the colours, undo and clear. Every
mark writes the picture with all marks into `value` and raises `change`, like
the SignaturePad - in the size of the picture, at most `maxexportwidth`
pixels wide. Without marks the value is empty; an empty value from ABAP takes
the marks off, a new `src` starts over.

```abap
z2ui5_cl_cci_image_markup=>render(
    view   = page
    src    = client->_bind( photo )
    value  = client->_bind( marked )
    change = client->_event( `MARKED` ) ).
```

Drawn with Konva on a canvas. A picture from another host taints the
canvas and cannot be exported - pass it as a data URL.

### Hall3D

`boxes` (bind of a `ty_t_box` table), `doors`, `markers`, `routes` (binds of
`ty_t_door`, `ty_t_marker`, `ty_t_route`), `floorwidth`, `floordepth`,
`markersize`, `selectedkey`, `showcontrols`, `width`, `height` · events
`boxpress` and `markerpress` (`$parameters>/key`).

A warehouse hall in 3D, on the plan of the FloorPlan (x to the right, y
downwards, in metres or any unit) with a height: a box is a lane or a rack
with `x`, `y`, `width`, `depth`, `height` and the share that is full, `fill`,
drawn from the floor up in the colour of its `state`. Doors are panels with
their name, markers small forklifts with a label, a route a band along its
`points` on the floor - e.g. from `z2ui5_cl_cci_floor_route=>shortest( )`.
The user turns, zooms and pans with the mouse or two fingers, hovers a box for
its `title`, `text` and fill, and clicks it.

```abap
z2ui5_cl_cci_hall_3d=>render(
    view     = page
    boxes    = client->_bind( t_box )
    doors    = client->_bind( t_door )
    markers  = client->_bind( t_marker )
    boxpress = client->_event( val = `BOX`
                               arg = `${$parameters>/key}` ) ).
```

Drawn with three.js and WebGL 2; all boxes are two instanced meshes, so a
hall of a few hundred boxes stays smooth, and the scene is drawn only when
something changes. Where WebGL is not available - an old device, a browser
with hardware acceleration off - the control says so instead of drawing.

### Chart.js finance and quality

Six more builders of `z2ui5_cl_cci_chartjs_cfg` for controlling and quality
(sample 36) - render the chart with the plugins in brackets:

| Method | From | Plugin |
|---|---|---|
| `waterfall( start_label start steps end_label )` | `label`, `value` (the change), `total` (a subtotal column) - colours up, down, total | `datalabels` (optional) |
| `control_chart( labels values limits )` | the measured values; `limits` (`center`, `ucl`, `lcl`) given, or mean ± 3 sigma (`control_limits( )`) | `annotation` |
| `pareto( items cutoff )` | `label`, `value` - sorted from the largest down, the cumulative % on the axis `y1` | `annotation` |
| `burn_down( start finish total actual )` | `date`, `value` - the remaining work per day against the ideal line | - |
| `box_plot( labels series violin )` | per label the raw values of its box (`lists`) | `boxplot` |
| `funnel( steps )` | `label`, `value`, `color` | `funnel`, `datalabels` |

A waterfall is a bar chart of floating bars: `data_span` with the pair in `x`
and a dataset's `parsing` (`x_axis_key = y`, `y_axis_key = x`) that stands
them upright; with the `datalabels` plugin each bar is labelled with its
change (+180, -95), a label that would overlap another is left out. The
control chart draws a point outside the limits in the colour of an error
(`point_background_color_t`), the limits and the centre line as lines of
the annotation plugin. A box plot and a violin come from
[chartjs-chart-boxplot](https://github.com/sgratzl/chartjs-chart-boxplot)
(`data_lists`: the raw values, the plugin computes the quartiles), a funnel
from [chartjs-chart-funnel](https://github.com/sgratzl/chartjs-chart-funnel);
both ship as library classes like every other plugin.

A colour per bar or per point - `background_color_t`, `border_color_t`,
`point_background_color_t`, `point_border_color_t` - is sent as the option
without `_t`; set the one or the other. `y_axis_id` names a second axis
(`scales-y1`).

```abap
s_bridge = z2ui5_cl_cci_chartjs_cfg=>waterfall( start_label = `Plan`
                                                start       = 1200
                                                steps       = VALUE #( ( label = `Price` value = 180 )
                                                                       ( label = `Volume` value = -95 ) )
                                                end_label   = `Actual` ).
z2ui5_cl_cci_chartjs=>render( view    = page
                              config  = client->_bind( val = s_bridge omit_initial = abap_true )
                              plugins = z2ui5_cl_cci_chartjs=>cs_plugin-datalabels ).
```

### PaymentQr

`z2ui5_cl_cci_payment_qr` builds the text of the QR code of a payment - pure
ABAP, drawn with the Barcode control (sample 37):

- `epc_payload( )` - the EPC QR code (GiroCode) of a SEPA credit transfer,
  EPC069-12 version 002 (or 001): BIC (optional in 002), name, IBAN, an
  amount in euros, a purpose, a creditor reference or a text, a note to the
  payer. UTF-8, separated by LF, at most 331 bytes.
- `swiss_payload( )` - the Swiss QR Code of a QR-bill after the Swiss
  Implementation Guidelines QR-bill 2.4: SPC 0200 1, the IBAN or QR-IBAN of
  a CH or LI account, the creditor and the debtor as structured addresses
  (type S - the combined type K is not allowed since 2.3), amount in CHF or
  EUR, the reference QRR, SCOR or NON, a message, EPD, billing information
  and up to two alternative procedures. Separated by CR LF, at most 997
  characters. A QR-IBAN takes a QR reference and nothing else, and both are
  for CHF only (2.4).

Both return `payload` and `messages` - one per problem, naming the field
(`creditor-town`) - and no payload while there are messages, so a code a
banking app would refuse is never drawn. The helpers: `iban_valid( )`
(modulo 97), `qr_iban( )` (institution id 30000 to 31999), `qrr_create( )`
and `qrr_valid( )` (the QR reference, modulo 10 recursive),
`creditor_reference( )` and `creditor_reference_valid( )` (ISO 11649).

```abap
DATA(result) = z2ui5_cl_cci_payment_qr=>swiss_payload( VALUE #(
    iban      = `CH44 3199 9123 0008 8901 2`
    creditor  = VALUE #( name = `Muster AG` street = `Musterstrasse` building = `12`
                         postal_code = `8000` town = `Seldwyla` country = `CH` )
    amount    = '1949.75'
    reference = `210000000003139471430009017` ) ).
payload = result-payload.

z2ui5_cl_cci_barcode=>render( view    = page
                              bcid    = z2ui5_cl_cci_payment_qr=>cs_bcid-swiss
                              text    = client->_bind( payload )
                              options = z2ui5_cl_cci_payment_qr=>c_options ).
```

`swissqrcode` is the bwip-js symbology that draws the Swiss cross into the
code; the EPC QR code is a plain `qrcode`, both with error correction level
M. Every text field of the QR-bill is checked against its character set
(chapter 4.1.1 of the guidelines: U+0020 to U+007E, U+00A0 to U+017F,
U+0218 to U+021B and the euro sign) - a message names the first character
outside it, `Only Latin characters - not U+0416`. The 997 characters are
counted as characters, the separators included. The 331 bytes of the EPC
QR code, which takes all of UTF-8, are counted exactly by `utf8_length( )`:
one byte below U+0080, two below U+0800, four for a surrogate pair (an
emoji), three for any other character (the euro sign). Both look at the
UTF-16 code unit of each character through a static `ASSIGN ... CASTING`
to two bytes, in the byte order `cl_abap_char_utilities=>endian` gives -
no conversion class, so the same code runs on 7.02, Standard ABAP and ABAP
Cloud.
### Kanban

`columns` (bind of a `ty_t_column` table), `cards` (bind of a `ty_t_card`
table), `editable`, `columnwidth`, `width`, `height` · events `cardmove`
(`$parameters>/key`, `/from`, `/to`, `/index`), `cardpress`
(`$parameters>/key`).

A board of columns with cards: opportunities from lead to won, orders from
open to shipped. A column has a `title`, an `info` line (a total), a `state`
or `color` for the line along its top and a WIP `limit` - the header shows
`count / limit`, in the colour of a warning when the limit is reached and of
an error above it. A card shows a `title`, a `subtitle`, a `text`, comma
separated `tags` and an `info` line (an amount, a due date), with the colour
of its `state` (or its own `color`) as a stripe; a `disabled` card stays
where it is. The cards of a column are shown in the order of their rows.

```abap
z2ui5_cl_cci_kanban=>render(
    view     = page
    columns  = client->_bind( t_column )
    cards    = client->_bind( t_card )
    cardmove = client->_event( val   = `MOVE`
                               t_arg = VALUE #( ( `${$parameters>/key}` )
                                                ( `${$parameters>/from}` )
                                                ( `${$parameters>/to}` )
                                                ( `${$parameters>/index}` ) ) ) ).
```

The user drags a card into another column or up and down inside one, with
the mouse or a finger (on a touch screen after a short press, so that a
swipe still scrolls). On the drop the control writes the move into the bound
card table - the row gets the new `column` and moves to its new place among
the rows, every other row stays as it is - and raises `cardmove` once, with
the position counted from 0 among the cards of that column. The handler reads
its own table; a total in a column's `info` is the app's to work out again.
A click, Enter or Space on a card raises `cardpress`. With the keyboard the
arrow keys go from card to card and Ctrl with an arrow key moves the card -
up or down, into the next column at the same height - with the same write
back and event, announced to a screen reader. The arrow in a header folds a
column to a narrow strip and writes `collapsed` back into the column table.

Plain HTML that follows the theme; the texts are written as text, never as
markup. SortableJS only does the dragging: on the drop the card's node goes
back to where UI5 drew it, and the move is drawn from the rows like any
other change, so UI5's renderer (which patches the DOM it finds) never meets
a DOM it did not write. Rows the server sends during a drag are drawn after
the drop. The focus and how far the board and its columns are scrolled
survive a new drawing - also when the page around the board is drawn
again. `npm run check:ui5` drives the board in a real OpenUI5 (1.71 and
1.154 were checked): native drags with the mouse, a finger, the keyboard.

### OrgChart

`nodes` (bind of a `ty_t_node` table), `selectedkey` (bind two-way),
`collapsed` (bind two-way, comma separated keys), `showcontrols`, `width`,
`height` · events `nodepress` (`$parameters>/key`), `toggle`
(`$parameters>/key`, `/collapsed`).

An organisation chart, top down: one box per position under the position its
`parent` names - empty for the top; several tops are allowed. A box shows a
`photo` or the `initials` (from the `name` when empty) in a circle, the
name, the `title` and the `unit`, and the colour of its `state` (or `color`)
as a stripe along the top. A `vacant` position is dashed and says Vacant, an
`assistant` is dotted and hangs on a dashed line. A row whose parent is not
in the table, is the row itself or closes a cycle becomes one more top and
is named in the browser console.

```abap
z2ui5_cl_cci_org_chart=>render(
    view        = page
    nodes       = client->_bind( t_node )
    selectedkey = client->_bind( selected )
    collapsed   = client->_bind( collapsed )
    nodepress   = client->_event( val = `NODE`
                                  arg = `${$parameters>/key}` ) ).
```

Under every manager a badge counts the direct reports. A click on it folds
that part of the tree away (the badge then says `+3`) and a second one opens
it; the folded keys are written into `collapsed` - so an app can open a chart
folded (``collapsed = `HR,OPS` ``) and keeps what the user folded - and
`toggle` is raised. A click on a box raises `nodepress` and writes its key
into `selectedkey`. A key the app writes into `selectedkey` is unfolded,
selected and moved into the middle - a search is a `selectedkey`. Zoom and
fit buttons in the corner, as in DocFlow.

With the keyboard the chart is one stop of the Tab order. The arrow keys
move a focus ring - drawn apart from the selection - from box to box: Up to
the manager, Down to the first direct report on the left, Left and Right to
the colleagues of the same manager as they are drawn; a folded team is not
entered. Home goes to the top, End to the last box shown, and the box is
moved into view. Enter selects it like a click (`nodepress`, `selectedkey`),
Space folds or opens its team like the badge (`+` opens, `-` folds;
`collapsed`, `toggle`). The canvas has no element per box, so a live region
says "Anna Berg, CEO, Board, 3 direct reports, open" each time the focus
moves. A box folded away with the mouse hands the focus to its manager.

A `photo` is a `data:image/...` URL or an address of the same origin as the
page; any other address is left out and the initials are shown - the
Content-Security-Policy allows no other host, and a picture of another origin
would taint the canvas. An SVG picture needs a `width` and a `height`. Drawn
with Cytoscape.js and cytoscape-dagre, the libraries of DocFlow; the colours
are read from the theme when the chart is drawn.
### ModelViewer

`value` (the model: a data URL, base64 or the text of the file, or a URL of
the same origin), `format` (`cs_format`: glb, gltf, stl, obj; empty:
detected), `parts` (bind of a `ty_t_part` table), `selectedpart` (bind
two-way), `partnames` (bind of a `ty_t_part_name` table, written by the
control), `upaxis` (`Y` or `Z`), `autorotate`, `showgrid`, `showshadow`,
`showcontrols`, `resettrigger` (raise it to bring the camera back), `width`,
`height` · events `partpress` (`$parameters>/name`, `$parameters>/label`) and
`load` (`$parameters>/parts`, `$parameters>/error`).

A product or a spare part in 3D - the variant a customer chose, the part a
technician has to replace. The camera shows the whole model; the user turns,
zooms and pans it with the mouse or two fingers, hovers a part for its label
and clicks it. The parts are the named nodes of the model - in a glTF its
nodes, in an OBJ its objects and groups, in an ASCII STL its solids. Once the
model is loaded, the control writes their names into `partnames` and raises
`load`; the parts table names them back: `color` or `state` colours a part,
`hidden` takes it away, an `opacity` between 0 and 1 makes it see-through (a
click goes through it to what is inside), and `label` is what the tooltip
says and `partpress` hands over. A row of a node styles every mesh below it.

```abap
z2ui5_cl_cci_model_viewer=>render(
    view         = page
    value        = client->_bind( model )
    format       = z2ui5_cl_cci_model_viewer=>cs_format-glb
    parts        = client->_bind( t_part )
    selectedpart = client->_bind( selected )
    partnames    = client->_bind( t_part_name )
    partpress    = client->_event( val = `PART`
                                   arg = `${$parameters>/name}` ) ).
```

Drawn with three.js and WebGL 2 - the same `lib/three.js` as Hall3D, with
three's loaders of glTF 2.0, STL and OBJ. A model compressed with Draco,
meshopt or KTX2 (Basis) is reported as an error: their decoders run in a
worker or in WebAssembly and are not shipped - export the model without the
compression. An OBJ is read without its `.mtl` file; colour its parts with
the parts table. The demo's pump is a glTF of 7 KB in the class as text,
written by `tools/pump-gltf.mjs`.

**Content-Security-Policy.** Nothing of a model given as data is requested:
the control decodes a data URL and base64 itself, and hands three's
GLTFLoader the bytes of the buffers and pictures of a GLB or a `.gltf` with
data URIs - a picture becomes a texture by `createImageBitmap( )` of its
bytes. So a policy of `'self'` is enough; without that, three would fetch a
`blob:` URL for every picture of a GLB and every `data:` URI (`connect-src
blob: data:`). The one exception is a browser whose image bitmaps three does
not trust - Safari before 17, Firefox before 98: there a picture takes three's
own way, an `<img>` of a `blob:` or `data:` URL, which needs `img-src blob:
data:`; without it the model shows, the picture does not. `npm run check:browser` loads models with pictures in a frame
whose policy allows no connection and no image at all. A `value` that is a
URL is fetched from the page's origin, and so is what a `.gltf` there refers
to (`connect-src 'self'`); a URL of another origin is refused. Where WebGL is
not available the control says so instead of drawing.
### DataGrid

`columns` (bind of a `ty_t_column` table), `rows` (bind of the app's own
table, two-way), `changes` (bind of a `ty_t_change` table), `groupby`,
`selectionmode` (`cs_selection_mode`: None, Single, Multi), `selectedfield`,
`editable`, `addrows`, `language`, `height`, `width` · events `change`
(`/count`, `/fields`, `/added`, `/action`), `selectionchange` (`/rows`),
`rowpress` (`/row`).

A grid of cells for mass data entry where `sap.ui.table` is too rigid -
planning values per month, a price list, quantities per plant. The rows are
the app's own table; a `ty_t_column` row describes one of its components:
`field` (upper case, as abap2UI5 sends it), `title`, `type` (`cs_type`:
text, number, integer, date, boolean, select), `editable`, `width`,
`min_width`, `frozen`, `align`, `decimals`, the `options` of a select (comma
separated), a `calc` under the column (`cs_calc`: sum, avg, count, min, max -
per group too with `groupby`), a `header_filter` and `sum_of`: the comma
separated fields the column adds up per row, worked out in the browser on
every edit.

```abap
z2ui5_cl_cci_data_grid=>render(
    view    = page
    columns = client->_bind( t_column )
    rows    = client->_bind( t_plan )
    changes = client->_bind( t_change )
    groupby = `DEPT`
    change  = client->_event( `CHANGED` ) ).
```

The user moves with the arrow keys, Tab and Enter, selects a range with the
mouse or Shift and the arrows, starts editing by typing, Enter or a double
click, empties a range with Delete and flips a flag with a click or Space.
Ctrl+C copies a range, Ctrl+V pastes a range copied from Excel into the
editable cells from the selected one on - a range larger than the clipboard
is filled by repeating it, a column that is not editable keeps its values, a
value that does not fit its column keeps the old one. A number may come with
a decimal comma or a decimal point, groups of thousands, blanks or a minus at
the end (`1.234,56-`); a date as `2026-12-04`, `4.12.2026` or in the order of
the locale.

A paste of more lines than there are rows below the selected cell stops at
the last row - unless the app passes `addrows` as `true`: then the missing
rows are appended to the bound table. A new row has the components of the
last row with their initial values (0, `abap_false`, blank, `00000000` for a
DATS) and the pasted values in the editable columns; a column that is not
editable stays initial, a column with `sum_of` adds up the new row.

Ctrl+Z undoes the last action as one step - an edit, a flag, the Delete of a
range, the paste of a range and the rows it added - and Ctrl+Y or
Ctrl+Shift+Z does it again, up to 100 actions back. The history is the
control's own: Tabulator's knows single cell edits only. It names cells by
their line, so rows from ABAP that differ from what the control wrote
(a reset, a value ABAP worked out) start it anew.

Every edit, paste, deletion, undo and redo is written into the bound rows - a
number as a number, a flag as `X` or `abap_true` the way it came, a date as
ISO or as a DATS the way it came - and raises `change` once, with the cells
it changed in `changes`: `row` (the line of the table, counted from 1 like
`sy-tabix`), `field`, `old` and `new` as text - `old` empty in a row the
paste added, no line for a row an undo dropped. `/added` is the number of
rows a paste appended (negative: dropped again by an undo), `/action` one of
`edit`, `paste`, `delete`, `undo`, `redo`. With `selectionmode` a column of check
boxes writes `selectedfield` (default `SELECTED`, an `abap_bool`) of the rows
and raises `selectionchange` with their lines; a click on the number of a
row raises `rowpress`. Titles, group names and texts are written as text,
never as HTML.

Drawn with Tabulator 6 and its plain stylesheet, in the colours of the UI5
theme. Tabulator needs nothing of the Content-Security-Policy beyond
`'self'`; the theme colours come in a `<style>` element of the control's
(like GridStack's), which needs `style-src 'unsafe-inline'` - without it the
grid keeps Tabulator's plain colours.

### DocPreview

`value` (the file as a data: URL or as base64), `mimetype` (`cs_mime` or any
MIME type), `filename`, `items` (bind of a `ty_t_item` table), `showheader`,
`nodatatext`, `height`, `width` · events `loaded` (`/kind`: docx, image,
gallery, pdf, text, other) and `error` (`/message`).

An attachment shown on the page without a download - the base64 of the
xstring an app read from GOS, a DMS or a table (`cl_web_http_utility=>encode_x_base64( )`
on ABAP Cloud and S/4HANA, `cl_http_utility=>encode_x_base64( )` before).
What it is comes from the MIME type, else from the data URL, else from the
extension of `filename`:

| Kind | Shown with |
|---|---|
| `.docx` | docx-preview and JSZip: pages of HTML with tables, pictures, headers and footers |
| PNG, JPEG, GIF, WebP, BMP, SVG | Viewer.js: zoom, turn, one to one, full screen; `items` shows several as a gallery |
| PDF | the browser's own viewer in an `<iframe>` of a `blob:` URL, as `sap.m.PDFViewer` does; where the browser has none (most phones) the download |
| text, CSV, XML, JSON, HTML | preformatted text, JSON indented; HTML as its source, never rendered |
| anything else | name, size and a download button |

```abap
z2ui5_cl_cci_doc_preview=>render(
    view     = page
    value    = client->_bind( attachment )      " base64
    mimetype = client->_bind( mime_type )
    filename = client->_bind( file_name )
    error    = client->_event( val = `PREVIEW_ERROR`
                               arg = `${$parameters>/message}` ) ).
```

A bar above the file names it, says its size and offers the download. An
SVG is drawn as an `<img>` only, so a script in it never runs; a link in a
.docx stays a link only to `http`, `https`, `mailto` or the document itself.
The fonts embedded in a .docx are left out (the page's fonts are used), and
so are its HTML parts (`altChunk`). A .doc, .xlsx or .pptx is a download.
For PDFs on a phone, or a PDF the browser should not render, use the PDF
popup of the ui-toolkit (`z2ui5_cl_utk_pop_pdf`).

**Content-Security-Policy.** Nothing is fetched from another host, and no
library needs `'unsafe-eval'` or a worker. What each kind needs beyond
`default-src 'self'`:

| Kind | Needs |
|---|---|
| picture, gallery | `img-src data:` - the picture and the icons of Viewer.js are data URLs |
| `.docx` | `style-src 'unsafe-inline'` for the `<style>` elements docx-preview writes (without it the text shows, the page layout does not), `img-src data:` for its pictures |
| PDF | `frame-src blob:` (or `child-src blob:`) |
| text, other | nothing |

A policy that blocks one of these blocks it silently; the control listens
for the browser's report and raises `error` with the directive.
### Scheduler

`events` (bind of a `ty_t_event` table), `resources` (bind of a
`ty_t_resource` table), `viewname` (`cs_view`: resourceTimelineDay, -Week,
-Month, resourceTimeGridDay, -Week, timeGridWeek, dayGridMonth, listWeek),
`date`, `viewbuttons`, `slotduration`, `slotwidth`, `mintime`, `maxtime`,
`firstday`, `locale`, `editable`, `selectable`, `nowindicator`, `height`,
`width` · events `eventpress` (`/key`), `eventchange` (`/key`, `/start`,
`/end`, `/resource`), `select` (`/start`, `/end`, `/resource`, `/allDay`),
`dateschange` (`/start`, `/end`, `/view`, `/date`).

Entries on resources over time: the service orders of technicians, the
bookings of rooms. A resource is a line with a `title`, below another
(`parent`) or in a `group`; an event names its `resource` and has a `start`
and an `end` as the Gantt writes them - `z2ui5_cl_cci_gantt=>date( )`
`2026-12-04`, `datetime( )` `2026-12-04 06:30` - a `title`, a `text`, a
`state` or `color`, `all_day` and `readonly`. An entry without times is drawn
all day; entries that overlap are stacked.

```abap
z2ui5_cl_cci_scheduler=>render(
    view        = page
    events      = client->_bind( t_event )
    resources   = client->_bind( t_resource )
    viewname    = client->_bind( view_name )
    date        = client->_bind( date )
    eventchange = client->_event( val = `MOVED`
                                  arg = `${$parameters>/key}` )
    select      = client->_event( val   = `NEW`
                                  t_arg = VALUE #( ( `${$parameters>/start}` )
                                                   ( `${$parameters>/end}` )
                                                   ( `${$parameters>/resource}` ) ) ) ).
```

An entry that is dragged to another time or resource, or stretched, is
written back into the bound table in the shape its dates came in -
`to_date( )` and `to_time( )` of `z2ui5_cl_cci_gantt` read them - and
`eventchange` is raised once, when the mouse is released. A free range that
is selected raises `select` for ABAP to create an entry; the arrows, today
and the view buttons write `viewname` and `date` back and raise
`dateschange`. Drawn with EventCalendar 5; titles and texts are text, never
HTML.

The texts of the calendar follow the language of UI5, or `locale` where the
app passes one: the buttons (today, day, week, month, list, the views of
the resources), the labels of the arrows and of folding a resource, "all
day", "+2 more" and "no events". Today and the names of day, week, month and
year come from the browser (`Intl.RelativeTimeFormat` and
`Intl.DisplayNames`), the rest from a table of the languages SAP ships most:
de, en, fr, es, it, nl, pt, pl, cs, sv, da, fi, nb (no), ja, zh (traditional
for zh-TW, zh-HK), ko, ru and tr - which also holds the words an older
browser without `Intl.DisplayNames` cannot derive. Another language gets
what the browser knows of it and English for the rest. Dates, times and the
title follow the locale through EventCalendar itself.

### ProjectGantt

`tasks` (bind of a `ty_t_task` table), `links` (bind of a `ty_t_link` table),
`columns` (bind of a `ty_t_column` table), `scale` (`cs_scale`: day, week,
month, quarter), `progressscale`, `editable`, `todaymarker`, `locale`,
`gridwidth`, `height`, `width` · events `taskpress` (`/id`), `taskchange`
(`/id`, `/start`, `/end`, `/progress`), `linkadd` (`/id`, `/source`,
`/target`, `/type`), `linkdelete` (`/id`).

A project plan: the tasks as a tree in a grid on the left, their bars on a
time axis on the right, the links between them. A task has a `parent`, a
`text`, a `start` and an `end` or a `duration` in days (dates as the Gantt
writes them), a `progress` in percent, a `type` (`cs_type`: task, project -
a summary task whose bar spans the tasks below it, without dates of its own
if it likes - or milestone), `closed`, a `state` or `color` and `readonly`. A
link goes from `source` to `target` with a `type` (`cs_link`: FS, SS, FF,
SF). The grid shows the text, start and duration unless `columns` says
otherwise (`cs_column`, with a title and a width each).

```abap
z2ui5_cl_cci_proj_gantt=>render(
    view       = page
    tasks      = client->_bind( t_task )
    links      = client->_bind( t_link )
    scale      = z2ui5_cl_cci_proj_gantt=>cs_scale-week
    taskchange = client->_event( val = `CHANGED`
                                 arg = `${$parameters>/id}` ) ).
```

A bar that is dragged, stretched or whose progress is dragged is written back
into the bound row - start, end or duration and progress in the shape they
came in, the summary tasks above it too - and `taskchange` is raised once,
when the mouse is released. A link drawn from one bar to another becomes a
row of the links (`SOURCE-TARGET` as its id) and raises `linkadd`; a link
that is double-clicked is deleted after dhtmlxGantt asks, and raises
`linkdelete`. Opening and closing a summary task writes `closed` back. There
is no editor dialog: what a task is called and holds is changed in ABAP.

Drawn with dhtmlxGantt 10, Community Edition (MIT): every control has a chart
of its own (`Gantt.getGanttInstance( )`), so two on one page are fine. The
critical path, auto-scheduling, resources, baselines and dhtmlxGantt's today
marker are PRO - the column of today is tinted by the control. The grid and
the dialogs speak the language of UI5, from the locales dhtmlxGantt has
built in; a task's text is escaped before dhtmlxGantt writes it as HTML. The
stylesheet's web font
(Inter, from Google's servers) is dropped when the library is generated -
the chart takes the font of the theme; its icons and images travel inside the
stylesheet as data URIs, like Font Awesome's fonts.

### Binding a configuration structure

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

### Third-party libraries

Twenty-three controls wrap a library that is not part of UI5 — Chart.js 4 (with
its plugins, among them chartjs-chart-geo 4 and the world atlas of
world-atlas 2, chartjs-chart-boxplot 4 and chartjs-chart-funnel 4), bwip-js 4, driver.js 1, Font Awesome 7, animate.css 4,
marked 18 and SunEditor 3 (each together with DOMPurify 3), zxing-wasm 3,
canvas-gauges 2, gridstack.js 14, pdfme 6, jsvectormap 1 (WorldMap),
Cytoscape.js 3 with cytoscape-dagre 4 (DocFlow, OrgChart), Frappe Gantt 1,
Konva 10 (ImageMarkup), three.js (Hall3D and ModelViewer, one bundle),
SortableJS 1 (Kanban), Tabulator 6 (DataGrid) and docx-preview 0.4 with
JSZip 3 and Viewer.js 1 (DocPreview), EventCalendar 5 (Scheduler) and
dhtmlxGantt 10, Community Edition (ProjectGantt).
Each control loads its library on
first use, cached per URL, so ten charts on a page fetch Chart.js once.

The other fifteen need nothing: SignaturePad, Validator, NetworkStatus, Clock,
ScanInput, WakeLock, Speech and KeyPress are self-contained, ExportSpreadsheet and
CodeEditor use libraries the UI5 distribution already carries, ImageMapster,
FloorPlan, MicroChart and FillLevel draw their own SVG, and Heatmap plain HTML.

**Everything ships with the repository.** Each library is generated into an
ABAP class of its own under `src/01` (`z2ui5_cl_cci_lib_*`, about 16.4 MB of
text in all - 7.3 MB of it pdfme, 1.4 MB dhtmlxGantt with its stylesheet,
1.25 MB the barcode reader's WebAssembly module, 1.1 MB bwip-js, 0.85 MB
SunEditor, 0.66 MB three.js, 0.48 MB Cytoscape.js with dagre, 0.47 MB
Tabulator, 0.23 MB docx-preview with JSZip and Viewer.js, 0.16 MB
EventCalendar) and served by the abap2UI5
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
