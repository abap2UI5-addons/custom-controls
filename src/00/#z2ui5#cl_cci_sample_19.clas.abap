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
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA splitter TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA list TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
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
    page = root->a( n = `displayBlock`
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

    splitter = page->ele( n  = `Splitter`
                                ns = `l`
        )->a( n = `height`
              v = `100%` ).

    /z2ui5/cl_cci_pdf_designer=>render( view     = splitter
                                       page     = client->_bind( s_page )
                                       elements = client->_bind( t_element )
                                       values   = client->_bind( t_value )
                                       change   = client->_event( `CHANGE` ) ).

    list = splitter->ele( `ScrollContainer`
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
        DATA temp1 TYPE /z2ui5/cl_cci_pdf_designer=>ty_s_element.
        DATA temp2 TYPE string.

    CASE client->get( )-event.

      WHEN `CHANGE`.
        on_change( ).

      WHEN `ADD`.
        " a row made in ABAP: the canvas draws it
        CLEAR temp1.
        temp1-type = /z2ui5/cl_cci_pdf_designer=>cs_type-text.
        temp1-name = |Text { lines( t_element ) + 1 }|.
        temp1-x = 20.
        temp1-y = 200.
        temp1-w = 80.
        temp1-h = 6.
        temp1-text = `A text added in ABAP`.
        INSERT temp1 INTO TABLE t_element.
        info = |ABAP added a text: { lines( t_element ) } elements.|.

      WHEN `TURN`.
        IF s_page-orientation = `L`.
          s_page-orientation = `P`.
        ELSE.
          s_page-orientation = `L`.
        ENDIF.
        IF s_page-orientation = `L`.
          temp2 = `landscape`.
        ELSE.
          temp2 = `portrait`.
        ENDIF.
        info = |The page is { temp2 } now.|.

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
      FIELD-SYMBOLS <temp3> LIKE LINE OF t_element.
      DATA temp4 LIKE sy-tabix.
    DATA now LIKE LINE OF t_element.
      DATA then LIKE LINE OF t_before.
      FIELD-SYMBOLS <temp1> LIKE LINE OF t_before.
      DATA temp2 LIKE sy-tabix.

    " The control has written the drawing into t_element. What changed is
    " read off the rows: an element the user drew or removed changes their
    " number, anything else is found row by row.
    IF lines( t_element ) > lines( t_before ).
      temp4 = sy-tabix.
      READ TABLE t_element INDEX lines( t_element ) ASSIGNING <temp3>.
      sy-tabix = temp4.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      info = |Drawn on the canvas: { <temp3>-name }. { lines( t_element ) } elements.|.
      RETURN.
    ENDIF.
    IF lines( t_element ) < lines( t_before ).
      info = |Removed on the canvas. { lines( t_element ) } elements are left.|.
      RETURN.
    ENDIF.

    LOOP AT t_element INTO now.
      temp2 = sy-tabix.
      READ TABLE t_before INDEX sy-tabix ASSIGNING <temp1>.
      sy-tabix = temp2.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      then = <temp1>.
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
    DATA temp5 TYPE /z2ui5/cl_cci_pdf_designer=>ty_t_element.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE /z2ui5/cl_cci_pdf_designer=>ty_t_value.
    DATA temp8 LIKE LINE OF temp7.

    CLEAR s_page.
    s_page-format = `A4`.
    s_page-orientation = `P`.
    s_page-margin_left = 20.
    s_page-margin_top = 20.
    s_page-margin_right = 20.
    s_page-margin_bottom = 20.

    CLEAR temp5.
    CLEAR temp6.
    temp6-id = `WINDOW`.
    temp6-type = /z2ui5/cl_cci_pdf_designer=>cs_type-rect.
    temp6-name = `Address window`.
    temp6-x = 20.
    temp6-y = 45.
    temp6-w = 85.
    temp6-h = 40.
    temp6-size = `0.5`.
    temp6-color = `BBBBBB`.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-id = `ADDRESS`.
    temp6-type = /z2ui5/cl_cci_pdf_designer=>cs_type-text.
    temp6-name = `Address`.
    temp6-x = 24.
    temp6-y = 50.
    temp6-w = 77.
    temp6-h = 20.
    temp6-text = `{NAME}`.
    temp6-size = 10.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-id = `HEADLINE`.
    temp6-type = /z2ui5/cl_cci_pdf_designer=>cs_type-text.
    temp6-name = `Headline`.
    temp6-x = 20.
    temp6-y = 95.
    temp6-w = 170.
    temp6-h = 9.
    temp6-text = `Delivery note {VBELN}`.
    temp6-size = 16.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-id = `BARCODE`.
    temp6-type = /z2ui5/cl_cci_pdf_designer=>cs_type-barcode.
    temp6-name = `Delivery barcode`.
    temp6-x = 130.
    temp6-y = 20.
    temp6-w = 60.
    temp6-h = 16.
    temp6-size = 8.
    temp6-text = `{VBELN}`.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-id = `QR`.
    temp6-type = /z2ui5/cl_cci_pdf_designer=>cs_type-barcode.
    temp6-name = `Tracking QR code`.
    temp6-x = 110.
    temp6-y = 45.
    temp6-w = 25.
    temp6-h = 25.
    temp6-symbology = /z2ui5/cl_cci_pdf_designer=>cs_symbology-qr.
    temp6-text = `https://abap2ui5.github.io/track?d={VBELN}`.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-id = `RULE`.
    temp6-type = /z2ui5/cl_cci_pdf_designer=>cs_type-line.
    temp6-name = `Rule`.
    temp6-x = 20.
    temp6-y = 106.
    temp6-w = 170.
    temp6-size = 1.
    temp6-color = `0A6ED1`.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-id = `ITEMS`.
    temp6-type = /z2ui5/cl_cci_pdf_designer=>cs_type-table.
    temp6-name = `Items`.
    temp6-x = 20.
    temp6-y = 112.
    temp6-w = 170.
    temp6-h = `23.74`.
    temp6-size = 9.
    temp6-columns = |POSNR\|Item\|20\|R\nARKTX\|Description\|0\|L\nLFIMG\|Quantity\|30\|R|.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-id = `FOOTER`.
    temp6-type = /z2ui5/cl_cci_pdf_designer=>cs_type-text.
    temp6-name = `Footer`.
    temp6-every_page = abap_true.
    temp6-x = 20.
    temp6-y = 280.
    temp6-w = 170.
    temp6-h = 5.
    temp6-text = `ACME Ltd. - every page carries this line, the canvas only shows it`.
    temp6-size = 8.
    temp6-color = `666666`.
    temp6-align = /z2ui5/cl_cci_pdf_designer=>cs_align-center.
    INSERT temp6 INTO TABLE temp5.
    t_element = temp5.

    CLEAR temp7.
    temp8-path = `VBELN`.
    temp8-value = `80004711`.
    INSERT temp8 INTO TABLE temp7.
    temp8-path = `NAME`.
    temp8-value = `Hardware Store Miller`.
    INSERT temp8 INTO TABLE temp7.
    t_value = temp7.

    t_before = t_element.
    info = `Move an element, drag a corner or draw a new one - ABAP says what it found.`.

  ENDMETHOD.

ENDCLASS.
