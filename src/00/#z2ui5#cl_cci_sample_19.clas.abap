"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - PdfDesigner demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_19</em>
"!
"! A delivery note drawn on an A4 page: an address window, a headline with a
"! placeholder, the barcode of the delivery and a QR code to track it, a rule, a table of items and a
"! footer that belongs to every page. Move an element, drag its corner, change its text or draw a new one
"! - the control writes the rows back into <em>t_element</em> and raises
"! <em>change</em>, and ABAP says in the strip above the page what it found
"! changed. The list on the right is bound to the same table.
"!
"! <em>Add text</em> puts a row into the table in ABAP, which the canvas
"! draws; <em>Landscape</em> turns the page.
"!
"! The control draws the page and nothing else: what prints such a form is
"! the app's.
CLASS /z2ui5/cl_cci_sample_19 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA s_page    TYPE /z2ui5/cl_cci_pdf_designer=>ty_s_page.
    DATA t_element TYPE /z2ui5/cl_cci_pdf_designer=>ty_t_element.
    DATA t_value   TYPE /z2ui5/cl_cci_pdf_designer=>ty_t_value.
    DATA info      TYPE string.

  PROTECTED SECTION.
    DATA client   TYPE REF TO /z2ui5/if_client.
    " not bound, so not PUBLIC - what the canvas showed before the change
    DATA t_before TYPE /z2ui5/cl_cci_pdf_designer=>ty_t_element.

    METHODS view_display.
    METHODS on_event.
    METHODS on_change.
    METHODS model_init.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_19 IMPLEMENTATION.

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

    DATA(root) = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = `xmlns:l`
              v = `sap.ui.layout` ).

    /z2ui5/cl_cci=>xmlns( root ).

    " the canvas takes the height of what it sits in: a page that does not
    " scroll, and a splitter that fills it
    DATA(page) = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - PdfDesigner`
            )->a( n = `enableScrolling`
                  v = `false` ).

    page->ele( `headerContent`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Add text`
            )->a( n = `icon`
                  v = `sap-icon://add`
            )->a( n = `press`
                  v = client->_event( `ADD` )
        )->tag( `Button`
            )->a( n = `text`
                  v = `Landscape`
            )->a( n = `icon`
                  v = `sap-icon://synchronize`
            )->a( n = `press`
                  v = client->_event( `TURN` )
        )->tag( `Button`
            )->a( n = `text`
                  v = `Reset`
            )->a( n = `icon`
                  v = `sap-icon://reset`
            )->a( n = `press`
                  v = client->_event( `RESET` ) ).

    page->ele( `subHeader`
        )->ele( `Toolbar`
            )->tag( `Text`
                )->a( n = `text`
                      v = client->_bind( info ) ).

    DATA(splitter) = page->ele( n  = `Splitter`
                                ns = `l`
        )->a( n = `height`
              v = `100%` ).

    /z2ui5/cl_cci_pdf_designer=>render( view     = splitter
                                       page     = client->_bind( s_page )
                                       elements = client->_bind( t_element )
                                       values   = client->_bind( t_value )
                                       change   = client->_event( `CHANGE` ) ).

    DATA(list) = splitter->ele( `ScrollContainer`
        )->a( n = `height`
              v = `100%`
        )->a( n = `vertical`
              v = `true` ).

    list->ele( `layoutData`
        )->tag( n  = `SplitterLayoutData`
                ns = `l`
            )->a( n = `size`
                  v = `26rem` ).

    list->ele( `Table`
        )->a( n = `items`
              v = client->_bind( t_element )
        )->a( n = `sticky`
              v = `ColumnHeaders`

        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `Element`
            )->end(
            )->ele( `Column`
                )->a( n = `width`
                      v = `6.5rem`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `Type`
            )->end(
            )->ele( `Column`
                )->a( n = `width`
                      v = `8rem`
                )->a( n = `hAlign`
                      v = `End`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `x / y, mm`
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
                              v = `{TYPE}`
                    )->tag( `Text`
                        )->a( n = `text`
                              v = `{X} / {Y}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `CHANGE`.
        on_change( ).

      WHEN `ADD`.
        " a row made in ABAP: the canvas draws it
        INSERT VALUE #( type = /z2ui5/cl_cci_pdf_designer=>cs_type-text
                        name = |Text { lines( t_element ) + 1 }|
                        x    = 20
                        y    = 200
                        w    = 80
                        h    = 6
                        text = `A text added in ABAP` ) INTO TABLE t_element.
        info = |ABAP added a text: { lines( t_element ) } elements.|.

      WHEN `TURN`.
        IF s_page-orientation = `L`.
          s_page-orientation = `P`.
        ELSE.
          s_page-orientation = `L`.
        ENDIF.
        info = |The page is { COND string( WHEN s_page-orientation = `L` THEN `landscape` ELSE `portrait` ) } now.|.

      WHEN `RESET`.
        model_init( ).

      WHEN OTHERS.
        RETURN.

    ENDCASE.

    " what the canvas shows from here on - the changed model goes back to
    " the browser with the answer
    t_before = t_element.

  ENDMETHOD.

  METHOD on_change.

    " The control has written the drawing into t_element. What changed is
    " read off the rows: an element the user drew or removed changes their
    " number, anything else is found row by row.
    IF lines( t_element ) > lines( t_before ).
      info = |Drawn on the canvas: { t_element[ lines( t_element ) ]-name }. { lines( t_element ) } elements.|.
      RETURN.
    ENDIF.
    IF lines( t_element ) < lines( t_before ).
      info = |Removed on the canvas. { lines( t_element ) } elements are left.|.
      RETURN.
    ENDIF.

    LOOP AT t_element INTO DATA(now).
      DATA(then) = t_before[ sy-tabix ].
      IF now = then.
        CONTINUE.
      ENDIF.
      IF now-x <> then-x OR now-y <> then-y.
        info = |{ now-name } moved to { now-x } / { now-y } mm.|.
      ELSEIF now-w <> then-w OR now-h <> then-h.
        info = |{ now-name } is { now-w } x { now-h } mm now.|.
      ELSE.
        info = |{ now-name } was changed on the canvas.|.
      ENDIF.
      RETURN.
    ENDLOOP.

  ENDMETHOD.

  METHOD model_init.

    s_page = VALUE #( format        = `A4`
                      orientation   = `P`
                      margin_left   = 20
                      margin_top    = 20
                      margin_right  = 20
                      margin_bottom = 20 ).

    t_element = VALUE #(
      ( id    = `WINDOW`
        type  = /z2ui5/cl_cci_pdf_designer=>cs_type-rect
        name  = `Address window`
        x     = 20
        y     = 45
        w     = 85
        h     = 40
        size  = `0.5`
        color = `BBBBBB` )
      ( id   = `ADDRESS`
        type = /z2ui5/cl_cci_pdf_designer=>cs_type-text
        name = `Address`
        x    = 24
        y    = 50
        w    = 77
        h    = 20
        text = `{NAME}`
        size = 10 )
      ( id   = `HEADLINE`
        type = /z2ui5/cl_cci_pdf_designer=>cs_type-text
        name = `Headline`
        x    = 20
        y    = 95
        w    = 170
        h    = 9
        text = `Delivery note {VBELN}`
        size = 16 )
      ( id    = `BARCODE`
        type  = /z2ui5/cl_cci_pdf_designer=>cs_type-barcode
        name  = `Delivery barcode`
        x     = 130
        y     = 20
        w     = 60
        h     = 16
        size  = 8
        text  = `{VBELN}` )
      ( id        = `QR`
        type      = /z2ui5/cl_cci_pdf_designer=>cs_type-barcode
        name      = `Tracking QR code`
        x         = 110
        y         = 45
        w         = 25
        h         = 25
        symbology = /z2ui5/cl_cci_pdf_designer=>cs_symbology-qr
        text      = `https://abap2ui5.github.io/track?d={VBELN}` )
      ( id    = `RULE`
        type  = /z2ui5/cl_cci_pdf_designer=>cs_type-line
        name  = `Rule`
        x     = 20
        y     = 106
        w     = 170
        size  = 1
        color = `0A6ED1` )
      ( id      = `ITEMS`
        type    = /z2ui5/cl_cci_pdf_designer=>cs_type-table
        name    = `Items`
        x       = 20
        y       = 112
        w       = 170
        " the height the canvas gives a head and three rows of this size: it
        " sizes a table itself, and any other height here would come back as
        " a change before the user did anything
        h       = `23.74`
        size    = 9
        columns = |POSNR\|Item\|20\|R\nARKTX\|Description\|0\|L\nLFIMG\|Quantity\|30\|R| )
      ( id         = `FOOTER`
        type       = /z2ui5/cl_cci_pdf_designer=>cs_type-text
        name       = `Footer`
        every_page = abap_true
        x          = 20
        y          = 280
        w          = 170
        h          = 5
        text       = `ACME Ltd. - every page carries this line, the canvas only shows it`
        size       = 8
        color      = `666666`
        align      = /z2ui5/cl_cci_pdf_designer=>cs_align-center ) ).

    t_value = VALUE #( ( path  = `VBELN`
                         value = `80004711` )
                       ( path  = `NAME`
                         value = `Hardware Store Miller` ) ).

    t_before = t_element.
    info = `Move an element, drag a corner or draw a new one - ABAP says what it found.`.

  ENDMETHOD.

ENDCLASS.
