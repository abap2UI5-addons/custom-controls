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

    IF client->check_on_init( ) IS NOT INITIAL.
      charts_build( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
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

    DATA lv_run TYPE i.
    DATA temp1 TYPE string_table.
    DATA temp2 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_series.
    DATA temp4 LIKE LINE OF temp2.
    DATA temp10 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp11 LIKE LINE OF temp10.
    DATA temp13 LIKE LINE OF temp10.
    DATA temp15 LIKE LINE OF temp10.
    DATA temp12 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp17 LIKE LINE OF temp12.
    DATA temp24 LIKE LINE OF temp12.
    DATA temp25 LIKE LINE OF temp12.
    DATA temp14 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp26 LIKE LINE OF temp14.
    DATA temp27 LIKE LINE OF temp14.
    DATA temp28 LIKE LINE OF temp14.
    DATA temp3 TYPE string_table.
    DATA temp6 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_series.
    DATA temp7 LIKE LINE OF temp6.
    DATA temp16 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp29 LIKE LINE OF temp16.
    DATA temp30 LIKE LINE OF temp16.
    DATA temp31 LIKE LINE OF temp16.
    DATA temp32 LIKE LINE OF temp16.
    DATA temp33 LIKE LINE OF temp16.
    DATA temp34 LIKE LINE OF temp16.
    DATA temp18 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_series.
    DATA temp19 LIKE LINE OF temp18.
    DATA temp35 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp36 LIKE LINE OF temp35.
    DATA temp38 LIKE LINE OF temp35.
    DATA temp41 LIKE LINE OF temp35.
    DATA temp42 LIKE LINE OF temp35.
    DATA temp43 LIKE LINE OF temp35.
    DATA temp44 LIKE LINE OF temp35.
    DATA temp37 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp45 LIKE LINE OF temp37.
    DATA temp46 LIKE LINE OF temp37.
    DATA temp47 LIKE LINE OF temp37.
    DATA temp48 LIKE LINE OF temp37.
    DATA temp49 LIKE LINE OF temp37.
    DATA temp50 LIKE LINE OF temp37.
    DATA temp39 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_threshold.
    DATA temp40 LIKE LINE OF temp39.
    DATA temp5 TYPE string_table.
    DATA temp8 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_span_series.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp20 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_span.
    DATA temp21 LIKE LINE OF temp20.
    DATA temp22 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_span.
    DATA temp23 LIKE LINE OF temp22.
    lv_run = mv_run MOD 3.

    CLEAR temp1.
    INSERT `Inbound` INTO TABLE temp1.
    INSERT `Picking` INTO TABLE temp1.
    INSERT `Replenishment` INTO TABLE temp1.
    CLEAR temp2.
    temp4-label = `under 15 min`.
    temp4-color = `#107e3e`.
    CLEAR temp10.
    temp11 = 8 + lv_run.
    INSERT temp11 INTO TABLE temp10.
    temp13 = 9.
    INSERT temp13 INTO TABLE temp10.
    temp15 = 10 - lv_run.
    INSERT temp15 INTO TABLE temp10.
    temp4-values = temp10.
    INSERT temp4 INTO TABLE temp2.
    temp4-label = `15 to 60 min`.
    temp4-color = `#e9730c`.
    CLEAR temp12.
    temp17 = 6.
    INSERT temp17 INTO TABLE temp12.
    temp24 = 7 + lv_run.
    INSERT temp24 INTO TABLE temp12.
    temp25 = 8.
    INSERT temp25 INTO TABLE temp12.
    temp4-values = temp12.
    INSERT temp4 INTO TABLE temp2.
    temp4-label = `over 60 min`.
    temp4-color = `#bb0000`.
    CLEAR temp14.
    temp26 = 4.
    INSERT temp26 INTO TABLE temp14.
    temp27 = 5.
    INSERT temp27 INTO TABLE temp14.
    temp28 = 6 + lv_run.
    INSERT temp28 INTO TABLE temp14.
    temp4-values = temp14.
    INSERT temp4 INTO TABLE temp2.
    s_queue = /z2ui5/cl_cci_chartjs_cfg=>stacked_bar(
        labels = temp1
        series = temp2 ).

    CLEAR temp3.
    INSERT `Mon` INTO TABLE temp3.
    INSERT `Tue` INTO TABLE temp3.
    INSERT `Wed` INTO TABLE temp3.
    INSERT `Thu` INTO TABLE temp3.
    INSERT `Fri` INTO TABLE temp3.
    INSERT `Sat` INTO TABLE temp3.
    CLEAR temp6.
    temp7-label = `Stock`.
    temp7-color = `#0a6ed1`.
    CLEAR temp16.
    temp29 = 720.
    INSERT temp29 INTO TABLE temp16.
    temp30 = 780.
    INSERT temp30 INTO TABLE temp16.
    temp31 = 850 + lv_run * 20.
    INSERT temp31 INTO TABLE temp16.
    temp32 = 910.
    INSERT temp32 INTO TABLE temp16.
    temp33 = 940 - lv_run * 30.
    INSERT temp33 INTO TABLE temp16.
    temp34 = 880.
    INSERT temp34 INTO TABLE temp16.
    temp7-values = temp16.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp18.
    temp19-label = `Goods receipt`.
    temp19-color = `#107e3e`.
    CLEAR temp35.
    temp36 = 120.
    INSERT temp36 INTO TABLE temp35.
    temp38 = 140.
    INSERT temp38 INTO TABLE temp35.
    temp41 = 150.
    INSERT temp41 INTO TABLE temp35.
    temp42 = 130 + lv_run * 10.
    INSERT temp42 INTO TABLE temp35.
    temp43 = 90.
    INSERT temp43 INTO TABLE temp35.
    temp44 = 20.
    INSERT temp44 INTO TABLE temp35.
    temp19-values = temp35.
    INSERT temp19 INTO TABLE temp18.
    temp19-label = `Goods issue`.
    temp19-color = `#6a6d70`.
    CLEAR temp37.
    temp45 = 60.
    INSERT temp45 INTO TABLE temp37.
    temp46 = 70.
    INSERT temp46 INTO TABLE temp37.
    temp47 = 90.
    INSERT temp47 INTO TABLE temp37.
    temp48 = 100.
    INSERT temp48 INTO TABLE temp37.
    temp49 = 150 - lv_run * 10.
    INSERT temp49 INTO TABLE temp37.
    temp50 = 80.
    INSERT temp50 INTO TABLE temp37.
    temp19-values = temp37.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp39.
    temp40-value = 900.
    temp40-label = `Capacity 900`.
    temp40-color = `#bb0000`.
    INSERT temp40 INTO TABLE temp39.
    s_stock = /z2ui5/cl_cci_chartjs_cfg=>bar_line(
        labels     = temp3
        lines      = temp6
        bars       = temp18
        thresholds = temp39 ).

    CLEAR temp5.
    INSERT `Dock 1` INTO TABLE temp5.
    INSERT `Dock 2` INTO TABLE temp5.
    INSERT `Dock 3` INTO TABLE temp5.
    INSERT `Dock 4` INTO TABLE temp5.
    CLEAR temp8.
    temp9-label = `Inbound`.
    temp9-color = `#107e3e`.
    CLEAR temp20.
    temp21-row = `Dock 1`.
    temp21-from = 6.
    temp21-to = 8.
    INSERT temp21 INTO TABLE temp20.
    temp21-row = `Dock 1`.
    temp21-from = 13.
    temp21-to = '14.5'.
    INSERT temp21 INTO TABLE temp20.
    temp21-row = `Dock 2`.
    temp21-from = 7.
    temp21-to = '9.5'.
    INSERT temp21 INTO TABLE temp20.
    temp21-row = `Dock 3`.
    temp21-from = 10 + lv_run.
    temp21-to = 12 + lv_run.
    INSERT temp21 INTO TABLE temp20.
    temp21-row = `Dock 4`.
    temp21-from = '6.5'.
    temp21-to = '7.5'.
    INSERT temp21 INTO TABLE temp20.
    temp9-spans = temp20.
    INSERT temp9 INTO TABLE temp8.
    temp9-label = `Outbound`.
    temp9-color = `#0a6ed1`.
    CLEAR temp22.
    temp23-row = `Dock 1`.
    temp23-from = 9.
    temp23-to = 11.
    INSERT temp23 INTO TABLE temp22.
    temp23-row = `Dock 2`.
    temp23-from = 12.
    temp23-to = 14.
    INSERT temp23 INTO TABLE temp22.
    temp23-row = `Dock 3`.
    temp23-from = 14 + lv_run.
    temp23-to = 16 + lv_run.
    INSERT temp23 INTO TABLE temp22.
    temp23-row = `Dock 4`.
    temp23-from = 8.
    temp23-to = '10.5'.
    INSERT temp23 INTO TABLE temp22.
    temp9-spans = temp22.
    INSERT temp9 INTO TABLE temp8.
    s_timeline = /z2ui5/cl_cci_chartjs_cfg=>timeline(
        rows     = temp5
        series   = temp8
        axis_min = 6
        axis_max = 18 ).

  ENDMETHOD.

  METHOD chart.

    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    box = view->ele( `VBox`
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

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA flex TYPE REF TO /z2ui5/cl_ui5_view_builder.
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
                  v = `abap2UI5 - Chart.js configs` ).

    page->ele( `headerContent`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Update data`
            )->a( n = `press`
                  v = client->_event( `UPDATE` ) ).

    flex = page->ele( `FlexBox`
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
