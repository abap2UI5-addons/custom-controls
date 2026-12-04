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

ENDCLASS.
