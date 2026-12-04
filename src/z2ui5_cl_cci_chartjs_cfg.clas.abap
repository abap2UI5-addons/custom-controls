"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Chart.js configs</p>
"!
"! Charts that come up again and again, as a filled
"! z2ui5_cl_cci_chartjs=>ty_chart - typed tables in, the configuration out,
"! no JSON built by hand:
"!
"! <ul><li><em>stacked_bar( )</em> - one bar per label, one stacked part per
"! series: open tasks by queue and age</li>
"! <li><em>bar_line( )</em> - bars and lines over the same labels, and
"! thresholds as horizontal lines across them: stock against the
"! capacity</li>
"! <li><em>timeline( )</em> - one row per label, bars from a value to a value
"! (hours of the day): the docks and when they are busy</li>
"! <li><em>sankey( )</em> - flows between nodes: goods from plants to
"! warehouses to customers (plugin sankey)</li>
"! <li><em>treemap( )</em> - rectangles as large as their value, in
"! groups: the stock by hall and bin (plugin treemap)</li>
"! <li><em>calendar_heatmap( )</em> - one cell per day, weeks as columns,
"! the darker the larger the value: picks per day (plugin matrix)</li>
"! <li><em>geo_choropleth( )</em> - countries coloured by a value, with a
"! legend: sales by country (plugin geo)</li>
"! <li><em>geo_bubbles( )</em> - circles at places on the world map, as
"! large as their value: the stock of the warehouses (plugin geo)</li></ul>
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
"! plugins = z2ui5_cl_cci_chartjs=>cs_plugin-annotation; the last five need
"! the plugin their method names. Every chart fills the height of the control
"! (maintainAspectRatio false).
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
    TYPES:
      "! A flow of a sankey chart from one node to another
      BEGIN OF ty_s_flow,
        from  TYPE string,
        to    TYPE string,
        value TYPE ty_value,
      END OF ty_s_flow.
    TYPES ty_t_flow TYPE STANDARD TABLE OF ty_s_flow WITH EMPTY KEY.
    TYPES:
      "! A leaf of a treemap
      BEGIN OF ty_s_tree_item,
        "! empty everywhere: no groups
        group TYPE string,
        name  TYPE string,
        value TYPE ty_value,
        "! any CSS colour; empty: the colour of its group
        color TYPE string,
      END OF ty_s_tree_item.
    TYPES ty_t_tree_item TYPE STANDARD TABLE OF ty_s_tree_item WITH EMPTY KEY.
    TYPES:
      "! The value of a day; two rows of one day are added up
      BEGIN OF ty_s_day,
        date  TYPE d,
        value TYPE ty_value,
      END OF ty_s_day.
    TYPES ty_t_day TYPE STANDARD TABLE OF ty_s_day WITH EMPTY KEY.
    TYPES:
      "! The value of a country
      BEGIN OF ty_s_country,
        "! ISO 3166-1 alpha-2 (DE), the numeric code or the English name
        code  TYPE string,
        value TYPE ty_value,
        "! shown in the tooltip instead of the name of the country
        text  TYPE string,
      END OF ty_s_country.
    TYPES ty_t_country TYPE STANDARD TABLE OF ty_s_country WITH EMPTY KEY.
    TYPES:
      "! A place on the world map
      BEGIN OF ty_s_place,
        key       TYPE string,
        name      TYPE string,
        latitude  TYPE ty_value,
        longitude TYPE ty_value,
        value     TYPE ty_value,
      END OF ty_s_place.
    TYPES ty_t_place TYPE STANDARD TABLE OF ty_s_place WITH EMPTY KEY.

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

    "! A sankey chart: the flows between nodes, each as wide as its value.
    "!
    "! A node is named by the key its flows use; nodes gives it a text and a
    "! colour, else it shows the key in the next colour of the palette.
    "! Render with plugins = z2ui5_cl_cci_chartjs=&gt;cs_plugin-sankey.
    "!
    "! @parameter flows  | the flows, from a node to a node
    "! @parameter nodes  | the texts and colours of the nodes, optional
    "! @parameter title  | shown above the chart; empty: none
    "! @parameter result | the configuration
    CLASS-METHODS sankey
      IMPORTING
        flows         TYPE ty_t_flow
        nodes         TYPE z2ui5_cl_cci_chartjs=>ty_node_t OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_chart.

    "! A treemap: one rectangle per item, as large as its value, the items
    "! of a group together under its caption.
    "!
    "! Render with plugins = z2ui5_cl_cci_chartjs=&gt;cs_plugin-treemap.
    "!
    "! @parameter items  | the leaves; group empty everywhere: no groups
    "! @parameter title  | shown above the chart; empty: none
    "! @parameter result | the configuration
    CLASS-METHODS treemap
      IMPORTING
        items         TYPE ty_t_tree_item
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_chart.

    "! A calendar heatmap: one cell per day from the first to the last day
    "! of days, a column per week (labelled with its Monday), a row per
    "! weekday - the darker, the larger the value. A day without a row is a
    "! cell of value 0.
    "!
    "! Render with plugins = z2ui5_cl_cci_chartjs=&gt;cs_plugin-matrix.
    "!
    "! @parameter days   | the values per day, in any order
    "! @parameter color  | the colour of the largest value (hex); empty: blue
    "! @parameter title  | shown above the chart; empty: none
    "! @parameter result | the configuration
    CLASS-METHODS calendar_heatmap
      IMPORTING
        days          TYPE ty_t_day
        color         TYPE string OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_chart.

    "! A choropleth: the countries of the world coloured by their value in
    "! steps, with a legend; a country without a value stays grey.
    "!
    "! Render with plugins = z2ui5_cl_cci_chartjs=&gt;cs_plugin-geo.
    "!
    "! @parameter values | the countries and their values
    "! @parameter label  | what the value is - the dataset's label
    "! @parameter scheme | the d3 colour scheme: blues (default), greens,
    "!                     oranges, reds, purples, ...
    "! @parameter title  | shown above the chart; empty: none
    "! @parameter result | the configuration
    CLASS-METHODS geo_choropleth
      IMPORTING
        values        TYPE ty_t_country
        label         TYPE string OPTIONAL
        scheme        TYPE string OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_chart.

    "! Bubbles on the world map: a circle at each place, as large as its
    "! value, over the outline of the countries.
    "!
    "! Render with plugins = z2ui5_cl_cci_chartjs=&gt;cs_plugin-geo.
    "!
    "! @parameter points | the places
    "! @parameter label  | what the value is - the dataset's label
    "! @parameter color  | the colour of the circles; empty: blue
    "! @parameter title  | shown above the chart; empty: none
    "! @parameter result | the configuration
    CLASS-METHODS geo_bubbles
      IMPORTING
        points        TYPE ty_t_place
        label         TYPE string OPTIONAL
        color         TYPE string OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE z2ui5_cl_cci_chartjs=>ty_chart.

    "! The ISO date of a day as text: 2026-12-04
    CLASS-METHODS iso_date
      IMPORTING
        val           TYPE d
      RETURNING
        VALUE(result) TYPE string.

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

    "! the days of a calendar heatmap, one row per day, ascending - the
    "! values of a day added up
    CLASS-METHODS days_summed
      IMPORTING
        days          TYPE ty_t_day
      RETURNING
        VALUE(result) TYPE ty_t_day.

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

  METHOD sankey.

    DATA ls_dataset TYPE z2ui5_cl_cci_chartjs=>ty_dataset.

    result = frame( type   = z2ui5_cl_cci_chartjs=>cs_type-sankey
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = z2ui5_cl_cci_chartjs=>cs_flag-false.

    LOOP AT flows INTO DATA(ls_flow).
      INSERT VALUE #( from = ls_flow-from
                      to   = ls_flow-to
                      flow = number( ls_flow-value ) ) INTO TABLE ls_dataset-data_flow.
    ENDLOOP.
    ls_dataset-nodes = nodes.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD treemap.

    DATA ls_dataset TYPE z2ui5_cl_cci_chartjs=>ty_dataset.

    result = frame( type   = z2ui5_cl_cci_chartjs=>cs_type-treemap
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = z2ui5_cl_cci_chartjs=>cs_flag-false.

    ls_dataset-label = title.
    LOOP AT items INTO DATA(ls_item).
      INSERT VALUE #( group = ls_item-group
                      name  = ls_item-name
                      value = number( ls_item-value )
                      color = ls_item-color ) INTO TABLE ls_dataset-tree.
    ENDLOOP.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD calendar_heatmap.

    " 1900-01-01 was a Monday: the days since then, MOD 7, are the weekday
    CONSTANTS lc_monday TYPE d VALUE '19000101'.
    DATA ls_dataset TYPE z2ui5_cl_cci_chartjs=>ty_dataset.

    result = frame( type   = z2ui5_cl_cci_chartjs=>cs_type-matrix
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = z2ui5_cl_cci_chartjs=>cs_flag-false.
    result-options-scales-y-type   = `category`.
    result-options-scales-y-offset = z2ui5_cl_cci_chartjs=>cs_flag-true.
    result-options-scales-y-labels = VALUE #( ( `Mon` ) ( `Tue` ) ( `Wed` ) ( `Thu` ) ( `Fri` ) ( `Sat` ) ( `Sun` ) ).
    result-options-scales-x-type   = `category`.
    result-options-scales-x-offset = z2ui5_cl_cci_chartjs=>cs_flag-true.

    ls_dataset-label       = title.
    ls_dataset-value_color = color.

    DATA(lt_day) = days_summed( days ).
    IF lt_day IS NOT INITIAL.
      DATA(lv_first) = lt_day[ 1 ]-date.
      DATA(lv_last)  = lt_day[ lines( lt_day ) ]-date.
      DATA(lv_date)  = lv_first.
      WHILE lv_date <= lv_last.
        DATA(lv_weekday) = ( lv_date - lc_monday ) MOD 7.
        DATA(lv_week) = iso_date( CONV d( lv_date - lv_weekday ) ).
        IF lv_weekday = 0 OR lv_date = lv_first.
          INSERT lv_week INTO TABLE result-options-scales-x-labels.
        ENDIF.
        " a day without a row is a cell of 0
        DATA(lv_value) = VALUE #( lt_day[ date = lv_date ]-value OPTIONAL ).
        INSERT VALUE #( x = lv_week
                        y = result-options-scales-y-labels[ lv_weekday + 1 ]
                        v = number( lv_value )
                        d = iso_date( lv_date ) ) INTO TABLE ls_dataset-data_matrix.
        lv_date = lv_date + 1.
      ENDWHILE.
    ENDIF.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD days_summed.

    LOOP AT days INTO DATA(ls_day) WHERE date IS NOT INITIAL.
      IF line_exists( result[ date = ls_day-date ] ).
        result[ date = ls_day-date ]-value = result[ date = ls_day-date ]-value + ls_day-value.
      ELSE.
        INSERT ls_day INTO TABLE result.
      ENDIF.
    ENDLOOP.
    SORT result BY date ASCENDING.

  ENDMETHOD.

  METHOD geo_choropleth.

    DATA ls_dataset TYPE z2ui5_cl_cci_chartjs=>ty_dataset.

    result = frame( type   = z2ui5_cl_cci_chartjs=>cs_type-choropleth
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = z2ui5_cl_cci_chartjs=>cs_flag-false.
    result-options-scales-projection-axis       = `x`.
    result-options-scales-projection-projection = `equalEarth`.
    result-options-scales-color-axis            = `x`.
    result-options-scales-color-quantize        = 5.
    result-options-scales-color-interpolate     = scheme.
    result-options-scales-color-legend-position = `bottom-right`.
    result-options-scales-color-legend-align    = `right`.

    ls_dataset-label = label.
    LOOP AT values INTO DATA(ls_value).
      INSERT VALUE #( key         = ls_value-code
                      value       = number( ls_value-value )
                      description = ls_value-text ) INTO TABLE ls_dataset-data_geo.
    ENDLOOP.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD geo_bubbles.

    DATA ls_dataset TYPE z2ui5_cl_cci_chartjs=>ty_dataset.

    result = frame( type   = z2ui5_cl_cci_chartjs=>cs_type-bubble_map
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = z2ui5_cl_cci_chartjs=>cs_flag-false.
    result-options-scales-projection-axis       = `x`.
    result-options-scales-projection-projection = `equalEarth`.
    result-options-scales-size-axis             = `x`.
    result-options-scales-size-range            = VALUE #( ( `4` ) ( `28` ) ).

    ls_dataset-label            = label.
    ls_dataset-background_color = color.
    ls_dataset-border_color     = color.
    LOOP AT points INTO DATA(ls_point).
      INSERT VALUE #( key         = ls_point-key
                      latitude    = number( ls_point-latitude )
                      longitude   = number( ls_point-longitude )
                      value       = number( ls_point-value )
                      description = ls_point-name ) INTO TABLE ls_dataset-data_geo.
    ENDLOOP.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD iso_date.

    result = |{ val(4) }-{ val+4(2) }-{ val+6(2) }|.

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
