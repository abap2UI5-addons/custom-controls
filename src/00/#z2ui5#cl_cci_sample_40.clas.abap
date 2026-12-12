"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Scheduler demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_40</em>
"!
"! A dispatch board: the service orders of this week on five technicians of
"! two regions, in the colour of their status - planned, released, in
"! progress, done. Two orders of Ben overlap.
"!
"! <ul><li>Drag an order to another time or another technician, or stretch
"! it: ABAP reads the new start, end and technician back and says whether it
"! now overlaps another order of the same technician.</li>
"! <li>Select a free range on a technician: ABAP creates a planned order
"! there.</li>
"! <li>A click on an order names it. Day, week and month are switched in
"! the browser - the buttons and the board are bound to the same field -
"! and the arrows of the board move the date, which comes back into
"! ABAP.</li></ul>
"!
"! The technicians and the orders are made up; the dates are this week.
CLASS /z2ui5/cl_cci_sample_40 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_event    TYPE /z2ui5/cl_cci_scheduler=>ty_t_event.
    DATA t_resource TYPE /z2ui5/cl_cci_scheduler=>ty_t_resource.
    DATA view_name  TYPE string.
    DATA date       TYPE string.
    DATA info       TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS board.
    "! the key of another order of the same technician whose time overlaps
    "! the order key, initial for none
    METHODS overlap
      IMPORTING
        key           TYPE string
      RETURNING
        VALUE(result) TYPE string.
    "! the name of a technician
    METHODS technician
      IMPORTING
        key           TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_40 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      board( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event.
        DATA temp2 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event.
        DATA ls_event LIKE temp1.
        DATA lv_key TYPE string.
        DATA temp3 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event.
        DATA temp4 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event.
        DATA lv_start_date TYPE d.
        DATA lv_start_time TYPE t.
        DATA lv_other TYPE string.
          DATA temp5 TYPE string.
          DATA temp6 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event.
        DATA lv_resource TYPE string.
        DATA lv_number TYPE string.
        DATA temp7 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event.

    CASE client->get( )-event.

      WHEN `ORDER`.
        CLEAR temp1.
        READ TABLE t_event INTO temp2 WITH KEY key = client->get_event_arg( ).
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_event = temp1.
        info = |{ ls_event-key } { ls_event-title } - { ls_event-text }: { technician( ls_event-resource ) }, { ls_event-start } to { ls_event-end }.|.

      WHEN `MOVED`.
        " the table holds the new start, end and technician already - the
        " event says which order moved
        lv_key = client->get_event_arg( ).
        CLEAR temp3.
        READ TABLE t_event INTO temp4 WITH KEY key = lv_key.
        IF sy-subrc = 0.
          temp3 = temp4.
        ENDIF.
        ls_event = temp3.
        lv_start_date = /z2ui5/cl_cci_gantt=>to_date( ls_event-start ).
        lv_start_time = /z2ui5/cl_cci_gantt=>to_time( ls_event-start ).
        info = |{ ls_event-key } { ls_event-title } moved: { technician( ls_event-resource ) }, | &&
               |{ lv_start_date DATE = ISO } { lv_start_time TIME = ISO } to { ls_event-end }.|.
        lv_other = overlap( lv_key ).
        IF lv_other IS NOT INITIAL.
          CLEAR temp5.
          READ TABLE t_event INTO temp6 WITH KEY key = lv_other.
          IF sy-subrc = 0.
            temp5 = temp6-title.
          ENDIF.
          info = |{ info } It overlaps { lv_other } { temp5 }.|.
        ENDIF.

      WHEN `SELECTED`.
        " a free range: a new planned order there
        lv_resource = client->get_event_arg( 3 ).
        IF lv_resource IS INITIAL.
          info = `Select the range on the line of a technician, not of a region.`.
          RETURN.
        ENDIF.
        lv_number = |SO-{ 4800 + lines( t_event ) }|.
        CLEAR temp7.
        temp7-key = lv_number.
        temp7-resource = lv_resource.
        temp7-start = client->get_event_arg( ).
        temp7-end = client->get_event_arg( 2 ).
        temp7-title = `New order`.
        temp7-text = `Customer to be named`.
        temp7-state = /z2ui5/cl_cci_scheduler=>cs_state-neutral.
        INSERT temp7 INTO TABLE t_event.
        info = |{ lv_number } planned for { technician( lv_resource ) }: { client->get_event_arg( ) } to { client->get_event_arg( 2 ) }.|.

      WHEN `DATES`.
        info = |Showing { client->get_event_arg( ) } to { client->get_event_arg( 2 ) } ({ client->get_event_arg( 3 ) }).|.

    ENDCASE.

  ENDMETHOD.

  METHOD overlap.

    DATA temp8 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event.
    DATA temp9 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event.
    DATA ls_event LIKE temp8.
    DATA ls_other LIKE LINE OF t_event.
    CLEAR temp8.
    READ TABLE t_event INTO temp9 WITH KEY key = key.
    IF sy-subrc = 0.
      temp8 = temp9.
    ENDIF.
    ls_event = temp8.
    " both texts have a time - they sort like the moments they stand for
    LOOP AT t_event INTO ls_other WHERE resource = ls_event-resource AND key <> key.
      IF ls_other-start < ls_event-end AND ls_event-start < ls_other-end.
        result = ls_other-key.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD technician.

    DATA temp10 TYPE string.
    DATA temp11 TYPE /z2ui5/cl_cci_scheduler=>ty_s_resource.
    CLEAR temp10.
    READ TABLE t_resource INTO temp11 WITH KEY key = key.
    IF sy-subrc = 0.
      temp10 = temp11-title.
    ENDIF.
    result = temp10.
    IF result IS INITIAL.
      result = key.
    ENDIF.

  ENDMETHOD.

  METHOD board.

    TYPES:
      BEGIN OF ty_s_order,
        tech     TYPE string,
        day      TYPE i,
        from     TYPE t,
        to       TYPE t,
        customer TYPE string,
        job      TYPE string,
        status   TYPE string,
      END OF ty_s_order.
    TYPES temp3 TYPE STANDARD TABLE OF ty_s_order WITH DEFAULT KEY.
DATA lt_order TYPE temp3.
    DATA temp12 TYPE d.
    DATA temp1 TYPE d.
    DATA lv_monday LIKE temp12.
    DATA temp13 TYPE /z2ui5/cl_cci_scheduler=>ty_t_resource.
    DATA temp14 LIKE LINE OF temp13.
    DATA temp15 LIKE lt_order.
    DATA temp16 LIKE LINE OF temp15.
    DATA ls_order LIKE LINE OF lt_order.
      DATA temp17 TYPE d.
      DATA lv_day LIKE temp17.
      DATA temp18 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event.
      DATA temp2 TYPE /z2ui5/cl_cci_scheduler=>ty_s_event-state.
      DATA temp4 TYPE xsdboolean.

    view_name = /z2ui5/cl_cci_scheduler=>cs_view-resource_timeline_week.
    info = `Drag an order, stretch it or select a free range on a technician.`.

    " the Monday of this week: 1900-01-01 was a Monday
    temp1 = '19000101'.
    temp12 = sy-datum - ( ( sy-datum - temp1 ) MOD 7 ).
    lv_monday = temp12.
    date = /z2ui5/cl_cci_gantt=>date( sy-datum ).

    CLEAR temp13.
    temp14-key = `T1`.
    temp14-title = `Anna Berger`.
    temp14-group = `Region North`.
    INSERT temp14 INTO TABLE temp13.
    temp14-key = `T2`.
    temp14-title = `Ben Okafor`.
    temp14-group = `Region North`.
    INSERT temp14 INTO TABLE temp13.
    temp14-key = `T3`.
    temp14-title = `Clara Novak`.
    temp14-group = `Region North`.
    INSERT temp14 INTO TABLE temp13.
    temp14-key = `T4`.
    temp14-title = `David Lindqvist`.
    temp14-group = `Region South`.
    INSERT temp14 INTO TABLE temp13.
    temp14-key = `T5`.
    temp14-title = `Eva Romano`.
    temp14-group = `Region South`.
    INSERT temp14 INTO TABLE temp13.
    t_resource = temp13.

    " the status of an order: done, in progress, released, planned
    CLEAR temp15.
    temp16-tech = `T1`.
    temp16-day = 0.
    temp16-from = '080000'.
    temp16-to = '113000'.
    temp16-customer = `Bakery Sonne`.
    temp16-job = `Oven maintenance`.
    temp16-status = `D`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T1`.
    temp16-day = 1.
    temp16-from = '090000'.
    temp16-to = '120000'.
    temp16-customer = `Hotel am Park`.
    temp16-job = `Boiler inspection`.
    temp16-status = `D`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T1`.
    temp16-day = 3.
    temp16-from = '130000'.
    temp16-to = '160000'.
    temp16-customer = `City library`.
    temp16-job = `Air conditioning`.
    temp16-status = `R`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T2`.
    temp16-day = 0.
    temp16-from = '073000'.
    temp16-to = '100000'.
    temp16-customer = `Dental clinic`.
    temp16-job = `Compressor repair`.
    temp16-status = `D`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T2`.
    temp16-day = 2.
    temp16-from = '090000'.
    temp16-to = '130000'.
    temp16-customer = `Brewery Hopfen`.
    temp16-job = `Cooling unit`.
    temp16-status = `I`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T2`.
    temp16-day = 2.
    temp16-from = '113000'.
    temp16-to = '150000'.
    temp16-customer = `Kindergarten`.
    temp16-job = `Heating check`.
    temp16-status = `R`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T3`.
    temp16-day = 1.
    temp16-from = '080000'.
    temp16-to = '163000'.
    temp16-customer = `Logistics centre`.
    temp16-job = `Dock door drive`.
    temp16-status = `I`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T3`.
    temp16-day = 4.
    temp16-from = '100000'.
    temp16-to = '120000'.
    temp16-customer = `Pharmacy Nord`.
    temp16-job = `Fridge alarm`.
    temp16-status = `P`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T4`.
    temp16-day = 0.
    temp16-from = '100000'.
    temp16-to = '140000'.
    temp16-customer = `Car dealer Sud`.
    temp16-job = `Lift inspection`.
    temp16-status = `D`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T4`.
    temp16-day = 2.
    temp16-from = '080000'.
    temp16-to = '100000'.
    temp16-customer = `Town hall`.
    temp16-job = `Fire damper test`.
    temp16-status = `R`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T4`.
    temp16-day = 3.
    temp16-from = '090000'.
    temp16-to = '153000'.
    temp16-customer = `Swimming pool`.
    temp16-job = `Pump replacement`.
    temp16-status = `P`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T5`.
    temp16-day = 1.
    temp16-from = '133000'.
    temp16-to = '170000'.
    temp16-customer = `Cinema Lux`.
    temp16-job = `Ventilation filters`.
    temp16-status = `I`.
    INSERT temp16 INTO TABLE temp15.
    temp16-tech = `T5`.
    temp16-day = 4.
    temp16-from = '080000'.
    temp16-to = '110000'.
    temp16-customer = `Bakery Sonne`.
    temp16-job = `Follow-up visit`.
    temp16-status = `P`.
    INSERT temp16 INTO TABLE temp15.
    lt_order = temp15.

    CLEAR t_event.
    LOOP AT lt_order INTO ls_order.
      temp17 = lv_monday + ls_order-day.
      lv_day = temp17.
      CLEAR temp18.
      temp18-key = |SO-{ 4700 + sy-tabix }|.
      temp18-resource = ls_order-tech.
      temp18-start = /z2ui5/cl_cci_gantt=>datetime( date = lv_day time = ls_order-from ).
      temp18-end = /z2ui5/cl_cci_gantt=>datetime( date = lv_day time = ls_order-to ).
      temp18-title = ls_order-customer.
      temp18-text = ls_order-job.
      CASE ls_order-status.
        WHEN `D`.
          temp2 = /z2ui5/cl_cci_scheduler=>cs_state-success.
        WHEN `I`.
          temp2 = /z2ui5/cl_cci_scheduler=>cs_state-warning.
        WHEN `R`.
          temp2 = /z2ui5/cl_cci_scheduler=>cs_state-information.
        WHEN OTHERS.
          temp2 = /z2ui5/cl_cci_scheduler=>cs_state-neutral.
      ENDCASE.
      temp18-state = temp2.
      temp4 = boolc( ls_order-status = `D` ).
      temp18-readonly = temp4.
      INSERT temp18 INTO TABLE t_event.
    ENDLOOP.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp19 TYPE string_table.
    DATA temp3 TYPE string_table.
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
                  v = `abap2UI5 - Scheduler` ).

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

    " bound to the same field as the board's view: the board follows the
    " buttons in the browser, without a roundtrip
    bar->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( view_name )
        " a width of its own: measured inside the HBox, the items come out
        " too narrow for their texts
        )->a( n = `width`
              v = `18rem`
        )->ele( `items`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_scheduler=>cs_view-resource_timeline_day
                )->a( n = `text`
                      v = `Day`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_scheduler=>cs_view-resource_timeline_week
                )->a( n = `text`
                      v = `Week`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_scheduler=>cs_view-resource_timeline_month
                )->a( n = `text`
                      v = `Month`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_scheduler=>cs_view-list_week
                )->a( n = `text`
                      v = `List` ).

    bar->tag( `Text`
        )->a( n = `text`
              v = `Planned - grey, released - blue, in progress - orange, done - green`
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    CLEAR temp19.
    INSERT `${$parameters>/start}` INTO TABLE temp19.
    INSERT `${$parameters>/end}` INTO TABLE temp19.
    INSERT `${$parameters>/resource}` INTO TABLE temp19.
    CLEAR temp3.
    INSERT `${$parameters>/start}` INTO TABLE temp3.
    INSERT `${$parameters>/end}` INTO TABLE temp3.
    INSERT `${$parameters>/view}` INTO TABLE temp3.
    /z2ui5/cl_cci_scheduler=>render(
        view         = box
        events       = client->_bind( t_event )
        resources    = client->_bind( t_resource )
        viewname     = client->_bind( view_name )
        date         = client->_bind( date )
        slotduration = `01:00`
        slotwidth    = `64`
        mintime      = `07:00`
        maxtime      = `18:00`
        eventpress   = client->_event( val = `ORDER`
                                       arg = `${$parameters>/key}` )
        eventchange  = client->_event( val = `MOVED`
                                       arg = `${$parameters>/key}` )
        select       = client->_event( val   = `SELECTED`
                                       t_arg = temp19 )
        dateschange  = client->_event( val   = `DATES`
                                       t_arg = temp3 ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
