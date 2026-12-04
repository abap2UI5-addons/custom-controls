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

ENDCLASS.


CLASS ltcl_cfg IMPLEMENTATION.

  METHOD labels.

    INSERT `Mon` INTO TABLE result.
    INSERT `Tue` INTO TABLE result.

  ENDMETHOD.

  METHOD number_as_text.

    cl_abap_unit_assert=>assert_equals( exp = `9.5`
                                        act = z2ui5_cl_cci_chartjs_cfg=>number( '9.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `900`
                                        act = z2ui5_cl_cci_chartjs_cfg=>number( 900 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = z2ui5_cl_cci_chartjs_cfg=>number( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `-3.25`
                                        act = z2ui5_cl_cci_chartjs_cfg=>number( '-3.25' ) ).

  ENDMETHOD.

  METHOD stacked.

    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>stacked_bar(
        labels = labels( )
        series = VALUE #( ( label = `New` color = `#107e3e` values = VALUE #( ( 8 ) ( 9 ) ) )
                          ( label = `Old` values = VALUE #( ( 4 ) ( '5.5' ) ) ) )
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
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_cci_chartjs=>cs_flag-false
                                        act = ls_chart-options-maintain_aspect_ratio ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-index_axis ).

  ENDMETHOD.

  METHOD bars_lines_threshold.

    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>bar_line(
        labels     = labels( )
        bars       = VALUE #( ( label = `Receipt` values = VALUE #( ( 120 ) ( 140 ) ) ) )
        lines      = VALUE #( ( label = `Stock` color = `#0a6ed1` values = VALUE #( ( 720 ) ( 780 ) ) ) )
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

    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>timeline(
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

    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>timeline( rows   = VALUE #( ( `Dock 1` ) )
                                                         series = VALUE #( ) ).

    cl_abap_unit_assert=>assert_initial( ls_chart-options-scales-x-min ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-scales-x-max ).

  ENDMETHOD.

  METHOD sankey_flows.

    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>sankey(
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
    cl_abap_unit_assert=>assert_equals( exp = z2ui5_cl_cci_chartjs=>cs_flag-false
                                        act = ls_chart-options-plugins-legend-display ).

  ENDMETHOD.

  METHOD treemap_items.

    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>treemap(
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
    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>calendar_heatmap(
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
    cl_abap_unit_assert=>assert_equals( exp = VALUE z2ui5_cl_cci_chartjs=>ty_matrix_data( x = `2026-11-30`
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

    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>calendar_heatmap( VALUE #( ) ).

    cl_abap_unit_assert=>assert_initial( ls_chart-data-datasets[ 1 ]-data_matrix ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lines( ls_chart-options-scales-y-labels ) ).

  ENDMETHOD.

  METHOD choropleth_countries.

    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>geo_choropleth(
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

  METHOD bubbles_places.

    DATA(ls_chart) = z2ui5_cl_cci_chartjs_cfg=>geo_bubbles(
        VALUE #( ( key = `HAM` name = `Hamburg` latitude = '53.55' longitude = '9.99' value = 120 ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = `bubbleMap`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE z2ui5_cl_cci_chartjs=>ty_geo_data( key         = `HAM`
                                                                                       value       = `120`
                                                                                       latitude    = `53.55`
                                                                                       longitude   = `9.99`
                                                                                       description = `Hamburg` )
                                        act = ls_chart-data-datasets[ 1 ]-data_geo[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `4` ) ( `28` ) )
                                        act = ls_chart-options-scales-size-range ).

  ENDMETHOD.

ENDCLASS.
