"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Chart.js configs</p>
"!
"! Three charts that come up again and again, as a filled
"! z2ui5_cl_cci_chartjs=>ty_chart - typed tables in, the configuration out,
"! no JSON built by hand:
"!
"! <ul><li><em>stacked_bar( )</em> - one bar per label, one stacked part per
"! series: open tasks by queue and age</li>
"! <li><em>bar_line( )</em> - bars and lines over the same labels, and
"! thresholds as horizontal lines across them: stock against the
"! capacity</li>
"! <li><em>timeline( )</em> - one row per label, bars from a value to a value
"! (hours of the day): the docks and when they are busy</li></ul>
"!
"! The result is a ty_chart like any other - change what you like before
"! binding it, with omit_initial as z2ui5_cl_cci_chartjs says:
"!
"!   ms_chart = z2ui5_cl_cci_chartjs_cfg=>stacked_bar( labels = ... series = ... ).
"!   z2ui5_cl_cci_chartjs=>render( view   = ...
"!                                 config = client->_bind( val          = ms_chart
"!                                                         omit_initial = abap_true ) ).
"!
"! Thresholds are lines of the annotation plugin: render the chart with
"! plugins = z2ui5_cl_cci_chartjs=>cs_plugin-annotation. Every chart fills the
"! height of the control (maintainAspectRatio false).
CLASS z2ui5_cl_cci_chartjs_cfg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! A value of a chart
    TYPES ty_value TYPE p LENGTH 16 DECIMALS 4.
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_value WITH EMPTY KEY.
    TYPES:
      "! One series: a part of each stacked bar, a bar or a line - one value
      "! per label, in the order of the labels
      BEGIN OF ty_s_series,
        label  TYPE string,
        "! any CSS colour; empty: the Chart.js default
        color  TYPE string,
        values TYPE ty_t_value,
      END OF ty_s_series.
    TYPES ty_t_series TYPE STANDARD TABLE OF ty_s_series WITH EMPTY KEY.
    TYPES:
      "! A horizontal line across the chart at a value of the y axis
      BEGIN OF ty_s_threshold,
        value TYPE ty_value,
        "! shown at the start of the line; empty: no label
        label TYPE string,
        "! any CSS colour; empty: the plugin's default
        color TYPE string,
      END OF ty_s_threshold.
    TYPES ty_t_threshold TYPE STANDARD TABLE OF ty_s_threshold WITH EMPTY KEY.
    TYPES:
      "! A bar of a timeline: in the row named row, from from to to
      BEGIN OF ty_s_span,
        row  TYPE string,
        from TYPE ty_value,
        to   TYPE ty_value,
      END OF ty_s_span.
    TYPES ty_t_span TYPE STANDARD TABLE OF ty_s_span WITH EMPTY KEY.
    TYPES:
      "! The bars of a timeline that belong together - one legend entry
      BEGIN OF ty_s_span_series,
        label TYPE string,
        color TYPE string,
        spans TYPE ty_t_span,
      END OF ty_s_span_series.
    TYPES ty_t_span_series TYPE STANDARD TABLE OF ty_s_span_series WITH EMPTY KEY.

    "! Stacked bars: one bar per label, one part per series.
    "!
    "! @parameter labels     | the bars
    "! @parameter series     | the parts, bottom first
    "! @parameter title      | shown above the chart; empty: none
    "! @parameter horizontal | abap_true: the bars run from left to right
    "! @parameter result     | the configuration
    CLASS-METHODS stacked_bar
      IMPORTING
        labels        TYPE string_table
        series        TYPE ty_t_series
        title         TYPE string OPTIONAL
        horizontal    TYPE abap_bool OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_chart.

    "! Bars and lines over the same labels, with thresholds across them.
    "!
    "! The lines are drawn above the bars. At most five thresholds - the
    "! annotation shapes of z2ui5_cl_cci_chartjs=>ty_shapes; more are left
    "! out. Render with the annotation plugin.
    "!
    "! @parameter labels     | the x axis
    "! @parameter bars       | the series drawn as bars
    "! @parameter lines      | the series drawn as lines
    "! @parameter thresholds | horizontal lines at a value
    "! @parameter title      | shown above the chart; empty: none
    "! @parameter result     | the configuration
    CLASS-METHODS bar_line
      IMPORTING
        labels        TYPE string_table
        bars          TYPE ty_t_series OPTIONAL
        lines         TYPE ty_t_series OPTIONAL
        thresholds    TYPE ty_t_threshold OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_chart.

    "! A timeline: one row per label, a bar from a value to a value -
    "! hours of the day, days of the month.
    "!
    "! A row may have several bars of one series. The bars of two series in
    "! one row stand side by side.
    "!
    "! @parameter rows     | the rows, top first
    "! @parameter series   | the bars
    "! @parameter axis_min | the start of the axis - with axis_max; when it is
    "!                       not below axis_max, Chart.js fits the axis
    "! @parameter axis_max | the end of the axis
    "! @parameter title    | shown above the chart; empty: none
    "! @parameter result   | the configuration
    CLASS-METHODS timeline
      IMPORTING
        rows          TYPE string_table
        series        TYPE ty_t_span_series
        axis_min      TYPE ty_value OPTIONAL
        axis_max      TYPE ty_value OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_chart.

    "! A value as Chart.js reads it: `9.5`, `-3`, `0` - no trailing zeros
    CLASS-METHODS number
      IMPORTING
        val           TYPE ty_value
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    "! the values of a series as the data of a dataset
    CLASS-METHODS data_of
      IMPORTING
        values        TYPE ty_t_value
      RETURNING
        VALUE(result) TYPE string_table.

    "! what every chart here has: the title, the height of the control
    CLASS-METHODS frame
      IMPORTING
        type          TYPE string
        labels        TYPE string_table
        title         TYPE string
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_chart.

    "! a threshold as an annotation line
    CLASS-METHODS annotation_of
      IMPORTING
        threshold     TYPE ty_s_threshold
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_annotations.

ENDCLASS.


CLASS z2ui5_cl_cci_chartjs_cfg IMPLEMENTATION.

  METHOD stacked_bar.

    result = frame( type   = `bar`
                    labels = labels
                    title  = title ).

    LOOP AT series INTO DATA(ls_series).
      INSERT VALUE #( label            = ls_series-label
                      background_color = ls_series-color
                      data             = data_of( ls_series-values ) ) INTO TABLE result-data-datasets.
    ENDLOOP.

    result-options-scales-x-stacked = abap_true.
    result-options-scales-y-stacked = abap_true.
    IF horizontal = abap_true.
      result-options-index_axis = `y`.
    ENDIF.

  ENDMETHOD.

  METHOD bar_line.

    result = frame( type   = `bar`
                    labels = labels
                    title  = title ).

    " the lines first in the legend and on top of the bars: a lower order is
    " drawn later
    LOOP AT lines INTO DATA(ls_line).
      INSERT VALUE #( type             = `line`
                      label            = ls_line-label
                      border_color     = ls_line-color
                      background_color = ls_line-color
                      order            = 1
                      data             = data_of( ls_line-values ) ) INTO TABLE result-data-datasets.
    ENDLOOP.

    LOOP AT bars INTO DATA(ls_bar).
      INSERT VALUE #( label            = ls_bar-label
                      background_color = ls_bar-color
                      order            = 2
                      data             = data_of( ls_bar-values ) ) INTO TABLE result-data-datasets.
    ENDLOOP.

    " one shape each - ty_shapes has five
    LOOP AT thresholds INTO DATA(ls_threshold).
      CASE sy-tabix.
        WHEN 1.
          result-options-plugins-annotation-annotations-shape1 = annotation_of( ls_threshold ).
        WHEN 2.
          result-options-plugins-annotation-annotations-shape2 = annotation_of( ls_threshold ).
        WHEN 3.
          result-options-plugins-annotation-annotations-shape3 = annotation_of( ls_threshold ).
        WHEN 4.
          result-options-plugins-annotation-annotations-shape4 = annotation_of( ls_threshold ).
        WHEN 5.
          result-options-plugins-annotation-annotations-shape5 = annotation_of( ls_threshold ).
        WHEN OTHERS.
          EXIT.
      ENDCASE.
    ENDLOOP.

  ENDMETHOD.

  METHOD timeline.

    DATA ls_dataset TYPE z2ui5_cl_cci_chartjs=>ty_dataset.

    result = frame( type   = `bar`
                    labels = rows
                    title  = title ).
    result-options-index_axis = `y`.

    LOOP AT series INTO DATA(ls_series).
      CLEAR ls_dataset.
      ls_dataset-label            = ls_series-label.
      ls_dataset-background_color = ls_series-color.
      LOOP AT ls_series-spans INTO DATA(ls_span).
        INSERT VALUE #( x = VALUE #( ( number( ls_span-from ) )
                                     ( number( ls_span-to ) ) )
                        y = ls_span-row ) INTO TABLE ls_dataset-data_span.
      ENDLOOP.
      INSERT ls_dataset INTO TABLE result-data-datasets.
    ENDLOOP.

    IF axis_min < axis_max.
      result-options-scales-x-min = number( axis_min ).
      result-options-scales-x-max = number( axis_max ).
    ENDIF.

  ENDMETHOD.

  METHOD number.

    result = |{ val }|.
    IF result CA `.`.
      " 9.5000 -> 9.5, 3.0000 -> 3
      WHILE strlen( result ) > 0 AND substring( val = result
                                                off = strlen( result ) - 1
                                                len = 1 ) = `0`.
        result = substring( val = result
                            len = strlen( result ) - 1 ).
      ENDWHILE.
      IF strlen( result ) > 0 AND substring( val = result
                                             off = strlen( result ) - 1
                                             len = 1 ) = `.`.
        result = substring( val = result
                            len = strlen( result ) - 1 ).
      ENDIF.
    ENDIF.
    IF result = `-0`.
      result = `0`.
    ENDIF.

  ENDMETHOD.

  METHOD data_of.

    LOOP AT values INTO DATA(lv_value).
      INSERT number( lv_value ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD frame.

    result-type        = type.
    result-data-labels = labels.
    result-options-maintain_aspect_ratio = z2ui5_cl_cci_chartjs=>cs_flag-false.
    IF title IS NOT INITIAL.
      result-options-plugins-title-display = abap_true.
      result-options-plugins-title-text    = title.
    ENDIF.

  ENDMETHOD.

  METHOD annotation_of.

    result-type         = `line`.
    result-y_min        = number( threshold-value ).
    result-y_max        = result-y_min.
    result-border_color = threshold-color.
    result-border_width = `2`.
    IF threshold-label IS NOT INITIAL.
      result-label-display  = abap_true.
      result-label-content  = threshold-label.
      result-label-position = `start`.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
