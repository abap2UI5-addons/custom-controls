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

    IF client->check_on_init( ).
      data_fill( ).
      info = `Click a marker or a country.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `MARKER`.
        DATA(lv_key) = client->get_event_arg( ).
        DATA(ls_marker) = VALUE #( t_marker[ key = lv_key ] OPTIONAL ).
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

    t_marker = VALUE #(
      ( key = `HAM` name = `Plant Hamburg` lat = '53.55' lon = '9.99' state = `Success` size = 8
        tooltip = `Plant Hamburg - running` )
      ( key = `MUC` name = `Plant Munich` lat = '48.14' lon = '11.58' state = `Success` size = 8
        tooltip = `Plant Munich - running` )
      ( key = `RTM` name = `DC Rotterdam` lat = '51.92' lon = '4.48'
        state = COND #( WHEN month MOD 2 = 0 THEN `Error` ELSE `Warning` )
        tooltip = |DC Rotterdam - backlog { 120 + month * 35 } pallets| )
      ( key = `WAW` name = `DC Warsaw` lat = '52.23' lon = '21.01' state = `Warning`
        tooltip = `DC Warsaw - one dock closed` )
      ( key = `MIL` name = `DC Milan` lat = '45.46' lon = '9.19' state = `Information`
        tooltip = `DC Milan` )
      ( key = `CHI` name = `DC Chicago` lat = '41.88' lon = '-87.63' state = `Success`
        tooltip = `DC Chicago` )
      ( key = `SHA` name = `Supplier Shanghai` lat = '31.23' lon = '121.47' color = `#945ecf`
        tooltip = `Supplier Shanghai` ) ).

    t_line = VALUE #(
      ( from = `HAM` to = `RTM` state = `Information` width = 2 )
      ( from = `HAM` to = `WAW` state = `Information` width = 2 )
      ( from = `MUC` to = `MIL` state = `Information` width = 2 )
      ( from = `HAM` to = `CHI` color = `#5b738b` width = 2 dash = `6 4` )
      ( from = `SHA` to = `HAM` color = `#945ecf` width = 3 animate = abap_true ) ).

    t_region = VALUE #(
      ( code = `DE` value = 1250 + month * 40 )
      ( code = `FR` value = 860 - month * 30 )
      ( code = `NL` value = 410 )
      ( code = `BE` value = 220 )
      ( code = `PL` value = 540 + month * 60 )
      ( code = `IT` value = 610 )
      ( code = `ES` value = 380 )
      ( code = `AT` value = 300 )
      ( code = `CH` value = 260 )
      ( code = `GB` value = 720 )
      ( code = `SE` value = 180 )
      ( code = `US` value = 1480 )
      ( code = `CA` value = 310 )
      ( code = `CN` value = 990 )
      ( code = `RU` state = `Error` tooltip = `Russia - no deliveries` ) ).

  ENDMETHOD.

  METHOD view_display.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory( ).

    DATA(root) = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc` ).

    /z2ui5/cl_cci=>xmlns( root ).

    DATA(page) = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - WorldMap` ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    DATA(bar) = box->ele( `HBox`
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
                                      t_arg = VALUE #( ( `${$parameters>/code}` )
                                                       ( `${$parameters>/name}` )
                                                       ( `${$parameters>/value}` ) ) ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
