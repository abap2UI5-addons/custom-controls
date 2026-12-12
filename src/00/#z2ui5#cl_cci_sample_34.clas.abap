"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ImageMarkup demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_34</em>
"!
"! A damage report at goods receipt: the picture of a pallet, and the tools
"! to mark what is wrong with it - an arrow at the crushed carton, a circle
"! around the torn label, a word. Every mark sends the picture with the marks
"! to ABAP as a PNG data URL; the line under it says how large it is, and
"! <em>Report damage</em> shows what ABAP received. <em>Discard marks</em>
"! empties the value in ABAP, which takes the marks off the picture.
"! <em>Delivery note</em> switches to another picture, <em>Blank</em> to a
"! white board.
"!
"! The pictures are drawn here as SVG, so the demo needs no file; a real app
"! takes a photo from the camera or a scan as a data URL.
CLASS /z2ui5/cl_cci_sample_34 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA picture  TYPE string.
    DATA src      TYPE string.
    DATA markup   TYPE string.
    DATA reported TYPE string.
    DATA info     TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS picture_set.
    "! a pallet with cartons, as an SVG data URL
    METHODS pallet
      RETURNING
        VALUE(result) TYPE string.
    "! a delivery note, as an SVG data URL
    METHODS delivery_note
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_34 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      picture = `PALLET`.
      picture_set( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `PICTURE`.
        picture_set( ).

      WHEN `MARKED`.
        IF markup IS INITIAL.
          info = `No marks left.`.
        ELSE.
          info = |Picture with marks received: { strlen( markup ) DIV 1024 } kB of PNG as a data URL.|.
        ENDIF.

      WHEN `REPORT`.
        IF markup IS INITIAL.
          client->message_toast_display( `Mark the damage first.` ).
          RETURN.
        ENDIF.
        reported = markup.
        info = `Damage reported - this is the picture ABAP received.`.

      WHEN `DISCARD`.
        " backend-driven: an empty value takes the marks off the picture
        CLEAR markup.
        CLEAR reported.
        info = `Marks discarded.`.

    ENDCASE.

  ENDMETHOD.

  METHOD picture_set.

    DATA temp1 TYPE string.
    CASE picture.
      WHEN `PALLET`.
        temp1 = pallet( ).
      WHEN `NOTE`.
        temp1 = delivery_note( ).
      WHEN OTHERS.
        temp1 = ``.
    ENDCASE.
    src = temp1.
    CLEAR markup.
    CLEAR reported.
    info = `Pick a tool and a colour, then draw on the picture.`.

  ENDMETHOD.

  METHOD pallet.

    " single quotes and no hash sign: the text goes into a data URL as it is
    DATA lv_svg TYPE string.
    lv_svg =
      `<svg xmlns='http://www.w3.org/2000/svg' width='960' height='640' viewBox='0 0 960 640'>` &&
      `<rect width='960' height='640' fill='rgb(226,229,232)'/>` &&
      `<rect y='520' width='960' height='120' fill='rgb(150,156,160)'/>` &&
      `<rect x='200' y='470' width='560' height='30' fill='rgb(181,135,84)'/>` &&
      `<rect x='200' y='500' width='60' height='30' fill='rgb(150,108,66)'/>` &&
      `<rect x='450' y='500' width='60' height='30' fill='rgb(150,108,66)'/>` &&
      `<rect x='700' y='500' width='60' height='30' fill='rgb(150,108,66)'/>` &&
      `<g stroke='rgb(140,105,60)' stroke-width='3' fill='rgb(205,165,110)'>` &&
      `<rect x='210' y='330' width='175' height='140'/><rect x='392' y='330' width='175' height='140'/>` &&
      `<rect x='574' y='330' width='175' height='140'/><rect x='210' y='185' width='175' height='140'/>` &&
      `<path d='M392 185 L567 185 L560 260 L520 240 L567 325 L392 325 Z'/>` &&
      `<rect x='574' y='185' width='175' height='140'/><rect x='300' y='40' width='175' height='140'/>` &&
      `<rect x='482' y='40' width='175' height='140'/></g>` &&
      `<rect x='600' y='215' width='120' height='70' fill='white' stroke='rgb(60,60,60)'/>` &&
      `<path d='M600 215 L640 250 L600 285 Z' fill='rgb(205,165,110)'/>` &&
      `<text x='650' y='245' font-family='Arial' font-size='16'>SSCC</text>` &&
      `<text x='650' y='268' font-family='Arial' font-size='12'>00340012...</text>` &&
      `<text x='20' y='32' font-family='Arial' font-size='20' fill='rgb(60,60,60)'>` &&
      `Goods receipt - inbound delivery 180004711, pallet 3 of 4</text></svg>`.
    result = |data:image/svg+xml;utf8,{ lv_svg }|.

  ENDMETHOD.

  METHOD delivery_note.

    DATA lv_svg TYPE string.
    lv_svg =
      `<svg xmlns='http://www.w3.org/2000/svg' width='800' height='1000' viewBox='0 0 800 1000'>` &&
      `<rect width='800' height='1000' fill='white'/>` &&
      `<g font-family='Arial' fill='rgb(40,40,40)'>` &&
      `<text x='60' y='90' font-size='34' font-weight='bold'>Delivery note</text>` &&
      `<text x='60' y='130' font-size='18'>No. 80004711 - 04.12.2026</text>` &&
      `<text x='480' y='90' font-size='16'>Supplier 10001</text>` &&
      `<text x='480' y='114' font-size='16'>Industriestr. 12</text>` &&
      `<line x1='60' y1='200' x2='740' y2='200' stroke='rgb(40,40,40)'/>` &&
      `<text x='60' y='230' font-size='16' font-weight='bold'>Item  Material        Description             Qty</text>` &&
      `<line x1='60' y1='245' x2='740' y2='245' stroke='rgb(40,40,40)'/>` &&
      `<text x='60' y='280' font-size='16'>10    MAT-100200    Carton 40x30x30         120 PC</text>` &&
      `<text x='60' y='315' font-size='16'>20    MAT-100310    Stretch film 500 mm      12 RL</text>` &&
      `<text x='60' y='350' font-size='16'>30    MAT-200015    Euro pallet               4 PC</text>` &&
      `<text x='60' y='385' font-size='16'>40    MAT-300777    Label roll 100x150       10 RL</text>` &&
      `<line x1='60' y1='410' x2='740' y2='410' stroke='rgb(40,40,40)'/>` &&
      `<text x='60' y='880' font-size='16'>Received:</text>` &&
      `<line x1='160' y1='880' x2='460' y2='880' stroke='rgb(40,40,40)'/>` &&
      `</g></svg>`.
    result = |data:image/svg+xml;utf8,{ lv_svg }|.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc` ).

    /z2ui5/cl_cci=>xmlns( root ).

    page = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - ImageMarkup` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( picture )
        )->a( n = `selectionChange`
              v = client->_event( `PICTURE` )

        )->ele( `items`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = `PALLET`
                )->a( n = `text`
                      v = `Pallet`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = `NOTE`
                )->a( n = `text`
                      v = `Delivery note`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = `BLANK`
                )->a( n = `text`
                      v = `Blank` ).

    bar->tag( `Button`
        )->a( n = `text`
              v = `Report damage`
        )->a( n = `type`
              v = `Emphasized`
        )->a( n = `press`
              v = client->_event( `REPORT` )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Discard marks`
        )->a( n = `press`
              v = client->_event( `DISCARD` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    /z2ui5/cl_cci_image_markup=>render(
        view   = box
        src    = client->_bind( src )
        value  = client->_bind( markup )
        tool   = /z2ui5/cl_cci_image_markup=>cs_tool-arrow
        height = `480px`
        change = client->_event( `MARKED` ) ).

    box->tag( `Image`
        )->a( n = `src`
              v = client->_bind( reported )
        )->a( n = `width`
              v = `320px`
        )->a( n = `visible`
              v = `{= !!${` && client->_bind_path( reported ) && `} }`
        )->a( n = `class`
              v = `sapUiSmallMarginTop` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
