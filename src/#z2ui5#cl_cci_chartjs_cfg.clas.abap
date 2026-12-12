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
"! large as their value: the stock of the warehouses (plugin geo)</li>
"! <li><em>waterfall( )</em> - a start, the changes up and down as floating
"! bars and the totals: the bridge from the planned to the actual profit</li>
"! <li><em>control_chart( )</em> - measured values as a line with the centre
"! line and the control limits (mean plus and minus three sigma, or given);
"! a value outside the limits in the colour of an error (plugin
"! annotation)</li>
"! <li><em>pareto( )</em> - bars sorted from the largest down and their
"! cumulative share as a line on a second axis of 0 to 100 %, with the 80 %
"! line: the defect types that matter (plugin annotation)</li>
"! <li><em>burn_down( )</em> - the work that remains per day against the
"! ideal line: a project, a sprint</li>
"! <li><em>box_plot( )</em> - per label the spread of its values as a box
"! with whiskers, or as a violin: the measurements per batch (plugin
"! boxplot)</li>
"! <li><em>funnel( )</em> - steps that get narrower: the sales pipeline from
"! the lead to the order (plugin funnel)</li></ul>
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
"! plugins = z2ui5_cl_cci_chartjs=>cs_plugin-annotation; the others need
"! the plugin their method names. The labels of waterfall( ) and funnel( )
"! are drawn by the datalabels plugin, where it is loaded. Every chart fills the height of the control
"! (maintainAspectRatio false).
CLASS /z2ui5/cl_cci_chartjs_cfg DEFINITION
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
    TYPES:
      "! A column of a waterfall: a change, or a subtotal
      BEGIN OF ty_s_step,
        label TYPE string,
        "! the change - up when positive, down when negative
        value TYPE ty_value,
        "! abap_true: a subtotal - the running total as a column from 0;
        "! value is ignored
        total TYPE abap_bool,
      END OF ty_s_step.
    TYPES ty_t_step TYPE STANDARD TABLE OF ty_s_step WITH EMPTY KEY.
    TYPES:
      "! The lines of a control chart
      BEGIN OF ty_s_limits,
        "! the centre line - the mean
        center TYPE ty_value,
        "! the upper control limit
        ucl    TYPE ty_value,
        "! the lower control limit
        lcl    TYPE ty_value,
        "! the standard deviation the limits were computed with
        sigma  TYPE ty_value,
      END OF ty_s_limits.
    TYPES:
      "! A category with its value: a defect type, a step of a funnel
      BEGIN OF ty_s_category,
        label TYPE string,
        value TYPE ty_value,
        "! any CSS colour; empty: the default
        color TYPE string,
      END OF ty_s_category.
    TYPES ty_t_category TYPE STANDARD TABLE OF ty_s_category WITH EMPTY KEY.
    "! The values of one box per label
    TYPES ty_t_value_list TYPE STANDARD TABLE OF ty_t_value WITH EMPTY KEY.
    TYPES:
      "! One series of boxes: the raw values of a box per label, in the
      "! order of the labels
      BEGIN OF ty_s_box_series,
        label TYPE string,
        "! a hex colour #rrggbb - the box is filled with it half
        "! transparent; empty: the default
        color TYPE string,
        lists TYPE ty_t_value_list,
      END OF ty_s_box_series.
    TYPES ty_t_box_series TYPE STANDARD TABLE OF ty_s_box_series WITH EMPTY KEY.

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
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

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
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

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
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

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
        nodes         TYPE /z2ui5/cl_cci_chartjs=>ty_node_t OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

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
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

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
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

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
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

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
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

    "! A waterfall: the start as a column from 0, each change as a floating
    "! bar from the running total up or down, a subtotal and the end as
    "! columns from 0 again - a profit bridge from plan to actual.
    "!
    "! Labelled with the change (+40, -15) where the datalabels plugin is
    "! loaded; a label that would overlap another is left out.
    "!
    "! @parameter start_label | the first column
    "! @parameter start       | its value
    "! @parameter steps       | the changes and subtotals, left to right
    "! @parameter end_label   | the last column, the running total at the
    "!                         end; empty: none
    "! @parameter color_up    | a change up; empty: green
    "! @parameter color_down  | a change down; empty: red
    "! @parameter color_total | the start, the subtotals and the end; empty:
    "!                         blue
    "! @parameter title       | shown above the chart; empty: none
    "! @parameter result      | the configuration
    CLASS-METHODS waterfall
      IMPORTING
        start_label   TYPE string
        start         TYPE ty_value
        steps         TYPE ty_t_step
        end_label     TYPE string OPTIONAL
        color_up      TYPE string OPTIONAL
        color_down    TYPE string OPTIONAL
        color_total   TYPE string OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

    "! The control limits of measured values: the mean as the centre line,
    "! the mean plus and minus three times the standard deviation of the
    "! sample (n - 1) as the upper and the lower limit.
    "!
    "! @parameter values | the measured values
    "! @parameter result | centre, limits and sigma; initial without values
    CLASS-METHODS control_limits
      IMPORTING
        values        TYPE ty_t_value
      RETURNING
        VALUE(result) TYPE ty_s_limits.

    "! A control chart (SPC): the measured values as a line, the centre line
    "! and the control limits as lines across; a value outside the limits is
    "! a point in the colour of an error.
    "!
    "! Render with plugins = z2ui5_cl_cci_chartjs=&gt;cs_plugin-annotation.
    "!
    "! @parameter labels      | the samples - a time, a number
    "! @parameter values      | the measured value per sample
    "! @parameter limits      | the centre and the limits when they are fixed
    "!                         (ucl above lcl; an initial centre is the
    "!                         mean); else computed, see control_limits( )
    "! @parameter label       | what is measured - the dataset's label
    "! @parameter color       | the line; empty: blue
    "! @parameter error_color | a point outside the limits and the limits;
    "!                         empty: red
    "! @parameter title       | shown above the chart; empty: none
    "! @parameter result      | the configuration
    CLASS-METHODS control_chart
      IMPORTING
        labels        TYPE string_table
        values        TYPE ty_t_value
        limits        TYPE ty_s_limits OPTIONAL
        label         TYPE string OPTIONAL
        color         TYPE string OPTIONAL
        error_color   TYPE string OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

    "! A Pareto chart: the categories as bars from the largest down, their
    "! cumulative share in % as a line on a second axis (y1, 0 to 100) on
    "! the right, and a line across at cutoff %.
    "!
    "! Render with plugins = z2ui5_cl_cci_chartjs=&gt;cs_plugin-annotation.
    "!
    "! @parameter items      | the categories, in any order; their color is
    "!                        not used
    "! @parameter label      | what the bars count - the dataset's label
    "! @parameter color      | the bars; empty: blue
    "! @parameter line_color | the cumulative line; empty: orange
    "! @parameter cutoff     | the line across, in %; 0: none
    "! @parameter title      | shown above the chart; empty: none
    "! @parameter result     | the configuration
    CLASS-METHODS pareto
      IMPORTING
        items         TYPE ty_t_category
        label         TYPE string OPTIONAL
        color         TYPE string OPTIONAL
        line_color    TYPE string OPTIONAL
        cutoff        TYPE ty_value DEFAULT 80
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

    "! A burn-down chart: a day per label from start to finish, the ideal
    "! line from total down to 0 on the last day, and the work that remains
    "! as a line up to the last day of actual. A day without a row keeps the
    "! remaining work of the day before (the first day: total).
    "!
    "! @parameter start  | the first day
    "! @parameter finish | the last day
    "! @parameter total  | the work at the start - hours, story points
    "! @parameter actual | the remaining work, of the days it was counted;
    "!                     two rows of one day are added up
    "! @parameter title  | shown above the chart; empty: none
    "! @parameter result | the configuration
    CLASS-METHODS burn_down
      IMPORTING
        start         TYPE d
        finish        TYPE d
        total         TYPE ty_value
        actual        TYPE ty_t_day OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

    "! Box plots: per label a box from the first to the third quartile with
    "! the median, whiskers and outliers - or a violin, the density of the
    "! values. The plugin computes them from the raw values.
    "!
    "! Render with plugins = z2ui5_cl_cci_chartjs=&gt;cs_plugin-boxplot.
    "!
    "! @parameter labels | the boxes of a series
    "! @parameter series | the values; boxes of two series stand side by side
    "! @parameter violin | abap_true: violins instead of boxes
    "! @parameter title  | shown above the chart; empty: none
    "! @parameter result | the configuration
    CLASS-METHODS box_plot
      IMPORTING
        labels        TYPE string_table
        series        TYPE ty_t_box_series
        violin        TYPE abap_bool OPTIONAL
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

    "! A funnel: one step per category, top first, each as wide as its
    "! value and narrowing to the next.
    "!
    "! Render with plugins = z2ui5_cl_cci_chartjs=&gt;cs_plugin-funnel, and
    "! datalabels for the values on the steps.
    "!
    "! @parameter steps  | the steps, top first; when none has a colour, the
    "!                     plugin colours them in blues
    "! @parameter title  | shown above the chart; empty: none
    "! @parameter result | the configuration
    CLASS-METHODS funnel
      IMPORTING
        steps         TYPE ty_t_category
        title         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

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
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_chart.

    "! the days of a calendar heatmap, one row per day, ascending - the
    "! values of a day added up
    CLASS-METHODS days_summed
      IMPORTING
        days          TYPE ty_t_day
      RETURNING
        VALUE(result) TYPE ty_t_day.

    "! a column of a waterfall
    CLASS-METHODS add_span
      IMPORTING
        label   TYPE string
        from    TYPE ty_value
        to      TYPE ty_value
        color   TYPE string
      CHANGING
        dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset
        labels  TYPE string_table.

    "! the lines of a control chart, as annotations
    CLASS-METHODS limit_lines
      IMPORTING
        limits        TYPE ty_s_limits
        color         TYPE string
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_shapes.

    "! a value with at most two decimals, as text
    "! every value of every list of a box plot, for the range of its axis
    CLASS-METHODS all_values
      IMPORTING
        series        TYPE ty_t_box_series
      RETURNING
        VALUE(result) TYPE ty_t_value.
    CLASS-METHODS rounded
      IMPORTING
        val           TYPE ty_value
      RETURNING
        VALUE(result) TYPE string.

    "! a colour, or the default when it is empty
    CLASS-METHODS color_or
      IMPORTING
        val           TYPE string
        fallback      TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! a threshold as an annotation line
    CLASS-METHODS annotation_of
      IMPORTING
        threshold     TYPE ty_s_threshold
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_chartjs=>ty_annotations.

ENDCLASS.


CLASS /z2ui5/cl_cci_chartjs_cfg IMPLEMENTATION.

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

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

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

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-sankey
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.

    LOOP AT flows INTO DATA(ls_flow).
      INSERT VALUE #( from = ls_flow-from
                      to   = ls_flow-to
                      flow = number( ls_flow-value ) ) INTO TABLE ls_dataset-data_flow.
    ENDLOOP.
    ls_dataset-nodes = nodes.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD treemap.

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-treemap
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.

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
    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-matrix
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.
    result-options-scales-y-type   = `category`.
    result-options-scales-y-offset = /z2ui5/cl_cci_chartjs=>cs_flag-true.
    result-options-scales-y-labels = VALUE #( ( `Mon` ) ( `Tue` ) ( `Wed` ) ( `Thu` ) ( `Fri` ) ( `Sat` ) ( `Sun` ) ).
    result-options-scales-x-type   = `category`.
    result-options-scales-x-offset = /z2ui5/cl_cci_chartjs=>cs_flag-true.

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

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-choropleth
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.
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

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-bubble_map
                    labels = VALUE #( )
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.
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

  METHOD waterfall.

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA lt_label TYPE string_table.

    DATA(lv_up) = color_or( val      = color_up
                            fallback = `#107e3e` ).
    DATA(lv_down) = color_or( val      = color_down
                              fallback = `#bb0000` ).
    DATA(lv_total) = color_or( val      = color_total
                               fallback = `#0a6ed1` ).

    " upright floating bars: data_span carries the pair in x, the label in y
    ls_dataset-parsing = VALUE #( x_axis_key = `y`
                                  y_axis_key = `x` ).
    " the change at the end of each bar, left out where it would overlap
    ls_dataset-datalabels-display = `auto`.
    ls_dataset-datalabels-anchor  = `end`.
    ls_dataset-datalabels-align   = `end`.

    add_span( EXPORTING label   = start_label
                        from    = 0
                        to      = start
                        color   = lv_total
              CHANGING  dataset = ls_dataset
                        labels  = lt_label ).
    DATA(lv_run) = start.
    LOOP AT steps INTO DATA(ls_step).
      IF ls_step-total = abap_true.
        add_span( EXPORTING label   = ls_step-label
                            from    = 0
                            to      = lv_run
                            color   = lv_total
                  CHANGING  dataset = ls_dataset
                            labels  = lt_label ).
        CONTINUE.
      ENDIF.
      add_span( EXPORTING label   = ls_step-label
                          from    = lv_run
                          to      = lv_run + ls_step-value
                          color   = COND #( WHEN ls_step-value < 0 THEN lv_down ELSE lv_up )
                CHANGING  dataset = ls_dataset
                          labels  = lt_label ).
      lv_run = lv_run + ls_step-value.
    ENDLOOP.
    IF end_label IS NOT INITIAL.
      add_span( EXPORTING label   = end_label
                          from    = 0
                          to      = lv_run
                          color   = lv_total
                CHANGING  dataset = ls_dataset
                          labels  = lt_label ).
    ENDIF.

    result = frame( type   = `bar`
                    labels = lt_label
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.
    " room above the highest bar for its label
    result-options-layout-padding-top = `24`.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD add_span.

    INSERT label INTO TABLE labels.
    INSERT VALUE #( x = VALUE #( ( number( from ) )
                                 ( number( to ) ) )
                    y = label ) INTO TABLE dataset-data_span.
    INSERT color INTO TABLE dataset-background_color_t.

  ENDMETHOD.

  METHOD control_limits.

    DATA lv_sum TYPE f.
    DATA lv_squares TYPE f.

    DATA(lv_count) = lines( values ).
    IF lv_count = 0.
      RETURN.
    ENDIF.
    LOOP AT values INTO DATA(lv_value).
      lv_sum = lv_sum + lv_value.
    ENDLOOP.
    DATA(lv_mean) = lv_sum / lv_count.
    IF lv_count > 1.
      LOOP AT values INTO lv_value.
        lv_squares = lv_squares + ( lv_value - lv_mean ) ** 2.
      ENDLOOP.
      result-sigma = sqrt( lv_squares / ( lv_count - 1 ) ).
    ENDIF.
    result-center = lv_mean.
    result-ucl    = result-center + 3 * result-sigma.
    result-lcl    = result-center - 3 * result-sigma.

  ENDMETHOD.

  METHOD control_chart.

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    DATA(lv_color) = color_or( val      = color
                               fallback = `#0a6ed1` ).
    DATA(lv_error) = color_or( val      = error_color
                               fallback = `#bb0000` ).
    DATA(ls_limits) = limits.
    IF ls_limits-ucl <= ls_limits-lcl.
      ls_limits = control_limits( values ).
    ELSEIF ls_limits-center IS INITIAL.
      ls_limits-center = control_limits( values )-center.
    ENDIF.

    result = frame( type   = `line`
                    labels = labels
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.

    ls_dataset-label        = label.
    ls_dataset-data         = data_of( values ).
    ls_dataset-border_color = lv_color.
    ls_dataset-point_radius = 4.
    LOOP AT values INTO DATA(lv_value).
      DATA(lv_point) = COND string( WHEN lv_value > ls_limits-ucl OR lv_value < ls_limits-lcl
                                    THEN lv_error
                                    ELSE lv_color ).
      INSERT lv_point INTO TABLE ls_dataset-point_background_color_t.
      INSERT lv_point INTO TABLE ls_dataset-point_border_color_t.
    ENDLOOP.
    INSERT ls_dataset INTO TABLE result-data-datasets.

    result-options-plugins-annotation-annotations = limit_lines( limits = ls_limits
                                                                 color  = lv_error ).
    " the limits inside the axis, with a margin - an annotation outside the
    " axis is not drawn and does not widen it
    DATA(lv_margin) = CONV ty_value( ( ls_limits-ucl - ls_limits-lcl ) / 6 ).
    result-options-scales-y-suggested_min = rounded( ls_limits-lcl - lv_margin ).
    result-options-scales-y-suggested_max = rounded( ls_limits-ucl + lv_margin ).

  ENDMETHOD.

  METHOD limit_lines.

    result-shape1 = annotation_of( VALUE #( value = limits-center
                                            label = |CL { rounded( limits-center ) }|
                                            color = `#107e3e` ) ).
    result-shape2 = annotation_of( VALUE #( value = limits-ucl
                                            label = |UCL { rounded( limits-ucl ) }|
                                            color = color ) ).
    result-shape3 = annotation_of( VALUE #( value = limits-lcl
                                            label = |LCL { rounded( limits-lcl ) }|
                                            color = color ) ).

  ENDMETHOD.

  METHOD pareto.

    DATA ls_bars TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA ls_line TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA lt_label TYPE string_table.
    DATA lv_total TYPE ty_value.
    DATA lv_running TYPE ty_value.

    DATA(lt_item) = items.
    SORT lt_item BY value DESCENDING.
    LOOP AT lt_item INTO DATA(ls_item).
      lv_total = lv_total + ls_item-value.
    ENDLOOP.

    ls_bars-label            = label.
    ls_bars-background_color = color_or( val      = color
                                         fallback = `#0a6ed1` ).
    ls_bars-y_axis_id        = `y`.
    ls_bars-order            = 2.
    ls_line-type             = `line`.
    ls_line-label            = `Cumulative %`.
    ls_line-border_color     = color_or( val      = line_color
                                         fallback = `#e9730c` ).
    ls_line-background_color = ls_line-border_color.
    ls_line-y_axis_id        = `y1`.
    ls_line-order            = 1.
    LOOP AT lt_item INTO ls_item.
      INSERT ls_item-label INTO TABLE lt_label.
      INSERT number( ls_item-value ) INTO TABLE ls_bars-data.
      lv_running = lv_running + ls_item-value.
      IF lv_total <> 0.
        INSERT rounded( lv_running * 100 / lv_total ) INTO TABLE ls_line-data.
      ENDIF.
    ENDLOOP.

    result = frame( type   = `bar`
                    labels = lt_label
                    title  = title ).
    INSERT ls_line INTO TABLE result-data-datasets.
    INSERT ls_bars INTO TABLE result-data-datasets.
    result-options-scales-y-begin_at_zero            = abap_true.
    result-options-scales-y1-min                     = `0`.
    result-options-scales-y1-max                     = `100`.
    result-options-scales-y1-position                = `right`.
    result-options-scales-y1-grid-draw_on_chart_area = /z2ui5/cl_cci_chartjs=>cs_flag-false.
    result-options-scales-y1-title-display           = abap_true.
    result-options-scales-y1-title-text              = `%`.

    IF cutoff > 0.
      result-options-plugins-annotation-annotations-shape1 = VALUE #(
          type         = `line`
          scaleid      = `y1`
          value        = number( cutoff )
          border_color = `#6a6d70`
          border_width = `1`
          label        = VALUE #( display  = abap_true
                                  content  = |{ number( cutoff ) } %|
                                  position = `end` ) ).
    ENDIF.

  ENDMETHOD.

  METHOD burn_down.

    DATA ls_ideal TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA ls_actual TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA lt_label TYPE string_table.

    DATA(lt_day) = days_summed( actual ).
    DELETE lt_day WHERE date < start OR date > finish.
    DATA(lv_last) = COND d( WHEN lt_day IS INITIAL THEN start - 1 ELSE lt_day[ lines( lt_day ) ]-date ).
    DATA(lv_days) = finish - start.
    DATA(lv_rest) = total.

    ls_ideal-label             = `Ideal`.
    ls_ideal-border_color      = `#6a6d70`.
    ls_ideal-border_dash       = VALUE #( ( 6 ) ( 6 ) ).
    ls_actual-label            = `Remaining`.
    ls_actual-border_color     = `#0a6ed1`.
    ls_actual-background_color = `#0a6ed1`.

    DATA(lv_date) = start.
    WHILE lv_date <= finish.
      INSERT iso_date( lv_date ) INTO TABLE lt_label.
      IF lv_days > 0.
        INSERT rounded( total - total * ( lv_date - start ) / lv_days ) INTO TABLE ls_ideal-data.
      ELSE.
        INSERT number( total ) INTO TABLE ls_ideal-data.
      ENDIF.
      IF lv_date <= lv_last.
        " a day without a row: what remained the day before
        lv_rest = VALUE #( lt_day[ date = lv_date ]-value DEFAULT lv_rest ).
        INSERT number( lv_rest ) INTO TABLE ls_actual-data.
      ENDIF.
      lv_date = lv_date + 1.
    ENDWHILE.

    result = frame( type   = `line`
                    labels = lt_label
                    title  = title ).
    INSERT ls_ideal INTO TABLE result-data-datasets.
    INSERT ls_actual INTO TABLE result-data-datasets.
    result-options-scales-y-begin_at_zero = abap_true.

  ENDMETHOD.

  METHOD box_plot.

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    result = frame( type   = COND #( WHEN violin = abap_true
                                     THEN /z2ui5/cl_cci_chartjs=>cs_type-violin
                                     ELSE /z2ui5/cl_cci_chartjs=>cs_type-boxplot )
                    labels = labels
                    title  = title ).
    IF lines( series ) < 2.
      result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.
    ENDIF.

    " the axis spans the values plus a tenth of their range on each side - a
    " spread of a few grams at 500 g must not sit flat on an axis from 0
    DATA(lt_all) = all_values( series ).
    SORT lt_all BY table_line.
    IF lt_all IS NOT INITIAL.
      DATA(lv_low) = lt_all[ 1 ].
      DATA(lv_high) = lt_all[ lines( lt_all ) ].
      DATA(lv_margin) = COND ty_value( WHEN lv_high > lv_low THEN ( lv_high - lv_low ) / 10 ELSE 1 ).
      result-options-scales-y-min = rounded( lv_low - lv_margin ).
      result-options-scales-y-max = rounded( lv_high + lv_margin ).
    ENDIF.

    LOOP AT series INTO DATA(ls_series).
      CLEAR ls_dataset.
      ls_dataset-label        = ls_series-label.
      ls_dataset-border_color = ls_series-color.
      IF ls_series-color IS NOT INITIAL.
        ls_dataset-border_width = 1.
      ENDIF.
      " #rrggbb and 80: the same colour, half transparent
      IF strlen( ls_series-color ) = 7.
        ls_dataset-background_color = |{ ls_series-color }80|.
      ELSE.
        ls_dataset-background_color = ls_series-color.
      ENDIF.
      LOOP AT ls_series-lists INTO DATA(lt_value).
        INSERT data_of( lt_value ) INTO TABLE ls_dataset-data_lists.
      ENDLOOP.
      INSERT ls_dataset INTO TABLE result-data-datasets.
    ENDLOOP.

  ENDMETHOD.

  METHOD all_values.

    LOOP AT series INTO DATA(ls_series).
      LOOP AT ls_series-lists INTO DATA(lt_value).
        INSERT LINES OF lt_value INTO TABLE result.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD funnel.

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA lt_label TYPE string_table.

    " the plugin draws shares from 0 to 1 and labels them in per cent: every
    " step as its share of the largest one, the number itself in the label
    DATA lv_top TYPE ty_value.
    LOOP AT steps INTO DATA(ls_top).
      IF ls_top-value > lv_top.
        lv_top = ls_top-value.
      ENDIF.
    ENDLOOP.
    LOOP AT steps INTO DATA(ls_step).
      INSERT |{ ls_step-label } ({ number( ls_step-value ) })| INTO TABLE lt_label.
      INSERT rounded( COND ty_value( WHEN lv_top > 0 THEN ls_step-value / lv_top ELSE 0 ) )
             INTO TABLE ls_dataset-data.
      INSERT ls_step-color INTO TABLE ls_dataset-background_color_t.
    ENDLOOP.
    " no colour at all: the plugin's blues, darker for a larger step; else a
    " step without one in the first colour of the palette
    DATA(lt_given) = ls_dataset-background_color_t.
    DELETE lt_given WHERE table_line IS INITIAL.
    IF lt_given IS INITIAL.
      CLEAR ls_dataset-background_color_t.
    ENDIF.
    LOOP AT ls_dataset-background_color_t ASSIGNING FIELD-SYMBOL(<lv_color>) WHERE table_line IS INITIAL.
      <lv_color> = `#5899da`.
    ENDLOOP.

    " the labels of the datalabels plugin are sized to fit a step
    ls_dataset-datalabels-font-size = 12.

    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-funnel
                    labels = lt_label
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD rounded.

    result = number( round( val = val
                            dec = 2 ) ).

  ENDMETHOD.

  METHOD color_or.

    result = COND #( WHEN val IS INITIAL THEN fallback ELSE val ).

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
    result-options-maintain_aspect_ratio = /z2ui5/cl_cci_chartjs=>cs_flag-false.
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
