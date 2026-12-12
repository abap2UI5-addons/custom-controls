"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Chart.js finance and quality demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_36</em>
"!
"! Six charts of controlling and quality, each built with
"! z2ui5_cl_cci_chartjs_cfg from a typed table: the bridge from the planned
"! to the actual profit as a waterfall (waterfall( ), labelled by the
"! datalabels plugin), the fill weight of a packaging line as a control
"! chart with one sample out of control (control_chart( ), annotation), the
"! defect types as a Pareto chart (pareto( ), annotation), a project as a
"! burn-down chart (burn_down( )), the fill weight per batch as box plots -
"! or violins (box_plot( ), plugin boxplot) - and the sales pipeline from
"! the lead to the order as a funnel (funnel( ), plugin funnel).
"! <em>Box / violin</em> switches the spread between the two.
"!
"! The numbers are made up.
CLASS /z2ui5/cl_cci_sample_36 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA s_bridge   TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_control  TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_pareto   TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_burndown TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_spread   TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_funnel   TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA mv_violin TYPE abap_bool.

    METHODS view_display.
    METHODS on_event.
    METHODS charts_build.
    METHODS spread_build.

    "! one chart with its title
    METHODS chart
      IMPORTING
        view    TYPE REF TO /z2ui5/cl_ui5_view_builder
        config  TYPE string
        title   TYPE string
        plugins TYPE string OPTIONAL.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_36 IMPLEMENTATION.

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
      DATA temp1 TYPE xsdboolean.

    IF client->get( )-event = `SPREAD`.
      temp1 = boolc( mv_violin = abap_false ).
      mv_violin = temp1.
      spread_build( ).
    ENDIF.

  ENDMETHOD.

  METHOD charts_build.

    " profit in thousand euros
    DATA temp1 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_step.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE string_table.
    DATA temp4 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp11 LIKE LINE OF temp4.
    DATA temp12 LIKE LINE OF temp4.
    DATA temp13 LIKE LINE OF temp4.
    DATA temp14 LIKE LINE OF temp4.
    DATA temp15 LIKE LINE OF temp4.
    DATA temp16 LIKE LINE OF temp4.
    DATA temp17 LIKE LINE OF temp4.
    DATA temp18 LIKE LINE OF temp4.
    DATA temp19 LIKE LINE OF temp4.
    DATA temp20 LIKE LINE OF temp4.
    DATA temp21 LIKE LINE OF temp4.
    DATA temp22 LIKE LINE OF temp4.
    DATA temp23 LIKE LINE OF temp4.
    DATA temp24 LIKE LINE OF temp4.
    DATA temp25 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_limits.
    DATA temp5 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_category.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_day.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp9 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_category.
    DATA temp10 LIKE LINE OF temp9.
    CLEAR temp1.
    CLEAR temp2.
    temp2-label = `Price`.
    temp2-value = 180.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-label = `Volume`.
    temp2-value = -95.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-label = `Mix`.
    temp2-value = 40.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-label = `Contribution`.
    temp2-total = abap_true.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-label = `Material`.
    temp2-value = -140.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-label = `Personnel`.
    temp2-value = -60.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-label = `Currency`.
    temp2-value = 25.
    INSERT temp2 INTO TABLE temp1.
    s_bridge = /z2ui5/cl_cci_chartjs_cfg=>waterfall(
        start_label = `Plan`
        start       = 1200
        steps       = temp1
        end_label   = `Actual` ).

    " grams per pack, target 500 - the limits from the qualification run
    CLEAR temp3.
    INSERT `06:00` INTO TABLE temp3.
    INSERT `06:30` INTO TABLE temp3.
    INSERT `07:00` INTO TABLE temp3.
    INSERT `07:30` INTO TABLE temp3.
    INSERT `08:00` INTO TABLE temp3.
    INSERT `08:30` INTO TABLE temp3.
    INSERT `09:00` INTO TABLE temp3.
    INSERT `09:30` INTO TABLE temp3.
    INSERT `10:00` INTO TABLE temp3.
    INSERT `10:30` INTO TABLE temp3.
    INSERT `11:00` INTO TABLE temp3.
    INSERT `11:30` INTO TABLE temp3.
    INSERT `12:00` INTO TABLE temp3.
    INSERT `12:30` INTO TABLE temp3.
    CLEAR temp4.
    temp11 = '500.4'.
    INSERT temp11 INTO TABLE temp4.
    temp12 = '499.1'.
    INSERT temp12 INTO TABLE temp4.
    temp13 = '501.2'.
    INSERT temp13 INTO TABLE temp4.
    temp14 = '500.0'.
    INSERT temp14 INTO TABLE temp4.
    temp15 = '498.7'.
    INSERT temp15 INTO TABLE temp4.
    temp16 = '500.9'.
    INSERT temp16 INTO TABLE temp4.
    temp17 = '501.6'.
    INSERT temp17 INTO TABLE temp4.
    temp18 = '499.5'.
    INSERT temp18 INTO TABLE temp4.
    temp19 = '504.1'.
    INSERT temp19 INTO TABLE temp4.
    temp20 = '500.3'.
    INSERT temp20 INTO TABLE temp4.
    temp21 = '499.8'.
    INSERT temp21 INTO TABLE temp4.
    temp22 = '498.9'.
    INSERT temp22 INTO TABLE temp4.
    temp23 = '500.6'.
    INSERT temp23 INTO TABLE temp4.
    temp24 = '501.0'.
    INSERT temp24 INTO TABLE temp4.
    CLEAR temp25.
    temp25-center = 500.
    temp25-ucl = '503.0'.
    temp25-lcl = '497.0'.
    s_control = /z2ui5/cl_cci_chartjs_cfg=>control_chart(
        labels = temp3
        values = temp4
        limits = temp25
        label  = `Fill weight (g)` ).

    CLEAR temp5.
    temp6-label = `Seal leak`.
    temp6-value = 9.
    INSERT temp6 INTO TABLE temp5.
    temp6-label = `Scratch`.
    temp6-value = 46.
    INSERT temp6 INTO TABLE temp5.
    temp6-label = `Wrong colour`.
    temp6-value = 5.
    INSERT temp6 INTO TABLE temp5.
    temp6-label = `Dent`.
    temp6-value = 31.
    INSERT temp6 INTO TABLE temp5.
    temp6-label = `Label misprint`.
    temp6-value = 18.
    INSERT temp6 INTO TABLE temp5.
    temp6-label = `Other`.
    temp6-value = 4.
    INSERT temp6 INTO TABLE temp5.
    s_pareto = /z2ui5/cl_cci_chartjs_cfg=>pareto(
        items = temp5
        label = `Defects this month` ).

    CLEAR temp7.
    temp8-date = '20261123'.
    temp8-value = 312.
    INSERT temp8 INTO TABLE temp7.
    temp8-date = '20261124'.
    temp8-value = 296.
    INSERT temp8 INTO TABLE temp7.
    temp8-date = '20261125'.
    temp8-value = 290.
    INSERT temp8 INTO TABLE temp7.
    temp8-date = '20261126'.
    temp8-value = 271.
    INSERT temp8 INTO TABLE temp7.
    temp8-date = '20261127'.
    temp8-value = 262.
    INSERT temp8 INTO TABLE temp7.
    temp8-date = '20261130'.
    temp8-value = 240.
    INSERT temp8 INTO TABLE temp7.
    temp8-date = '20261201'.
    temp8-value = 232.
    INSERT temp8 INTO TABLE temp7.
    temp8-date = '20261202'.
    temp8-value = 205.
    INSERT temp8 INTO TABLE temp7.
    temp8-date = '20261203'.
    temp8-value = 188.
    INSERT temp8 INTO TABLE temp7.
    temp8-date = '20261204'.
    temp8-value = 176.
    INSERT temp8 INTO TABLE temp7.
    s_burndown = /z2ui5/cl_cci_chartjs_cfg=>burn_down(
        start  = '20261123'
        finish = '20261211'
        total  = 320
        actual = temp7 ).

    spread_build( ).

    CLEAR temp9.
    temp10-label = `Leads`.
    temp10-value = 1200.
    INSERT temp10 INTO TABLE temp9.
    temp10-label = `Qualified`.
    temp10-value = 640.
    INSERT temp10 INTO TABLE temp9.
    temp10-label = `Offers`.
    temp10-value = 310.
    INSERT temp10 INTO TABLE temp9.
    temp10-label = `Negotiation`.
    temp10-value = 140.
    INSERT temp10 INTO TABLE temp9.
    temp10-label = `Orders`.
    temp10-value = 87.
    INSERT temp10 INTO TABLE temp9.
    s_funnel = /z2ui5/cl_cci_chartjs_cfg=>funnel(
        temp9 ).

  ENDMETHOD.

  METHOD spread_build.

    " grams per pack, ten packs weighed per batch
    DATA temp11 TYPE string_table.
    DATA temp12 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_box_series.
    DATA temp13 LIKE LINE OF temp12.
    DATA temp26 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value_list.
    DATA temp1 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    DATA temp6 LIKE LINE OF temp1.
    DATA temp8 LIKE LINE OF temp1.
    DATA temp9 LIKE LINE OF temp1.
    DATA temp10 LIKE LINE OF temp1.
    DATA temp14 LIKE LINE OF temp1.
    DATA temp15 LIKE LINE OF temp1.
    DATA temp16 LIKE LINE OF temp1.
    DATA temp17 LIKE LINE OF temp1.
    DATA temp3 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp18 LIKE LINE OF temp3.
    DATA temp19 LIKE LINE OF temp3.
    DATA temp20 LIKE LINE OF temp3.
    DATA temp21 LIKE LINE OF temp3.
    DATA temp22 LIKE LINE OF temp3.
    DATA temp23 LIKE LINE OF temp3.
    DATA temp24 LIKE LINE OF temp3.
    DATA temp25 LIKE LINE OF temp3.
    DATA temp27 LIKE LINE OF temp3.
    DATA temp28 LIKE LINE OF temp3.
    DATA temp5 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp29 LIKE LINE OF temp5.
    DATA temp30 LIKE LINE OF temp5.
    DATA temp31 LIKE LINE OF temp5.
    DATA temp32 LIKE LINE OF temp5.
    DATA temp33 LIKE LINE OF temp5.
    DATA temp34 LIKE LINE OF temp5.
    DATA temp35 LIKE LINE OF temp5.
    DATA temp36 LIKE LINE OF temp5.
    DATA temp37 LIKE LINE OF temp5.
    DATA temp38 LIKE LINE OF temp5.
    DATA temp7 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp39 LIKE LINE OF temp7.
    DATA temp40 LIKE LINE OF temp7.
    DATA temp41 LIKE LINE OF temp7.
    DATA temp42 LIKE LINE OF temp7.
    DATA temp43 LIKE LINE OF temp7.
    DATA temp44 LIKE LINE OF temp7.
    DATA temp45 LIKE LINE OF temp7.
    DATA temp46 LIKE LINE OF temp7.
    DATA temp47 LIKE LINE OF temp7.
    DATA temp48 LIKE LINE OF temp7.
    CLEAR temp11.
    INSERT `Batch 4711` INTO TABLE temp11.
    INSERT `Batch 4712` INTO TABLE temp11.
    INSERT `Batch 4713` INTO TABLE temp11.
    INSERT `Batch 4714` INTO TABLE temp11.
    CLEAR temp12.
    temp13-label = `Fill weight (g)`.
    temp13-color = `#0a6ed1`.
    CLEAR temp26.
    CLEAR temp1.
    temp2 = '500.2'.
    INSERT temp2 INTO TABLE temp1.
    temp4 = '499.8'.
    INSERT temp4 INTO TABLE temp1.
    temp6 = '500.9'.
    INSERT temp6 INTO TABLE temp1.
    temp8 = '501.1'.
    INSERT temp8 INTO TABLE temp1.
    temp9 = '499.5'.
    INSERT temp9 INTO TABLE temp1.
    temp10 = '500.4'.
    INSERT temp10 INTO TABLE temp1.
    temp14 = '500.0'.
    INSERT temp14 INTO TABLE temp1.
    temp15 = '498.9'.
    INSERT temp15 INTO TABLE temp1.
    temp16 = '500.6'.
    INSERT temp16 INTO TABLE temp1.
    temp17 = '501.4'.
    INSERT temp17 INTO TABLE temp1.
    INSERT temp1 INTO TABLE temp26.
    CLEAR temp3.
    temp18 = '501.5'.
    INSERT temp18 INTO TABLE temp3.
    temp19 = '502.0'.
    INSERT temp19 INTO TABLE temp3.
    temp20 = '500.8'.
    INSERT temp20 INTO TABLE temp3.
    temp21 = '501.9'.
    INSERT temp21 INTO TABLE temp3.
    temp22 = '502.4'.
    INSERT temp22 INTO TABLE temp3.
    temp23 = '501.1'.
    INSERT temp23 INTO TABLE temp3.
    temp24 = '501.7'.
    INSERT temp24 INTO TABLE temp3.
    temp25 = '502.9'.
    INSERT temp25 INTO TABLE temp3.
    temp27 = '501.3'.
    INSERT temp27 INTO TABLE temp3.
    temp28 = '500.9'.
    INSERT temp28 INTO TABLE temp3.
    INSERT temp3 INTO TABLE temp26.
    CLEAR temp5.
    temp29 = '499.0'.
    INSERT temp29 INTO TABLE temp5.
    temp30 = '500.5'.
    INSERT temp30 INTO TABLE temp5.
    temp31 = '498.2'.
    INSERT temp31 INTO TABLE temp5.
    temp32 = '501.8'.
    INSERT temp32 INTO TABLE temp5.
    temp33 = '497.9'.
    INSERT temp33 INTO TABLE temp5.
    temp34 = '500.1'.
    INSERT temp34 INTO TABLE temp5.
    temp35 = '502.3'.
    INSERT temp35 INTO TABLE temp5.
    temp36 = '499.4'.
    INSERT temp36 INTO TABLE temp5.
    temp37 = '498.8'.
    INSERT temp37 INTO TABLE temp5.
    temp38 = '504.1'.
    INSERT temp38 INTO TABLE temp5.
    INSERT temp5 INTO TABLE temp26.
    CLEAR temp7.
    temp39 = '500.1'.
    INSERT temp39 INTO TABLE temp7.
    temp40 = '500.3'.
    INSERT temp40 INTO TABLE temp7.
    temp41 = '499.9'.
    INSERT temp41 INTO TABLE temp7.
    temp42 = '500.0'.
    INSERT temp42 INTO TABLE temp7.
    temp43 = '500.4'.
    INSERT temp43 INTO TABLE temp7.
    temp44 = '499.7'.
    INSERT temp44 INTO TABLE temp7.
    temp45 = '500.2'.
    INSERT temp45 INTO TABLE temp7.
    temp46 = '500.6'.
    INSERT temp46 INTO TABLE temp7.
    temp47 = '499.8'.
    INSERT temp47 INTO TABLE temp7.
    temp48 = '500.0'.
    INSERT temp48 INTO TABLE temp7.
    INSERT temp7 INTO TABLE temp26.
    temp13-lists = temp26.
    INSERT temp13 INTO TABLE temp12.
    s_spread = /z2ui5/cl_cci_chartjs_cfg=>box_plot(
        labels = temp11
        series = temp12
        violin = mv_violin ).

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
                  v = `abap2UI5 - Chart.js finance and quality` ).

    page->ele( `headerContent`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Box / violin`
            )->a( n = `press`
                  v = client->_event( `SPREAD` ) ).

    flex = page->ele( `FlexBox`
        )->a( n = `wrap`
              v = `Wrap` ).

    chart( view    = flex
           config  = client->_bind( val          = s_bridge
                                    omit_initial = abap_true )
           title   = `Profit bridge, plan to actual (k EUR)`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-datalabels ).
    chart( view    = flex
           config  = client->_bind( val          = s_control
                                    omit_initial = abap_true )
           title   = `Fill weight of line 3 - control chart`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-annotation ).
    chart( view    = flex
           config  = client->_bind( val          = s_pareto
                                    omit_initial = abap_true )
           title   = `Defect types - Pareto`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-annotation ).
    chart( view   = flex
           config = client->_bind( val          = s_burndown
                                   omit_initial = abap_true )
           title  = `Project burn-down (hours)` ).
    chart( view    = flex
           config  = client->_bind( val          = s_spread
                                    omit_initial = abap_true )
           title   = `Fill weight per batch`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-boxplot ).
    chart( view    = flex
           config  = client->_bind( val          = s_funnel
                                    omit_initial = abap_true )
           title   = `Sales pipeline`
           plugins = |{ /z2ui5/cl_cci_chartjs=>cs_plugin-funnel },{ /z2ui5/cl_cci_chartjs=>cs_plugin-datalabels }| ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
