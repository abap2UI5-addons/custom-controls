"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - overview</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_00</em>
"!
"! Front door of this control library: one row per demo app, with the
"! third-party library each control needs, and a button that launches it. Use
"! it to check an installation - if the list renders and a demo runs, the
"! abap2UI5 core serves this library's control modules and the frontend
"! loads them.
"!
"! One row per DEMO, not per control: CodeEditor has no demo of its own, it is
"! the editor inside the Markdown one, so it has no row here either.
CLASS /z2ui5/cl_cci_sample_00 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    TYPES:
      BEGIN OF ty_s_control,
        name        TYPE string,
        module      TYPE string,
        description TYPE string,
        library     TYPE string,
        app         TYPE string,
      END OF ty_s_control.

    DATA t_controls TYPE STANDARD TABLE OF ty_s_control WITH EMPTY KEY.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS on_launch.
    METHODS model_init.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_00 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ).
      model_init( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory( ).

    view->ele( n  = `View`
               ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = `displayBlock`
              v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 custom controls`

            )->ele( `MessageStrip`
                )->a( n = `text`
                      v = `These controls are delivered by the custom-controls addon, ` &&
                          `not by abap2UI5 or its frontend.`
                )->a( n = `type`
                      v = `Information`
                )->a( n = `showIcon`
                      v = `true`
                )->a( n = `class`
                      v = `sapUiSmallMargin`
            )->end(

            )->ele( `Table`
                )->a( n = `items`
                      v = client->_bind( t_controls )
                " width=auto belongs WITH the margin class: a sap.m.Table is
                " 100% wide by default, so adding a left and right margin makes
                " it 100% + 2rem and the last column hangs off the right edge.
                " `auto` lets the margins come out of the width instead.
                )->a( n = `width`
                      v = `auto`
                )->a( n = `class`
                      v = `sapUiResponsiveMargin`

                " Widths matter here: without them sap.m.Table hands every
                " column as much room as its content wants, and four long text
                " columns push the Demo button clean off the right edge. Only
                " the description is left flexible, so it absorbs the slack and
                " the button column always stays on screen. The fixed ones add
                " up to 49rem, which still leaves the description room on a
                " laptop - anything narrower folds columns away below.
                "
                " demandPopin moves a column under the row instead of squeezing
                " it once the screen is too narrow - on a phone the list keeps
                " the control name and the button, and folds the rest away.
                )->ele( `columns`
                    )->ele( `Column`
                        )->a( n = `width`
                              v = `11rem`
                        )->tag( `Text`
                            )->a( n = `text`
                                  v = `Control`
                    )->end(
                    )->ele( `Column`
                        )->a( n = `width`
                              v = `18rem`
                        )->a( n = `minScreenWidth`
                              v = `Tablet`
                        )->a( n = `demandPopin`
                              v = `true`
                        )->tag( `Text`
                            )->a( n = `text`
                                  v = `Module`
                    )->end(
                    )->ele( `Column`
                        )->a( n = `minScreenWidth`
                              v = `Desktop`
                        )->a( n = `demandPopin`
                              v = `true`
                        )->a( n = `popinDisplay`
                              v = `Inline`
                        )->tag( `Text`
                            )->a( n = `text`
                                  v = `What it does`
                    )->end(
                    " Which third-party library the control pulls in. Controls
                    " that need none say so - that is information, not an
                    " empty cell.
                    )->ele( `Column`
                        )->a( n = `width`
                              v = `13rem`
                        )->a( n = `minScreenWidth`
                              v = `Tablet`
                        )->a( n = `demandPopin`
                              v = `true`
                        )->tag( `Text`
                            )->a( n = `text`
                                  v = `Library`
                    )->end(
                    )->ele( `Column`
                        )->a( n = `width`
                              v = `7rem`
                        )->a( n = `hAlign`
                              v = `End`
                        )->tag( `Text`
                            )->a( n = `text`
                                  v = `Demo`
                    )->end(
                )->end(

                )->ele( `items`
                    )->ele( `ColumnListItem`
                        )->ele( `cells`
                            )->tag( `Text`
                                )->a( n = `text`
                                      v = `{NAME}`
                            )->tag( `Text`
                                )->a( n = `text`
                                      v = `{MODULE}`
                            )->tag( `Text`
                                )->a( n = `text`
                                      v = `{DESCRIPTION}`
                            )->tag( `Text`
                                )->a( n = `text`
                                      v = `{LIBRARY}`
                            )->tag( `Button`
                                )->a( n = `text`
                                      v = `Open`
                                )->a( n = `icon`
                                      v = `sap-icon://play`
                                )->a( n = `press`
                                      v = client->_event(
                                              val = `LAUNCH`
                                              arg = `${APP}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD on_event.

    IF client->get_event( ) = `LAUNCH`.
      on_launch( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_launch.

    " instantiated only to fail early with a readable message - the tab below
    " would otherwise open on a dump
    DATA li_app TYPE REF TO /z2ui5/if_app ##NEEDED.

    " the demo class name is resolved on the client from the pressed row
    DATA(lv_class) = to_upper( client->get_event_arg( ) ).
    IF lv_class IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        CREATE OBJECT li_app TYPE (lv_class).
      CATCH cx_root.
        client->message_box_display( text = |Demo app { lv_class } not found.|
                                     type = `error` ).
        RETURN.
    ENDTRY.

    " Open in a new tab rather than navigating: the overview stays put, so
    " trying the next control does not mean walking back first. The URL is
    " relative on purpose - open_new_tab refuses anything that does not
    " resolve to the same origin.
    client->follow_up_action( val   = client->cs_event-open_new_tab
                              t_arg = VALUE #( ( |?app_start={ lv_class }| ) ) ).

  ENDMETHOD.

  METHOD model_init.

    " `library` names the third-party code the control loads, because that is
    " what the control needs besides its own module:
    "
    "   none        nothing is fetched - the control is self-contained
    "   from UI5    shipped with the UI5 distribution, so wherever UI5 comes
    "               from, this comes with it
    "   a name      a library loaded on first use - it ships with this
    "               repository and is served by the abap2UI5 endpoint
    "
    " Deliberately without version numbers: those are pinned in package.json
    " and would rot here on the next bump, with nothing to catch it.
    "
    " CodeEditor has no row of its own - it has no demo of its own either. It
    " is the editor on the left of the Markdown demo, which is where it is
    " shown; a second row launching the very same app was noise.
    " The demo apps are this class's siblings, Z2UI5_CL_CCI_SAMPLE_01 to _58.
    " Their names are derived from this class's own rather than written out,
    " so an installation renamed into another namespace launches its own demos
    " and not the original names (the rename rewrites no literal).
    DATA(demo) = substring_after( val = cl_abap_classdescr=>get_class_name( me )
                                  sub = `=` ).
    demo = substring( val = demo
                      len = strlen( demo ) - 2 ).

    t_controls = VALUE #(
      ( name        = `SignaturePad`
        module      = `z2ui5_cci/cc/SignaturePad`
        description = `Canvas for mouse, finger or stylus; hands the stroke over as a base64 PNG`
        library     = `none`
        app         = |{ demo }01| )
      ( name        = `ExportSpreadsheet`
        module      = `z2ui5_cci/cc/ExportSpreadsheet`
        description = `Exports the rows a table is bound to as .xlsx, in the browser`
        library     = `sap.ui.export, from UI5`
        app         = |{ demo }02| )
      ( name        = `Validator`
        module      = `z2ui5_cci/cc/Validator`
        description = `Checks a form against rules declared in ABAP, without a roundtrip`
        library     = `none`
        app         = |{ demo }03| )
      ( name        = `ChartJs`
        module      = `z2ui5_cci/cc/ChartJs`
        description = `Chart.js canvas driven by a bound ABAP structure`
        library     = `Chart.js`
        app         = |{ demo }04| )
      ( name        = `Barcode`
        module      = `z2ui5_cci/cc/Barcode`
        description = `Barcodes and QR codes with bwip-js, rendered in the browser`
        library     = `bwip-js`
        app         = |{ demo }05| )
      ( name        = `DriverJs`
        module      = `z2ui5_cci/cc/DriverJs`
        description = `Product tours and spotlight highlights over your own controls`
        library     = `driver.js`
        app         = |{ demo }06| )
      ( name        = `FontAwesome`
        module      = `z2ui5_cci/cc/FontAwesome`
        description = `Font Awesome as UI5 icons and as CSS classes`
        library     = `Font Awesome`
        app         = |{ demo }07| )
      ( name        = `AnimateCss`
        module      = `z2ui5_cci/cc/AnimateCss`
        description = `Makes the animate.css class names work on any control`
        library     = `animate.css`
        app         = |{ demo }08| )
      ( name        = `ImageMapster`
        module      = `z2ui5_cci/cc/ImageMapster`
        description = `Image map that highlights, selects and reports the region clicked`
        library     = `none`
        app         = |{ demo }09| )
      ( name        = `Markdown`
        module      = `z2ui5_cci/cc/Markdown`
        description = `Renders a bound Markdown string as HTML, sanitized by default`
        library     = `marked, DOMPurify`
        app         = |{ demo }10| )
      ( name        = `BarcodeScanner`
        module      = `z2ui5_cci/cc/BarcodeScanner`
        description = `Scans every barcode in the camera picture at once, into an ABAP table`
        library     = `zxing-wasm`
        app         = |{ demo }11| )
      ( name        = `RichTextEditor`
        module      = `z2ui5_cci/cc/RichTextEditor`
        description = `WYSIWYG editor for HTML, bound two-way - on OpenUI5 as on SAPUI5`
        library     = `SunEditor, DOMPurify`
        app         = |{ demo }12| )
      ( name        = `NetworkStatus`
        module      = `z2ui5_cci/cc/NetworkStatus`
        description = `Online, offline or server not reachable - icon, signal bars and latency, measured in the browser`
        library     = `none`
        app         = |{ demo }13| )
      ( name        = `Clock`
        module      = `z2ui5_cci/cc/Clock`
        description = `Date and time ticking in the browser; a button underneath, so it fits an overflow menu`
        library     = `none`
        app         = |{ demo }14| )
      ( name        = `ScanInput`
        module      = `z2ui5_cci/cc/ScanInput`
        description = `Scan field that keeps the focus, selects on focus, beeps on Error, soft keyboard on and off`
        library     = `none`
        app         = |{ demo }15| )
      ( name        = `Gauge`
        module      = `z2ui5_cci/cc/Gauge`
        description = `Round gauge with a scale, coloured zones and a needle on the bound value`
        library     = `canvas-gauges`
        app         = |{ demo }16| )
      ( name        = `GridStack`
        module      = `z2ui5_cci/cc/GridStack`
        description = `Boxes on a grid, shown or dragged and resized; positions go back into the table`
        library     = `gridstack.js`
        app         = |{ demo }17| )
      ( name        = `FloorPlan`
        module      = `z2ui5_cci/cc/FloorPlan`
        description = `Zoomable plan of boxes with a fill level; the closer the view, the more each one shows`
        library     = `none`
        app         = |{ demo }18| )
      ( name        = `PdfDesigner`
        module      = `z2ui5_cci/cc/PdfDesigner`
        description = `A page to draw a form on: texts, tables, images and barcodes, moved and resized with the mouse`
        library     = `pdfme`
        app         = |{ demo }19| )
      ( name        = `WakeLock`
        module      = `z2ui5_cci/cc/WakeLock`
        description = `Keeps the screen of the device on while the view is shown - wall screens, forklift terminals`
        library     = `none`
        app         = |{ demo }20| )
      ( name        = `Speech`
        module      = `z2ui5_cci/cc/Speech`
        description = `The browser reads a bound text aloud, and writes what it understood back`
        library     = `none`
        app         = |{ demo }21| )
      ( name        = `Heatmap`
        module      = `z2ui5_cci/cc/Heatmap`
        description = `A table of cells, each the darker the larger its value; a click reports row and column`
        library     = `none`
        app         = |{ demo }22| )
      ( name        = `FloorPlan routes`
        module      = `z2ui5_cci/cc/FloorPlan`
        description = `Lines and markers on a FloorPlan, and the shortest way around its boxes worked out in ABAP`
        library     = `none`
        app         = |{ demo }23| )
      ( name        = `KeyPress`
        module      = `z2ui5_cci/cc/KeyPress`
        description = `A key pressed while the focus is in one control - Delete in a list - and not while the user types in a field`
        library     = `none`
        app         = |{ demo }24| )
      ( name        = `FloorPlan layout`
        module      = `z2ui5_cci/cc/FloorPlan`
        description = `Places for the boxes nobody measured, below the others, and an outline around every group`
        library     = `none`
        app         = |{ demo }25| )
      ( name        = `Bands and levels`
        module      = `ABAP only`
        description = `A number as a colour of the theme by thresholds, and values ranked into terciles`
        library     = `none`
        app         = |{ demo }26| )
      ( name        = `Chart.js configs`
        module      = `z2ui5_cci/cc/ChartJs`
        description = `Stacked bars, bars with a line and a threshold, and a timeline built from typed tables`
        library     = `Chart.js`
        app         = |{ demo }27| )
      ( name        = `WorldMap`
        module      = `z2ui5_cci/cc/WorldMap`
        description = `A map of the world with markers, routes between them and countries coloured by a value`
        library     = `jsvectormap`
        app         = |{ demo }28| )
      ( name        = `Chart.js plugins`
        module      = `z2ui5_cci/cc/ChartJs`
        description = `Sankey, treemap, calendar heatmap, choropleth and bubbles on the world map, from typed tables`
        library     = `Chart.js and its plugins`
        app         = |{ demo }29| )
      ( name        = `MicroChart`
        module      = `z2ui5_cci/cc/MicroChart`
        description = `A line, columns or a bullet chart small enough for a table cell, coloured by a state`
        library     = `none`
        app         = |{ demo }30| )
      ( name        = `FillLevel`
        module      = `z2ui5_cci/cc/FillLevel`
        description = `A silo, a tank or a rack that fills up to a share, coloured by bands`
        library     = `none`
        app         = |{ demo }31| )
      ( name        = `DocFlow`
        module      = `z2ui5_cci/cc/DocFlow`
        description = `Document flow from order to invoice as a graph laid out left to right; a click reports the document`
        library     = `Cytoscape.js, cytoscape-dagre`
        app         = |{ demo }32| )
      ( name        = `Gantt`
        module      = `z2ui5_cci/cc/Gantt`
        description = `Bars on a time axis per row - work centres, dock doors; dragged dates go back into the table`
        library     = `Frappe Gantt`
        app         = |{ demo }33| )
      ( name        = `ImageMarkup`
        module      = `z2ui5_cci/cc/ImageMarkup`
        description = `Arrows, circles, boxes and text drawn on a photo; the result goes back as a PNG`
        library     = `Konva`
        app         = |{ demo }34| )
      ( name        = `Hall3D`
        module      = `z2ui5_cci/cc/Hall3D`
        description = `A warehouse hall in 3D - racks with a fill level, doors, forklifts and routes; a click reports the bay`
        library     = `three.js`
        app         = |{ demo }35| )
      ( name        = `Chart.js finance and quality`
        module      = `z2ui5_cci/cc/ChartJs`
        description = `Waterfall, control chart, Pareto, burn-down, box plot and funnel, built from typed tables`
        library     = `Chart.js and its plugins`
        app         = |{ demo }36| )
      ( name        = `PaymentQr`
        module      = `z2ui5_cci/cc/Barcode`
        description = `The EPC QR code (GiroCode) and the Swiss QR-bill code built and checked in ABAP, drawn as a QR code`
        library     = `bwip-js`
        app         = |{ demo }37| )
      ( name        = `Kanban`
        module      = `z2ui5_cci/cc/Kanban`
        description = `A board of columns with cards dragged from one to the next - the new order goes back into the table`
        library     = `SortableJS`
        app         = |{ demo }38| )
      ( name        = `OrgChart`
        module      = `z2ui5_cci/cc/OrgChart`
        description = `An organisation chart laid out top down, teams folded with a click; a click reports the person`
        library     = `Cytoscape.js, cytoscape-dagre`
        app         = |{ demo }39| )
      ( name        = `Scheduler`
        module      = `z2ui5_cci/cc/Scheduler`
        description = `Service orders on technicians over a week; dragged, stretched and new orders go back into the table`
        library     = `EventCalendar`
        app         = |{ demo }40| )
      ( name        = `ProjectGantt`
        module      = `z2ui5_cci/cc/ProjectGantt`
        description = `A project plan - phases, tasks, milestones and their links; dragged dates and new links go back into the tables`
        library     = `dhtmlxGantt`
        app         = |{ demo }41| )
      ( name        = `DataGrid`
        module      = `z2ui5_cci/cc/DataGrid`
        description = `Cells to type and paste into like a spreadsheet - planning values, price lists; every edit goes back into the table`
        library     = `Tabulator`
        app         = |{ demo }42| )
      ( name        = `DocPreview`
        module      = `z2ui5_cci/cc/DocPreview`
        description = `An attachment shown without a download - a Word document, pictures with zoom, a PDF, a text`
        library     = `docx-preview, JSZip, Viewer.js`
        app         = |{ demo }43| )
      ( name        = `ModelViewer`
        module      = `z2ui5_cci/cc/ModelViewer`
        description = `A 3D model of a product or a spare part - glTF, STL or OBJ - turned, coloured by state; a click reports the part`
        library     = `three.js`
        app         = |{ demo }44| )
      ( name        = `Formula`
        module      = `z2ui5_cci/cc/Formula`
        description = `A formula written in TeX - an order quantity, a price rule - drawn in the theme's colours`
        library     = `KaTeX`
        app         = |{ demo }45| )
      ( name        = `DiffView`
        module      = `z2ui5_cci/cc/DiffView`
        description = `What changed between two texts or in a unified diff, side by side or inline`
        library     = `diff2html, jsdiff`
        app         = |{ demo }46| )
      ( name        = `ImageCrop`
        module      = `z2ui5_cci/cc/ImageCrop`
        description = `A photo picked or taken on the phone, cut to a frame and made small - for a damage report, a badge`
        library     = `Cropper.js, Compressor.js`
        app         = |{ demo }47| )
      ( name        = `FlowEditor`
        module      = `z2ui5_cci/cc/FlowEditor`
        description = `Steps and the links between them, moved and linked by the user - an approval workflow, a routing`
        library     = `Drawflow`
        app         = |{ demo }48| )
      ( name        = `MindMap`
        module      = `z2ui5_cci/cc/MindMap`
        description = `A mind map of topics as flat rows - the causes of a quality problem, a kick-off; added, renamed, moved`
        library     = `Mind Elixir`
        app         = |{ demo }49| )
      ( name        = `Terminal`
        module      = `z2ui5_cci/cc/Terminal`
        description = `A command line whose commands ABAP answers - a support console, a scanner dialogue`
        library     = `xterm.js`
        app         = |{ demo }50| )
      ( name        = `Panorama`
        module      = `z2ui5_cci/cc/Panorama`
        description = `A 360-degree photo turned and zoomed, with hot spots - a rack inspection, a site walk`
        library     = `Pannellum`
        app         = |{ demo }51| )
      ( name        = `Survey`
        module      = `z2ui5_cci/cc/Survey`
        description = `A questionnaire from SurveyJS JSON - a supplier self-assessment; the answers back as rows`
        library     = `SurveyJS Form Library`
        app         = |{ demo }52| )
      ( name        = `Diagram`
        module      = `z2ui5_cci/cc/Diagram`
        description = `A diagram from mermaid text - the order-to-cash process, document states, a plan; nodes pressed`
        library     = `mermaid`
        app         = |{ demo }53| )
      ( name        = `Ocr`
        module      = `z2ui5_cci/cc/Ocr`
        description = `Reads the printed text of a photo - a type plate, a delivery note - into a string, in the browser`
        library     = `tesseract.js`
        app         = |{ demo }54| )
      ( name        = `Nlp`
        module      = `z2ui5_cci/cc/Nlp`
        description = `What is in an English text - people, places, dates, amounts, your own patterns - as rows for ABAP`
        library     = `compromise`
        app         = |{ demo }55| )
      ( name        = `Scene3D`
        module      = `z2ui5_cci/cc/Scene3D`
        description = `A 3D scene from a table of boxes and cylinders - a line, a machine taken apart; parts glide and travel`
        library     = `three.js`
        app         = |{ demo }56| )
      ( name        = `CargoLoad`
        module      = `z2ui5_cci/cc/CargoLoad`
        description = `A load floor in 3D loaded by drag and drop - pallets stacked and turned; ABAP checks, balances and plans`
        library     = `three.js`
        app         = |{ demo }57| )
      ( name        = `ImageInspect`
        module      = `z2ui5_cci/cc/ImageInspect`
        description = `A picture inspected in the browser - where it differs from a reference, how many things are on it`
        library     = `none`
        app         = |{ demo }58| ) ).

  ENDMETHOD.

ENDCLASS.
