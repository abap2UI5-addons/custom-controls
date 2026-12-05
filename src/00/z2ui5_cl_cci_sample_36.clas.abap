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
CLASS z2ui5_cl_cci_sample_36 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES z2ui5_if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA s_bridge   TYPE z2ui5_cl_cci_chartjs=>ty_chart.
    DATA s_control  TYPE z2ui5_cl_cci_chartjs=>ty_chart.
    DATA s_pareto   TYPE z2ui5_cl_cci_chartjs=>ty_chart.
    DATA s_burndown TYPE z2ui5_cl_cci_chartjs=>ty_chart.
    DATA s_spread   TYPE z2ui5_cl_cci_chartjs=>ty_chart.
    DATA s_funnel   TYPE z2ui5_cl_cci_chartjs=>ty_chart.

  PROTECTED SECTION.
    DATA client TYPE REF TO z2ui5_if_client.
    DATA mv_violin TYPE abap_bool.

    METHODS view_display.
    METHODS on_event.
    METHODS charts_build.
    METHODS spread_build.

    "! one chart with its title
    METHODS chart
      IMPORTING
        view    TYPE REF TO z2ui5_cl_ui5_view_builder
        config  TYPE string
        title   TYPE string
        plugins TYPE string OPTIONAL.

  PRIVATE SECTION.
ENDCLASS.


CLASS z2ui5_cl_cci_sample_36 IMPLEMENTATION.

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
      DATA temp1 TYPE xsdboolean.

    IF client->get( )-event = `SPREAD`.
      temp1 = boolc( mv_violin = abap_false ).
      mv_violin = temp1.
      spread_build( ).
    ENDIF.

  ENDMETHOD.

  METHOD charts_build.

    " profit in thousand euros
    DATA temp1 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_step.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 TYPE string_table.
    DATA temp4 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp11 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_s_limits.
    DATA temp5 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_category.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_day.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp9 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_category.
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
    s_bridge = z2ui5_cl_cci_chartjs_cfg=>waterfall(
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
    INSERT '500.4' INTO TABLE temp4.
    INSERT '499.1' INTO TABLE temp4.
    INSERT '501.2' INTO TABLE temp4.
    INSERT '500.0' INTO TABLE temp4.
    INSERT '498.7' INTO TABLE temp4.
    INSERT '500.9' INTO TABLE temp4.
    INSERT '501.6' INTO TABLE temp4.
    INSERT '499.5' INTO TABLE temp4.
    INSERT '504.1' INTO TABLE temp4.
    INSERT '500.3' INTO TABLE temp4.
    INSERT '499.8' INTO TABLE temp4.
    INSERT '498.9' INTO TABLE temp4.
    INSERT '500.6' INTO TABLE temp4.
    INSERT '501.0' INTO TABLE temp4.
    CLEAR temp11.
    temp11-center = 500.
    temp11-ucl = '503.0'.
    temp11-lcl = '497.0'.
    s_control = z2ui5_cl_cci_chartjs_cfg=>control_chart(
        labels = temp3
        values = temp4
        limits = temp11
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
    s_pareto = z2ui5_cl_cci_chartjs_cfg=>pareto(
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
    s_burndown = z2ui5_cl_cci_chartjs_cfg=>burn_down(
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
    s_funnel = z2ui5_cl_cci_chartjs_cfg=>funnel(
        temp9 ).

  ENDMETHOD.

  METHOD spread_build.

    " grams per pack, ten packs weighed per batch
    DATA temp11 TYPE string_table.
    DATA temp12 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_box_series.
    DATA temp13 LIKE LINE OF temp12.
    DATA temp14 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value_list.
    DATA temp1 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp3 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp5 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp7 TYPE z2ui5_cl_cci_chartjs_cfg=>ty_t_value.
    CLEAR temp11.
    INSERT `Batch 4711` INTO TABLE temp11.
    INSERT `Batch 4712` INTO TABLE temp11.
    INSERT `Batch 4713` INTO TABLE temp11.
    INSERT `Batch 4714` INTO TABLE temp11.
    CLEAR temp12.
    temp13-label = `Fill weight (g)`.
    temp13-color = `#0a6ed1`.
    CLEAR temp14.
    CLEAR temp1.
    INSERT '500.2' INTO TABLE temp1.
    INSERT '499.8' INTO TABLE temp1.
    INSERT '500.9' INTO TABLE temp1.
    INSERT '501.1' INTO TABLE temp1.
    INSERT '499.5' INTO TABLE temp1.
    INSERT '500.4' INTO TABLE temp1.
    INSERT '500.0' INTO TABLE temp1.
    INSERT '498.9' INTO TABLE temp1.
    INSERT '500.6' INTO TABLE temp1.
    INSERT '501.4' INTO TABLE temp1.
    INSERT temp1 INTO TABLE temp14.
    CLEAR temp3.
    INSERT '501.5' INTO TABLE temp3.
    INSERT '502.0' INTO TABLE temp3.
    INSERT '500.8' INTO TABLE temp3.
    INSERT '501.9' INTO TABLE temp3.
    INSERT '502.4' INTO TABLE temp3.
    INSERT '501.1' INTO TABLE temp3.
    INSERT '501.7' INTO TABLE temp3.
    INSERT '502.9' INTO TABLE temp3.
    INSERT '501.3' INTO TABLE temp3.
    INSERT '500.9' INTO TABLE temp3.
    INSERT temp3 INTO TABLE temp14.
    CLEAR temp5.
    INSERT '499.0' INTO TABLE temp5.
    INSERT '500.5' INTO TABLE temp5.
    INSERT '498.2' INTO TABLE temp5.
    INSERT '501.8' INTO TABLE temp5.
    INSERT '497.9' INTO TABLE temp5.
    INSERT '500.1' INTO TABLE temp5.
    INSERT '502.3' INTO TABLE temp5.
    INSERT '499.4' INTO TABLE temp5.
    INSERT '498.8' INTO TABLE temp5.
    INSERT '504.1' INTO TABLE temp5.
    INSERT temp5 INTO TABLE temp14.
    CLEAR temp7.
    INSERT '500.1' INTO TABLE temp7.
    INSERT '500.3' INTO TABLE temp7.
    INSERT '499.9' INTO TABLE temp7.
    INSERT '500.0' INTO TABLE temp7.
    INSERT '500.4' INTO TABLE temp7.
    INSERT '499.7' INTO TABLE temp7.
    INSERT '500.2' INTO TABLE temp7.
    INSERT '500.6' INTO TABLE temp7.
    INSERT '499.8' INTO TABLE temp7.
    INSERT '500.0' INTO TABLE temp7.
    INSERT temp7 INTO TABLE temp14.
    temp13-lists = temp14.
    INSERT temp13 INTO TABLE temp12.
    s_spread = z2ui5_cl_cci_chartjs_cfg=>box_plot(
        labels = temp11
        series = temp12
        violin = mv_violin ).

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
           plugins = z2ui5_cl_cci_chartjs=>cs_plugin-datalabels ).
    chart( view    = flex
           config  = client->_bind( val          = s_control
                                    omit_initial = abap_true )
           title   = `Fill weight of line 3 - control chart`
           plugins = z2ui5_cl_cci_chartjs=>cs_plugin-annotation ).
    chart( view    = flex
           config  = client->_bind( val          = s_pareto
                                    omit_initial = abap_true )
           title   = `Defect types - Pareto`
           plugins = z2ui5_cl_cci_chartjs=>cs_plugin-annotation ).
    chart( view   = flex
           config = client->_bind( val          = s_burndown
                                   omit_initial = abap_true )
           title  = `Project burn-down (hours)` ).
    chart( view    = flex
           config  = client->_bind( val          = s_spread
                                    omit_initial = abap_true )
           title   = `Fill weight per batch`
           plugins = z2ui5_cl_cci_chartjs=>cs_plugin-boxplot ).
    chart( view    = flex
           config  = client->_bind( val          = s_funnel
                                    omit_initial = abap_true )
           title   = `Sales pipeline`
           plugins = |{ z2ui5_cl_cci_chartjs=>cs_plugin-funnel },{ z2ui5_cl_cci_chartjs=>cs_plugin-datalabels }| ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
