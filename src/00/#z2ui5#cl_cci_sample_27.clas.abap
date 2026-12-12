"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Chart.js configs demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_27</em>
"!
"! Three charts built with z2ui5_cl_cci_chartjs_cfg from typed tables - no
"! JSON written by hand: open tasks by queue and age as stacked bars
"! (stacked_bar( )), the stock of the week as a line over the goods
"! movements with the capacity as a threshold (bar_line( ), rendered with
"! the annotation plugin), and the docks of the day as a timeline - a bar
"! from an hour to an hour (timeline( )). <em>Update data</em> builds the
"! three again with other numbers.
"!
"! The numbers are made up.
CLASS /z2ui5/cl_cci_sample_27 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA s_queue    TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_stock    TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_timeline TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA mv_run TYPE i.

    METHODS view_display.
    METHODS on_event.
    METHODS charts_build.

    "! one chart with its title
    METHODS chart
      IMPORTING
        view    TYPE REF TO /z2ui5/cl_ui5_view_builder
        config  TYPE string
        title   TYPE string
        plugins TYPE string OPTIONAL.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_27 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      charts_build( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    IF client->get( )-event = `UPDATE`.
      mv_run = mv_run + 1.
      charts_build( ).
    ENDIF.

  ENDMETHOD.

  METHOD charts_build.

    DATA(lv_run) = mv_run MOD 3.

    s_queue = /z2ui5/cl_cci_chartjs_cfg=>stacked_bar(
        labels = VALUE #( ( `Inbound` ) ( `Picking` ) ( `Replenishment` ) )
        series = VALUE #( ( label  = `under 15 min`
                            color  = `#107e3e`
                            values = VALUE #( ( 8 + lv_run ) ( CONV #( 9 ) ) ( 10 - lv_run ) ) )
                          ( label  = `15 to 60 min`
                            color  = `#e9730c`
                            values = VALUE #( ( CONV #( 6 ) ) ( 7 + lv_run ) ( CONV #( 8 ) ) ) )
                          ( label  = `over 60 min`
                            color  = `#bb0000`
                            values = VALUE #( ( CONV #( 4 ) ) ( CONV #( 5 ) ) ( 6 + lv_run ) ) ) ) ).

    s_stock = /z2ui5/cl_cci_chartjs_cfg=>bar_line(
        labels     = VALUE #( ( `Mon` ) ( `Tue` ) ( `Wed` ) ( `Thu` ) ( `Fri` ) ( `Sat` ) )
        lines      = VALUE #( ( label  = `Stock`
                                color  = `#0a6ed1`
                                values = VALUE #( ( CONV #( 720 ) ) ( CONV #( 780 ) ) ( 850 + lv_run * 20 ) ( CONV #( 910 ) ) ( 940 - lv_run * 30 ) ( CONV #( 880 ) ) ) ) )
        bars       = VALUE #( ( label  = `Goods receipt`
                                color  = `#107e3e`
                                values = VALUE #( ( CONV #( 120 ) ) ( CONV #( 140 ) ) ( CONV #( 150 ) ) ( 130 + lv_run * 10 ) ( CONV #( 90 ) ) ( CONV #( 20 ) ) ) )
                              ( label  = `Goods issue`
                                color  = `#6a6d70`
                                values = VALUE #( ( CONV #( 60 ) ) ( CONV #( 70 ) ) ( CONV #( 90 ) ) ( CONV #( 100 ) ) ( 150 - lv_run * 10 ) ( CONV #( 80 ) ) ) ) )
        thresholds = VALUE #( ( value = 900
                                label = `Capacity 900`
                                color = `#bb0000` ) ) ).

    s_timeline = /z2ui5/cl_cci_chartjs_cfg=>timeline(
        rows     = VALUE #( ( `Dock 1` ) ( `Dock 2` ) ( `Dock 3` ) ( `Dock 4` ) )
        series   = VALUE #( ( label = `Inbound`
                              color = `#107e3e`
                              spans = VALUE #( ( row = `Dock 1` from = 6 to = 8 )
                                               ( row = `Dock 1` from = 13 to = '14.5' )
                                               ( row = `Dock 2` from = 7 to = '9.5' )
                                               ( row = `Dock 3` from = 10 + lv_run to = 12 + lv_run )
                                               ( row = `Dock 4` from = '6.5' to = '7.5' ) ) )
                            ( label = `Outbound`
                              color = `#0a6ed1`
                              spans = VALUE #( ( row = `Dock 1` from = 9 to = 11 )
                                               ( row = `Dock 2` from = 12 to = 14 )
                                               ( row = `Dock 3` from = 14 + lv_run to = 16 + lv_run )
                                               ( row = `Dock 4` from = 8 to = '10.5' ) ) ) )
        axis_min = 6
        axis_max = 18 ).

  ENDMETHOD.

  METHOD chart.

    DATA(box) = view->ele( `VBox`
                    )->a( n = `class`
                          v = `sapUiSmallMargin`
                    )->tag( `Title`
                        )->a( n = `text`
                              v = title
                        )->a( n = `level`
                              v = `H4` ).

    /z2ui5/cl_cci_chartjs=>render(
        view    = box
        config  = config
        plugins = plugins
        width   = `480px`
        height  = `300px` ).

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
                  v = `abap2UI5 - Chart.js configs` ).

    page->ele( `headerContent`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Update data`
            )->a( n = `press`
                  v = client->_event( `UPDATE` ) ).

    DATA(flex) = page->ele( `FlexBox`
        )->a( n = `wrap`
              v = `Wrap` ).

    chart( view   = flex
           config = client->_bind( val          = s_queue
                                   omit_initial = abap_true )
           title  = `Open tasks by queue and age` ).
    chart( view    = flex
           config  = client->_bind( val          = s_stock
                                    omit_initial = abap_true )
           title   = `Stock of the week against the capacity`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-annotation ).
    chart( view   = flex
           config = client->_bind( val          = s_timeline
                                   omit_initial = abap_true )
           title  = `Docks today, by the hour` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
