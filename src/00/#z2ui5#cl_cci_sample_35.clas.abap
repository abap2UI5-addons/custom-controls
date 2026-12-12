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

    IF client->check_on_init( ) IS NOT INITIAL.
      hall_build( ).
      traffic_build( ).
      info = |{ lines( t_box ) } bays. Hover one for its stock, click it to select it.|.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE /z2ui5/cl_cci_hall_3d=>ty_s_box.
        DATA temp2 TYPE /z2ui5/cl_cci_hall_3d=>ty_s_box.
        DATA ls_box LIKE temp1.
        DATA temp3 TYPE /z2ui5/cl_cci_hall_3d=>ty_s_marker.
        DATA temp4 TYPE /z2ui5/cl_cci_hall_3d=>ty_s_marker.
        DATA ls_marker LIKE temp3.
        DATA temp5 TYPE string.
          FIELD-SYMBOLS <ls_box> TYPE /z2ui5/cl_cci_hall_3d=>ty_s_box.

    CASE client->get( )-event.

      WHEN `BOX`.
        CLEAR temp1.
        READ TABLE t_box INTO temp2 WITH KEY key = client->get_event_arg( ).
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_box = temp1.
        info = |{ ls_box-title }: { ls_box-text }|.

      WHEN `MARKER`.
        CLEAR temp3.
        READ TABLE t_marker INTO temp4 WITH KEY key = client->get_event_arg( ).
        IF sy-subrc = 0.
          temp3 = temp4.
        ENDIF.
        ls_marker = temp3.
        CASE ls_marker-state.
          WHEN /z2ui5/cl_cci_hall_3d=>cs_state-success.
            temp5 = `on its way`.
          WHEN /z2ui5/cl_cci_hall_3d=>cs_state-error.
            temp5 = `waiting for repair`.
          WHEN OTHERS.
            temp5 = `idle`.
        ENDCASE.
        info = |Forklift { ls_marker-title } - { temp5 }.|.

      WHEN `NEXT`.
        moves = ( moves + 1 ) MOD 4.
        traffic_build( ).
        IF moves = 0.
          " the first forklift has put its pallet away
          READ TABLE t_box WITH KEY key = `06-18` ASSIGNING <ls_box>.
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
      DATA lv_row LIKE sy-index.
      DATA lv_pair TYPE i.
      DATA temp6 TYPE /z2ui5/cl_cci_hall_3d=>ty_number.
      DATA lv_y LIKE temp6.
        DATA lv_bay LIKE sy-index.
        DATA lv_hash TYPE i.
        DATA temp7 TYPE i.
        DATA lv_pallets LIKE temp7.
        DATA lv_blocked TYPE abap_bool.
        DATA temp3 TYPE xsdboolean.
        DATA lv_key TYPE string.
        DATA temp8 TYPE /z2ui5/cl_cci_hall_3d=>ty_s_box.
        DATA temp1 TYPE /z2ui5/cl_cci_hall_3d=>ty_s_box-state.
        DATA temp2 TYPE /z2ui5/cl_cci_hall_3d=>ty_s_box-text.
    DATA temp9 TYPE /z2ui5/cl_cci_hall_3d=>ty_t_door.
    DATA temp10 LIKE LINE OF temp9.

    " six double rows: two rows of racks back to back, an aisle behind them
    DO 12 TIMES.
      lv_row = sy-index.
      lv_pair = ( lv_row - 1 ) DIV 2.
      temp6 = 4 + 6 * lv_pair + ( lv_row - 1 ) MOD 2 * '1.2'.
      lv_y = temp6.

      DO 25 TIMES.
        lv_bay = sy-index.
        " a made-up stock: 0 to 4 pallets per bay, few of them full
        lv_hash = ( lv_row * 31 + lv_bay * 17 + lv_row * lv_bay * 7 ) MOD 23.
        IF lv_hash < 4.
          temp7 = 0.
        ELSEIF lv_hash < 10.
          temp7 = 1.
        ELSEIF lv_hash < 15.
          temp7 = 2.
        ELSEIF lv_hash < 20.
          temp7 = 3.
        ELSE.
          temp7 = 4.
        ENDIF.
        lv_pallets = temp7.
        temp3 = boolc( ( lv_row = 5 AND lv_bay BETWEEN 9 AND 10 ) OR ( lv_row = 10 AND lv_bay = 21 ) ).
        lv_blocked = temp3.
        lv_key = |{ lv_row WIDTH = 2 ALIGN = RIGHT PAD = `0` }-{ lv_bay WIDTH = 2 ALIGN = RIGHT PAD = `0` }|.

        CLEAR temp8.
        temp8-key = lv_key.
        temp8-x = 4 + ( lv_bay - 1 ) * '2.2'.
        temp8-y = lv_y.
        temp8-width = '2.1'.
        temp8-depth = '1.2'.
        temp8-height = 6.
        temp8-fill = lv_pallets / 4.
        IF lv_blocked = abap_true.
          temp1 = /z2ui5/cl_cci_hall_3d=>cs_state-none.
        ELSEIF lv_pallets = 4.
          temp1 = /z2ui5/cl_cci_hall_3d=>cs_state-error.
        ELSEIF lv_pallets = 3.
          temp1 = /z2ui5/cl_cci_hall_3d=>cs_state-warning.
        ELSE.
          temp1 = /z2ui5/cl_cci_hall_3d=>cs_state-success.
        ENDIF.
        temp8-state = temp1.
        temp8-title = |Bay { lv_key }|.
        IF lv_blocked = abap_true.
          temp2 = `blocked - rack inspection`.
        ELSE.
          temp2 = |{ lv_pallets } of 4 pallets|.
        ENDIF.
        temp8-text = temp2.
        temp8-disabled = lv_blocked.
        INSERT temp8 INTO TABLE t_box.
      ENDDO.
    ENDDO.

    " door 2 is busy, door 4 is closed for repair
    CLEAR temp9.
    temp10-y = '43.4'.
    temp10-width = 4.
    temp10-depth = '0.6'.
    temp10-height = '4.5'.
    temp10-key = `D1`.
    temp10-x = 6.
    temp10-title = `Door 1`.
    temp10-state = /z2ui5/cl_cci_hall_3d=>cs_state-information.
    INSERT temp10 INTO TABLE temp9.
    temp10-key = `D2`.
    temp10-x = 18.
    temp10-title = `Door 2`.
    temp10-state = /z2ui5/cl_cci_hall_3d=>cs_state-warning.
    INSERT temp10 INTO TABLE temp9.
    temp10-key = `D3`.
    temp10-x = 30.
    temp10-title = `Door 3`.
    temp10-state = /z2ui5/cl_cci_hall_3d=>cs_state-information.
    INSERT temp10 INTO TABLE temp9.
    temp10-key = `D4`.
    temp10-x = 42.
    temp10-title = `Door 4`.
    temp10-state = /z2ui5/cl_cci_hall_3d=>cs_state-error.
    INSERT temp10 INTO TABLE temp9.
    t_door = temp9.

  ENDMETHOD.

  METHOD traffic_build.

    " the way of forklift F1 from door 2 into the aisle behind rows 5 and 6,
    " to bay 06-18 - and how far along it the forklift is at each move
    DATA temp11 TYPE /z2ui5/cl_cci_hall_3d=>ty_t_point.
    DATA temp12 LIKE LINE OF temp11.
    DATA lt_way LIKE temp11.
    DATA ls_at LIKE LINE OF lt_way.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_way.
    DATA temp4 LIKE sy-tabix.
    DATA temp13 TYPE /z2ui5/cl_cci_hall_3d=>ty_t_marker.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp15 TYPE /z2ui5/cl_cci_hall_3d=>ty_t_route.
    DATA temp16 LIKE LINE OF temp15.
    CLEAR temp11.
    temp12-x = 20.
    temp12-y = 42.
    INSERT temp12 INTO TABLE temp11.
    temp12-x = 20.
    temp12-y = 40.
    INSERT temp12 INTO TABLE temp11.
    temp12-x = 61.
    temp12-y = 40.
    INSERT temp12 INTO TABLE temp11.
    temp12-x = 61.
    temp12-y = '20.2'.
    INSERT temp12 INTO TABLE temp11.
    temp12-x = '42.5'.
    temp12-y = '20.2'.
    INSERT temp12 INTO TABLE temp11.
    lt_way = temp11.
    temp4 = sy-tabix.
    READ TABLE lt_way INDEX moves + 2 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_at = <temp3>.

    CLEAR temp13.
    temp14-key = `F1`.
    temp14-x = ls_at-x.
    temp14-y = ls_at-y.
    temp14-state = /z2ui5/cl_cci_hall_3d=>cs_state-success.
    temp14-title = `F1`.
    INSERT temp14 INTO TABLE temp13.
    temp14-key = `F2`.
    temp14-x = 2.
    temp14-y = 14 + moves * 4.
    temp14-state = /z2ui5/cl_cci_hall_3d=>cs_state-warning.
    temp14-title = `F2`.
    INSERT temp14 INTO TABLE temp13.
    temp14-key = `F3`.
    temp14-x = 50.
    temp14-y = '32.2'.
    temp14-state = /z2ui5/cl_cci_hall_3d=>cs_state-error.
    temp14-title = `F3`.
    INSERT temp14 INTO TABLE temp13.
    t_marker = temp13.

    CLEAR temp15.
    temp16-key = `F1`.
    temp16-points = lt_way.
    temp16-state = /z2ui5/cl_cci_hall_3d=>cs_state-information.
    INSERT temp16 INTO TABLE temp15.
    t_route = temp15.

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
                  v = `abap2UI5 - Hall3D` ).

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
