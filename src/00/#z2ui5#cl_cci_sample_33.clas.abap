"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Gantt demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_33</em>
"!
"! Two plans on one Gantt chart, picked above it:
"!
"! <ul><li><em>Production</em> - the operations of five production orders on
"! the work centres that make them, by day. An order goes from milling to
"! assembly to painting to packing; the arrows say which operation waits
"! for which. Drag the progress handle of a bar to report progress.</li>
"! <li><em>Dock doors</em> - the trucks of today at six doors of a dock, in
"! slots by the hour. Drag a slot to another time or stretch it; ABAP reads
"! the new start and end back and says whether it now overlaps another slot
"! at the same door.</li></ul>
"!
"! A click on a bar names it. The view mode - hours, quarter days, days,
"! weeks - is switched in the browser, without a roundtrip: the buttons and
"! the chart are bound to the same field.
"!
"! The orders and the trucks are made up; the dates are around today.
CLASS /z2ui5/cl_cci_sample_33 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_task    TYPE /z2ui5/cl_cci_gantt=>ty_t_task.
    DATA t_row     TYPE /z2ui5/cl_cci_gantt=>ty_t_row.
    DATA view_mode TYPE string.
    DATA scenario  TYPE string.
    DATA info      TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS production_plan.
    METHODS dock_plan.
    "! the key of another task at the same row whose time overlaps the task
    "! key, initial for none
    METHODS overlap
      IMPORTING
        key           TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_33 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      dock_plan( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get_event( ).

      WHEN `SCENARIO`.
        IF scenario = `PRODUCTION`.
          production_plan( ).
        ELSE.
          dock_plan( ).
        ENDIF.

      WHEN `TASK`.
        DATA(ls_task) = VALUE #( t_task[ key = client->get_event_arg( ) ] OPTIONAL ).
        DATA(ls_row) = VALUE #( t_row[ key = ls_task-row ] OPTIONAL ).
        info = |{ ls_task-name } on { ls_row-text }: { ls_task-start } to { ls_task-end }, { ls_task-progress } % done.|.

      WHEN `MOVED`.
        " the table holds the new start and end already - the event says
        " which row moved
        DATA(lv_key) = client->get_event_arg( ).
        ls_task = VALUE #( t_task[ key = lv_key ] OPTIONAL ).
        DATA(lv_start_date) = /z2ui5/cl_cci_gantt=>to_date( ls_task-start ).
        DATA(lv_start_time) = /z2ui5/cl_cci_gantt=>to_time( ls_task-start ).
        info = |{ ls_task-name } moved: starts { lv_start_date DATE = ISO }|.
        IF strlen( ls_task-start ) > 10.
          info = |{ info } { lv_start_time TIME = ISO }|.
        ENDIF.
        info = |{ info }, ends { ls_task-end }.|.
        DATA(lv_other) = overlap( lv_key ).
        IF lv_other IS NOT INITIAL.
          DATA(lv_line) = COND string( WHEN scenario = `DOCK` THEN `door` ELSE `work centre` ).
          info = |{ info } It overlaps { VALUE string( t_task[ key = lv_other ]-name OPTIONAL ) } at the same { lv_line }.|.
        ENDIF.

      WHEN `PROGRESS`.
        info = |Progress of { client->get_event_arg( ) } reported: { client->get_event_arg( 2 ) } %.|.

    ENDCASE.

  ENDMETHOD.

  METHOD overlap.

    DATA(ls_task) = VALUE #( t_task[ key = key ] OPTIONAL ).
    " both shapes of the text sort like the time they stand for; an end
    " without a time is the whole of that day, one with a time a moment
    DATA(lv_whole_day) = xsdbool( strlen( ls_task-end ) <= 10 ).
    LOOP AT t_task INTO DATA(ls_other) WHERE row = ls_task-row AND key <> key.
      IF ( lv_whole_day = abap_true AND ls_other-start <= ls_task-end AND ls_task-start <= ls_other-end )
          OR ( lv_whole_day = abap_false AND ls_other-start < ls_task-end AND ls_task-start < ls_other-end ).
        result = ls_other-key.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD production_plan.

    " the first free day of each work centre
    DATA lt_free TYPE STANDARD TABLE OF d WITH EMPTY KEY.

    scenario = `PRODUCTION`.
    view_mode = /z2ui5/cl_cci_gantt=>cs_view_mode-day.
    info = `Five production orders on four work centres. Drag the progress handle of a bar.`.

    t_row = VALUE #( ( key = `CNC`   text = `CNC milling`     info = `WC 1100 - 2 shifts` )
                     ( key = `ASSY`  text = `Assembly line 1` info = `WC 1200` )
                     ( key = `PAINT` text = `Paint shop`      info = `WC 1300 - drying 1 day` )
                     ( key = `PACK`  text = `Packing`         info = `WC 1400` ) ).

    " a plan as a scheduler leaves it: an order goes through the four work
    " centres in turn, and a work centre takes one order after the other
    DATA(lv_first) = CONV d( sy-datum - 4 ).
    lt_free = VALUE #( ( lv_first ) ( lv_first ) ( lv_first ) ( lv_first ) ).

    CLEAR t_task.
    DO 5 TIMES.
      DATA(lv_order) = sy-index.
      DATA(lv_number) = |{ 4710 + lv_order }|.
      " one colour per order, from the chart palette of the theme
      DATA(lv_color) = |var(--sapChart_OrderedColor_{ lv_order },{ SWITCH string( lv_order
                         WHEN 1 THEN `#5899da` WHEN 2 THEN `#e8743b` WHEN 3 THEN `#19a979`
                         WHEN 4 THEN `#ed4a7b` ELSE `#945ecf` ) })|.
      DATA(lv_ready) = lv_first.

      LOOP AT t_row INTO DATA(ls_row).
        DATA(lv_step) = sy-tabix.
        DATA(lv_days) = SWITCH i( lv_step WHEN 1 THEN 1 + lv_order MOD 2
                                          WHEN 2 THEN 2 - lv_order MOD 2
                                          WHEN 3 THEN 2
                                          ELSE 1 ).
        DATA(lv_from) = lv_ready.
        IF lt_free[ lv_step ] > lv_from.
          lv_from = lt_free[ lv_step ].
        ENDIF.
        DATA(lv_to) = CONV d( lv_from + lv_days - 1 ).
        lt_free[ lv_step ] = lv_to + 1.
        lv_ready = lv_to + 1.

        INSERT VALUE #( key      = |1000{ lv_number }-{ lv_step * 10 }|
                        row      = ls_row-key
                        name     = lv_number
                        start    = /z2ui5/cl_cci_gantt=>date( lv_from )
                        end      = /z2ui5/cl_cci_gantt=>date( lv_to )
                        progress = COND #( WHEN lv_to < sy-datum THEN 100
                                           WHEN lv_from > sy-datum THEN 0
                                           ELSE 50 )
                        " order 4714 waits for the paint shop - drawn in the colour of an error
                        state    = COND #( WHEN lv_order = 4 AND lv_step = 3 THEN /z2ui5/cl_cci_gantt=>cs_state-error )
                        color    = COND #( WHEN NOT ( lv_order = 4 AND lv_step = 3 ) THEN lv_color )
                        depends  = COND #( WHEN lv_step > 1 THEN |1000{ lv_number }-{ lv_step * 10 - 10 }| )
                      ) INTO TABLE t_task.
      ENDLOOP.
    ENDDO.

  ENDMETHOD.

  METHOD dock_plan.

    TYPES:
      BEGIN OF ty_s_slot,
        door    TYPE string,
        carrier TYPE string,
        from    TYPE t,
        to      TYPE t,
        state   TYPE string,
      END OF ty_s_slot.
    DATA lt_slot TYPE STANDARD TABLE OF ty_s_slot WITH EMPTY KEY.

    scenario = `DOCK`.
    view_mode = /z2ui5/cl_cci_gantt=>cs_view_mode-hour.
    info = `The trucks of today at six doors. Drag a slot to another time.`.

    t_row = VALUE #( ( key = `D1` text = `Door 1` info = `Inbound` )
                     ( key = `D2` text = `Door 2` info = `Inbound` )
                     ( key = `D3` text = `Door 3` info = `Inbound - reefer` )
                     ( key = `D4` text = `Door 4` info = `Outbound` )
                     ( key = `D5` text = `Door 5` info = `Outbound` )
                     ( key = `D6` text = `Door 6` info = `Outbound - parcel` ) ).

    lt_slot = VALUE #( ( door = `D1` carrier = `Nordfracht`   from = '060000' to = '073000' state = `Success` )
                       ( door = `D1` carrier = `Alpentrans`   from = '080000' to = '090000' state = `Success` )
                       ( door = `D1` carrier = `Rheinlog`     from = '103000' to = '120000' state = `Warning` )
                       ( door = `D2` carrier = `Elbe Cargo`   from = '063000' to = '080000' state = `Success` )
                       ( door = `D2` carrier = `Hafenexpress` from = '090000' to = '100000' state = `Information` )
                       ( door = `D2` carrier = `Ostwind`      from = '130000' to = '143000' state = `Information` )
                       ( door = `D3` carrier = `Frostline`    from = '070000' to = '090000' state = `Error` )
                       ( door = `D3` carrier = `Kuehlkette`   from = '110000' to = '120000' state = `Information` )
                       ( door = `D4` carrier = `Transeuropa`  from = '060000' to = '070000' state = `Success` )
                       ( door = `D4` carrier = `Westbahn`     from = '090000' to = '103000' state = `Information` )
                       ( door = `D4` carrier = `Nordsped`     from = '140000' to = '160000' state = `Information` )
                       ( door = `D5` carrier = `Mainland`     from = '073000' to = '090000' state = `Warning` )
                       ( door = `D5` carrier = `Nordfracht`   from = '120000' to = '133000' state = `Information` )
                       ( door = `D6` carrier = `Paketblitz`   from = '080000' to = '083000' state = `Success` )
                       ( door = `D6` carrier = `Citykurier`   from = '110000' to = '113000' state = `Information` )
                       ( door = `D6` carrier = `Expressline`  from = '160000' to = '170000' state = `Information` ) ).

    CLEAR t_task.
    LOOP AT lt_slot INTO DATA(ls_slot).
      INSERT VALUE #( key   = |T{ sy-tabix WIDTH = 3 ALIGN = RIGHT PAD = `0` }|
                      row   = ls_slot-door
                      name  = ls_slot-carrier
                      start = /z2ui5/cl_cci_gantt=>datetime( date = sy-datum
                                                            time = ls_slot-from )
                      end   = /z2ui5/cl_cci_gantt=>datetime( date = sy-datum
                                                            time = ls_slot-to )
                      state = ls_slot-state ) INTO TABLE t_task.
    ENDLOOP.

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
                  v = `abap2UI5 - Gantt` ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    DATA(bar) = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( scenario )
        )->a( n = `selectionChange`
              v = client->_event( `SCENARIO` )

        )->ele( `items`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = `DOCK`
                )->a( n = `text`
                      v = `Dock doors`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = `PRODUCTION`
                )->a( n = `text`
                      v = `Production` ).

    " bound to the same field as the chart's view mode: the chart follows
    " the buttons in the browser, without a roundtrip
    bar->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( view_mode )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin`

        )->ele( `items`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_gantt=>cs_view_mode-hour
                )->a( n = `text`
                      v = `Hours`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_gantt=>cs_view_mode-quarter_day
                )->a( n = `text`
                      v = `Quarter days`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_gantt=>cs_view_mode-day
                )->a( n = `text`
                      v = `Days`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_gantt=>cs_view_mode-week
                )->a( n = `text`
                      v = `Weeks` ).

    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    /z2ui5/cl_cci_gantt=>render(
        view             = box
        tasks            = client->_bind( t_task )
        rows             = client->_bind( t_row )
        viewmode         = client->_bind( view_mode )
        progresseditable = `true`
        taskpress        = client->_event( val = `TASK`
                                           arg = `${$parameters>/key}` )
        datechange       = client->_event( val = `MOVED`
                                           arg = `${$parameters>/key}` )
        progresschange   = client->_event( val   = `PROGRESS`
                                           t_arg = VALUE #( ( `${$parameters>/key}` )
                                                            ( `${$parameters>/progress}` ) ) ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
