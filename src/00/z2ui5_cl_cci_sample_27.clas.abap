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
CLASS z2ui5_cl_cci_sample_27 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA s_queue    TYPE z2ui5_cl_cci_chartjs=>ty_chart.
    DATA s_stock    TYPE z2ui5_cl_cci_chartjs=>ty_chart.
    DATA s_timeline TYPE z2ui5_cl_cci_chartjs=>ty_chart.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.
    DATA mv_run TYPE i.

    METHODS view_display.
    METHODS on_event.
    METHODS charts_build.

    "! one chart with its title
    METHODS chart
      IMPORTING
        view    TYPE REF TO z2ui5_cl_ui5_view_builder
        config  TYPE string
        title   TYPE string
        plugins TYPE string OPTIONAL.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_cci_sample_27 IMPLEMENTATION.

  METHOD z2ui5_if_app~main.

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
    DATA temp2 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_series.
    DATA temp4 LIKE LINE OF temp2.
    DATA temp10 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp11 LIKE LINE OF temp10.
    DATA temp13 LIKE LINE OF temp10.
    DATA temp12 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp15 LIKE LINE OF temp12.
    DATA temp14 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp17 LIKE LINE OF temp14.
    DATA temp3 TYPE string_table.
    DATA temp6 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_series.
    DATA temp7 LIKE LINE OF temp6.
    DATA temp16 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp24 LIKE LINE OF temp16.
    DATA temp25 LIKE LINE OF temp16.
    DATA temp18 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_series.
    DATA temp19 LIKE LINE OF temp18.
    DATA temp26 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp27 LIKE LINE OF temp26.
    DATA temp28 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp29 LIKE LINE OF temp28.
    DATA temp30 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_threshold.
    DATA temp31 LIKE LINE OF temp30.
    DATA temp5 TYPE string_table.
    DATA temp8 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_span_series.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp20 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_span.
    DATA temp21 LIKE LINE OF temp20.
    DATA temp22 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_span.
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
    INSERT 9 INTO TABLE temp10.
    temp13 = 10 - lv_run.
    INSERT temp13 INTO TABLE temp10.
    temp4-values = temp10.
    INSERT temp4 INTO TABLE temp2.
    temp4-label = `15 to 60 min`.
    temp4-color = `#e9730c`.
    CLEAR temp12.
    INSERT 6 INTO TABLE temp12.
    temp15 = 7 + lv_run.
    INSERT temp15 INTO TABLE temp12.
    INSERT 8 INTO TABLE temp12.
    temp4-values = temp12.
    INSERT temp4 INTO TABLE temp2.
    temp4-label = `over 60 min`.
    temp4-color = `#bb0000`.
    CLEAR temp14.
    INSERT 4 INTO TABLE temp14.
    INSERT 5 INTO TABLE temp14.
    temp17 = 6 + lv_run.
    INSERT temp17 INTO TABLE temp14.
    temp4-values = temp14.
    INSERT temp4 INTO TABLE temp2.
    s_queue = z2ui5_cl_cci_chartjs_cfg=>stacked_bar(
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
    INSERT 720 INTO TABLE temp16.
    INSERT 780 INTO TABLE temp16.
    temp24 = 850 + lv_run * 20.
    INSERT temp24 INTO TABLE temp16.
    INSERT 910 INTO TABLE temp16.
    temp25 = 940 - lv_run * 30.
    INSERT temp25 INTO TABLE temp16.
    INSERT 880 INTO TABLE temp16.
    temp7-values = temp16.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp18.
    temp19-label = `Goods receipt`.
    temp19-color = `#107e3e`.
    CLEAR temp26.
    INSERT 120 INTO TABLE temp26.
    INSERT 140 INTO TABLE temp26.
    INSERT 150 INTO TABLE temp26.
    temp27 = 130 + lv_run * 10.
    INSERT temp27 INTO TABLE temp26.
    INSERT 90 INTO TABLE temp26.
    INSERT 20 INTO TABLE temp26.
    temp19-values = temp26.
    INSERT temp19 INTO TABLE temp18.
    temp19-label = `Goods issue`.
    temp19-color = `#6a6d70`.
    CLEAR temp28.
    INSERT 60 INTO TABLE temp28.
    INSERT 70 INTO TABLE temp28.
    INSERT 90 INTO TABLE temp28.
    INSERT 100 INTO TABLE temp28.
    temp29 = 150 - lv_run * 10.
    INSERT temp29 INTO TABLE temp28.
    INSERT 80 INTO TABLE temp28.
    temp19-values = temp28.
    INSERT temp19 INTO TABLE temp18.
    CLEAR temp30.
    temp31-value = 900.
    temp31-label = `Capacity 900`.
    temp31-color = `#bb0000`.
    INSERT temp31 INTO TABLE temp30.
    s_stock = z2ui5_cl_cci_chartjs_cfg=>bar_line(
        labels     = temp3
        lines      = temp6
        bars       = temp18
        thresholds = temp30 ).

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
    s_timeline = z2ui5_cl_cci_chartjs_cfg=>timeline(
        rows     = temp5
        series   = temp8
        axis_min = 6
        axis_max = 18 ).

  ENDMETHOD.

  METHOD chart.

    DATA box TYPE REF TO z2ui5_cl_ui5_view_builder.
    box = view->ele( `VBox`
                    )->a( n = `class`
                          v = `sapUiSmallMargin`
                    )->tag( `Title`
                        )->a( n = `text`
                              v = title
                        )->a( n = `level`
                              v = `H4` ).

    z2ui5_cl_cci_chartjs=>render(
        view    = box
        config  = config
        plugins = plugins
        width   = `480px`
        height  = `300px` ).

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA root TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA page TYPE REF TO z2ui5_cl_ui5_view_builder.
    DATA flex TYPE REF TO z2ui5_cl_ui5_view_builder.
    view = z2ui5_cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc` ).

    z2ui5_cl_cci=>xmlns( root ).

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
           plugins = z2ui5_cl_cci_chartjs=>cs_plugin-annotation ).
    chart( view   = flex
           config = client->_bind( val          = s_timeline
                                   omit_initial = abap_true )
           title  = `Docks today, by the hour` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
