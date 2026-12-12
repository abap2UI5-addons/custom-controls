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

    IF client->get( )-event = `SPREAD`.
      mv_violin = xsdbool( mv_violin = abap_false ).
      spread_build( ).
    ENDIF.

  ENDMETHOD.

  METHOD charts_build.

    " profit in thousand euros
    s_bridge = /z2ui5/cl_cci_chartjs_cfg=>waterfall(
        start_label = `Plan`
        start       = 1200
        steps       = VALUE #( ( label = `Price` value = 180 )
                               ( label = `Volume` value = -95 )
                               ( label = `Mix` value = 40 )
                               ( label = `Contribution` total = abap_true )
                               ( label = `Material` value = -140 )
                               ( label = `Personnel` value = -60 )
                               ( label = `Currency` value = 25 ) )
        end_label   = `Actual` ).

    " grams per pack, target 500 - the limits from the qualification run
    s_control = /z2ui5/cl_cci_chartjs_cfg=>control_chart(
        labels = VALUE #( ( `06:00` ) ( `06:30` ) ( `07:00` ) ( `07:30` ) ( `08:00` ) ( `08:30` ) ( `09:00` )
                          ( `09:30` ) ( `10:00` ) ( `10:30` ) ( `11:00` ) ( `11:30` ) ( `12:00` ) ( `12:30` ) )
        values = VALUE #( ( CONV #( '500.4' ) ) ( CONV #( '499.1' ) ) ( CONV #( '501.2' ) ) ( CONV #( '500.0' ) ) ( CONV #( '498.7' ) )
                          ( CONV #( '500.9' ) ) ( CONV #( '501.6' ) ) ( CONV #( '499.5' ) ) ( CONV #( '504.1' ) ) ( CONV #( '500.3' ) )
                          ( CONV #( '499.8' ) ) ( CONV #( '498.9' ) ) ( CONV #( '500.6' ) ) ( CONV #( '501.0' ) ) )
        limits = VALUE #( center = 500
                          ucl    = '503.0'
                          lcl    = '497.0' )
        label  = `Fill weight (g)` ).

    s_pareto = /z2ui5/cl_cci_chartjs_cfg=>pareto(
        items = VALUE #( ( label = `Seal leak` value = 9 )
                         ( label = `Scratch` value = 46 )
                         ( label = `Wrong colour` value = 5 )
                         ( label = `Dent` value = 31 )
                         ( label = `Label misprint` value = 18 )
                         ( label = `Other` value = 4 ) )
        label = `Defects this month` ).

    s_burndown = /z2ui5/cl_cci_chartjs_cfg=>burn_down(
        start  = '20261123'
        finish = '20261211'
        total  = 320
        actual = VALUE #( ( date = '20261123' value = 312 )
                          ( date = '20261124' value = 296 )
                          ( date = '20261125' value = 290 )
                          ( date = '20261126' value = 271 )
                          ( date = '20261127' value = 262 )
                          ( date = '20261130' value = 240 )
                          ( date = '20261201' value = 232 )
                          ( date = '20261202' value = 205 )
                          ( date = '20261203' value = 188 )
                          ( date = '20261204' value = 176 ) ) ).

    spread_build( ).

    s_funnel = /z2ui5/cl_cci_chartjs_cfg=>funnel(
        VALUE #( ( label = `Leads` value = 1200 )
                 ( label = `Qualified` value = 640 )
                 ( label = `Offers` value = 310 )
                 ( label = `Negotiation` value = 140 )
                 ( label = `Orders` value = 87 ) ) ).

  ENDMETHOD.

  METHOD spread_build.

    " grams per pack, ten packs weighed per batch
    s_spread = /z2ui5/cl_cci_chartjs_cfg=>box_plot(
        labels = VALUE #( ( `Batch 4711` ) ( `Batch 4712` ) ( `Batch 4713` ) ( `Batch 4714` ) )
        series = VALUE #( ( label = `Fill weight (g)`
                            color = `#0a6ed1`
                            lists = VALUE #(
                              ( VALUE #( ( CONV #( '500.2' ) ) ( CONV #( '499.8' ) ) ( CONV #( '500.9' ) ) ( CONV #( '501.1' ) ) ( CONV #( '499.5' ) )
                                         ( CONV #( '500.4' ) ) ( CONV #( '500.0' ) ) ( CONV #( '498.9' ) ) ( CONV #( '500.6' ) ) ( CONV #( '501.4' ) ) ) )
                              ( VALUE #( ( CONV #( '501.5' ) ) ( CONV #( '502.0' ) ) ( CONV #( '500.8' ) ) ( CONV #( '501.9' ) ) ( CONV #( '502.4' ) )
                                         ( CONV #( '501.1' ) ) ( CONV #( '501.7' ) ) ( CONV #( '502.9' ) ) ( CONV #( '501.3' ) ) ( CONV #( '500.9' ) ) ) )
                              ( VALUE #( ( CONV #( '499.0' ) ) ( CONV #( '500.5' ) ) ( CONV #( '498.2' ) ) ( CONV #( '501.8' ) ) ( CONV #( '497.9' ) )
                                         ( CONV #( '500.1' ) ) ( CONV #( '502.3' ) ) ( CONV #( '499.4' ) ) ( CONV #( '498.8' ) ) ( CONV #( '504.1' ) ) ) )
                              ( VALUE #( ( CONV #( '500.1' ) ) ( CONV #( '500.3' ) ) ( CONV #( '499.9' ) ) ( CONV #( '500.0' ) ) ( CONV #( '500.4' ) )
                                         ( CONV #( '499.7' ) ) ( CONV #( '500.2' ) ) ( CONV #( '500.6' ) ) ( CONV #( '499.8' ) ) ( CONV #( '500.0' ) ) ) ) ) ) )
        violin = mv_violin ).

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
                  v = `abap2UI5 - Chart.js finance and quality` ).

    page->ele( `headerContent`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Box / violin`
            )->a( n = `press`
                  v = client->_event( `SPREAD` ) ).

    DATA(flex) = page->ele( `FlexBox`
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
