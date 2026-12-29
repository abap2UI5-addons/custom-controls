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

    DATA t_controls TYPE STANDARD TABLE OF ty_s_control WITH DEFAULT KEY.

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
    IF client->check_on_init( ) IS NOT INITIAL.
      model_init( ).
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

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
    DATA lv_class TYPE string.
    DATA temp1 TYPE string_table.
    DATA temp2 LIKE LINE OF temp1.
    lv_class = to_upper( client->get_event_arg( ) ).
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
    CLEAR temp1.
    temp2 = |?app_start={ lv_class }|.
    INSERT temp2 INTO TABLE temp1.
    client->follow_up_action( val   = client->cs_event-open_new_tab
                              t_arg = temp1 ).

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
    DATA demo TYPE string.
    DATA temp3 LIKE t_controls.
    DATA temp4 LIKE LINE OF temp3.
    demo = substring_after( val = cl_abap_classdescr=>get_class_name( me )
                                  sub = `=` ).
    demo = substring( val = demo
                      len = strlen( demo ) - 2 ).

    CLEAR temp3.
    temp4-name = `SignaturePad`.
    temp4-module = `z2ui5_cci/cc/SignaturePad`.
    temp4-description = `Canvas for mouse, finger or stylus; hands the stroke over as a base64 PNG`.
    temp4-library = `none`.
    temp4-app = |{ demo }01|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ExportSpreadsheet`.
    temp4-module = `z2ui5_cci/cc/ExportSpreadsheet`.
    temp4-description = `Exports the rows a table is bound to as .xlsx, in the browser`.
    temp4-library = `sap.ui.export, from UI5`.
    temp4-app = |{ demo }02|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Validator`.
    temp4-module = `z2ui5_cci/cc/Validator`.
    temp4-description = `Checks a form against rules declared in ABAP, without a roundtrip`.
    temp4-library = `none`.
    temp4-app = |{ demo }03|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ChartJs`.
    temp4-module = `z2ui5_cci/cc/ChartJs`.
    temp4-description = `Chart.js canvas driven by a bound ABAP structure`.
    temp4-library = `Chart.js`.
    temp4-app = |{ demo }04|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Barcode`.
    temp4-module = `z2ui5_cci/cc/Barcode`.
    temp4-description = `Barcodes and QR codes with bwip-js, rendered in the browser`.
    temp4-library = `bwip-js`.
    temp4-app = |{ demo }05|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `DriverJs`.
    temp4-module = `z2ui5_cci/cc/DriverJs`.
    temp4-description = `Product tours and spotlight highlights over your own controls`.
    temp4-library = `driver.js`.
    temp4-app = |{ demo }06|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `FontAwesome`.
    temp4-module = `z2ui5_cci/cc/FontAwesome`.
    temp4-description = `Font Awesome as UI5 icons and as CSS classes`.
    temp4-library = `Font Awesome`.
    temp4-app = |{ demo }07|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `AnimateCss`.
    temp4-module = `z2ui5_cci/cc/AnimateCss`.
    temp4-description = `Makes the animate.css class names work on any control`.
    temp4-library = `animate.css`.
    temp4-app = |{ demo }08|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ImageMapster`.
    temp4-module = `z2ui5_cci/cc/ImageMapster`.
    temp4-description = `Image map that highlights, selects and reports the region clicked`.
    temp4-library = `none`.
    temp4-app = |{ demo }09|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Markdown`.
    temp4-module = `z2ui5_cci/cc/Markdown`.
    temp4-description = `Renders a bound Markdown string as HTML, sanitized by default`.
    temp4-library = `marked, DOMPurify`.
    temp4-app = |{ demo }10|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `BarcodeScanner`.
    temp4-module = `z2ui5_cci/cc/BarcodeScanner`.
    temp4-description = `Scans every barcode in the camera picture at once, into an ABAP table`.
    temp4-library = `zxing-wasm`.
    temp4-app = |{ demo }11|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `RichTextEditor`.
    temp4-module = `z2ui5_cci/cc/RichTextEditor`.
    temp4-description = `WYSIWYG editor for HTML, bound two-way - on OpenUI5 as on SAPUI5`.
    temp4-library = `SunEditor, DOMPurify`.
    temp4-app = |{ demo }12|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `NetworkStatus`.
    temp4-module = `z2ui5_cci/cc/NetworkStatus`.
    temp4-description = `Online, offline or server not reachable - icon, signal bars and latency, measured in the browser`.
    temp4-library = `none`.
    temp4-app = |{ demo }13|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Clock`.
    temp4-module = `z2ui5_cci/cc/Clock`.
    temp4-description = `Date and time ticking in the browser; a button underneath, so it fits an overflow menu`.
    temp4-library = `none`.
    temp4-app = |{ demo }14|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ScanInput`.
    temp4-module = `z2ui5_cci/cc/ScanInput`.
    temp4-description = `Scan field that keeps the focus, selects on focus, beeps on Error, soft keyboard on and off`.
    temp4-library = `none`.
    temp4-app = |{ demo }15|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Gauge`.
    temp4-module = `z2ui5_cci/cc/Gauge`.
    temp4-description = `Round gauge with a scale, coloured zones and a needle on the bound value`.
    temp4-library = `canvas-gauges`.
    temp4-app = |{ demo }16|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `GridStack`.
    temp4-module = `z2ui5_cci/cc/GridStack`.
    temp4-description = `Boxes on a grid, shown or dragged and resized; positions go back into the table`.
    temp4-library = `gridstack.js`.
    temp4-app = |{ demo }17|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `FloorPlan`.
    temp4-module = `z2ui5_cci/cc/FloorPlan`.
    temp4-description = `Zoomable plan of boxes with a fill level; the closer the view, the more each one shows`.
    temp4-library = `none`.
    temp4-app = |{ demo }18|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `PdfDesigner`.
    temp4-module = `z2ui5_cci/cc/PdfDesigner`.
    temp4-description = `A page to draw a form on: texts, tables, images and barcodes, moved and resized with the mouse`.
    temp4-library = `pdfme`.
    temp4-app = |{ demo }19|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `WakeLock`.
    temp4-module = `z2ui5_cci/cc/WakeLock`.
    temp4-description = `Keeps the screen of the device on while the view is shown - wall screens, forklift terminals`.
    temp4-library = `none`.
    temp4-app = |{ demo }20|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Speech`.
    temp4-module = `z2ui5_cci/cc/Speech`.
    temp4-description = `The browser reads a bound text aloud, and writes what it understood back`.
    temp4-library = `none`.
    temp4-app = |{ demo }21|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Heatmap`.
    temp4-module = `z2ui5_cci/cc/Heatmap`.
    temp4-description = `A table of cells, each the darker the larger its value; a click reports row and column`.
    temp4-library = `none`.
    temp4-app = |{ demo }22|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `FloorPlan routes`.
    temp4-module = `z2ui5_cci/cc/FloorPlan`.
    temp4-description = `Lines and markers on a FloorPlan, and the shortest way around its boxes worked out in ABAP`.
    temp4-library = `none`.
    temp4-app = |{ demo }23|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `KeyPress`.
    temp4-module = `z2ui5_cci/cc/KeyPress`.
    temp4-description = `A key pressed while the focus is in one control - Delete in a list - and not while the user types in a field`.
    temp4-library = `none`.
    temp4-app = |{ demo }24|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `FloorPlan layout`.
    temp4-module = `z2ui5_cci/cc/FloorPlan`.
    temp4-description = `Places for the boxes nobody measured, below the others, and an outline around every group`.
    temp4-library = `none`.
    temp4-app = |{ demo }25|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Bands and levels`.
    temp4-module = `ABAP only`.
    temp4-description = `A number as a colour of the theme by thresholds, and values ranked into terciles`.
    temp4-library = `none`.
    temp4-app = |{ demo }26|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Chart.js configs`.
    temp4-module = `z2ui5_cci/cc/ChartJs`.
    temp4-description = `Stacked bars, bars with a line and a threshold, and a timeline built from typed tables`.
    temp4-library = `Chart.js`.
    temp4-app = |{ demo }27|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `WorldMap`.
    temp4-module = `z2ui5_cci/cc/WorldMap`.
    temp4-description = `A map of the world with markers, routes between them and countries coloured by a value`.
    temp4-library = `jsvectormap`.
    temp4-app = |{ demo }28|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Chart.js plugins`.
    temp4-module = `z2ui5_cci/cc/ChartJs`.
    temp4-description = `Sankey, treemap, calendar heatmap, choropleth and bubbles on the world map, from typed tables`.
    temp4-library = `Chart.js and its plugins`.
    temp4-app = |{ demo }29|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `MicroChart`.
    temp4-module = `z2ui5_cci/cc/MicroChart`.
    temp4-description = `A line, columns or a bullet chart small enough for a table cell, coloured by a state`.
    temp4-library = `none`.
    temp4-app = |{ demo }30|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `FillLevel`.
    temp4-module = `z2ui5_cci/cc/FillLevel`.
    temp4-description = `A silo, a tank or a rack that fills up to a share, coloured by bands`.
    temp4-library = `none`.
    temp4-app = |{ demo }31|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `DocFlow`.
    temp4-module = `z2ui5_cci/cc/DocFlow`.
    temp4-description = `Document flow from order to invoice as a graph laid out left to right; a click reports the document`.
    temp4-library = `Cytoscape.js, cytoscape-dagre`.
    temp4-app = |{ demo }32|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Gantt`.
    temp4-module = `z2ui5_cci/cc/Gantt`.
    temp4-description = `Bars on a time axis per row - work centres, dock doors; dragged dates go back into the table`.
    temp4-library = `Frappe Gantt`.
    temp4-app = |{ demo }33|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ImageMarkup`.
    temp4-module = `z2ui5_cci/cc/ImageMarkup`.
    temp4-description = `Arrows, circles, boxes and text drawn on a photo; the result goes back as a PNG`.
    temp4-library = `Konva`.
    temp4-app = |{ demo }34|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Hall3D`.
    temp4-module = `z2ui5_cci/cc/Hall3D`.
    temp4-description = `A warehouse hall in 3D - racks with a fill level, doors, forklifts and routes; a click reports the bay`.
    temp4-library = `three.js`.
    temp4-app = |{ demo }35|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Chart.js finance and quality`.
    temp4-module = `z2ui5_cci/cc/ChartJs`.
    temp4-description = `Waterfall, control chart, Pareto, burn-down, box plot and funnel, built from typed tables`.
    temp4-library = `Chart.js and its plugins`.
    temp4-app = |{ demo }36|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `PaymentQr`.
    temp4-module = `z2ui5_cci/cc/Barcode`.
    temp4-description = `The EPC QR code (GiroCode) and the Swiss QR-bill code built and checked in ABAP, drawn as a QR code`.
    temp4-library = `bwip-js`.
    temp4-app = |{ demo }37|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Kanban`.
    temp4-module = `z2ui5_cci/cc/Kanban`.
    temp4-description = `A board of columns with cards dragged from one to the next - the new order goes back into the table`.
    temp4-library = `SortableJS`.
    temp4-app = |{ demo }38|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `OrgChart`.
    temp4-module = `z2ui5_cci/cc/OrgChart`.
    temp4-description = `An organisation chart laid out top down, teams folded with a click; a click reports the person`.
    temp4-library = `Cytoscape.js, cytoscape-dagre`.
    temp4-app = |{ demo }39|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Scheduler`.
    temp4-module = `z2ui5_cci/cc/Scheduler`.
    temp4-description = `Service orders on technicians over a week; dragged, stretched and new orders go back into the table`.
    temp4-library = `EventCalendar`.
    temp4-app = |{ demo }40|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ProjectGantt`.
    temp4-module = `z2ui5_cci/cc/ProjectGantt`.
    temp4-description = `A project plan - phases, tasks, milestones and their links; dragged dates and new links go back into the tables`.
    temp4-library = `dhtmlxGantt`.
    temp4-app = |{ demo }41|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `DataGrid`.
    temp4-module = `z2ui5_cci/cc/DataGrid`.
    temp4-description = `Cells to type and paste into like a spreadsheet - planning values, price lists; every edit goes back into the table`.
    temp4-library = `Tabulator`.
    temp4-app = |{ demo }42|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `DocPreview`.
    temp4-module = `z2ui5_cci/cc/DocPreview`.
    temp4-description = `An attachment shown without a download - a Word document, pictures with zoom, a PDF, a text`.
    temp4-library = `docx-preview, JSZip, Viewer.js`.
    temp4-app = |{ demo }43|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ModelViewer`.
    temp4-module = `z2ui5_cci/cc/ModelViewer`.
    temp4-description = `A 3D model of a product or a spare part - glTF, STL or OBJ - turned, coloured by state; a click reports the part`.
    temp4-library = `three.js`.
    temp4-app = |{ demo }44|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Formula`.
    temp4-module = `z2ui5_cci/cc/Formula`.
    temp4-description = `A formula written in TeX - an order quantity, a price rule - drawn in the theme's colours`.
    temp4-library = `KaTeX`.
    temp4-app = |{ demo }45|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `DiffView`.
    temp4-module = `z2ui5_cci/cc/DiffView`.
    temp4-description = `What changed between two texts or in a unified diff, side by side or inline`.
    temp4-library = `diff2html, jsdiff`.
    temp4-app = |{ demo }46|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ImageCrop`.
    temp4-module = `z2ui5_cci/cc/ImageCrop`.
    temp4-description = `A photo picked or taken on the phone, cut to a frame and made small - for a damage report, a badge`.
    temp4-library = `Cropper.js, Compressor.js`.
    temp4-app = |{ demo }47|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `FlowEditor`.
    temp4-module = `z2ui5_cci/cc/FlowEditor`.
    temp4-description = `Steps and the links between them, moved and linked by the user - an approval workflow, a routing`.
    temp4-library = `Drawflow`.
    temp4-app = |{ demo }48|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `MindMap`.
    temp4-module = `z2ui5_cci/cc/MindMap`.
    temp4-description = `A mind map of topics as flat rows - the causes of a quality problem, a kick-off; added, renamed, moved`.
    temp4-library = `Mind Elixir`.
    temp4-app = |{ demo }49|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Terminal`.
    temp4-module = `z2ui5_cci/cc/Terminal`.
    temp4-description = `A command line whose commands ABAP answers - a support console, a scanner dialogue`.
    temp4-library = `xterm.js`.
    temp4-app = |{ demo }50|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Panorama`.
    temp4-module = `z2ui5_cci/cc/Panorama`.
    temp4-description = `A 360-degree photo turned and zoomed, with hot spots - a rack inspection, a site walk`.
    temp4-library = `Pannellum`.
    temp4-app = |{ demo }51|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Survey`.
    temp4-module = `z2ui5_cci/cc/Survey`.
    temp4-description = `A questionnaire from SurveyJS JSON - a supplier self-assessment; the answers back as rows`.
    temp4-library = `SurveyJS Form Library`.
    temp4-app = |{ demo }52|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Diagram`.
    temp4-module = `z2ui5_cci/cc/Diagram`.
    temp4-description = `A diagram from mermaid text - the order-to-cash process, document states, a plan; nodes pressed`.
    temp4-library = `mermaid`.
    temp4-app = |{ demo }53|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Ocr`.
    temp4-module = `z2ui5_cci/cc/Ocr`.
    temp4-description = `Reads the printed text of a photo - a type plate, a delivery note - into a string, in the browser`.
    temp4-library = `tesseract.js`.
    temp4-app = |{ demo }54|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Nlp`.
    temp4-module = `z2ui5_cci/cc/Nlp`.
    temp4-description = `What is in an English text - people, places, dates, amounts, your own patterns - as rows for ABAP`.
    temp4-library = `compromise`.
    temp4-app = |{ demo }55|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Scene3D`.
    temp4-module = `z2ui5_cci/cc/Scene3D`.
    temp4-description = `A 3D scene from a table of boxes and cylinders - a line, a machine taken apart; parts glide and travel`.
    temp4-library = `three.js`.
    temp4-app = |{ demo }56|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `CargoLoad`.
    temp4-module = `z2ui5_cci/cc/CargoLoad`.
    temp4-description = `A load floor in 3D loaded by drag and drop - pallets stacked and turned; ABAP checks, balances and plans`.
    temp4-library = `three.js`.
    temp4-app = |{ demo }57|.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `ImageInspect`.
    temp4-module = `z2ui5_cci/cc/ImageInspect`.
    temp4-description = `A picture inspected in the browser - where it differs from a reference, how many things are on it`.
    temp4-library = `none`.
    temp4-app = |{ demo }58|.
    INSERT temp4 INTO TABLE temp3.
    t_controls = temp3.

  ENDMETHOD.

ENDCLASS.
