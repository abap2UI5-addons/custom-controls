"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Hall3D demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_35</em>
"!
"! A warehouse hall in 3D: six double rows of racks with 25 bays each - 300
"! boxes - four doors at the front, three forklifts and the way one of them
"! takes from a door to its bin. How full a bay is shows as the coloured
"! part of its box: green while there is room, orange when it is nearly
"! full, red when it is full; a pale box is blocked.
"!
"! Turn the hall with the mouse, zoom with the wheel, pan with the right
"! button. Hover a bay for its stock; click it and its key arrives in ABAP.
"! <em>Next move</em> sends the forklifts on and fills the bay the first one
"! drove to. The stock is made up.
CLASS /z2ui5/cl_cci_sample_35 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_box    TYPE /z2ui5/cl_cci_hall_3d=>ty_t_box.
    DATA t_door   TYPE /z2ui5/cl_cci_hall_3d=>ty_t_door.
    DATA t_marker TYPE /z2ui5/cl_cci_hall_3d=>ty_t_marker.
    DATA t_route  TYPE /z2ui5/cl_cci_hall_3d=>ty_t_route.
    DATA selected TYPE string.
    DATA info     TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    " how many moves the forklifts made - not bound, so not PUBLIC
    DATA moves  TYPE i.

    METHODS view_display.
    METHODS on_event.
    "! the racks, the doors - built once
    METHODS hall_build.
    "! the forklifts and the route at the current move
    METHODS traffic_build.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_35 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      hall_build( ).
      traffic_build( ).
      info = |{ lines( t_box ) } bays. Hover one for its stock, click it to select it.|.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `BOX`.
        DATA(ls_box) = VALUE #( t_box[ key = client->get_event_arg( ) ] OPTIONAL ).
        info = |{ ls_box-title }: { ls_box-text }|.

      WHEN `MARKER`.
        DATA(ls_marker) = VALUE #( t_marker[ key = client->get_event_arg( ) ] OPTIONAL ).
        info = |Forklift { ls_marker-title } - { SWITCH string( ls_marker-state
                 WHEN /z2ui5/cl_cci_hall_3d=>cs_state-success THEN `on its way`
                 WHEN /z2ui5/cl_cci_hall_3d=>cs_state-error   THEN `waiting for repair`
                 ELSE `idle` ) }.|.

      WHEN `NEXT`.
        moves = ( moves + 1 ) MOD 4.
        traffic_build( ).
        IF moves = 0.
          " the first forklift has put its pallet away
          ASSIGN t_box[ key = `06-18` ] TO FIELD-SYMBOL(<ls_box>).
          IF <ls_box> IS ASSIGNED.
            <ls_box>-fill  = 1.
            <ls_box>-state = /z2ui5/cl_cci_hall_3d=>cs_state-error.
            <ls_box>-text  = `4 of 4 pallets - full`.
          ENDIF.
          info = `Pallet put away in bay 06-18.`.
        ELSE.
          info = |Move { moves } of 3.|.
        ENDIF.

    ENDCASE.

  ENDMETHOD.

  METHOD hall_build.

    " six double rows: two rows of racks back to back, an aisle behind them
    DO 12 TIMES.
      DATA(lv_row) = sy-index.
      DATA(lv_pair) = ( lv_row - 1 ) DIV 2.
      DATA(lv_y) = CONV /z2ui5/cl_cci_hall_3d=>ty_number( 4 + 6 * lv_pair + ( lv_row - 1 ) MOD 2 * '1.2' ).

      DO 25 TIMES.
        DATA(lv_bay) = sy-index.
        " a made-up stock: 0 to 4 pallets per bay, few of them full
        DATA(lv_hash) = ( lv_row * 31 + lv_bay * 17 + lv_row * lv_bay * 7 ) MOD 23.
        DATA(lv_pallets) = COND i( WHEN lv_hash < 4  THEN 0
                                   WHEN lv_hash < 10 THEN 1
                                   WHEN lv_hash < 15 THEN 2
                                   WHEN lv_hash < 20 THEN 3
                                   ELSE 4 ).
        DATA(lv_blocked) = xsdbool( ( lv_row = 5 AND lv_bay BETWEEN 9 AND 10 ) OR ( lv_row = 10 AND lv_bay = 21 ) ).
        DATA(lv_key) = |{ lv_row WIDTH = 2 ALIGN = RIGHT PAD = `0` }-{ lv_bay WIDTH = 2 ALIGN = RIGHT PAD = `0` }|.

        INSERT VALUE #( key      = lv_key
                        x        = 4 + ( lv_bay - 1 ) * '2.2'
                        y        = lv_y
                        width    = '2.1'
                        depth    = '1.2'
                        height   = 6
                        fill     = lv_pallets / 4
                        state    = COND #( WHEN lv_blocked = abap_true THEN /z2ui5/cl_cci_hall_3d=>cs_state-none
                                           WHEN lv_pallets = 4 THEN /z2ui5/cl_cci_hall_3d=>cs_state-error
                                           WHEN lv_pallets = 3 THEN /z2ui5/cl_cci_hall_3d=>cs_state-warning
                                           ELSE /z2ui5/cl_cci_hall_3d=>cs_state-success )
                        title    = |Bay { lv_key }|
                        text     = COND #( WHEN lv_blocked = abap_true THEN `blocked - rack inspection`
                                           ELSE |{ lv_pallets } of 4 pallets| )
                        disabled = lv_blocked ) INTO TABLE t_box.
      ENDDO.
    ENDDO.

    " door 2 is busy, door 4 is closed for repair
    t_door = VALUE #( y      = '43.4'
                      width  = 4
                      depth  = '0.6'
                      height = '4.5'
                      ( key = `D1` x = 6  title = `Door 1` state = /z2ui5/cl_cci_hall_3d=>cs_state-information )
                      ( key = `D2` x = 18 title = `Door 2` state = /z2ui5/cl_cci_hall_3d=>cs_state-warning )
                      ( key = `D3` x = 30 title = `Door 3` state = /z2ui5/cl_cci_hall_3d=>cs_state-information )
                      ( key = `D4` x = 42 title = `Door 4` state = /z2ui5/cl_cci_hall_3d=>cs_state-error ) ).

  ENDMETHOD.

  METHOD traffic_build.

    " the way of forklift F1 from door 2 into the aisle behind rows 5 and 6,
    " to bay 06-18 - and how far along it the forklift is at each move
    DATA(lt_way) = VALUE /z2ui5/cl_cci_hall_3d=>ty_t_point( ( x = 20 y = 42 )
                                                          ( x = 20 y = 40 )
                                                          ( x = 61 y = 40 )
                                                          ( x = 61 y = '20.2' )
                                                          ( x = '42.5' y = '20.2' ) ).
    DATA(ls_at) = lt_way[ moves + 2 ].

    t_marker = VALUE #( ( key   = `F1`
                          x     = ls_at-x
                          y     = ls_at-y
                          state = /z2ui5/cl_cci_hall_3d=>cs_state-success
                          title = `F1` )
                        ( key   = `F2`
                          x     = 2
                          y     = 14 + moves * 4
                          state = /z2ui5/cl_cci_hall_3d=>cs_state-warning
                          title = `F2` )
                        ( key   = `F3`
                          x     = 50
                          y     = '32.2'
                          state = /z2ui5/cl_cci_hall_3d=>cs_state-error
                          title = `F3` ) ).

    t_route = VALUE #( ( key    = `F1`
                         points = lt_way
                         state  = /z2ui5/cl_cci_hall_3d=>cs_state-information ) ).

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
                  v = `abap2UI5 - Hall3D` ).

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
              v = `Next move`
        )->a( n = `icon`
              v = `sap-icon://shipping-status`
        )->a( n = `type`
              v = `Emphasized`
        )->a( n = `press`
              v = client->_event( `NEXT` ) ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    /z2ui5/cl_cci_hall_3d=>render(
        view        = box
        boxes       = client->_bind( t_box )
        doors       = client->_bind( t_door )
        markers     = client->_bind( t_marker )
        routes      = client->_bind( t_route )
        floorwidth  = `64`
        floordepth  = `44`
        selectedkey = client->_bind( selected )
        height      = `560px`
        boxpress    = client->_event( val = `BOX`
                                      arg = `${$parameters>/key}` )
        markerpress = client->_event( val = `MARKER`
                                      arg = `${$parameters>/key}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
