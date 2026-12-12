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
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_value WITH DEFAULT KEY.
    TYPES:
      "! One series: a part of each stacked bar, a bar or a line - one value
      "! per label, in the order of the labels
      BEGIN OF ty_s_series,
        label  TYPE string,
        "! any CSS colour; empty: the Chart.js default
        color  TYPE string,
        values TYPE ty_t_value,
      END OF ty_s_series.
    TYPES ty_t_series TYPE STANDARD TABLE OF ty_s_series WITH DEFAULT KEY.
    TYPES:
      "! A horizontal line across the chart at a value of the y axis
      BEGIN OF ty_s_threshold,
        value TYPE ty_value,
        "! shown at the start of the line; empty: no label
        label TYPE string,
        "! any CSS colour; empty: the plugin's default
        color TYPE string,
      END OF ty_s_threshold.
    TYPES ty_t_threshold TYPE STANDARD TABLE OF ty_s_threshold WITH DEFAULT KEY.
    TYPES:
      "! A bar of a timeline: in the row named row, from from to to
      BEGIN OF ty_s_span,
        row  TYPE string,
        from TYPE ty_value,
        to   TYPE ty_value,
      END OF ty_s_span.
    TYPES ty_t_span TYPE STANDARD TABLE OF ty_s_span WITH DEFAULT KEY.
    TYPES:
      "! The bars of a timeline that belong together - one legend entry
      BEGIN OF ty_s_span_series,
        label TYPE string,
        color TYPE string,
        spans TYPE ty_t_span,
      END OF ty_s_span_series.
    TYPES ty_t_span_series TYPE STANDARD TABLE OF ty_s_span_series WITH DEFAULT KEY.
    TYPES:
      "! A flow of a sankey chart from one node to another
      BEGIN OF ty_s_flow,
        from  TYPE string,
        to    TYPE string,
        value TYPE ty_value,
      END OF ty_s_flow.
    TYPES ty_t_flow TYPE STANDARD TABLE OF ty_s_flow WITH DEFAULT KEY.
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
    TYPES ty_t_tree_item TYPE STANDARD TABLE OF ty_s_tree_item WITH DEFAULT KEY.
    TYPES:
      "! The value of a day; two rows of one day are added up
      BEGIN OF ty_s_day,
        date  TYPE d,
        value TYPE ty_value,
      END OF ty_s_day.
    TYPES ty_t_day TYPE STANDARD TABLE OF ty_s_day WITH DEFAULT KEY.
    TYPES:
      "! The value of a country
      BEGIN OF ty_s_country,
        "! ISO 3166-1 alpha-2 (DE), the numeric code or the English name
        code  TYPE string,
        value TYPE ty_value,
        "! shown in the tooltip instead of the name of the country
        text  TYPE string,
      END OF ty_s_country.
    TYPES ty_t_country TYPE STANDARD TABLE OF ty_s_country WITH DEFAULT KEY.
    TYPES:
      "! A place on the world map
      BEGIN OF ty_s_place,
        key       TYPE string,
        name      TYPE string,
        latitude  TYPE ty_value,
        longitude TYPE ty_value,
        value     TYPE ty_value,
      END OF ty_s_place.
    TYPES ty_t_place TYPE STANDARD TABLE OF ty_s_place WITH DEFAULT KEY.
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
    TYPES ty_t_step TYPE STANDARD TABLE OF ty_s_step WITH DEFAULT KEY.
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
    TYPES ty_t_category TYPE STANDARD TABLE OF ty_s_category WITH DEFAULT KEY.
    "! The values of one box per label
    TYPES ty_t_value_list TYPE STANDARD TABLE OF ty_t_value WITH DEFAULT KEY.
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
    TYPES ty_t_box_series TYPE STANDARD TABLE OF ty_s_box_series WITH DEFAULT KEY.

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
    DATA ls_series LIKE LINE OF series.
      DATA temp134 TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    result = frame( type   = `bar`
                    labels = labels
                    title  = title ).

    LOOP AT series INTO ls_series.
      CLEAR temp134.
      temp134-label = ls_series-label.
      temp134-background_color = ls_series-color.
      temp134-data = data_of( ls_series-values ).
      INSERT temp134 INTO TABLE result-data-datasets.
    ENDLOOP.

    result-options-scales-x-stacked = abap_true.
    result-options-scales-y-stacked = abap_true.
    IF horizontal = abap_true.
      result-options-index_axis = `y`.
    ENDIF.

  ENDMETHOD.

  METHOD bar_line.
    DATA ls_line LIKE LINE OF lines.
      DATA temp135 TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA ls_bar LIKE LINE OF bars.
      DATA temp136 TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA ls_threshold LIKE LINE OF thresholds.

    result = frame( type   = `bar`
                    labels = labels
                    title  = title ).

    " the lines first in the legend and on top of the bars: a lower order is
    " drawn later
    LOOP AT lines INTO ls_line.
      CLEAR temp135.
      temp135-type = `line`.
      temp135-label = ls_line-label.
      temp135-border_color = ls_line-color.
      temp135-background_color = ls_line-color.
      temp135-order = 1.
      temp135-data = data_of( ls_line-values ).
      INSERT temp135 INTO TABLE result-data-datasets.
    ENDLOOP.

    LOOP AT bars INTO ls_bar.
      CLEAR temp136.
      temp136-label = ls_bar-label.
      temp136-background_color = ls_bar-color.
      temp136-order = 2.
      temp136-data = data_of( ls_bar-values ).
      INSERT temp136 INTO TABLE result-data-datasets.
    ENDLOOP.

    " one shape each - ty_shapes has five
    LOOP AT thresholds INTO ls_threshold.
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
    DATA ls_series LIKE LINE OF series.
      DATA ls_span LIKE LINE OF ls_series-spans.
        DATA temp137 TYPE /z2ui5/cl_cci_chartjs=>ty_span_data.
        DATA temp99 TYPE string_table.

    result = frame( type   = `bar`
                    labels = rows
                    title  = title ).
    result-options-index_axis = `y`.

    LOOP AT series INTO ls_series.
      CLEAR ls_dataset.
      ls_dataset-label            = ls_series-label.
      ls_dataset-background_color = ls_series-color.
      LOOP AT ls_series-spans INTO ls_span.
        CLEAR temp137.
        CLEAR temp99.
        INSERT number( ls_span-from ) INTO TABLE temp99.
        INSERT number( ls_span-to ) INTO TABLE temp99.
        temp137-x = temp99.
        temp137-y = ls_span-row.
        INSERT temp137 INTO TABLE ls_dataset-data_span.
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

    DATA temp138 TYPE string_table.
    DATA ls_flow LIKE LINE OF flows.
      DATA temp139 TYPE /z2ui5/cl_cci_chartjs=>ty_flow_data.
    CLEAR temp138.
    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-sankey
                    labels = temp138
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.

    LOOP AT flows INTO ls_flow.
      CLEAR temp139.
      temp139-from = ls_flow-from.
      temp139-to = ls_flow-to.
      temp139-flow = number( ls_flow-value ).
      INSERT temp139 INTO TABLE ls_dataset-data_flow.
    ENDLOOP.
    ls_dataset-nodes = nodes.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD treemap.

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    DATA temp140 TYPE string_table.
    DATA ls_item LIKE LINE OF items.
      DATA temp141 TYPE /z2ui5/cl_cci_chartjs=>ty_tree_data.
    CLEAR temp140.
    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-treemap
                    labels = temp140
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.

    ls_dataset-label = title.
    LOOP AT items INTO ls_item.
      CLEAR temp141.
      temp141-group = ls_item-group.
      temp141-name = ls_item-name.
      temp141-value = number( ls_item-value ).
      temp141-color = ls_item-color.
      INSERT temp141 INTO TABLE ls_dataset-tree.
    ENDLOOP.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD calendar_heatmap.

    " 1900-01-01 was a Monday: the days since then, MOD 7, are the weekday
    CONSTANTS lc_monday TYPE d VALUE '19000101'.
    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    DATA temp142 TYPE string_table.
    DATA temp143 TYPE string_table.
    DATA lt_day TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_day.
      DATA lv_first TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_day-date.
      FIELD-SYMBOLS <temp101> LIKE LINE OF lt_day.
      DATA temp102 LIKE sy-tabix.
      DATA lv_last TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_day-date.
      FIELD-SYMBOLS <temp103> LIKE LINE OF lt_day.
      DATA temp104 LIKE sy-tabix.
      DATA lv_date LIKE lv_first.
        DATA lv_weekday TYPE i.
        DATA temp145 TYPE d.
        DATA lv_week TYPE string.
        DATA temp146 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_value.
        DATA temp147 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_day.
        DATA lv_value LIKE temp146.
        DATA temp148 TYPE /z2ui5/cl_cci_chartjs=>ty_matrix_data.
        FIELD-SYMBOLS <temp105> LIKE LINE OF result-options-scales-y-labels.
        DATA temp106 LIKE sy-tabix.
    CLEAR temp142.
    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-matrix
                    labels = temp142
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.
    result-options-scales-y-type   = `category`.
    result-options-scales-y-offset = /z2ui5/cl_cci_chartjs=>cs_flag-true.
    CLEAR temp143.
    INSERT `Mon` INTO TABLE temp143.
    INSERT `Tue` INTO TABLE temp143.
    INSERT `Wed` INTO TABLE temp143.
    INSERT `Thu` INTO TABLE temp143.
    INSERT `Fri` INTO TABLE temp143.
    INSERT `Sat` INTO TABLE temp143.
    INSERT `Sun` INTO TABLE temp143.
    result-options-scales-y-labels = temp143.
    result-options-scales-x-type   = `category`.
    result-options-scales-x-offset = /z2ui5/cl_cci_chartjs=>cs_flag-true.

    ls_dataset-label       = title.
    ls_dataset-value_color = color.

    lt_day = days_summed( days ).
    IF lt_day IS NOT INITIAL.
      temp102 = sy-tabix.
      READ TABLE lt_day INDEX 1 ASSIGNING <temp101>.
      sy-tabix = temp102.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_first = <temp101>-date.
      temp104 = sy-tabix.
      READ TABLE lt_day INDEX lines( lt_day ) ASSIGNING <temp103>.
      sy-tabix = temp104.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_last  = <temp103>-date.
      lv_date = lv_first.
      WHILE lv_date <= lv_last.
        lv_weekday = ( lv_date - lc_monday ) MOD 7.
        temp145 = lv_date - lv_weekday.
        lv_week = iso_date( temp145 ).
        IF lv_weekday = 0 OR lv_date = lv_first.
          INSERT lv_week INTO TABLE result-options-scales-x-labels.
        ENDIF.
        " a day without a row is a cell of 0
        CLEAR temp146.
        READ TABLE lt_day INTO temp147 WITH KEY date = lv_date.
        IF sy-subrc = 0.
          temp146 = temp147-value.
        ENDIF.
        lv_value = temp146.
        CLEAR temp148.
        temp148-x = lv_week.
        temp106 = sy-tabix.
        READ TABLE result-options-scales-y-labels INDEX lv_weekday + 1 ASSIGNING <temp105>.
        sy-tabix = temp106.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp148-y = <temp105>.
        temp148-v = number( lv_value ).
        temp148-d = iso_date( lv_date ).
        INSERT temp148 INTO TABLE ls_dataset-data_matrix.
        lv_date = lv_date + 1.
      ENDWHILE.
    ENDIF.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD days_summed.

    DATA ls_day LIKE LINE OF days.
      DATA temp149 LIKE sy-subrc.
        FIELD-SYMBOLS <temp150> LIKE LINE OF result.
        DATA temp151 LIKE sy-tabix.
        FIELD-SYMBOLS <temp107> LIKE LINE OF result.
        DATA temp108 LIKE sy-tabix.
    LOOP AT days INTO ls_day WHERE date IS NOT INITIAL.
      READ TABLE result WITH KEY date = ls_day-date TRANSPORTING NO FIELDS.
      temp149 = sy-subrc.
      IF temp149 = 0.
        temp151 = sy-tabix.
        READ TABLE result WITH KEY date = ls_day-date ASSIGNING <temp150>.
        sy-tabix = temp151.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp108 = sy-tabix.
        READ TABLE result WITH KEY date = ls_day-date ASSIGNING <temp107>.
        sy-tabix = temp108.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        <temp150>-value = <temp107>-value + ls_day-value.
      ELSE.
        INSERT ls_day INTO TABLE result.
      ENDIF.
    ENDLOOP.
    SORT result BY date ASCENDING.

  ENDMETHOD.

  METHOD geo_choropleth.

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    DATA temp152 TYPE string_table.
    DATA ls_value LIKE LINE OF values.
      DATA temp153 TYPE /z2ui5/cl_cci_chartjs=>ty_geo_data.
    CLEAR temp152.
    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-choropleth
                    labels = temp152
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
    LOOP AT values INTO ls_value.
      CLEAR temp153.
      temp153-key = ls_value-code.
      temp153-value = number( ls_value-value ).
      temp153-description = ls_value-text.
      INSERT temp153 INTO TABLE ls_dataset-data_geo.
    ENDLOOP.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD geo_bubbles.

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.

    DATA temp154 TYPE string_table.
    DATA temp155 TYPE string_table.
    DATA ls_point LIKE LINE OF points.
      DATA temp157 TYPE /z2ui5/cl_cci_chartjs=>ty_geo_data.
    CLEAR temp154.
    result = frame( type   = /z2ui5/cl_cci_chartjs=>cs_type-bubble_map
                    labels = temp154
                    title  = title ).
    result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.
    result-options-scales-projection-axis       = `x`.
    result-options-scales-projection-projection = `equalEarth`.
    result-options-scales-size-axis             = `x`.
    CLEAR temp155.
    INSERT `4` INTO TABLE temp155.
    INSERT `28` INTO TABLE temp155.
    result-options-scales-size-range            = temp155.

    ls_dataset-label            = label.
    ls_dataset-background_color = color.
    ls_dataset-border_color     = color.
    LOOP AT points INTO ls_point.
      CLEAR temp157.
      temp157-key = ls_point-key.
      temp157-latitude = number( ls_point-latitude ).
      temp157-longitude = number( ls_point-longitude ).
      temp157-value = number( ls_point-value ).
      temp157-description = ls_point-name.
      INSERT temp157 INTO TABLE ls_dataset-data_geo.
    ENDLOOP.
    INSERT ls_dataset INTO TABLE result-data-datasets.

  ENDMETHOD.

  METHOD waterfall.

    DATA ls_dataset TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA lt_label TYPE string_table.

    DATA lv_up TYPE string.
    DATA lv_down TYPE string.
    DATA lv_total TYPE string.
    DATA lv_run LIKE start.
    DATA ls_step LIKE LINE OF steps.
      DATA temp158 TYPE string.
    lv_up = color_or( val      = color_up
                            fallback = `#107e3e` ).
    lv_down = color_or( val      = color_down
                              fallback = `#bb0000` ).
    lv_total = color_or( val      = color_total
                               fallback = `#0a6ed1` ).

    " upright floating bars: data_span carries the pair in x, the label in y
    CLEAR ls_dataset-parsing.
    ls_dataset-parsing-x_axis_key = `y`.
    ls_dataset-parsing-y_axis_key = `x`.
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
    lv_run = start.
    LOOP AT steps INTO ls_step.
      IF ls_step-total = abap_true.
        add_span( EXPORTING label   = ls_step-label
                            from    = 0
                            to      = lv_run
                            color   = lv_total
                  CHANGING  dataset = ls_dataset
                            labels  = lt_label ).
        CONTINUE.
      ENDIF.
      IF ls_step-value < 0.
        temp158 = lv_down.
      ELSE.
        temp158 = lv_up.
      ENDIF.
      add_span( EXPORTING label   = ls_step-label
                          from    = lv_run
                          to      = lv_run + ls_step-value
                          color   = temp158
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
    DATA temp159 TYPE /z2ui5/cl_cci_chartjs=>ty_span_data.
    DATA temp109 TYPE string_table.

    INSERT label INTO TABLE labels.
    CLEAR temp159.
    CLEAR temp109.
    INSERT number( from ) INTO TABLE temp109.
    INSERT number( to ) INTO TABLE temp109.
    temp159-x = temp109.
    temp159-y = label.
    INSERT temp159 INTO TABLE dataset-data_span.
    INSERT color INTO TABLE dataset-background_color_t.

  ENDMETHOD.

  METHOD control_limits.

    DATA lv_sum TYPE f.
    DATA lv_squares TYPE f.

    DATA lv_count TYPE i.
    DATA lv_value LIKE LINE OF values.
    DATA lv_mean TYPE f.
    lv_count = lines( values ).
    IF lv_count = 0.
      RETURN.
    ENDIF.
    LOOP AT values INTO lv_value.
      lv_sum = lv_sum + lv_value.
    ENDLOOP.
    lv_mean = lv_sum / lv_count.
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

    DATA lv_color TYPE string.
    DATA lv_error TYPE string.
    DATA ls_limits LIKE limits.
    DATA lv_value LIKE LINE OF values.
      DATA temp160 TYPE string.
      DATA lv_point LIKE temp160.
    DATA temp161 TYPE ty_value.
    DATA lv_margin LIKE temp161.
    lv_color = color_or( val      = color
                               fallback = `#0a6ed1` ).
    lv_error = color_or( val      = error_color
                               fallback = `#bb0000` ).
    ls_limits = limits.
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
    LOOP AT values INTO lv_value.
      IF lv_value > ls_limits-ucl OR lv_value < ls_limits-lcl.
        temp160 = lv_error.
      ELSE.
        temp160 = lv_color.
      ENDIF.
      lv_point = temp160.
      INSERT lv_point INTO TABLE ls_dataset-point_background_color_t.
      INSERT lv_point INTO TABLE ls_dataset-point_border_color_t.
    ENDLOOP.
    INSERT ls_dataset INTO TABLE result-data-datasets.

    result-options-plugins-annotation-annotations = limit_lines( limits = ls_limits
                                                                 color  = lv_error ).
    " the limits inside the axis, with a margin - an annotation outside the
    " axis is not drawn and does not widen it
    temp161 = ( ls_limits-ucl - ls_limits-lcl ) / 6.
    lv_margin = temp161.
    result-options-scales-y-suggested_min = rounded( ls_limits-lcl - lv_margin ).
    result-options-scales-y-suggested_max = rounded( ls_limits-ucl + lv_margin ).

  ENDMETHOD.

  METHOD limit_lines.

    DATA temp162 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_threshold.
    DATA temp163 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_threshold.
    DATA temp164 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_threshold.
    CLEAR temp162.
    temp162-value = limits-center.
    temp162-label = |CL { rounded( limits-center ) }|.
    temp162-color = `#107e3e`.
    result-shape1 = annotation_of( temp162 ).
    CLEAR temp163.
    temp163-value = limits-ucl.
    temp163-label = |UCL { rounded( limits-ucl ) }|.
    temp163-color = color.
    result-shape2 = annotation_of( temp163 ).
    CLEAR temp164.
    temp164-value = limits-lcl.
    temp164-label = |LCL { rounded( limits-lcl ) }|.
    temp164-color = color.
    result-shape3 = annotation_of( temp164 ).

  ENDMETHOD.

  METHOD pareto.

    DATA ls_bars TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA ls_line TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA lt_label TYPE string_table.
    DATA lv_total TYPE ty_value.
    DATA lv_running TYPE ty_value.

    DATA lt_item LIKE items.
    DATA ls_item LIKE LINE OF lt_item.
    lt_item = items.
    SORT lt_item BY value DESCENDING.
    LOOP AT lt_item INTO ls_item.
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
      CLEAR result-options-plugins-annotation-annotations-shape1.
      result-options-plugins-annotation-annotations-shape1-type = `line`.
      result-options-plugins-annotation-annotations-shape1-scaleid = `y1`.
      result-options-plugins-annotation-annotations-shape1-value = number( cutoff ).
      result-options-plugins-annotation-annotations-shape1-border_color = `#6a6d70`.
      result-options-plugins-annotation-annotations-shape1-border_width = `1`.
      CLEAR result-options-plugins-annotation-annotations-shape1-label.
      result-options-plugins-annotation-annotations-shape1-label-display = abap_true.
      result-options-plugins-annotation-annotations-shape1-label-content = |{ number( cutoff ) } %|.
      result-options-plugins-annotation-annotations-shape1-label-position = `end`.
    ENDIF.

  ENDMETHOD.

  METHOD burn_down.

    DATA ls_ideal TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA ls_actual TYPE /z2ui5/cl_cci_chartjs=>ty_dataset.
    DATA lt_label TYPE string_table.

    DATA lt_day TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_day.
    DATA temp165 TYPE d.
      FIELD-SYMBOLS <temp111> LIKE LINE OF lt_day.
      DATA temp112 LIKE sy-tabix.
    DATA lv_last LIKE temp165.
    DATA lv_days TYPE i.
    DATA lv_rest LIKE total.
    DATA temp166 TYPE /z2ui5/cl_cci_chartjs=>ty_dash.
    DATA lv_date LIKE start.
        DATA temp168 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_value.
        DATA temp169 TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_s_day.
    lt_day = days_summed( actual ).
    DELETE lt_day WHERE date < start OR date > finish.
    IF lt_day IS INITIAL.
      temp165 = start - 1.
    ELSE.
      temp112 = sy-tabix.
      READ TABLE lt_day INDEX lines( lt_day ) ASSIGNING <temp111>.
      sy-tabix = temp112.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp165 = <temp111>-date.
    ENDIF.
    lv_last = temp165.
    lv_days = finish - start.
    lv_rest = total.

    ls_ideal-label             = `Ideal`.
    ls_ideal-border_color      = `#6a6d70`.
    CLEAR temp166.
    INSERT 6 INTO TABLE temp166.
    INSERT 6 INTO TABLE temp166.
    ls_ideal-border_dash       = temp166.
    ls_actual-label            = `Remaining`.
    ls_actual-border_color     = `#0a6ed1`.
    ls_actual-background_color = `#0a6ed1`.

    lv_date = start.
    WHILE lv_date <= finish.
      INSERT iso_date( lv_date ) INTO TABLE lt_label.
      IF lv_days > 0.
        INSERT rounded( total - total * ( lv_date - start ) / lv_days ) INTO TABLE ls_ideal-data.
      ELSE.
        INSERT number( total ) INTO TABLE ls_ideal-data.
      ENDIF.
      IF lv_date <= lv_last.
        " a day without a row: what remained the day before
        CLEAR temp168.
        READ TABLE lt_day INTO temp169 WITH KEY date = lv_date.
        IF sy-subrc = 0.
          temp168 = temp169-value.
        ELSE.
          temp168 = lv_rest.
        ENDIF.
        lv_rest = temp168.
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

    DATA temp170 TYPE string.
    DATA lt_all TYPE /z2ui5/cl_cci_chartjs_cfg=>ty_t_value.
      DATA lv_low LIKE LINE OF lt_all.
      FIELD-SYMBOLS <temp113> LIKE LINE OF lt_all.
      DATA temp114 LIKE sy-tabix.
      DATA lv_high LIKE LINE OF lt_all.
      FIELD-SYMBOLS <temp115> LIKE LINE OF lt_all.
      DATA temp116 LIKE sy-tabix.
      DATA temp171 TYPE ty_value.
      DATA lv_margin LIKE temp171.
    DATA ls_series LIKE LINE OF series.
      DATA lt_value LIKE LINE OF ls_series-lists.
    IF violin = abap_true.
      temp170 = /z2ui5/cl_cci_chartjs=>cs_type-violin.
    ELSE.
      temp170 = /z2ui5/cl_cci_chartjs=>cs_type-boxplot.
    ENDIF.
    result = frame( type   = temp170
                    labels = labels
                    title  = title ).
    IF lines( series ) < 2.
      result-options-plugins-legend-display = /z2ui5/cl_cci_chartjs=>cs_flag-false.
    ENDIF.

    " the axis spans the values plus a tenth of their range on each side - a
    " spread of a few grams at 500 g must not sit flat on an axis from 0
    lt_all = all_values( series ).
    SORT lt_all BY table_line.
    IF lt_all IS NOT INITIAL.
      temp114 = sy-tabix.
      READ TABLE lt_all INDEX 1 ASSIGNING <temp113>.
      sy-tabix = temp114.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_low = <temp113>.
      temp116 = sy-tabix.
      READ TABLE lt_all INDEX lines( lt_all ) ASSIGNING <temp115>.
      sy-tabix = temp116.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_high = <temp115>.
      IF lv_high > lv_low.
        temp171 = ( lv_high - lv_low ) / 10.
      ELSE.
        temp171 = 1.
      ENDIF.
      lv_margin = temp171.
      result-options-scales-y-min = rounded( lv_low - lv_margin ).
      result-options-scales-y-max = rounded( lv_high + lv_margin ).
    ENDIF.

    LOOP AT series INTO ls_series.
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
      LOOP AT ls_series-lists INTO lt_value.
        INSERT data_of( lt_value ) INTO TABLE ls_dataset-data_lists.
      ENDLOOP.
      INSERT ls_dataset INTO TABLE result-data-datasets.
    ENDLOOP.

  ENDMETHOD.

  METHOD all_values.

    DATA ls_series LIKE LINE OF series.
      DATA lt_value LIKE LINE OF ls_series-lists.
    LOOP AT series INTO ls_series.
      LOOP AT ls_series-lists INTO lt_value.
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
    DATA ls_top LIKE LINE OF steps.
    DATA ls_step LIKE LINE OF steps.
      DATA temp172 LIKE LINE OF lt_label.
      DATA temp173 TYPE ty_value.
    DATA lt_given LIKE ls_dataset-background_color_t.
    FIELD-SYMBOLS <lv_color> LIKE LINE OF ls_dataset-background_color_t.
    LOOP AT steps INTO ls_top.
      IF ls_top-value > lv_top.
        lv_top = ls_top-value.
      ENDIF.
    ENDLOOP.
    LOOP AT steps INTO ls_step.
      temp172 = |{ ls_step-label } ({ number( ls_step-value ) })|.
      INSERT temp172 INTO TABLE lt_label.
      IF lv_top > 0.
        temp173 = ls_step-value / lv_top.
      ELSE.
        temp173 = 0.
      ENDIF.
      INSERT rounded( temp173 )
             INTO TABLE ls_dataset-data.
      INSERT ls_step-color INTO TABLE ls_dataset-background_color_t.
    ENDLOOP.
    " no colour at all: the plugin's blues, darker for a larger step; else a
    " step without one in the first colour of the palette
    lt_given = ls_dataset-background_color_t.
    DELETE lt_given WHERE table_line IS INITIAL.
    IF lt_given IS INITIAL.
      CLEAR ls_dataset-background_color_t.
    ENDIF.
    LOOP AT ls_dataset-background_color_t ASSIGNING <lv_color> WHERE table_line IS INITIAL.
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

    DATA temp174 TYPE string.
    IF val IS INITIAL.
      temp174 = fallback.
    ELSE.
      temp174 = val.
    ENDIF.
    result = temp174.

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

    DATA lv_value LIKE LINE OF values.
    LOOP AT values INTO lv_value.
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
