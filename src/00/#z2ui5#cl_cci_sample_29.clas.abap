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

    IF client->check_on_init( ) IS NOT INITIAL.
      charts_build( ).
      info = `Click a flow, a bin, a day, a country or a warehouse.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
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

    DATA temp1 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_flow.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp11 TYPE /z2ui5/cl_cci_chartjs=>ty_node_t.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp3 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_tree_item.
    DATA temp4 LIKE LINE OF temp3.
      DATA lv_weekday TYPE i.
      DATA temp5 TYPE i.
        DATA temp13 TYPE i.
      DATA lv_value LIKE temp5.
      DATA temp6 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_day.
    DATA temp7 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_country.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp9 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_place.
    DATA temp10 LIKE LINE OF temp9.
    CLEAR temp1.
    temp2-from = `HAM`.
    temp2-to = `DC North`.
    temp2-value = 420.
    INSERT temp2 INTO TABLE temp1.
    temp2-from = `HAM`.
    temp2-to = `DC South`.
    temp2-value = 160.
    INSERT temp2 INTO TABLE temp1.
    temp2-from = `MUC`.
    temp2-to = `DC South`.
    temp2-value = 380.
    INSERT temp2 INTO TABLE temp1.
    temp2-from = `MUC`.
    temp2-to = `DC North`.
    temp2-value = 90.
    INSERT temp2 INTO TABLE temp1.
    temp2-from = `DC North`.
    temp2-to = `Scandinavia`.
    temp2-value = 230.
    INSERT temp2 INTO TABLE temp1.
    temp2-from = `DC North`.
    temp2-to = `Benelux`.
    temp2-value = 280.
    INSERT temp2 INTO TABLE temp1.
    temp2-from = `DC South`.
    temp2-to = `Alps`.
    temp2-value = 310.
    INSERT temp2 INTO TABLE temp1.
    temp2-from = `DC South`.
    temp2-to = `Italy`.
    temp2-value = 230.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp11.
    temp12-key = `HAM`.
    temp12-text = `Plant Hamburg`.
    temp12-color = `#0a6ed1`.
    INSERT temp12 INTO TABLE temp11.
    temp12-key = `MUC`.
    temp12-text = `Plant Munich`.
    temp12-color = `#e9730c`.
    INSERT temp12 INTO TABLE temp11.
    s_sankey = /z2ui5/cl_cci_chartjs_cfg=>sankey(
        flows = temp1
        nodes = temp11 ).

    CLEAR temp3.
    CLEAR temp4.
    temp4-group = `Hall 1`.
    temp4-name = `A-01`.
    temp4-value = 420.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-group = `Hall 1`.
    temp4-name = `A-02`.
    temp4-value = 260.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-group = `Hall 1`.
    temp4-name = `A-03`.
    temp4-value = 130.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-group = `Hall 2`.
    temp4-name = `B-01`.
    temp4-value = 380.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-group = `Hall 2`.
    temp4-name = `B-02`.
    temp4-value = 90.
    temp4-color = `#bb0000`.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-group = `Cold store`.
    temp4-name = `C-01`.
    temp4-value = 210.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-group = `Cold store`.
    temp4-name = `C-02`.
    temp4-value = 150.
    INSERT temp4 INTO TABLE temp3.
    s_treemap = /z2ui5/cl_cci_chartjs_cfg=>treemap(
        temp3 ).

    " a quarter of picks: quiet weekends, busy Mondays, a wave in November
    DO 13 * 7 TIMES.
      lv_weekday = ( sy-index - 1 ) MOD 7.
      IF lv_weekday >= 5.
        temp5 = ( sy-index * 7 ) MOD 11.
      ELSE.
        IF lv_weekday = 0.
          temp13 = 25.
        ELSE.
          temp13 = 0.
        ENDIF.
        temp5 = 40 + ( sy-index * 37 ) MOD 45 + temp13.
      ENDIF.
      lv_value = temp5.
      IF lv_date+4(2) = `11`.
        lv_value = lv_value + 30.
      ENDIF.
      CLEAR temp6.
      temp6-date = lv_date.
      temp6-value = lv_value.
      INSERT temp6 INTO TABLE lt_day.
      lv_date = lv_date + 1.
    ENDDO.
    s_calendar = /z2ui5/cl_cci_chartjs_cfg=>calendar_heatmap( days  = lt_day
                                                             color = `#107e3e` ).

    CLEAR temp7.
    temp8-code = `DE`.
    temp8-value = 1250.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `FR`.
    temp8-value = 860.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `PL`.
    temp8-value = 540.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `IT`.
    temp8-value = 610.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `ES`.
    temp8-value = 380.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `GB`.
    temp8-value = 720.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `US`.
    temp8-value = 1480.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `CA`.
    temp8-value = 310.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `BR`.
    temp8-value = 420.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `CN`.
    temp8-value = 990.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `IN`.
    temp8-value = 270.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `AU`.
    temp8-value = 190.
    INSERT temp8 INTO TABLE temp7.
    temp8-code = `ZA`.
    temp8-value = 120.
    INSERT temp8 INTO TABLE temp7.
    s_sales = /z2ui5/cl_cci_chartjs_cfg=>geo_choropleth(
        values = temp7
        label  = `Sales (kEUR)` ).

    CLEAR temp9.
    temp10-key = `HAM`.
    temp10-name = `Hamburg`.
    temp10-latitude = '53.55'.
    temp10-longitude = '9.99'.
    temp10-value = 420.
    INSERT temp10 INTO TABLE temp9.
    temp10-key = `MUC`.
    temp10-name = `Munich`.
    temp10-latitude = '48.14'.
    temp10-longitude = '11.58'.
    temp10-value = 380.
    INSERT temp10 INTO TABLE temp9.
    temp10-key = `CHI`.
    temp10-name = `Chicago`.
    temp10-latitude = '41.88'.
    temp10-longitude = '-87.63'.
    temp10-value = 520.
    INSERT temp10 INTO TABLE temp9.
    temp10-key = `SAO`.
    temp10-name = `Sao Paulo`.
    temp10-latitude = '-23.55'.
    temp10-longitude = '-46.63'.
    temp10-value = 210.
    INSERT temp10 INTO TABLE temp9.
    temp10-key = `SHA`.
    temp10-name = `Shanghai`.
    temp10-latitude = '31.23'.
    temp10-longitude = '121.47'.
    temp10-value = 610.
    INSERT temp10 INTO TABLE temp9.
    temp10-key = `SYD`.
    temp10-name = `Sydney`.
    temp10-latitude = '-33.87'.
    temp10-longitude = '151.21'.
    temp10-value = 140.
    INSERT temp10 INTO TABLE temp9.
    s_bubbles = /z2ui5/cl_cci_chartjs_cfg=>geo_bubbles(
        points = temp9
        label  = `Stock (pallets)`
        color  = `#e9730c` ).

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
                  v = `abap2UI5 - Chart.js plugins` ).

    page->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    flex = page->ele( `FlexBox`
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

    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp11 TYPE string_table.
    box = view->ele( `VBox`
                    )->a( n = `class`
                          v = `sapUiSmallMargin`
                    )->tag( `Title`
                        )->a( n = `text`
                              v = title
                        )->a( n = `level`
                              v = `H4` ).

    CLEAR temp11.
    INSERT title INTO TABLE temp11.
    INSERT `${$parameters>/label}` INTO TABLE temp11.
    /z2ui5/cl_cci_chartjs=>render(
        view         = box
        config       = config
        plugins      = plugins
        width        = width
        height       = `300px`
        elementpress = client->_event( val   = `PRESS`
                                       t_arg = temp11 ) ).

  ENDMETHOD.

ENDCLASS.
