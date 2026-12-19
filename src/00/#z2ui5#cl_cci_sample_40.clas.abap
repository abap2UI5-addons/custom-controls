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

    IF client->check_on_init( ).
      board( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `ORDER`.
        DATA(ls_event) = VALUE #( t_event[ key = client->get_event_arg( ) ] OPTIONAL ).
        info = |{ ls_event-key } { ls_event-title } - { ls_event-text }: { technician( ls_event-resource ) }, { ls_event-start } to { ls_event-end }.|.

      WHEN `MOVED`.
        " the table holds the new start, end and technician already - the
        " event says which order moved
        DATA(lv_key) = client->get_event_arg( ).
        ls_event = VALUE #( t_event[ key = lv_key ] OPTIONAL ).
        DATA(lv_start_date) = /z2ui5/cl_cci_gantt=>to_date( ls_event-start ).
        DATA(lv_start_time) = /z2ui5/cl_cci_gantt=>to_time( ls_event-start ).
        info = |{ ls_event-key } { ls_event-title } moved: { technician( ls_event-resource ) }, | &&
               |{ lv_start_date DATE = ISO } { lv_start_time TIME = ISO } to { ls_event-end }.|.
        DATA(lv_other) = overlap( lv_key ).
        IF lv_other IS NOT INITIAL.
          info = |{ info } It overlaps { lv_other } { VALUE string( t_event[ key = lv_other ]-title OPTIONAL ) }.|.
        ENDIF.

      WHEN `SELECTED`.
        " a free range: a new planned order there
        DATA(lv_resource) = client->get_event_arg( 3 ).
        IF lv_resource IS INITIAL.
          info = `Select the range on the line of a technician, not of a region.`.
          RETURN.
        ENDIF.
        DATA(lv_number) = |SO-{ 4800 + lines( t_event ) }|.
        INSERT VALUE #( key      = lv_number
                        resource = lv_resource
                        start    = client->get_event_arg( )
                        end      = client->get_event_arg( 2 )
                        title    = `New order`
                        text     = `Customer to be named`
                        state    = /z2ui5/cl_cci_scheduler=>cs_state-neutral ) INTO TABLE t_event.
        info = |{ lv_number } planned for { technician( lv_resource ) }: { client->get_event_arg( ) } to { client->get_event_arg( 2 ) }.|.

      WHEN `DATES`.
        info = |Showing { client->get_event_arg( ) } to { client->get_event_arg( 2 ) } ({ client->get_event_arg( 3 ) }).|.

    ENDCASE.

  ENDMETHOD.

  METHOD overlap.

    DATA(ls_event) = VALUE #( t_event[ key = key ] OPTIONAL ).
    " both texts have a time - they sort like the moments they stand for
    LOOP AT t_event INTO DATA(ls_other) WHERE resource = ls_event-resource AND key <> key.
      IF ls_other-start < ls_event-end AND ls_event-start < ls_other-end.
        result = ls_other-key.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD technician.

    result = VALUE #( t_resource[ key = key ]-title OPTIONAL ).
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
    DATA lt_order TYPE STANDARD TABLE OF ty_s_order WITH EMPTY KEY.

    view_name = /z2ui5/cl_cci_scheduler=>cs_view-resource_timeline_week.
    info = `Drag an order, stretch it or select a free range on a technician.`.

    " the Monday of this week: 1900-01-01 was a Monday
    DATA(lv_monday) = CONV d( sy-datum - ( ( sy-datum - CONV d( '19000101' ) ) MOD 7 ) ).
    date = /z2ui5/cl_cci_gantt=>date( sy-datum ).

    t_resource = VALUE #( ( key = `T1` title = `Anna Berger`    group = `Region North` )
                          ( key = `T2` title = `Ben Okafor`     group = `Region North` )
                          ( key = `T3` title = `Clara Novak`    group = `Region North` )
                          ( key = `T4` title = `David Lindqvist` group = `Region South` )
                          ( key = `T5` title = `Eva Romano`     group = `Region South` ) ).

    " the status of an order: done, in progress, released, planned
    lt_order = VALUE #(
      ( tech = `T1` day = 0 from = '080000' to = '113000' customer = `Bakery Sonne`     job = `Oven maintenance`     status = `D` )
      ( tech = `T1` day = 1 from = '090000' to = '120000' customer = `Hotel am Park`    job = `Boiler inspection`    status = `D` )
      ( tech = `T1` day = 3 from = '130000' to = '160000' customer = `City library`     job = `Air conditioning`     status = `R` )
      ( tech = `T2` day = 0 from = '073000' to = '100000' customer = `Dental clinic`    job = `Compressor repair`    status = `D` )
      ( tech = `T2` day = 2 from = '090000' to = '130000' customer = `Brewery Hopfen`   job = `Cooling unit`         status = `I` )
      ( tech = `T2` day = 2 from = '113000' to = '150000' customer = `Kindergarten`     job = `Heating check`        status = `R` )
      ( tech = `T3` day = 1 from = '080000' to = '163000' customer = `Logistics centre` job = `Dock door drive`      status = `I` )
      ( tech = `T3` day = 4 from = '100000' to = '120000' customer = `Pharmacy Nord`    job = `Fridge alarm`         status = `P` )
      ( tech = `T4` day = 0 from = '100000' to = '140000' customer = `Car dealer Sud`   job = `Lift inspection`      status = `D` )
      ( tech = `T4` day = 2 from = '080000' to = '100000' customer = `Town hall`        job = `Fire damper test`     status = `R` )
      ( tech = `T4` day = 3 from = '090000' to = '153000' customer = `Swimming pool`    job = `Pump replacement`     status = `P` )
      ( tech = `T5` day = 1 from = '133000' to = '170000' customer = `Cinema Lux`       job = `Ventilation filters`  status = `I` )
      ( tech = `T5` day = 4 from = '080000' to = '110000' customer = `Bakery Sonne`     job = `Follow-up visit`      status = `P` ) ).

    CLEAR t_event.
    LOOP AT lt_order INTO DATA(ls_order).
      DATA(lv_day) = CONV d( lv_monday + ls_order-day ).
      INSERT VALUE #( key      = |SO-{ 4700 + sy-tabix }|
                      resource = ls_order-tech
                      start    = /z2ui5/cl_cci_gantt=>datetime( date = lv_day
                                                               time = ls_order-from )
                      end      = /z2ui5/cl_cci_gantt=>datetime( date = lv_day
                                                               time = ls_order-to )
                      title    = ls_order-customer
                      text     = ls_order-job
                      state    = SWITCH #( ls_order-status
                                           WHEN `D` THEN /z2ui5/cl_cci_scheduler=>cs_state-success
                                           WHEN `I` THEN /z2ui5/cl_cci_scheduler=>cs_state-warning
                                           WHEN `R` THEN /z2ui5/cl_cci_scheduler=>cs_state-information
                                           ELSE /z2ui5/cl_cci_scheduler=>cs_state-neutral )
                      " what is done stays where it was
                      readonly = xsdbool( ls_order-status = `D` ) ) INTO TABLE t_event.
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
                  v = `abap2UI5 - Scheduler` ).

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
                                       t_arg = VALUE #( ( `${$parameters>/start}` )
                                                        ( `${$parameters>/end}` )
                                                        ( `${$parameters>/resource}` ) ) )
        dateschange  = client->_event( val   = `DATES`
                                       t_arg = VALUE #( ( `${$parameters>/start}` )
                                                        ( `${$parameters>/end}` )
                                                        ( `${$parameters>/view}` ) ) ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
