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

    DATA temp1 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_series.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp4 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp5 LIKE LINE OF temp4.
    DATA temp8 LIKE LINE OF temp4.
    DATA temp7 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp9 LIKE LINE OF temp7.
    DATA temp11 LIKE LINE OF temp7.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA temp3 TYPE string_table.
    FIELD-SYMBOLS <temp9> LIKE LINE OF ls_chart-data-datasets.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF ls_chart-data-datasets.
    DATA temp6 LIKE sy-tabix.
    CLEAR temp1.
    CLEAR temp2.
    temp2-label = `New`.
    temp2-color = `#107e3e`.
    CLEAR temp4.
    temp5 = 8.
    INSERT temp5 INTO TABLE temp4.
    temp8 = 9.
    INSERT temp8 INTO TABLE temp4.
    temp2-values = temp4.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-label = `Old`.
    CLEAR temp7.
    temp9 = 4.
    INSERT temp9 INTO TABLE temp7.
    temp11 = '5.5'.
    INSERT temp11 INTO TABLE temp7.
    temp2-values = temp7.
    INSERT temp2 INTO TABLE temp1.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>stacked_bar(
        labels = labels( )
        series = temp1
        title  = `Tasks` ).

    cl_abap_unit_assert=>assert_equals( exp = `bar`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_chart-data-datasets ) ).
    CLEAR temp3.
    INSERT `4` INTO TABLE temp3.
    INSERT `5.5` INTO TABLE temp3.
    temp10 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 2 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp3
                                        act = <temp9>-data ).
    temp6 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `#107e3e`
                                        act = <temp5>-background_color ).
    cl_abap_unit_assert=>assert_true( ls_chart-options-scales-x-stacked ).
    cl_abap_unit_assert=>assert_true( ls_chart-options-scales-y-stacked ).
    cl_abap_unit_assert=>assert_equals( exp = `Tasks`
                                        act = ls_chart-options-plugins-title-text ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_chartjs=>cs_flag-false
                                        act = ls_chart-options-maintain_aspect_ratio ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-index_axis ).

  ENDMETHOD.

  METHOD bars_lines_threshold.

    DATA temp7 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_series.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp11 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp13 LIKE LINE OF temp11.
    DATA temp17 LIKE LINE OF temp11.
    DATA temp15 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_series.
    DATA temp16 LIKE LINE OF temp15.
    DATA temp18 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp1 LIKE LINE OF temp18.
    DATA temp2 LIKE LINE OF temp18.
    DATA temp20 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_threshold.
    DATA temp21 LIKE LINE OF temp20.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    FIELD-SYMBOLS <temp9> LIKE LINE OF ls_chart-data-datasets.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF ls_chart-data-datasets.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF ls_chart-data-datasets.
    DATA temp14 LIKE sy-tabix.
    CLEAR temp7.
    temp8-label = `Receipt`.
    CLEAR temp11.
    temp13 = 120.
    INSERT temp13 INTO TABLE temp11.
    temp17 = 140.
    INSERT temp17 INTO TABLE temp11.
    temp8-values = temp11.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp15.
    temp16-label = `Stock`.
    temp16-color = `#0a6ed1`.
    CLEAR temp18.
    temp1 = 720.
    INSERT temp1 INTO TABLE temp18.
    temp2 = 780.
    INSERT temp2 INTO TABLE temp18.
    temp16-values = temp18.
    INSERT temp16 INTO TABLE temp15.
    CLEAR temp20.
    temp21-value = 900.
    temp21-label = `Capacity`.
    temp21-color = `#bb0000`.
    INSERT temp21 INTO TABLE temp20.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>bar_line(
        labels     = labels( )
        bars       = temp7
        lines      = temp15
        thresholds = temp20 ).

    temp10 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `line`
                                        act = <temp9>-type ).
    temp12 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `#0a6ed1`
                                        act = <temp11>-border_color ).
    temp14 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 2 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp13>-type ).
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

    DATA temp15 TYPE string_table.
    DATA temp17 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_span_series.
    DATA temp20 LIKE LINE OF temp17.
    DATA temp24 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_span.
    DATA temp26 LIKE LINE OF temp24.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    FIELD-SYMBOLS <temp17> LIKE LINE OF ls_chart-data-datasets.
    DATA temp18 LIKE sy-tabix.
    DATA temp19 TYPE string_table.
    FIELD-SYMBOLS <temp22> LIKE LINE OF ls_chart-data-datasets.
    DATA temp23 LIKE sy-tabix.
    FIELD-SYMBOLS <temp27> LIKE LINE OF <temp22>-data_span.
    DATA temp28 LIKE sy-tabix.
    FIELD-SYMBOLS <temp21> LIKE LINE OF ls_chart-data-datasets.
    DATA temp22 LIKE sy-tabix.
    FIELD-SYMBOLS <temp24> LIKE LINE OF <temp21>-data_span.
    DATA temp25 LIKE sy-tabix.
    CLEAR temp15.
    INSERT `Dock 1` INTO TABLE temp15.
    INSERT `Dock 2` INTO TABLE temp15.
    CLEAR temp17.
    temp20-label = `Inbound`.
    CLEAR temp24.
    temp26-row = `Dock 1`.
    temp26-from = 6.
    temp26-to = 8.
    INSERT temp26 INTO TABLE temp24.
    temp26-row = `Dock 1`.
    temp26-from = 10.
    temp26-to = '12.5'.
    INSERT temp26 INTO TABLE temp24.
    temp20-spans = temp24.
    INSERT temp20 INTO TABLE temp17.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>timeline(
        rows     = temp15
        series   = temp17
        axis_min = 6
        axis_max = 18 ).

    cl_abap_unit_assert=>assert_equals( exp = `y`
                                        act = ls_chart-options-index_axis ).
    temp18 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( <temp17>-data_span ) ).
    CLEAR temp19.
    INSERT `10` INTO TABLE temp19.
    INSERT `12.5` INTO TABLE temp19.
    temp23 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp22>.
    sy-tabix = temp23.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp28 = sy-tabix.
    READ TABLE <temp22>-data_span INDEX 2 ASSIGNING <temp27>.
    sy-tabix = temp28.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp19
                                        act = <temp27>-x ).
    temp22 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp25 = sy-tabix.
    READ TABLE <temp21>-data_span INDEX 2 ASSIGNING <temp24>.
    sy-tabix = temp25.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Dock 1`
                                        act = <temp24>-y ).
    cl_abap_unit_assert=>assert_equals( exp = `6`
                                        act = ls_chart-options-scales-x-min ).
    cl_abap_unit_assert=>assert_equals( exp = `18`
                                        act = ls_chart-options-scales-x-max ).

  ENDMETHOD.

  METHOD timeline_axis_fitted.

    DATA temp23 TYPE string_table.
    DATA temp26 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_span_series.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    CLEAR temp23.
    INSERT `Dock 1` INTO TABLE temp23.
    CLEAR temp26.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>timeline( rows   = temp23
                                                         series = temp26 ).

    cl_abap_unit_assert=>assert_initial( ls_chart-options-scales-x-min ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-scales-x-max ).

  ENDMETHOD.

  METHOD sankey_flows.

    DATA temp25 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_flow.
    DATA temp26 LIKE LINE OF temp25.
    DATA temp27 TYPE /z2ui5/cl_cci_chartjs=>ty_node_t.
    DATA temp29 LIKE LINE OF temp27.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    FIELD-SYMBOLS <temp27> LIKE LINE OF ls_chart-data-datasets.
    DATA temp28 LIKE sy-tabix.
    FIELD-SYMBOLS <temp29> LIKE LINE OF ls_chart-data-datasets.
    DATA temp30 LIKE sy-tabix.
    FIELD-SYMBOLS <temp30> LIKE LINE OF <temp29>-data_flow.
    DATA temp31 LIKE sy-tabix.
    FIELD-SYMBOLS <temp31> LIKE LINE OF ls_chart-data-datasets.
    DATA temp32 LIKE sy-tabix.
    FIELD-SYMBOLS <temp32> LIKE LINE OF <temp31>-nodes.
    DATA temp33 LIKE sy-tabix.
    CLEAR temp25.
    temp26-from = `Plant`.
    temp26-to = `DC North`.
    temp26-value = 120.
    INSERT temp26 INTO TABLE temp25.
    temp26-from = `Plant`.
    temp26-to = `DC South`.
    temp26-value = '80.5'.
    INSERT temp26 INTO TABLE temp25.
    CLEAR temp27.
    temp29-key = `Plant`.
    temp29-text = `Plant Hamburg`.
    temp29-color = `#107e3e`.
    INSERT temp29 INTO TABLE temp27.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>sankey(
        flows = temp25
        nodes = temp27 ).

    cl_abap_unit_assert=>assert_equals( exp = `sankey`
                                        act = ls_chart-type ).
    temp28 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp27>.
    sy-tabix = temp28.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( <temp27>-data_flow ) ).
    temp30 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp29>.
    sy-tabix = temp30.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp31 = sy-tabix.
    READ TABLE <temp29>-data_flow INDEX 2 ASSIGNING <temp30>.
    sy-tabix = temp31.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `80.5`
                                        act = <temp30>-flow ).
    temp32 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp33 = sy-tabix.
    READ TABLE <temp31>-nodes INDEX 1 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Plant Hamburg`
                                        act = <temp32>-text ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_chartjs=>cs_flag-false
                                        act = ls_chart-options-plugins-legend-display ).

  ENDMETHOD.

  METHOD treemap_items.

    DATA temp33 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_tree_item.
    DATA temp34 LIKE LINE OF temp33.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    FIELD-SYMBOLS <temp35> LIKE LINE OF ls_chart-data-datasets.
    DATA temp36 LIKE sy-tabix.
    FIELD-SYMBOLS <temp34> LIKE LINE OF <temp35>-tree.
    DATA temp35 LIKE sy-tabix.
    FIELD-SYMBOLS <temp37> LIKE LINE OF ls_chart-data-datasets.
    DATA temp38 LIKE sy-tabix.
    FIELD-SYMBOLS <temp36> LIKE LINE OF <temp37>-tree.
    DATA temp37 LIKE sy-tabix.
    FIELD-SYMBOLS <temp39> LIKE LINE OF ls_chart-data-datasets.
    DATA temp40 LIKE sy-tabix.
    FIELD-SYMBOLS <temp38> LIKE LINE OF <temp39>-tree.
    DATA temp39 LIKE sy-tabix.
    CLEAR temp33.
    CLEAR temp34.
    temp34-group = `Hall 1`.
    temp34-name = `A-01`.
    temp34-value = 40.
    INSERT temp34 INTO TABLE temp33.
    CLEAR temp34.
    temp34-group = `Hall 2`.
    temp34-name = `B-01`.
    temp34-value = 15.
    temp34-color = `#bb0000`.
    INSERT temp34 INTO TABLE temp33.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>treemap(
        items = temp33
        title = `Stock` ).

    cl_abap_unit_assert=>assert_equals( exp = `treemap`
                                        act = ls_chart-type ).
    temp36 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp35>.
    sy-tabix = temp36.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp35 = sy-tabix.
    READ TABLE <temp35>-tree INDEX 2 ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Hall 2`
                                        act = <temp34>-group ).
    temp38 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp37>.
    sy-tabix = temp38.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp37 = sy-tabix.
    READ TABLE <temp37>-tree INDEX 1 ASSIGNING <temp36>.
    sy-tabix = temp37.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `40`
                                        act = <temp36>-value ).
    temp40 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp39>.
    sy-tabix = temp40.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp39 = sy-tabix.
    READ TABLE <temp39>-tree INDEX 2 ASSIGNING <temp38>.
    sy-tabix = temp39.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `#bb0000`
                                        act = <temp38>-color ).

  ENDMETHOD.

  METHOD calendar_weeks.

    " 2026-12-02 is a Wednesday, 2026-12-08 the Tuesday after
    DATA temp41 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_day.
    DATA temp42 LIKE LINE OF temp41.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA lt_cell TYPE /z2ui5/cl_cci_chartjs=>ty_matrix_data_t.
    FIELD-SYMBOLS <temp40> LIKE LINE OF ls_chart-data-datasets.
    DATA temp44 LIKE sy-tabix.
    DATA temp43 TYPE string_table.
    DATA temp45 TYPE /z2ui5/cl_cci_chartjs=>ty_matrix_data.
    FIELD-SYMBOLS <temp45> LIKE LINE OF lt_cell.
    DATA temp46 LIKE sy-tabix.
    FIELD-SYMBOLS <temp46> LIKE LINE OF lt_cell.
    DATA temp47 LIKE sy-tabix.
    FIELD-SYMBOLS <temp48> LIKE LINE OF lt_cell.
    DATA temp49 LIKE sy-tabix.
    FIELD-SYMBOLS <temp50> LIKE LINE OF lt_cell.
    DATA temp51 LIKE sy-tabix.
    FIELD-SYMBOLS <temp52> LIKE LINE OF ls_chart-data-datasets.
    DATA temp53 LIKE sy-tabix.
    CLEAR temp41.
    temp42-date = '20261208'.
    temp42-value = 3.
    INSERT temp42 INTO TABLE temp41.
    temp42-date = '20261202'.
    temp42-value = 5.
    INSERT temp42 INTO TABLE temp41.
    temp42-date = '20261202'.
    temp42-value = 2.
    INSERT temp42 INTO TABLE temp41.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>calendar_heatmap(
        days  = temp41
        color = `#0a6ed1` ).

    temp44 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp40>.
    sy-tabix = temp44.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lt_cell = <temp40>-data_matrix.
    cl_abap_unit_assert=>assert_equals( exp = `matrix`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lines( lt_cell ) ).
    CLEAR temp43.
    INSERT `2026-11-30` INTO TABLE temp43.
    INSERT `2026-12-07` INTO TABLE temp43.
    cl_abap_unit_assert=>assert_equals( exp = temp43
                                        act = ls_chart-options-scales-x-labels ).
    " the two rows of one day are added up
    CLEAR temp45.
    temp45-x = `2026-11-30`.
    temp45-y = `Wed`.
    temp45-v = `7`.
    temp45-d = `2026-12-02`.
    temp46 = sy-tabix.
    READ TABLE lt_cell INDEX 1 ASSIGNING <temp45>.
    sy-tabix = temp46.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp45
                                        act = <temp45> ).
    " a day without a row is a cell of 0
    temp47 = sy-tabix.
    READ TABLE lt_cell INDEX 2 ASSIGNING <temp46>.
    sy-tabix = temp47.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = <temp46>-v ).
    temp49 = sy-tabix.
    READ TABLE lt_cell INDEX 7 ASSIGNING <temp48>.
    sy-tabix = temp49.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Tue`
                                        act = <temp48>-y ).
    temp51 = sy-tabix.
    READ TABLE lt_cell INDEX 7 ASSIGNING <temp50>.
    sy-tabix = temp51.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `2026-12-07`
                                        act = <temp50>-x ).
    temp53 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp52>.
    sy-tabix = temp53.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `#0a6ed1`
                                        act = <temp52>-value_color ).

  ENDMETHOD.

  METHOD calendar_empty.

    DATA temp54 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_day.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    FIELD-SYMBOLS <temp55> LIKE LINE OF ls_chart-data-datasets.
    DATA temp56 LIKE sy-tabix.
    CLEAR temp54.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>calendar_heatmap( temp54 ).

    temp56 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp55>.
    sy-tabix = temp56.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp55>-data_matrix ).
    cl_abap_unit_assert=>assert_equals( exp = 7
                                        act = lines( ls_chart-options-scales-y-labels ) ).

  ENDMETHOD.

  METHOD choropleth_countries.

    DATA temp57 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_country.
    DATA temp58 LIKE LINE OF temp57.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    FIELD-SYMBOLS <temp59> LIKE LINE OF ls_chart-data-datasets.
    DATA temp60 LIKE sy-tabix.
    FIELD-SYMBOLS <temp47> LIKE LINE OF <temp59>-data_geo.
    DATA temp48 LIKE sy-tabix.
    FIELD-SYMBOLS <temp61> LIKE LINE OF ls_chart-data-datasets.
    DATA temp62 LIKE sy-tabix.
    FIELD-SYMBOLS <temp49> LIKE LINE OF <temp61>-data_geo.
    DATA temp50 LIKE sy-tabix.
    CLEAR temp57.
    CLEAR temp58.
    temp58-code = `DE`.
    temp58-value = 1250.
    INSERT temp58 INTO TABLE temp57.
    CLEAR temp58.
    temp58-code = `FR`.
    temp58-value = '310.5'.
    temp58-text = `France (estimate)`.
    INSERT temp58 INTO TABLE temp57.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>geo_choropleth(
        values = temp57
        label  = `Sales`
        scheme = `greens` ).

    cl_abap_unit_assert=>assert_equals( exp = `choropleth`
                                        act = ls_chart-type ).
    temp60 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp59>.
    sy-tabix = temp60.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp48 = sy-tabix.
    READ TABLE <temp59>-data_geo INDEX 2 ASSIGNING <temp47>.
    sy-tabix = temp48.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `310.5`
                                        act = <temp47>-value ).
    temp62 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp61>.
    sy-tabix = temp62.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp50 = sy-tabix.
    READ TABLE <temp61>-data_geo INDEX 2 ASSIGNING <temp49>.
    sy-tabix = temp50.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `France (estimate)`
                                        act = <temp49>-description ).
    cl_abap_unit_assert=>assert_equals( exp = `greens`
                                        act = ls_chart-options-scales-color-interpolate ).
    cl_abap_unit_assert=>assert_equals( exp = `equalEarth`
                                        act = ls_chart-options-scales-projection-projection ).

  ENDMETHOD.

  METHOD waterfall_bridge.

    DATA temp63 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_step.
    DATA temp64 LIKE LINE OF temp63.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    FIELD-SYMBOLS <temp51> LIKE LINE OF ls_chart-data-datasets.
    DATA temp52 LIKE sy-tabix.
    DATA temp65 TYPE string_table.
    DATA temp67 TYPE string_table.
    FIELD-SYMBOLS <temp53> LIKE LINE OF ls_dataset-data_span.
    DATA temp54 LIKE sy-tabix.
    DATA temp69 TYPE string_table.
    FIELD-SYMBOLS <temp55> LIKE LINE OF ls_dataset-data_span.
    DATA temp56 LIKE sy-tabix.
    DATA temp71 TYPE string_table.
    FIELD-SYMBOLS <temp57> LIKE LINE OF ls_dataset-data_span.
    DATA temp58 LIKE sy-tabix.
    DATA temp73 TYPE string_table.
    FIELD-SYMBOLS <temp59> LIKE LINE OF ls_dataset-data_span.
    DATA temp60 LIKE sy-tabix.
    FIELD-SYMBOLS <temp75> LIKE LINE OF ls_dataset-data_span.
    DATA temp76 LIKE sy-tabix.
    DATA temp77 TYPE string_table.
    CLEAR temp63.
    CLEAR temp64.
    temp64-label = `Price`.
    temp64-value = 120.
    INSERT temp64 INTO TABLE temp63.
    CLEAR temp64.
    temp64-label = `Volume`.
    temp64-value = '-45.5'.
    INSERT temp64 INTO TABLE temp63.
    CLEAR temp64.
    temp64-label = `Subtotal`.
    temp64-total = abap_true.
    INSERT temp64 INTO TABLE temp63.
    CLEAR temp64.
    temp64-label = `Cost`.
    temp64-value = -80.
    INSERT temp64 INTO TABLE temp63.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>waterfall(
        start_label = `Plan`
        start       = 1000
        steps       = temp63
        end_label   = `Actual`
        color_down  = `#aa0808` ).

    temp52 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp51>.
    sy-tabix = temp52.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_dataset = <temp51>.
    cl_abap_unit_assert=>assert_equals( exp = `bar`
                                        act = ls_chart-type ).
    CLEAR temp65.
    INSERT `Plan` INTO TABLE temp65.
    INSERT `Price` INTO TABLE temp65.
    INSERT `Volume` INTO TABLE temp65.
    INSERT `Subtotal` INTO TABLE temp65.
    INSERT `Cost` INTO TABLE temp65.
    INSERT `Actual` INTO TABLE temp65.
    cl_abap_unit_assert=>assert_equals( exp = temp65
                                        act = ls_chart-data-labels ).
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = lines( ls_dataset-data_span ) ).
    " the start from 0, a change from the running total, a subtotal from 0
    CLEAR temp67.
    INSERT `0` INTO TABLE temp67.
    INSERT `1000` INTO TABLE temp67.
    temp54 = sy-tabix.
    READ TABLE ls_dataset-data_span INDEX 1 ASSIGNING <temp53>.
    sy-tabix = temp54.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp67
                                        act = <temp53>-x ).
    CLEAR temp69.
    INSERT `1120` INTO TABLE temp69.
    INSERT `1074.5` INTO TABLE temp69.
    temp56 = sy-tabix.
    READ TABLE ls_dataset-data_span INDEX 3 ASSIGNING <temp55>.
    sy-tabix = temp56.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp69
                                        act = <temp55>-x ).
    CLEAR temp71.
    INSERT `0` INTO TABLE temp71.
    INSERT `1074.5` INTO TABLE temp71.
    temp58 = sy-tabix.
    READ TABLE ls_dataset-data_span INDEX 4 ASSIGNING <temp57>.
    sy-tabix = temp58.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp71
                                        act = <temp57>-x ).
    CLEAR temp73.
    INSERT `0` INTO TABLE temp73.
    INSERT `994.5` INTO TABLE temp73.
    temp60 = sy-tabix.
    READ TABLE ls_dataset-data_span INDEX 6 ASSIGNING <temp59>.
    sy-tabix = temp60.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp73
                                        act = <temp59>-x ).
    temp76 = sy-tabix.
    READ TABLE ls_dataset-data_span INDEX 5 ASSIGNING <temp75>.
    sy-tabix = temp76.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Cost`
                                        act = <temp75>-y ).
    CLEAR temp77.
    INSERT `#0a6ed1` INTO TABLE temp77.
    INSERT `#107e3e` INTO TABLE temp77.
    INSERT `#aa0808` INTO TABLE temp77.
    INSERT `#0a6ed1` INTO TABLE temp77.
    INSERT `#aa0808` INTO TABLE temp77.
    INSERT `#0a6ed1` INTO TABLE temp77.
    cl_abap_unit_assert=>assert_equals(
        exp = temp77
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
    DATA temp79 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp61 LIKE LINE OF temp79.
    DATA temp62 LIKE LINE OF temp79.
    DATA temp63 LIKE LINE OF temp79.
    DATA temp64 LIKE LINE OF temp79.
    DATA temp65 LIKE LINE OF temp79.
    DATA ls_limits TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_limits.
    DATA temp81 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    CLEAR temp79.
    temp61 = 8.
    INSERT temp61 INTO TABLE temp79.
    temp62 = 12.
    INSERT temp62 INTO TABLE temp79.
    temp63 = 10.
    INSERT temp63 INTO TABLE temp79.
    temp64 = 8.
    INSERT temp64 INTO TABLE temp79.
    temp65 = 12.
    INSERT temp65 INTO TABLE temp79.
    ls_limits = /z2ui5/cl_cci_chartjs_cfg=>control_limits( temp79 ).

    cl_abap_unit_assert=>assert_equals( exp = 10
                                        act = ls_limits-center ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = ls_limits-sigma ).
    cl_abap_unit_assert=>assert_equals( exp = 16
                                        act = ls_limits-ucl ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = ls_limits-lcl ).
    CLEAR temp81.
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_chartjs_cfg=>control_limits( temp81 ) ).

  ENDMETHOD.

  METHOD control_chart_out_of_limits.

    DATA temp82 TYPE string_table.
    DATA temp66 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp29 LIKE LINE OF temp66.
    DATA temp30 LIKE LINE OF temp66.
    DATA temp31 LIKE LINE OF temp66.
    DATA temp32 LIKE LINE OF temp66.
    DATA temp33 LIKE LINE OF temp66.
    DATA temp34 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_limits.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    FIELD-SYMBOLS <temp68> LIKE LINE OF ls_chart-data-datasets.
    DATA temp69 LIKE sy-tabix.
    DATA temp84 TYPE string_table.
    CLEAR temp82.
    INSERT `1` INTO TABLE temp82.
    INSERT `2` INTO TABLE temp82.
    INSERT `3` INTO TABLE temp82.
    INSERT `4` INTO TABLE temp82.
    INSERT `5` INTO TABLE temp82.
    CLEAR temp66.
    temp29 = 8.
    INSERT temp29 INTO TABLE temp66.
    temp30 = 12.
    INSERT temp30 INTO TABLE temp66.
    temp31 = 10.
    INSERT temp31 INTO TABLE temp66.
    temp32 = 8.
    INSERT temp32 INTO TABLE temp66.
    temp33 = 12.
    INSERT temp33 INTO TABLE temp66.
    CLEAR temp34.
    temp34-ucl = 11.
    temp34-lcl = 9.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>control_chart(
        labels = temp82
        values = temp66
        limits = temp34
        label  = `Weight` ).

    temp69 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp68>.
    sy-tabix = temp69.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_dataset = <temp68>.
    cl_abap_unit_assert=>assert_equals( exp = `line`
                                        act = ls_chart-type ).
    " outside the given limits: 8 and 12 - the centre is the mean
    CLEAR temp84.
    INSERT `#bb0000` INTO TABLE temp84.
    INSERT `#bb0000` INTO TABLE temp84.
    INSERT `#0a6ed1` INTO TABLE temp84.
    INSERT `#bb0000` INTO TABLE temp84.
    INSERT `#bb0000` INTO TABLE temp84.
    cl_abap_unit_assert=>assert_equals(
        exp = temp84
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
    DATA temp86 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp70 LIKE LINE OF temp86.
    DATA temp71 LIKE LINE OF temp86.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA temp88 TYPE string_table.
    FIELD-SYMBOLS <temp72> LIKE LINE OF ls_chart-data-datasets.
    DATA temp73 LIKE sy-tabix.
    DATA temp90 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp74 LIKE LINE OF temp90.
    DATA temp75 LIKE LINE OF temp90.
    DATA temp76 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_limits.
    CLEAR temp86.
    temp70 = 9.
    INSERT temp70 INTO TABLE temp86.
    temp71 = 11.
    INSERT temp71 INTO TABLE temp86.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>control_chart( labels = labels( )
                                                              values = temp86 ).

    cl_abap_unit_assert=>assert_equals( exp = `10`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-y_min ).
    CLEAR temp88.
    INSERT `#0a6ed1` INTO TABLE temp88.
    INSERT `#0a6ed1` INTO TABLE temp88.
    temp73 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp72>.
    sy-tabix = temp73.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp88
                                        act = <temp72>-point_background_color_t ).
    " given ones with a centre of their own
    CLEAR temp90.
    temp74 = 9.
    INSERT temp74 INTO TABLE temp90.
    temp75 = 11.
    INSERT temp75 INTO TABLE temp90.
    CLEAR temp76.
    temp76-center = '10.5'.
    temp76-ucl = 12.
    temp76-lcl = 9.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>control_chart( labels = labels( )
                                                        values = temp90
                                                        limits = temp76 ).
    cl_abap_unit_assert=>assert_equals( exp = `10.5`
                                        act = ls_chart-options-plugins-annotation-annotations-shape1-y_min ).

  ENDMETHOD.

  METHOD pareto_sorted_cumulative.

    DATA temp92 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_category.
    DATA temp93 LIKE LINE OF temp92.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA temp94 TYPE string_table.
    DATA ls_line TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    FIELD-SYMBOLS <temp77> LIKE LINE OF ls_chart-data-datasets.
    DATA temp78 LIKE sy-tabix.
    DATA ls_bars TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    FIELD-SYMBOLS <temp79> LIKE LINE OF ls_chart-data-datasets.
    DATA temp80 LIKE sy-tabix.
    DATA temp96 TYPE string_table.
    DATA temp98 TYPE string_table.
    DATA ls_cutoff LIKE ls_chart-options-plugins-annotation-annotations-shape1.
    DATA temp100 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_category.
    DATA temp101 LIKE LINE OF temp100.
    CLEAR temp92.
    temp93-label = `Scratch`.
    temp93-value = 10.
    INSERT temp93 INTO TABLE temp92.
    temp93-label = `Dent`.
    temp93-value = 50.
    INSERT temp93 INTO TABLE temp92.
    temp93-label = `Label`.
    temp93-value = 25.
    INSERT temp93 INTO TABLE temp92.
    temp93-label = `Other`.
    temp93-value = 15.
    INSERT temp93 INTO TABLE temp92.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>pareto(
        items = temp92
        label = `Defects` ).

    CLEAR temp94.
    INSERT `Dent` INTO TABLE temp94.
    INSERT `Label` INTO TABLE temp94.
    INSERT `Other` INTO TABLE temp94.
    INSERT `Scratch` INTO TABLE temp94.
    cl_abap_unit_assert=>assert_equals( exp = temp94
                                        act = ls_chart-data-labels ).
    temp78 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp77>.
    sy-tabix = temp78.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_line = <temp77>.
    temp80 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 2 ASSIGNING <temp79>.
    sy-tabix = temp80.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_bars = <temp79>.
    CLEAR temp96.
    INSERT `50` INTO TABLE temp96.
    INSERT `25` INTO TABLE temp96.
    INSERT `15` INTO TABLE temp96.
    INSERT `10` INTO TABLE temp96.
    cl_abap_unit_assert=>assert_equals( exp = temp96
                                        act = ls_bars-data ).
    CLEAR temp98.
    INSERT `50` INTO TABLE temp98.
    INSERT `75` INTO TABLE temp98.
    INSERT `90` INTO TABLE temp98.
    INSERT `100` INTO TABLE temp98.
    cl_abap_unit_assert=>assert_equals( exp = temp98
                                        act = ls_line-data ).
    cl_abap_unit_assert=>assert_equals( exp = `line`
                                        act = ls_line-type ).
    cl_abap_unit_assert=>assert_equals( exp = `y1`
                                        act = ls_line-y_axis_id ).
    cl_abap_unit_assert=>assert_equals( exp = `100`
                                        act = ls_chart-options-scales-y1-max ).
    cl_abap_unit_assert=>assert_equals( exp = `right`
                                        act = ls_chart-options-scales-y1-position ).
    ls_cutoff = ls_chart-options-plugins-annotation-annotations-shape1.
    cl_abap_unit_assert=>assert_equals( exp = `y1`
                                        act = ls_cutoff-scaleid ).
    cl_abap_unit_assert=>assert_equals( exp = `80`
                                        act = ls_cutoff-value ).

    " no line across
    CLEAR temp100.
    temp101-label = `A`.
    temp101-value = 1.
    INSERT temp101 INTO TABLE temp100.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>pareto( items  = temp100
                                                 cutoff = 0 ).
    cl_abap_unit_assert=>assert_initial( ls_chart-options-plugins-annotation-annotations-shape1 ).

  ENDMETHOD.

  METHOD burn_down_days.

    " five days, 40 hours; counted on the first, second and fourth day
    DATA temp102 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_day.
    DATA temp103 LIKE LINE OF temp102.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    FIELD-SYMBOLS <temp104> LIKE LINE OF ls_chart-data-labels.
    DATA temp105 LIKE sy-tabix.
    DATA temp106 TYPE string_table.
    FIELD-SYMBOLS <temp81> LIKE LINE OF ls_chart-data-datasets.
    DATA temp82 LIKE sy-tabix.
    DATA temp108 TYPE string_table.
    FIELD-SYMBOLS <temp83> LIKE LINE OF ls_chart-data-datasets.
    DATA temp84 LIKE sy-tabix.
    DATA temp110 TYPE /z2ui5/cl_cci_chartjs=>ty_dash.
    FIELD-SYMBOLS <temp85> LIKE LINE OF ls_chart-data-datasets.
    DATA temp86 LIKE sy-tabix.
    CLEAR temp102.
    temp103-date = '20261207'.
    temp103-value = 38.
    INSERT temp103 INTO TABLE temp102.
    temp103-date = '20261208'.
    temp103-value = 30.
    INSERT temp103 INTO TABLE temp102.
    temp103-date = '20261210'.
    temp103-value = 12.
    INSERT temp103 INTO TABLE temp102.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>burn_down(
        start  = '20261207'
        finish = '20261211'
        total  = 40
        actual = temp102 ).

    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lines( ls_chart-data-labels ) ).
    temp105 = sy-tabix.
    READ TABLE ls_chart-data-labels INDEX 5 ASSIGNING <temp104>.
    sy-tabix = temp105.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `2026-12-11`
                                        act = <temp104> ).
    CLEAR temp106.
    INSERT `40` INTO TABLE temp106.
    INSERT `30` INTO TABLE temp106.
    INSERT `20` INTO TABLE temp106.
    INSERT `10` INTO TABLE temp106.
    INSERT `0` INTO TABLE temp106.
    temp82 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp81>.
    sy-tabix = temp82.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp106
                                        act = <temp81>-data ).
    " the third day keeps the second's, the fifth is not drawn yet
    CLEAR temp108.
    INSERT `38` INTO TABLE temp108.
    INSERT `30` INTO TABLE temp108.
    INSERT `30` INTO TABLE temp108.
    INSERT `12` INTO TABLE temp108.
    temp84 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 2 ASSIGNING <temp83>.
    sy-tabix = temp84.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp108
                                        act = <temp83>-data ).
    CLEAR temp110.
    INSERT 6 INTO TABLE temp110.
    INSERT 6 INTO TABLE temp110.
    temp86 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp85>.
    sy-tabix = temp86.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp110
                                        act = <temp85>-border_dash ).

  ENDMETHOD.

  METHOD box_plot_lists.

    DATA temp112 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_box_series.
    DATA temp113 LIKE LINE OF temp112.
    DATA temp87 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value_list.
    DATA temp35 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp3 LIKE LINE OF temp35.
    DATA temp4 LIKE LINE OF temp35.
    DATA temp5 LIKE LINE OF temp35.
    DATA temp37 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
    DATA temp6 LIKE LINE OF temp37.
    DATA temp7 LIKE LINE OF temp37.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    FIELD-SYMBOLS <temp89> LIKE LINE OF ls_chart-data-datasets.
    DATA temp90 LIKE sy-tabix.
    DATA temp114 TYPE string_table.
    FIELD-SYMBOLS <temp91> LIKE LINE OF ls_dataset-data_lists.
    DATA temp92 LIKE sy-tabix.
    DATA temp116 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_box_series.
    CLEAR temp112.
    temp113-label = `Batch`.
    temp113-color = `#0a6ed1`.
    CLEAR temp87.
    CLEAR temp35.
    temp3 = '499.5'.
    INSERT temp3 INTO TABLE temp35.
    temp4 = 501.
    INSERT temp4 INTO TABLE temp35.
    temp5 = 500.
    INSERT temp5 INTO TABLE temp35.
    INSERT temp35 INTO TABLE temp87.
    CLEAR temp37.
    temp6 = 498.
    INSERT temp6 INTO TABLE temp37.
    temp7 = 502.
    INSERT temp7 INTO TABLE temp37.
    INSERT temp37 INTO TABLE temp87.
    temp113-lists = temp87.
    INSERT temp113 INTO TABLE temp112.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>box_plot(
        labels = labels( )
        series = temp112 ).

    temp90 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp89>.
    sy-tabix = temp90.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_dataset = <temp89>.
    cl_abap_unit_assert=>assert_equals( exp = `boxplot`
                                        act = ls_chart-type ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_dataset-data_lists ) ).
    CLEAR temp114.
    INSERT `499.5` INTO TABLE temp114.
    INSERT `501` INTO TABLE temp114.
    INSERT `500` INTO TABLE temp114.
    temp92 = sy-tabix.
    READ TABLE ls_dataset-data_lists INDEX 1 ASSIGNING <temp91>.
    sy-tabix = temp92.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp114
                                        act = <temp91> ).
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

    CLEAR temp116.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>box_plot( labels = labels( )
                                                   series = temp116
                                                   violin = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = `violin`
                                        act = ls_chart-type ).

  ENDMETHOD.

  METHOD funnel_steps.

    DATA temp117 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_category.
    DATA temp118 LIKE LINE OF temp117.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA temp119 TYPE string_table.
    FIELD-SYMBOLS <temp93> LIKE LINE OF ls_chart-data-datasets.
    DATA temp94 LIKE sy-tabix.
    DATA temp121 TYPE string_table.
    FIELD-SYMBOLS <temp123> LIKE LINE OF ls_chart-data-datasets.
    DATA temp124 LIKE sy-tabix.
    DATA temp125 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_category.
    DATA temp126 LIKE LINE OF temp125.
    DATA temp127 TYPE string_table.
    FIELD-SYMBOLS <temp95> LIKE LINE OF ls_chart-data-datasets.
    DATA temp96 LIKE sy-tabix.
    CLEAR temp117.
    temp118-label = `Leads`.
    temp118-value = 1200.
    INSERT temp118 INTO TABLE temp117.
    temp118-label = `Offers`.
    temp118-value = 300.
    INSERT temp118 INTO TABLE temp117.
    temp118-label = `Orders`.
    temp118-value = '87.5'.
    INSERT temp118 INTO TABLE temp117.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>funnel( temp117 ).

    cl_abap_unit_assert=>assert_equals( exp = `funnel`
                                        act = ls_chart-type ).
    " shares of the largest step - the plugin labels them in per cent
    CLEAR temp119.
    INSERT `1` INTO TABLE temp119.
    INSERT `0.25` INTO TABLE temp119.
    INSERT `0.07` INTO TABLE temp119.
    temp94 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp93>.
    sy-tabix = temp94.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp119
                                        act = <temp93>-data ).
    CLEAR temp121.
    INSERT `Leads (1200)` INTO TABLE temp121.
    INSERT `Offers (300)` INTO TABLE temp121.
    INSERT `Orders (87.5)` INTO TABLE temp121.
    cl_abap_unit_assert=>assert_equals( exp = temp121
                                        act = ls_chart-data-labels ).
    " no colour given: the plugin's
    temp124 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp123>.
    sy-tabix = temp124.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp123>-background_color_t ).

    CLEAR temp125.
    CLEAR temp126.
    temp126-label = `Leads`.
    temp126-value = 10.
    temp126-color = `#0a6ed1`.
    INSERT temp126 INTO TABLE temp125.
    CLEAR temp126.
    temp126-label = `Orders`.
    temp126-value = 2.
    INSERT temp126 INTO TABLE temp125.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>funnel( temp125 ).
    CLEAR temp127.
    INSERT `#0a6ed1` INTO TABLE temp127.
    INSERT `#5899da` INTO TABLE temp127.
    temp96 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp95>.
    sy-tabix = temp96.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp127
                                        act = <temp95>-background_color_t ).

  ENDMETHOD.

  METHOD bubbles_places.

    DATA temp129 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_place.
    DATA temp130 LIKE LINE OF temp129.
    DATA ls_chart TYPE /z2ui5/cl_cci_chartjs=>ty_chart.
    DATA temp131 TYPE /z2ui5/cl_cci_chartjs=>ty_geo_data.
    FIELD-SYMBOLS <temp97> LIKE LINE OF ls_chart-data-datasets.
    DATA temp98 LIKE sy-tabix.
    FIELD-SYMBOLS <temp39> LIKE LINE OF <temp97>-data_geo.
    DATA temp40 LIKE sy-tabix.
    DATA temp132 TYPE string_table.
    CLEAR temp129.
    temp130-key = `HAM`.
    temp130-name = `Hamburg`.
    temp130-latitude = '53.55'.
    temp130-longitude = '9.99'.
    temp130-value = 120.
    INSERT temp130 INTO TABLE temp129.
    ls_chart = /z2ui5/cl_cci_chartjs_cfg=>geo_bubbles(
        temp129 ).

    cl_abap_unit_assert=>assert_equals( exp = `bubbleMap`
                                        act = ls_chart-type ).
    CLEAR temp131.
    temp131-key = `HAM`.
    temp131-value = `120`.
    temp131-latitude = `53.55`.
    temp131-longitude = `9.99`.
    temp131-description = `Hamburg`.
    temp98 = sy-tabix.
    READ TABLE ls_chart-data-datasets INDEX 1 ASSIGNING <temp97>.
    sy-tabix = temp98.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp40 = sy-tabix.
    READ TABLE <temp97>-data_geo INDEX 1 ASSIGNING <temp39>.
    sy-tabix = temp40.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = temp131
                                        act = <temp39> ).
    CLEAR temp132.
    INSERT `4` INTO TABLE temp132.
    INSERT `28` INTO TABLE temp132.
    cl_abap_unit_assert=>assert_equals( exp = temp132
                                        act = ls_chart-options-scales-size-range ).

  ENDMETHOD.

ENDCLASS.
