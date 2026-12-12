"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - FloorPlan routes</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_23</em>
"!
"! Lines and markers on a FloorPlan, and z2ui5_cl_cci_floor_route to work a
"! way out: a hall with two blocks of lanes, a wall with a door, and three
"! forklifts as markers.
"!
"! Click a lane: ABAP measures the way of every forklift to it around the
"! lanes and the wall, draws the shortest one as a line with an arrow and
"! names the forklift that is nearest - which is not always the one that is
"! closest as the crow flies. Click a forklift to send only that one.
"! <em>Move forklifts</em> puts them somewhere else; only the markers are
"! drawn again, the plan stays as it is.
"!
"! The hall and the forklifts are made up.
CLASS /z2ui5/cl_cci_sample_23 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_item   TYPE /z2ui5/cl_cci_floor_plan=>ty_t_item.
    DATA t_area   TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.
    DATA t_line   TYPE /z2ui5/cl_cci_floor_plan=>ty_t_line.
    DATA t_marker TYPE /z2ui5/cl_cci_floor_plan=>ty_t_marker.
    DATA selected TYPE string.
    DATA info     TYPE string.

  PROTECTED SECTION.
    DATA client   TYPE REF TO /z2ui5/if_client.
    " not bound, so not PUBLIC - they survive the roundtrip here as well
    DATA round    TYPE i.
    DATA forklift TYPE string.

    METHODS view_display.
    METHODS on_event.
    METHODS model_init.
    METHODS forklifts_place.
    "! the way of one forklift, or of the nearest one, to the selected lane
    METHODS route_show.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_23 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      model_init( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `LANE`.
        " any forklift may go
        CLEAR forklift.
        route_show( ).

      WHEN `FORKLIFT`.
        forklift = client->get_event_arg( ).
        route_show( ).

      WHEN `MOVE`.
        round = round + 1.
        forklifts_place( ).
        route_show( ).

    ENDCASE.

  ENDMETHOD.

  METHOD route_show.

    DATA ls_best TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    DATA lv_best TYPE string.

    CLEAR t_line.
    IF selected IS INITIAL.
      info = `Click a lane.`.
      RETURN.
    ENDIF.

    LOOP AT t_marker INTO DATA(ls_marker).
      IF forklift IS NOT INITIAL AND ls_marker-key <> forklift.
        CONTINUE.
      ENDIF.
      " cell = 1: a forklift needs about a metre, and the 0.3 m between two
      " lanes is no way
      DATA(ls_route) = /z2ui5/cl_cci_floor_route=>shortest(
          items      = t_item
          areas      = t_area
          from_point = VALUE #( x = ls_marker-x
                                y = ls_marker-y )
          to         = selected
          cell       = 1 ).
      IF ls_route-found = abap_false.
        CONTINUE.
      ENDIF.
      IF lv_best IS INITIAL OR ls_route-distance < ls_best-distance.
        ls_best = ls_route.
        lv_best = ls_marker-key.
      ENDIF.
    ENDLOOP.

    IF lv_best IS INITIAL.
      info = |No way to lane { selected }.|.
      RETURN.
    ENDIF.

    INSERT VALUE #( key    = `ROUTE`
                    points = ls_best-points
                    state  = /z2ui5/cl_cci_floor_plan=>cs_state-information
                    arrow  = abap_true
                    title  = |{ ls_best-distance DECIMALS = 0 } m| ) INTO TABLE t_line.

    info = COND #( WHEN forklift IS INITIAL
                   THEN |Forklift { lv_best } is nearest to lane { selected }: { ls_best-distance DECIMALS = 0 } m.|
                   ELSE |Forklift { lv_best } to lane { selected }: { ls_best-distance DECIMALS = 0 } m.| ).

  ENDMETHOD.

  METHOD model_init.

    " plan units are metres. One hall, a wall across it with a door at the
    " lower end, a block of lanes on either side
    t_area = VALUE #( ( key = `HALL` x = 0 y = 0 width = 80 height = 40 title = `Hall` ) ).

    CLEAR t_item.
    DO 2 TIMES.
      DATA(lv_block) = sy-index.
      DATA(lv_left)  = COND i( WHEN lv_block = 1 THEN 3 ELSE 46 ).
      DO 10 TIMES.
        DATA(lv_number) = lv_block * 100 + sy-index.
        INSERT VALUE #( key    = |{ lv_number }|
                        title  = |{ lv_number }|
                        x      = lv_left + ( sy-index - 1 ) * 3
                        y      = 0
                        width  = '2.7'
                        height = 14
                        fill   = ( ( lv_number * 37 ) MOD 90 ) / 100
                        dir    = /z2ui5/cl_cci_floor_plan=>cs_dir-down
                        state  = /z2ui5/cl_cci_floor_plan=>cs_state-success )
               INTO TABLE t_item.
      ENDDO.
    ENDDO.

    " the wall takes no click and is drawn hatched; the door is the 8 m it
    " leaves open at the bottom
    INSERT VALUE #( key      = `WALL`
                    x        = 38
                    y        = 0
                    width    = 2
                    height   = 32
                    blocked  = abap_true
                    disabled = abap_true ) INTO TABLE t_item.

    forklifts_place( ).
    info = `Click a lane: the nearest forklift is sent.`.

  ENDMETHOD.

  METHOD forklifts_place.

    " no random numbers: the same picture on every system
    DATA(lv_shift) = round * 7.

    t_marker = VALUE #(
        ( key   = `1`
          text  = `1`
          title = `Forklift 1`
          x     = 10 + ( lv_shift MOD 20 )
          y     = 30
          state = /z2ui5/cl_cci_floor_plan=>cs_state-information )
        ( key   = `2`
          text  = `2`
          title = `Forklift 2`
          x     = 34
          y     = 18 + ( lv_shift MOD 12 )
          state = /z2ui5/cl_cci_floor_plan=>cs_state-information )
        ( key   = `3`
          text  = `3`
          title = `Forklift 3`
          x     = 70 - ( lv_shift MOD 25 )
          y     = 26
          state = /z2ui5/cl_cci_floor_plan=>cs_state-information ) ).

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
                  v = `abap2UI5 - FloorPlan routes` ).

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
              v = `Move forklifts`
        )->a( n = `press`
              v = client->_event( `MOVE` ) ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    /z2ui5/cl_cci_floor_plan=>render(
        view          = box
        items         = client->_bind( t_item )
        areas         = client->_bind( t_area )
        lines         = client->_bind( t_line )
        markers       = client->_bind( t_marker )
        selectedkeys  = client->_bind( selected )
        selectionmode = /z2ui5/cl_cci_floor_plan=>cs_selection_mode-single
        height        = `70vh`
        itempress     = client->_event( `LANE` )
        markerpress   = client->_event( val = `FORKLIFT`
                                        arg = `${$parameters>/key}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
