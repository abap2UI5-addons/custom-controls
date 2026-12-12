"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - WorldMap demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_28</em>
"!
"! The plants and distribution centres of a company on a map of the world,
"! the routes between them (the one with goods on their way moves), and the
"! countries coloured by their sales with a legend. A marker shows its
"! state - a centre with a backlog is red. A click on a marker or a country
"! arrives in ABAP. <em>Europe</em> zooms onto Europe, <em>World</em> back
"! out, <em>Next month</em> sends other numbers - the map keeps the zoom.
"!
"! Offline: jsvectormap and its map ship with the addon. The numbers are
"! made up.
CLASS /z2ui5/cl_cci_sample_28 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_marker TYPE /z2ui5/cl_cci_world_map=>ty_t_marker.
    DATA t_line   TYPE /z2ui5/cl_cci_world_map=>ty_t_line.
    DATA t_region TYPE /z2ui5/cl_cci_world_map=>ty_t_region.
    DATA info     TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA month  TYPE i.
    DATA focus  TYPE string.

    METHODS view_display.
    METHODS on_event.
    METHODS data_fill.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_28 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      data_fill( ).
      info = `Click a marker or a country.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA lv_key TYPE string.
        DATA temp1 TYPE /z2ui5/cl_cci_world_map=>ty_s_marker.
        DATA temp2 TYPE /z2ui5/cl_cci_world_map=>ty_s_marker.
        DATA ls_marker LIKE temp1.

    CASE client->get( )-event.

      WHEN `MARKER`.
        lv_key = client->get_event_arg( ).
        CLEAR temp1.
        READ TABLE t_marker INTO temp2 WITH KEY key = lv_key.
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_marker = temp1.
        info = |Marker { lv_key }: { ls_marker-tooltip }|.

      WHEN `REGION`.
        info = |Country { client->get_event_arg( ) } ({ client->get_event_arg( 2 ) }), sales { client->get_event_arg( 3 ) }|.

      WHEN `EUROPE`.
        focus = /z2ui5/cl_cci_world_map=>cs_focus-europe.
        view_display( ).

      WHEN `WORLD`.
        CLEAR focus.
        view_display( ).

      WHEN `MONTH`.
        month = month + 1.
        data_fill( ).
        info = |Month { month + 1 }.|.

    ENDCASE.

  ENDMETHOD.

  METHOD data_fill.

    DATA temp3 TYPE /z2ui5/cl_cci_world_map=>ty_t_marker.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp1 TYPE /z2ui5/cl_cci_world_map=>ty_s_marker-state.
    DATA temp5 TYPE /z2ui5/cl_cci_world_map=>ty_t_line.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE /z2ui5/cl_cci_world_map=>ty_t_region.
    DATA temp8 LIKE LINE OF temp7.
    CLEAR temp3.
    CLEAR temp4.
    temp4-key = `HAM`.
    temp4-name = `Plant Hamburg`.
    temp4-lat = '53.55'.
    temp4-lon = '9.99'.
    temp4-state = `Success`.
    temp4-size = 8.
    temp4-tooltip = `Plant Hamburg - running`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-key = `MUC`.
    temp4-name = `Plant Munich`.
    temp4-lat = '48.14'.
    temp4-lon = '11.58'.
    temp4-state = `Success`.
    temp4-size = 8.
    temp4-tooltip = `Plant Munich - running`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-key = `RTM`.
    temp4-name = `DC Rotterdam`.
    temp4-lat = '51.92'.
    temp4-lon = '4.48'.
    IF month MOD 2 = 0.
      temp1 = `Error`.
    ELSE.
      temp1 = `Warning`.
    ENDIF.
    temp4-state = temp1.
    temp4-tooltip = |DC Rotterdam - backlog { 120 + month * 35 } pallets|.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-key = `WAW`.
    temp4-name = `DC Warsaw`.
    temp4-lat = '52.23'.
    temp4-lon = '21.01'.
    temp4-state = `Warning`.
    temp4-tooltip = `DC Warsaw - one dock closed`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-key = `MIL`.
    temp4-name = `DC Milan`.
    temp4-lat = '45.46'.
    temp4-lon = '9.19'.
    temp4-state = `Information`.
    temp4-tooltip = `DC Milan`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-key = `CHI`.
    temp4-name = `DC Chicago`.
    temp4-lat = '41.88'.
    temp4-lon = '-87.63'.
    temp4-state = `Success`.
    temp4-tooltip = `DC Chicago`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-key = `SHA`.
    temp4-name = `Supplier Shanghai`.
    temp4-lat = '31.23'.
    temp4-lon = '121.47'.
    temp4-color = `#945ecf`.
    temp4-tooltip = `Supplier Shanghai`.
    INSERT temp4 INTO TABLE temp3.
    t_marker = temp3.

    CLEAR temp5.
    CLEAR temp6.
    temp6-from = `HAM`.
    temp6-to = `RTM`.
    temp6-state = `Information`.
    temp6-width = 2.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-from = `HAM`.
    temp6-to = `WAW`.
    temp6-state = `Information`.
    temp6-width = 2.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-from = `MUC`.
    temp6-to = `MIL`.
    temp6-state = `Information`.
    temp6-width = 2.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-from = `HAM`.
    temp6-to = `CHI`.
    temp6-color = `#5b738b`.
    temp6-width = 2.
    temp6-dash = `6 4`.
    INSERT temp6 INTO TABLE temp5.
    CLEAR temp6.
    temp6-from = `SHA`.
    temp6-to = `HAM`.
    temp6-color = `#945ecf`.
    temp6-width = 3.
    temp6-animate = abap_true.
    INSERT temp6 INTO TABLE temp5.
    t_line = temp5.

    CLEAR temp7.
    CLEAR temp8.
    temp8-code = `DE`.
    temp8-value = 1250 + month * 40.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `FR`.
    temp8-value = 860 - month * 30.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `NL`.
    temp8-value = 410.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `BE`.
    temp8-value = 220.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `PL`.
    temp8-value = 540 + month * 60.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `IT`.
    temp8-value = 610.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `ES`.
    temp8-value = 380.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `AT`.
    temp8-value = 300.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `CH`.
    temp8-value = 260.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `GB`.
    temp8-value = 720.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `SE`.
    temp8-value = 180.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `US`.
    temp8-value = 1480.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `CA`.
    temp8-value = 310.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `CN`.
    temp8-value = 990.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-code = `RU`.
    temp8-state = `Error`.
    temp8-tooltip = `Russia - no deliveries`.
    INSERT temp8 INTO TABLE temp7.
    t_region = temp7.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp9 TYPE string_table.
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
                  v = `abap2UI5 - WorldMap` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->tag( `Button`
        )->a( n = `text`
              v = `Europe`
        )->a( n = `press`
              v = client->_event( `EUROPE` ) ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `World`
        )->a( n = `press`
              v = client->_event( `WORLD` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Next month`
        )->a( n = `press`
              v = client->_event( `MONTH` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    CLEAR temp9.
    INSERT `${$parameters>/code}` INTO TABLE temp9.
    INSERT `${$parameters>/name}` INTO TABLE temp9.
    INSERT `${$parameters>/value}` INTO TABLE temp9.
    /z2ui5/cl_cci_world_map=>render(
        view        = box
        markers     = client->_bind( t_marker )
        lines       = client->_bind( t_line )
        regions     = client->_bind( t_region )
        map         = /z2ui5/cl_cci_world_map=>cs_map-world
        legendtitle = `Sales (kEUR)`
        focus       = focus
        height      = `520px`
        markerpress = client->_event( val = `MARKER`
                                      arg = `${$parameters>/key}` )
        regionpress = client->_event( val   = `REGION`
                                      t_arg = temp9 ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
