"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Chart.js plugins demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_29</em>
"!
"! The chart types of four Chart.js plugins, each built with
"! z2ui5_cl_cci_chartjs_cfg from a typed table: the goods from the plants
"! through the distribution centres to the regions as a sankey (plugin
"! sankey), the stock by hall and bin as a treemap (treemap), the picks of
"! a quarter as a calendar heatmap (matrix), the sales by country as a
"! choropleth and the warehouses as bubbles on the world map (geo - the
"! world atlas ships with the plugin, nothing is loaded from elsewhere).
"! A click on a country, a day, a bin or a flow arrives in ABAP with its key.
"!
"! The numbers are made up.
CLASS /z2ui5/cl_cci_sample_29 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA s_sankey   TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_treemap  TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_calendar TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_sales    TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA s_bubbles  TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA info       TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS charts_build.

    "! one chart with its title
    METHODS chart
      IMPORTING
        view    TYPE REF TO /z2ui5/cl_ui5_view_builder
        config  TYPE string
        title   TYPE string
        plugins TYPE string
        width   TYPE string DEFAULT `480px`.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_29 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      charts_build( ).
      info = `Click a flow, a bin, a day, a country or a warehouse.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    IF client->get( )-event = `PRESS`.
      info = |{ client->get_event_arg( ) }: { client->get_event_arg( 2 ) }|.
    ENDIF.

  ENDMETHOD.

  METHOD charts_build.

    DATA lt_day  TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_day.
    DATA lv_date TYPE d VALUE '20260907'.

    s_sankey = /z2ui5/cl_cci_chartjs_cfg=>sankey(
        flows = VALUE #( ( from = `HAM` to = `DC North` value = 420 )
                         ( from = `HAM` to = `DC South` value = 160 )
                         ( from = `MUC` to = `DC South` value = 380 )
                         ( from = `MUC` to = `DC North` value = 90 )
                         ( from = `DC North` to = `Scandinavia` value = 230 )
                         ( from = `DC North` to = `Benelux` value = 280 )
                         ( from = `DC South` to = `Alps` value = 310 )
                         ( from = `DC South` to = `Italy` value = 230 ) )
        nodes = VALUE #( ( key = `HAM` text = `Plant Hamburg` color = `#0a6ed1` )
                         ( key = `MUC` text = `Plant Munich` color = `#e9730c` ) ) ).

    s_treemap = /z2ui5/cl_cci_chartjs_cfg=>treemap(
        VALUE #( ( group = `Hall 1` name = `A-01` value = 420 )
                 ( group = `Hall 1` name = `A-02` value = 260 )
                 ( group = `Hall 1` name = `A-03` value = 130 )
                 ( group = `Hall 2` name = `B-01` value = 380 )
                 ( group = `Hall 2` name = `B-02` value = 90 color = `#bb0000` )
                 ( group = `Cold store` name = `C-01` value = 210 )
                 ( group = `Cold store` name = `C-02` value = 150 ) ) ).

    " a quarter of picks: quiet weekends, busy Mondays, a wave in November
    DO 13 * 7 TIMES.
      DATA(lv_weekday) = ( sy-index - 1 ) MOD 7.
      DATA(lv_value) = COND i( WHEN lv_weekday >= 5 THEN ( sy-index * 7 ) MOD 11
                               ELSE 40 + ( sy-index * 37 ) MOD 45 + COND i( WHEN lv_weekday = 0 THEN 25 ELSE 0 ) ).
      IF lv_date+4(2) = `11`.
        lv_value = lv_value + 30.
      ENDIF.
      INSERT VALUE #( date  = lv_date
                      value = lv_value ) INTO TABLE lt_day.
      lv_date = lv_date + 1.
    ENDDO.
    s_calendar = /z2ui5/cl_cci_chartjs_cfg=>calendar_heatmap( days  = lt_day
                                                             color = `#107e3e` ).

    s_sales = /z2ui5/cl_cci_chartjs_cfg=>geo_choropleth(
        values = VALUE #( ( code = `DE` value = 1250 )
                          ( code = `FR` value = 860 )
                          ( code = `PL` value = 540 )
                          ( code = `IT` value = 610 )
                          ( code = `ES` value = 380 )
                          ( code = `GB` value = 720 )
                          ( code = `US` value = 1480 )
                          ( code = `CA` value = 310 )
                          ( code = `BR` value = 420 )
                          ( code = `CN` value = 990 )
                          ( code = `IN` value = 270 )
                          ( code = `AU` value = 190 )
                          ( code = `ZA` value = 120 ) )
        label  = `Sales (kEUR)` ).

    s_bubbles = /z2ui5/cl_cci_chartjs_cfg=>geo_bubbles(
        points = VALUE #( ( key = `HAM` name = `Hamburg` latitude = '53.55' longitude = '9.99' value = 420 )
                          ( key = `MUC` name = `Munich` latitude = '48.14' longitude = '11.58' value = 380 )
                          ( key = `CHI` name = `Chicago` latitude = '41.88' longitude = '-87.63' value = 520 )
                          ( key = `SAO` name = `Sao Paulo` latitude = '-23.55' longitude = '-46.63' value = 210 )
                          ( key = `SHA` name = `Shanghai` latitude = '31.23' longitude = '121.47' value = 610 )
                          ( key = `SYD` name = `Sydney` latitude = '-33.87' longitude = '151.21' value = 140 ) )
        label  = `Stock (pallets)`
        color  = `#e9730c` ).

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
                  v = `abap2UI5 - Chart.js plugins` ).

    page->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    DATA(flex) = page->ele( `FlexBox`
        )->a( n = `wrap`
              v = `Wrap` ).

    chart( view    = flex
           config  = client->_bind( val          = s_sankey
                                    omit_initial = abap_true )
           title   = `Goods from the plants to the regions (sankey)`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-sankey ).
    chart( view    = flex
           config  = client->_bind( val          = s_treemap
                                    omit_initial = abap_true )
           title   = `Stock by hall and bin (treemap)`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-treemap ).
    chart( view    = flex
           config  = client->_bind( val          = s_calendar
                                    omit_initial = abap_true )
           title   = `Picks per day (matrix)`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-matrix
           width   = `720px` ).
    chart( view    = flex
           config  = client->_bind( val          = s_sales
                                    omit_initial = abap_true )
           title   = `Sales by country (geo, choropleth)`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-geo
           width   = `600px` ).
    chart( view    = flex
           config  = client->_bind( val          = s_bubbles
                                    omit_initial = abap_true )
           title   = `Warehouses (geo, bubbleMap)`
           plugins = /z2ui5/cl_cci_chartjs=>cs_plugin-geo
           width   = `600px` ).

    client->view_display( view->stringify( ) ).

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
        view         = box
        config       = config
        plugins      = plugins
        width        = width
        height       = `300px`
        elementpress = client->_event( val   = `PRESS`
                                       t_arg = VALUE #( ( title )
                                                        ( `${$parameters>/label}` ) ) ) ).

  ENDMETHOD.

ENDCLASS.
