---
layout: home

hero:
  name: "Custom Controls"
  text: "Twenty ready-to-use custom controls, one builder class each."
  image:
    src: /logo.svg
    alt: abap2UI5 addons
  actions:
    - theme: brand
      text: Get started
      link: /guide
    - theme: alt
      text: GitHub
      link: https://github.com/abap2UI5-addons/custom-controls
    - theme: alt
      text: All addons
      link: https://abap2ui5-addons.github.io/

features:
  - title: "SignaturePad, Validator, ExportSpreadsheet, CodeEditor, NetworkStatus, Clock, ScanInput without external libraries"
  - title: "ChartJs, Barcode, DriverJs, FontAwesome, AnimateCss, Markdown, Gauge wrap well-known JS libraries"
  - title: "GridStack shows boxes on a grid or lets the user drag and resize them, positions go back into the ABAP table"
  - title: "FloorPlan draws a zoomable plan of boxes with a fill level, more detail the closer the view, no library - with lines, markers and the shortest way around the boxes worked out in ABAP"
  - title: "WakeLock keeps the screen on, Speech reads a text aloud, Heatmap colours a table of cells by value - no library"
  - title: "PdfDesigner is a page to draw a form on - texts, lines, boxes, tables, images and barcodes, with pdfme"
  - title: "BarcodeScanner reads every barcode in the picture at once, or counts identical labels"
  - title: "RichTextEditor (SunEditor) works on OpenUI5 too, with DOMPurify sanitizing"
  - title: "Everything ships as ABAP classes: no BSP, no ICF node, no CDN - runs on ABAP Cloud too"
  - title: "One builder class per control, one sample app per control"
---

## What it does

A library of twenty-three custom controls for abap2UI5: signature pad, Chart.js charts, barcodes, a camera scanner that reads several barcodes at once, Excel export, form validation, product tours, Font Awesome, animations, clickable image maps, Markdown, a code editor, a rich text editor, a network status display, a clock, a scan field, a gauge with a needle, a grid of boxes the user can rearrange, a zoomable floor plan with routes and markers, a page to draw a PDF form on, a screen wake lock, speech output and a heatmap. The controls ship as ABAP classes the abap2UI5 endpoint serves, so nothing in abap2UI5 or its frontend has to change. Each control is used from ABAP through a builder class with one render( ) method; properties bind, values come back into ABAP variables and events arrive in the app like for any built-in control. The overview app z2ui5_cl_cci_sample_00 lists every control with its sample.

## Requirements

- Standard ABAP 7.50 or higher
- NetWeaver 7.02 - 7.40: the downported branch 702
- ABAP Cloud (SAP BTP ABAP environment) works: the repository is classes only
- abap2UI5 in a version that serves ?z2ui5-bundle=cci from its endpoint
- ExportSpreadsheet needs SAPUI5 (sap.ui.export is missing under OpenUI5)
- The browser needs no internet access for the controls: every third-party library ships with the repository
- BarcodeScanner needs https and 'wasm-unsafe-eval' in the CSP script-src

## Installation

With [abapGit](https://abapgit.org), from [the repository](https://github.com/abap2UI5-addons/custom-controls):

- Install with abapGit in this order: abap2UI5, then this repository
- Branch main is the default; branch 702 for NetWeaver 7.02 - 7.40
- Brings ABAP classes only: the control modules and every third-party library are generated into classes (about 5 MB) and served by the abap2UI5 endpoint - no BSP application, no ICF node to activate
- Coming from an older installation: the BSP application Z2UI5_CCI and its ICF nodes can be deleted
- Start ?app_start=z2ui5_cl_cci_sample_00
- Bind configuration structures with omit_initial = abap_true; the controls turn the field names into camelCase themselves, no mapper needed; a true-default option is a ty_flag set to cs_flag-false, a boolean render( ) parameter takes `true`/`false` (z2ui5_cl_cci=>bool( ))

The [Guide](/guide) has every step.

## A first app

```abap
z2ui5_cl_cci_rich_text=>render(
    view   = page
    value  = client->_bind( mv_html )
    height = `20rem`
    change = client->_event( `TEXT_CHANGED` ) ).
```

## Links

- [abap2UI5-addons/custom-controls-customer](https://github.com/abap2UI5-addons/custom-controls-customer)
- [abap2UI5-addons/js-libraries-obsolet (replaced)](https://github.com/abap2UI5-addons/js-libraries-obsolet)
- [abap2UI5-addons/custom-controls-obsolet (replaced)](https://github.com/abap2UI5-addons/custom-controls-obsolet)
- [Chart.js](https://www.chartjs.org)
- [zxing-wasm](https://github.com/Sec-ant/zxing-wasm)
- [SunEditor](https://github.com/JiHong88/SunEditor)
- [The repository](https://github.com/abap2UI5-addons/custom-controls) - issues and pull requests welcome
