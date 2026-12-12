CLASS ltcl_cfg DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    METHODS labels
      RETURNING
        VALUE(result) TYPE string_table.

    METHODS number_as_text FOR TESTING.
    METHODS stacked FOR TESTING.
    METHODS bars_lines_threshold FOR TESTING.
    METHODS timeline_spans FOR TESTING.
    METHODS timeline_axis_fitted FOR TESTING.
    METHODS sankey_flows FOR TESTING.
    METHODS treemap_items FOR TESTING.
    METHODS calendar_weeks FOR TESTING.
    METHODS calendar_empty FOR TESTING.
    METHODS choropleth_countries FOR TESTING.
    METHODS bubbles_places FOR TESTING.
    METHODS waterfall_bridge FOR TESTING.
    METHODS control_limits_computed FOR TESTING.
    METHODS control_chart_out_of_limits FOR TESTING.
    METHODS control_chart_given_limits FOR TESTING.
    METHODS pareto_sorted_cumulative FOR TESTING.
    METHODS burn_down_days FOR TESTING.
    METHODS box_plot_lists FOR TESTING.
    METHODS funnel_steps FOR TESTING.

ENDCLASS.


CLASS ltcl_cfg IMPLEMENTATION.

  METHOD labels.

    INSERT `Mon` INTO TABLE result.
    INSERT `Tue` INTO TABLE result.

  ENDMETHOD.

  METHOD number_as_text.

    cl_abap_unit_assert=>assert_equals( exp = `9.5`
                                        act = /z2ui5/cl_cci_chartjs_cfg=>number( '9.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `900`
                                        act = /z2ui5/cl_cci_chartjs_cfg=>number( 900 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = /z2ui5/cl_cci_chartjs_cfg=>number( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-3.25`
                                        act = /z2ui5/cl_cci_chartjs_cfg=>number( '-3.25' ) ).

  ENDMETHOD.

  METHOD stacked.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>stacked_bar(
        labels = labels( )
        series = VALUE #( ( label = `New` color = `#107e3e` values = VALUE #( ( CONV #( 8 ) ) ( CONV #( 9 ) ) ) )
                          ( label = `Old` values = VALUE #( ( CONV #( 4 ) ) ( CONV #( '5.5' ) ) ) ) )
        title  = `Tasks` ).

    cl_abap_unit_assert=>assert_equals( exp = `bar`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_chart-data-datasets ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `4` ) ( `5.5` ) )
                                        act = ls_chart-data-datasets[ 2 ]-data ).
    cl_abap_unit_assert=>assert_equals( exp = `#107e3e`
                                        act = ls_chart-data-datasets[ 1 ]-background_color ).
    cl_abap_unit_assert=>assert_true( ls_chart-options-scales-x-stacked ).
    cl_abap_unit_assert=>assert_true( ls_chart-options-scales-y-stacked ).
    cl_abap_unit_assert=>assert_equals( exp = `Tasks`
                                        act = ls_chart-options-plugins-title-text ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_chartjs=>cs_flag-false
                                        act = ls_chart-options-maintain_aspect_ratio ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-index_axis ).

  ENDMETHOD.

  METHOD bars_lines_threshold.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>bar_line(
        labels     = labels( )
        bars       = VALUE #( ( label = `Receipt` values = VALUE #( ( CONV #( 120 ) ) ( CONV #( 140 ) ) ) ) )
        lines      = VALUE #( ( label = `Stock` color = `#0a6ed1` values = VALUE #( ( CONV #( 720 ) ) ( CONV #( 780 ) ) ) ) )
        thresholds = VALUE #( ( value = 900 label = `Capacity` color = `#bb0000` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `line`
                                        act = ls_chart-data-datasets[ 1 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `#0a6ed1`
                                        act = ls_chart-data-datasets[ 1 ]-border_color ).
    cl_abap_unit_assert=>assert_initial( ls_chart-data-datasets[ 2 ]-type ).
    cl_abap_unit_assert=>assert_equals( exp = `line`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-type ).
    cl_abap_unit_assert=>assert_equals( exp = `900`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-y_min ).
    cl_abap_unit_assert=>assert_equals( exp = `900`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-y_max ).
    cl_abap_unit_assert=>assert_equals( exp = `Capacity`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-label-content ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-plugins-annotation-annotations-shape2 ).

  ENDMETHOD.

  METHOD timeline_spans.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>timeline(
        rows     = VALUE #( ( `Dock 1` ) ( `Dock 2` ) )
        series   = VALUE #( ( label = `Inbound`
                              spans = VALUE #( ( row = `Dock 1` from = 6 to = 8 )
                                               ( row = `Dock 1` from = 10 to = '12.5' ) ) ) )
        axis_min = 6
        axis_max = 18 ).

    cl_abap_unit_assert=>assert_equals( exp = `y`
                                        act = ls_chart-options-index_axis ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_chart-data-datasets[ 1 ]-data_span ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `10` ) ( `12.5` ) )
                                        act = ls_chart-data-datasets[ 1 ]-data_span[ 2 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = `Dock 1`
                                        act = ls_chart-data-datasets[ 1 ]-data_span[ 2 ]-y ).
    cl_abap_unit_assert=>assert_equals( exp = `6`
                                        act = ls_chart-options-scales-x-min ).
    cl_abap_unit_assert=>assert_equals( exp = `18`
                                        act = ls_chart-options-scales-x-max ).

  ENDMETHOD.

  METHOD timeline_axis_fitted.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>timeline( rows   = VALUE #( ( `Dock 1` ) )
                                                         series = VALUE #( ) ).

    cl_abap_unit_assert=>assert_initial( ls_chart-options-scales-x-min ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-scales-x-max ).

  ENDMETHOD.

  METHOD sankey_flows.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>sankey(
        flows = VALUE #( ( from = `Plant` to = `DC North` value = 120 )
                         ( from = `Plant` to = `DC South` value = '80.5' ) )
        nodes = VALUE #( ( key = `Plant` text = `Plant Hamburg` color = `#107e3e` ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `sankey`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_chart-data-datasets[ 1 ]-data_flow ) ).
    cl_abap_unit_assert=>assert_equals( exp = `80.5`
                                        act = ls_chart-data-datasets[ 1 ]-data_flow[ 2 ]-flow ).
    cl_abap_unit_assert=>assert_equals( exp = `Plant Hamburg`
                                        act = ls_chart-data-datasets[ 1 ]-nodes[ 1 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_chartjs=>cs_flag-false
                                        act = ls_chart-options-plugins-legend-display ).

  ENDMETHOD.

  METHOD treemap_items.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>treemap(
        items = VALUE #( ( group = `Hall 1` name = `A-01` value = 40 )
                         ( group = `Hall 2` name = `B-01` value = 15 color = `#bb0000` ) )
        title = `Stock` ).

    cl_abap_unit_assert=>assert_equals( exp = `treemap`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = `Hall 2`
                                        act = ls_chart-data-datasets[ 1 ]-tree[ 2 ]-group ).
    cl_abap_unit_assert=>assert_equals( exp = `40`
                                        act = ls_chart-data-datasets[ 1 ]-tree[ 1 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = `#bb0000`
                                        act = ls_chart-data-datasets[ 1 ]-tree[ 2 ]-color ).

  ENDMETHOD.

  METHOD calendar_weeks.

    " 2026-12-02 is a Wednesday, 2026-12-08 the Tuesday after
    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>calendar_heatmap(
        days  = VALUE #( ( date = '20261208' value = 3 )
                         ( date = '20261202' value = 5 )
                         ( date = '20261202' value = 2 ) )
        color = `#0a6ed1` ).

    DATA(lt_cell) = ls_chart-data-datasets[ 1 ]-data_matrix.
    cl_abap_unit_assert=>assert_equals( exp = `matrix`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lines( lt_cell ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `2026-11-30` ) ( `2026-12-07` ) )
                                        act = ls_chart-options-scales-x-labels ).
    " the two rows of one day are added up
    cl_abap_unit_assert=>assert_equals( exp = VALUE /z2ui5/cl_cci_chartjs=>ty_matrix_data( x = `2026-11-30`
                                                                                          y = `Wed`
                                                                                          v = `7`
                                                                                          d = `2026-12-02` )
                                        act = lt_cell[ 1 ] ).
    " a day without a row is a cell of 0
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = lt_cell[ 2 ]-v ).
    cl_abap_unit_assert=>assert_equals( exp = `Tue`
                                        act = lt_cell[ 7 ]-y ).
    cl_abap_unit_assert=>assert_equals( exp = `2026-12-07`
                                        act = lt_cell[ 7 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = `#0a6ed1`
                                        act = ls_chart-data-datasets[ 1 ]-value_color ).

  ENDMETHOD.

  METHOD calendar_empty.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>calendar_heatmap( VALUE #( ) ).

    cl_abap_unit_assert=>assert_initial( ls_chart-data-datasets[ 1 ]-data_matrix ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lines( ls_chart-options-scales-y-labels ) ).

  ENDMETHOD.

  METHOD choropleth_countries.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>geo_choropleth(
        values = VALUE #( ( code = `DE` value = 1250 )
                          ( code = `FR` value = '310.5' text = `France (estimate)` ) )
        label  = `Sales`
        scheme = `greens` ).

    cl_abap_unit_assert=>assert_equals( exp = `choropleth`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = `310.5`
                                        act = ls_chart-data-datasets[ 1 ]-data_geo[ 2 ]-value ).
    cl_abap_unit_assert=>assert_equals( exp = `France (estimate)`
                                        act = ls_chart-data-datasets[ 1 ]-data_geo[ 2 ]-description ).
    cl_abap_unit_assert=>assert_equals( exp = `greens`
                                        act = ls_chart-options-scales-color-interpolate ).
    cl_abap_unit_assert=>assert_equals( exp = `equalEarth`
                                        act = ls_chart-options-scales-projection-projection ).

  ENDMETHOD.

  METHOD waterfall_bridge.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>waterfall(
        start_label = `Plan`
        start       = 1000
        steps       = VALUE #( ( label = `Price` value = 120 )
                               ( label = `Volume` value = '-45.5' )
                               ( label = `Subtotal` total = abap_true )
                               ( label = `Cost` value = -80 ) )
        end_label   = `Actual`
        color_down  = `#aa0808` ).

    DATA(ls_dataset) = ls_chart-data-datasets[ 1 ].
    cl_abap_unit_assert=>assert_equals( exp = `bar`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Plan` ) ( `Price` ) ( `Volume` ) ( `Subtotal` ) ( `Cost` ) ( `Actual` ) )
                                        act = ls_chart-data-labels ).
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = lines( ls_dataset-data_span ) ).
    " the start from 0, a change from the running total, a subtotal from 0
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `0` ) ( `1000` ) )
                                        act = ls_dataset-data_span[ 1 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `1120` ) ( `1074.5` ) )
                                        act = ls_dataset-data_span[ 3 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `0` ) ( `1074.5` ) )
                                        act = ls_dataset-data_span[ 4 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `0` ) ( `994.5` ) )
                                        act = ls_dataset-data_span[ 6 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = `Cost`
                                        act = ls_dataset-data_span[ 5 ]-y ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `#0a6ed1` ) ( `#107e3e` ) ( `#aa0808` ) ( `#0a6ed1` ) ( `#aa0808` ) ( `#0a6ed1` ) )
        act = ls_dataset-background_color_t ).
    " upright: the pair is read for y, the label for x
    cl_abap_unit_assert=>assert_equals( exp = `y`
                                        act = ls_dataset-parsing-x_axis_key ).
    cl_abap_unit_assert=>assert_equals( exp = `x`
                                        act = ls_dataset-parsing-y_axis_key ).
    cl_abap_unit_assert=>assert_equals( exp = `auto`
                                        act = ls_dataset-datalabels-display ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-index_axis ).

  ENDMETHOD.

  METHOD control_limits_computed.

    " mean 10, sample standard deviation 2 (squares 4 + 4 + 0 + 4 + 4 over 4)
    DATA(ls_limits) = /z2ui5/cl_cci_chartjs_cfg=>control_limits( VALUE #( ( CONV #( 8 ) ) ( CONV #( 12 ) ) ( CONV #( 10 ) ) ( CONV #( 8 ) ) ( CONV #( 12 ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = 10
                                        act = ls_limits-center ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = ls_limits-sigma ).
    cl_abap_unit_assert=>assert_equals( exp = 16
                                        act = ls_limits-ucl ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = ls_limits-lcl ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_chartjs_cfg=>control_limits( VALUE #( ) ) ).

  ENDMETHOD.

  METHOD control_chart_out_of_limits.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>control_chart(
        labels = VALUE #( ( `1` ) ( `2` ) ( `3` ) ( `4` ) ( `5` ) )
        values = VALUE #( ( CONV #( 8 ) ) ( CONV #( 12 ) ) ( CONV #( 10 ) ) ( CONV #( 8 ) ) ( CONV #( 12 ) ) )
        limits = VALUE #( ucl = 11 lcl = 9 )
        label  = `Weight` ).

    DATA(ls_dataset) = ls_chart-data-datasets[ 1 ].
    cl_abap_unit_assert=>assert_equals( exp = `line`
                                        act = ls_chart-type ).
    " outside the given limits: 8 and 12 - the centre is the mean
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `#bb0000` ) ( `#bb0000` ) ( `#0a6ed1` ) ( `#bb0000` ) ( `#bb0000` ) )
        act = ls_dataset-point_background_color_t ).
    cl_abap_unit_assert=>assert_equals( exp = ls_dataset-point_background_color_t
                                        act = ls_dataset-point_border_color_t ).
    cl_abap_unit_assert=>assert_equals( exp = `10`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-y_min ).
    cl_abap_unit_assert=>assert_equals( exp = `CL 10`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-label-content ).
    cl_abap_unit_assert=>assert_equals( exp = `11`
                                        act = ls_chart-options-plugins-annotation-annotations-shape2-y_min ).
    cl_abap_unit_assert=>assert_equals( exp = `UCL 11`
                                        act = ls_chart-options-plugins-annotation-annotations-shape2-label-content ).
    cl_abap_unit_assert=>assert_equals( exp = `9`
                                        act = ls_chart-options-plugins-annotation-annotations-shape3-y_max ).
    cl_abap_unit_assert=>assert_equals( exp = `#bb0000`
                                        act = ls_chart-options-plugins-annotation-annotations-shape3-border_color ).
    " the limits inside the axis: a sixth of their distance as margin
    cl_abap_unit_assert=>assert_equals( exp = `8.67`
                                        act = ls_chart-options-scales-y-suggested_min ).
    cl_abap_unit_assert=>assert_equals( exp = `11.33`
                                        act = ls_chart-options-scales-y-suggested_max ).

  ENDMETHOD.

  METHOD control_chart_given_limits.

    " no limits given: mean +- 3 sigma, nothing outside
    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>control_chart( labels = labels( )
                                                              values = VALUE #( ( CONV #( 9 ) ) ( CONV #( 11 ) ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `10`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-y_min ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `#0a6ed1` ) ( `#0a6ed1` ) )
                                        act = ls_chart-data-datasets[ 1 ]-point_background_color_t ).
    " given ones with a centre of their own
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>control_chart( labels = labels( )
                                                        values = VALUE #( ( CONV #( 9 ) ) ( CONV #( 11 ) ) )
                                                        limits = VALUE #( center = '10.5' ucl = 12 lcl = 9 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `10.5`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-y_min ).

  ENDMETHOD.

  METHOD pareto_sorted_cumulative.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>pareto(
        items = VALUE #( ( label = `Scratch` value = 10 )
                         ( label = `Dent` value = 50 )
                         ( label = `Label` value = 25 )
                         ( label = `Other` value = 15 ) )
        label = `Defects` ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Dent` ) ( `Label` ) ( `Other` ) ( `Scratch` ) )
                                        act = ls_chart-data-labels ).
    DATA(ls_line) = ls_chart-data-datasets[ 1 ].
    DATA(ls_bars) = ls_chart-data-datasets[ 2 ].
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `50` ) ( `25` ) ( `15` ) ( `10` ) )
                                        act = ls_bars-data ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `50` ) ( `75` ) ( `90` ) ( `100` ) )
                                        act = ls_line-data ).
    cl_abap_unit_assert=>assert_equals( exp = `line`
                                        act = ls_line-type ).
    cl_abap_unit_assert=>assert_equals( exp = `y1`
                                        act = ls_line-y_axis_id ).
    cl_abap_unit_assert=>assert_equals( exp = `100`
                                        act = ls_chart-options-scales-y1-max ).
    cl_abap_unit_assert=>assert_equals( exp = `right`
                                        act = ls_chart-options-scales-y1-position ).
    DATA(ls_cutoff) = ls_chart-options-plugins-annotation-annotations-shape1.
    cl_abap_unit_assert=>assert_equals( exp = `y1`
                                        act = ls_cutoff-scaleid ).
    cl_abap_unit_assert=>assert_equals( exp = `80`
                                        act = ls_cutoff-value ).

    " no line across
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>pareto( items  = VALUE #( ( label = `A` value = 1 ) )
                                                 cutoff = 0 ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-plugins-annotation-annotations-shape1 ).

  ENDMETHOD.

  METHOD burn_down_days.

    " five days, 40 hours; counted on the first, second and fourth day
    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>burn_down(
        start  = '20261207'
        finish = '20261211'
        total  = 40
        actual = VALUE #( ( date = '20261207' value = 38 )
                          ( date = '20261208' value = 30 )
                          ( date = '20261210' value = 12 ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( ls_chart-data-labels ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2026-12-11`
                                        act = ls_chart-data-labels[ 5 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `40` ) ( `30` ) ( `20` ) ( `10` ) ( `0` ) )
                                        act = ls_chart-data-datasets[ 1 ]-data ).
    " the third day keeps the second's, the fifth is not drawn yet
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `38` ) ( `30` ) ( `30` ) ( `12` ) )
                                        act = ls_chart-data-datasets[ 2 ]-data ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE /z2ui5/cl_cci_chartjs=>ty_dash( ( 6 ) ( 6 ) )
                                        act = ls_chart-data-datasets[ 1 ]-border_dash ).

  ENDMETHOD.

  METHOD box_plot_lists.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>box_plot(
        labels = labels( )
        series = VALUE #( ( label = `Batch`
                            color = `#0a6ed1`
                            lists = VALUE #( ( VALUE #( ( CONV #( '499.5' ) ) ( CONV #( 501 ) ) ( CONV #( 500 ) ) ) )
                                             ( VALUE #( ( CONV #( 498 ) ) ( CONV #( 502 ) ) ) ) ) ) ) ).

    DATA(ls_dataset) = ls_chart-data-datasets[ 1 ].
    cl_abap_unit_assert=>assert_equals( exp = `boxplot`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_dataset-data_lists ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `499.5` ) ( `501` ) ( `500` ) )
                                        act = ls_dataset-data_lists[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = `#0a6ed180`
                                        act = ls_dataset-background_color ).
    " the axis: 498 to 502 and a tenth of that range on each side
    cl_abap_unit_assert=>assert_equals( exp = `497.6`
                                        act = ls_chart-options-scales-y-min ).
    cl_abap_unit_assert=>assert_equals( exp = `502.4`
                                        act = ls_chart-options-scales-y-max ).
    cl_abap_unit_assert=>assert_equals( exp = `#0a6ed1`
                                        act = ls_dataset-border_color ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_chartjs=>cs_flag-false
                                        act = ls_chart-options-plugins-legend-display ).

    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>box_plot( labels = labels( )
                                                   series = VALUE #( )
                                                   violin = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = `violin`
                                        act = ls_chart-type ).

  ENDMETHOD.

  METHOD funnel_steps.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>funnel( VALUE #( ( label = `Leads` value = 1200 )
                                                                ( label = `Offers` value = 300 )
                                                                ( label = `Orders` value = '87.5' ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `funnel`
                                        act = ls_chart-type ).
    " shares of the largest step - the plugin labels them in per cent
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `1` ) ( `0.25` ) ( `0.07` ) )
                                        act = ls_chart-data-datasets[ 1 ]-data ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `Leads (1200)` ) ( `Offers (300)` ) ( `Orders (87.5)` ) )
                                        act = ls_chart-data-labels ).
    " no colour given: the plugin's
    cl_abap_unit_assert=>assert_initial( ls_chart-data-datasets[ 1 ]-background_color_t ).

    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>funnel( VALUE #( ( label = `Leads` value = 10 color = `#0a6ed1` )
                                                          ( label = `Orders` value = 2 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `#0a6ed1` ) ( `#5899da` ) )
                                        act = ls_chart-data-datasets[ 1 ]-background_color_t ).

  ENDMETHOD.

  METHOD bubbles_places.

    DATA(ls_chart) = /z2ui5/cl_cci_chartjs_cfg=>geo_bubbles(
        VALUE #( ( key = `HAM` name = `Hamburg` latitude = '53.55' longitude = '9.99' value = 120 ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `bubbleMap`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE /z2ui5/cl_cci_chartjs=>ty_geo_data( key         = `HAM`
                                                                                       value       = `120`
                                                                                       latitude    = `53.55`
                                                                                       longitude   = `9.99`
                                                                                       description = `Hamburg` )
                                        act = ls_chart-data-datasets[ 1 ]-data_geo[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `4` ) ( `28` ) )
                                        act = ls_chart-options-scales-size-range ).

  ENDMETHOD.

ENDCLASS.
