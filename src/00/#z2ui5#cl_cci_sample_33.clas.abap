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

    IF client->check_on_init( ) IS NOT INITIAL.
      dock_plan( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE /z2ui5/cl_cci_gantt=>ty_s_task.
        DATA temp2 TYPE /z2ui5/cl_cci_gantt=>ty_s_task.
        DATA ls_task LIKE temp1.
        DATA temp3 TYPE /z2ui5/cl_cci_gantt=>ty_s_row.
        DATA temp4 TYPE /z2ui5/cl_cci_gantt=>ty_s_row.
        DATA ls_row LIKE temp3.
        DATA lv_key TYPE string.
        DATA temp5 TYPE /z2ui5/cl_cci_gantt=>ty_s_task.
        DATA temp6 TYPE /z2ui5/cl_cci_gantt=>ty_s_task.
        DATA lv_start_date TYPE d.
        DATA lv_start_time TYPE t.
        DATA lv_other TYPE string.
          DATA temp7 TYPE string.
          DATA lv_line LIKE temp7.
          DATA temp8 TYPE string.
          DATA temp9 TYPE /z2ui5/cl_cci_gantt=>ty_s_task.

    CASE client->get( )-event.

      WHEN `SCENARIO`.
        IF scenario = `PRODUCTION`.
          production_plan( ).
        ELSE.
          dock_plan( ).
        ENDIF.

      WHEN `TASK`.
        CLEAR temp1.
        READ TABLE t_task INTO temp2 WITH KEY key = client->get_event_arg( ).
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_task = temp1.
        CLEAR temp3.
        READ TABLE t_row INTO temp4 WITH KEY key = ls_task-row.
        IF sy-subrc = 0.
          temp3 = temp4.
        ENDIF.
        ls_row = temp3.
        info = |{ ls_task-name } on { ls_row-text }: { ls_task-start } to { ls_task-end }, { ls_task-progress } % done.|.

      WHEN `MOVED`.
        " the table holds the new start and end already - the event says
        " which row moved
        lv_key = client->get_event_arg( ).
        CLEAR temp5.
        READ TABLE t_task INTO temp6 WITH KEY key = lv_key.
        IF sy-subrc = 0.
          temp5 = temp6.
        ENDIF.
        ls_task = temp5.
        lv_start_date = /z2ui5/cl_cci_gantt=>to_date( ls_task-start ).
        lv_start_time = /z2ui5/cl_cci_gantt=>to_time( ls_task-start ).
        info = |{ ls_task-name } moved: starts { lv_start_date DATE = ISO }|.
        IF strlen( ls_task-start ) > 10.
          info = |{ info } { lv_start_time TIME = ISO }|.
        ENDIF.
        info = |{ info }, ends { ls_task-end }.|.
        lv_other = overlap( lv_key ).
        IF lv_other IS NOT INITIAL.
          IF scenario = `DOCK`.
            temp7 = `door`.
          ELSE.
            temp7 = `work centre`.
          ENDIF.
          lv_line = temp7.
          CLEAR temp8.
          READ TABLE t_task INTO temp9 WITH KEY key = lv_other.
          IF sy-subrc = 0.
            temp8 = temp9-name.
          ENDIF.
          info = |{ info } It overlaps { temp8 } at the same { lv_line }.|.
        ENDIF.

      WHEN `PROGRESS`.
        info = |Progress of { client->get_event_arg( ) } reported: { client->get_event_arg( 2 ) } %.|.

    ENDCASE.

  ENDMETHOD.

  METHOD overlap.

    DATA temp10 TYPE /z2ui5/cl_cci_gantt=>ty_s_task.
    DATA temp11 TYPE /z2ui5/cl_cci_gantt=>ty_s_task.
    DATA ls_task LIKE temp10.
    DATA lv_whole_day TYPE abap_bool.
    DATA temp1 TYPE xsdboolean.
    DATA ls_other LIKE LINE OF t_task.
    CLEAR temp10.
    READ TABLE t_task INTO temp11 WITH KEY key = key.
    IF sy-subrc = 0.
      temp10 = temp11.
    ENDIF.
    ls_task = temp10.
    " both shapes of the text sort like the time they stand for; an end
    " without a time is the whole of that day, one with a time a moment
    temp1 = boolc( strlen( ls_task-end ) <= 10 ).
    lv_whole_day = temp1.
    LOOP AT t_task INTO ls_other WHERE row = ls_task-row AND key <> key.
      IF ( lv_whole_day = abap_true AND ls_other-start <= ls_task-end AND ls_task-start <= ls_other-end )
          OR ( lv_whole_day = abap_false AND ls_other-start < ls_task-end AND ls_task-start < ls_other-end ).
        result = ls_other-key.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD production_plan.

    " the first free day of each work centre
    TYPES temp5 TYPE STANDARD TABLE OF d WITH DEFAULT KEY.
DATA lt_free TYPE temp5.
    DATA temp12 TYPE /z2ui5/cl_cci_gantt=>ty_t_row.
    DATA temp13 LIKE LINE OF temp12.
    DATA temp14 TYPE d.
    DATA lv_first LIKE temp14.
    DATA temp15 LIKE lt_free.
      DATA lv_order LIKE sy-index.
      DATA lv_number TYPE string.
      DATA temp17 TYPE string.
      DATA lv_color TYPE string.
      DATA lv_ready LIKE lv_first.
      DATA ls_row LIKE LINE OF t_row.
        DATA lv_step LIKE sy-tabix.
        DATA temp18 TYPE i.
        DATA lv_days LIKE temp18.
        DATA lv_from LIKE lv_ready.
        FIELD-SYMBOLS <temp19> LIKE LINE OF lt_free.
        DATA temp20 LIKE sy-tabix.
          FIELD-SYMBOLS <temp21> LIKE LINE OF lt_free.
          DATA temp22 LIKE sy-tabix.
        DATA temp23 TYPE d.
        DATA lv_to LIKE temp23.
        FIELD-SYMBOLS <temp24> LIKE LINE OF lt_free.
        DATA temp25 LIKE sy-tabix.
        DATA temp26 TYPE /z2ui5/cl_cci_gantt=>ty_s_task.
        DATA temp1 TYPE /z2ui5/cl_cci_gantt=>ty_s_task-progress.
        DATA temp2 TYPE /z2ui5/cl_cci_gantt=>ty_s_task-state.
        DATA temp3 TYPE /z2ui5/cl_cci_gantt=>ty_s_task-color.
        DATA temp4 TYPE /z2ui5/cl_cci_gantt=>ty_s_task-depends.

    scenario = `PRODUCTION`.
    view_mode = /z2ui5/cl_cci_gantt=>cs_view_mode-day.
    info = `Five production orders on four work centres. Drag the progress handle of a bar.`.

    CLEAR temp12.
    temp13-key = `CNC`.
    temp13-text = `CNC milling`.
    temp13-info = `WC 1100 - 2 shifts`.
    INSERT temp13 INTO TABLE temp12.
    temp13-key = `ASSY`.
    temp13-text = `Assembly line 1`.
    temp13-info = `WC 1200`.
    INSERT temp13 INTO TABLE temp12.
    temp13-key = `PAINT`.
    temp13-text = `Paint shop`.
    temp13-info = `WC 1300 - drying 1 day`.
    INSERT temp13 INTO TABLE temp12.
    temp13-key = `PACK`.
    temp13-text = `Packing`.
    temp13-info = `WC 1400`.
    INSERT temp13 INTO TABLE temp12.
    t_row = temp12.

    " a plan as a scheduler leaves it: an order goes through the four work
    " centres in turn, and a work centre takes one order after the other
    temp14 = sy-datum - 4.
    lv_first = temp14.
    CLEAR temp15.
    INSERT lv_first INTO TABLE temp15.
    INSERT lv_first INTO TABLE temp15.
    INSERT lv_first INTO TABLE temp15.
    INSERT lv_first INTO TABLE temp15.
    lt_free = temp15.

    CLEAR t_task.
    DO 5 TIMES.
      lv_order = sy-index.
      lv_number = |{ 4710 + lv_order }|.
      " one colour per order, from the chart palette of the theme
      CASE lv_order.
        WHEN 1.
          temp17 = `#5899da`.
        WHEN 2.
          temp17 = `#e8743b`.
        WHEN 3.
          temp17 = `#19a979`.
        WHEN 4.
          temp17 = `#ed4a7b`.
        WHEN OTHERS.
          temp17 = `#945ecf`.
      ENDCASE.
      lv_color = |var(--sapChart_OrderedColor_{ lv_order },{ temp17 })|.
      lv_ready = lv_first.

      LOOP AT t_row INTO ls_row.
        lv_step = sy-tabix.
        CASE lv_step.
          WHEN 1.
            temp18 = 1 + lv_order MOD 2.
          WHEN 2.
            temp18 = 2 - lv_order MOD 2.
          WHEN 3.
            temp18 = 2.
          WHEN OTHERS.
            temp18 = 1.
        ENDCASE.
        lv_days = temp18.
        lv_from = lv_ready.
        temp20 = sy-tabix.
        READ TABLE lt_free INDEX lv_step ASSIGNING <temp19>.
        sy-tabix = temp20.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp19> > lv_from.
          temp22 = sy-tabix.
          READ TABLE lt_free INDEX lv_step ASSIGNING <temp21>.
          sy-tabix = temp22.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_from = <temp21>.
        ENDIF.
        temp23 = lv_from + lv_days - 1.
        lv_to = temp23.
        temp25 = sy-tabix.
        READ TABLE lt_free INDEX lv_step ASSIGNING <temp24>.
        sy-tabix = temp25.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        <temp24> = lv_to + 1.
        lv_ready = lv_to + 1.

        CLEAR temp26.
        temp26-key = |1000{ lv_number }-{ lv_step * 10 }|.
        temp26-row = ls_row-key.
        temp26-name = lv_number.
        temp26-start = /z2ui5/cl_cci_gantt=>date( lv_from ).
        temp26-end = /z2ui5/cl_cci_gantt=>date( lv_to ).
        IF lv_to < sy-datum.
          temp1 = 100.
        ELSEIF lv_from > sy-datum.
          temp1 = 0.
        ELSE.
          temp1 = 50.
        ENDIF.
        temp26-progress = temp1.
        IF lv_order = 4 AND lv_step = 3.
          temp2 = /z2ui5/cl_cci_gantt=>cs_state-error.
        ELSE.
          CLEAR temp2.
        ENDIF.
        temp26-state = temp2.
        IF NOT ( lv_order = 4 AND lv_step = 3 ).
          temp3 = lv_color.
        ELSE.
          CLEAR temp3.
        ENDIF.
        temp26-color = temp3.
        IF lv_step > 1.
          temp4 = |1000{ lv_number }-{ lv_step * 10 - 10 }|.
        ELSE.
          CLEAR temp4.
        ENDIF.
        temp26-depends = temp4.
        INSERT temp26 INTO TABLE t_task.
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
    TYPES temp6 TYPE STANDARD TABLE OF ty_s_slot WITH DEFAULT KEY.
DATA lt_slot TYPE temp6.
    DATA temp27 TYPE /z2ui5/cl_cci_gantt=>ty_t_row.
    DATA temp28 LIKE LINE OF temp27.
    DATA temp29 LIKE lt_slot.
    DATA temp30 LIKE LINE OF temp29.
    DATA ls_slot LIKE LINE OF lt_slot.
      DATA temp31 TYPE /z2ui5/cl_cci_gantt=>ty_s_task.

    scenario = `DOCK`.
    view_mode = /z2ui5/cl_cci_gantt=>cs_view_mode-hour.
    info = `The trucks of today at six doors. Drag a slot to another time.`.

    CLEAR temp27.
    temp28-key = `D1`.
    temp28-text = `Door 1`.
    temp28-info = `Inbound`.
    INSERT temp28 INTO TABLE temp27.
    temp28-key = `D2`.
    temp28-text = `Door 2`.
    temp28-info = `Inbound`.
    INSERT temp28 INTO TABLE temp27.
    temp28-key = `D3`.
    temp28-text = `Door 3`.
    temp28-info = `Inbound - reefer`.
    INSERT temp28 INTO TABLE temp27.
    temp28-key = `D4`.
    temp28-text = `Door 4`.
    temp28-info = `Outbound`.
    INSERT temp28 INTO TABLE temp27.
    temp28-key = `D5`.
    temp28-text = `Door 5`.
    temp28-info = `Outbound`.
    INSERT temp28 INTO TABLE temp27.
    temp28-key = `D6`.
    temp28-text = `Door 6`.
    temp28-info = `Outbound - parcel`.
    INSERT temp28 INTO TABLE temp27.
    t_row = temp27.

    CLEAR temp29.
    temp30-door = `D1`.
    temp30-carrier = `Nordfracht`.
    temp30-from = '060000'.
    temp30-to = '073000'.
    temp30-state = `Success`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D1`.
    temp30-carrier = `Alpentrans`.
    temp30-from = '080000'.
    temp30-to = '090000'.
    temp30-state = `Success`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D1`.
    temp30-carrier = `Rheinlog`.
    temp30-from = '103000'.
    temp30-to = '120000'.
    temp30-state = `Warning`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D2`.
    temp30-carrier = `Elbe Cargo`.
    temp30-from = '063000'.
    temp30-to = '080000'.
    temp30-state = `Success`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D2`.
    temp30-carrier = `Hafenexpress`.
    temp30-from = '090000'.
    temp30-to = '100000'.
    temp30-state = `Information`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D2`.
    temp30-carrier = `Ostwind`.
    temp30-from = '130000'.
    temp30-to = '143000'.
    temp30-state = `Information`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D3`.
    temp30-carrier = `Frostline`.
    temp30-from = '070000'.
    temp30-to = '090000'.
    temp30-state = `Error`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D3`.
    temp30-carrier = `Kuehlkette`.
    temp30-from = '110000'.
    temp30-to = '120000'.
    temp30-state = `Information`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D4`.
    temp30-carrier = `Transeuropa`.
    temp30-from = '060000'.
    temp30-to = '070000'.
    temp30-state = `Success`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D4`.
    temp30-carrier = `Westbahn`.
    temp30-from = '090000'.
    temp30-to = '103000'.
    temp30-state = `Information`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D4`.
    temp30-carrier = `Nordsped`.
    temp30-from = '140000'.
    temp30-to = '160000'.
    temp30-state = `Information`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D5`.
    temp30-carrier = `Mainland`.
    temp30-from = '073000'.
    temp30-to = '090000'.
    temp30-state = `Warning`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D5`.
    temp30-carrier = `Nordfracht`.
    temp30-from = '120000'.
    temp30-to = '133000'.
    temp30-state = `Information`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D6`.
    temp30-carrier = `Paketblitz`.
    temp30-from = '080000'.
    temp30-to = '083000'.
    temp30-state = `Success`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D6`.
    temp30-carrier = `Citykurier`.
    temp30-from = '110000'.
    temp30-to = '113000'.
    temp30-state = `Information`.
    INSERT temp30 INTO TABLE temp29.
    temp30-door = `D6`.
    temp30-carrier = `Expressline`.
    temp30-from = '160000'.
    temp30-to = '170000'.
    temp30-state = `Information`.
    INSERT temp30 INTO TABLE temp29.
    lt_slot = temp29.

    CLEAR t_task.
    LOOP AT lt_slot INTO ls_slot.
      CLEAR temp31.
      temp31-key = |T{ sy-tabix WIDTH = 3 ALIGN = RIGHT PAD = `0` }|.
      temp31-row = ls_slot-door.
      temp31-name = ls_slot-carrier.
      temp31-start = /z2ui5/cl_cci_gantt=>datetime( date = sy-datum time = ls_slot-from ).
      temp31-end = /z2ui5/cl_cci_gantt=>datetime( date = sy-datum time = ls_slot-to ).
      temp31-state = ls_slot-state.
      INSERT temp31 INTO TABLE t_task.
    ENDLOOP.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp32 TYPE string_table.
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
                  v = `abap2UI5 - Gantt` ).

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

    CLEAR temp32.
    INSERT `${$parameters>/key}` INTO TABLE temp32.
    INSERT `${$parameters>/progress}` INTO TABLE temp32.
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
                                           t_arg = temp32 ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
