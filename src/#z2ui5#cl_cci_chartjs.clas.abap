"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Chart.js</p>
"!
"! The ABAP half of the z2ui5_cci.cc.ChartJs custom control: the view builder
"! that emits its XML element, plus the type tree of a Chart.js configuration.
"!
"! Fill a ty_chart structure, bind it to <em>config</em>, and the frontend
"! draws it. The structure mirrors the Chart.js configuration object one to
"! one, so the Chart.js documentation is the reference for what a field means -
"! neither this class nor the control interprets them.
"!
"! Bind it with omit_initial:
"!
"!   config = client->_bind( val          = ms_chart
"!                           omit_initial = abap_true )
"!
"! Without omit_initial every field the app left alone would arrive as 0 or
"! `` and override the Chart.js default. The control turns the ABAP field
"! names into the camelCase names Chart.js reads (border_width -&gt;
"! borderWidth), so no mapper is needed. An option whose Chart.js default is true is a ty_flag, set to
"! cs_flag-false to switch it off; an abap_bool field can only switch an
"! option ON, because omit_initial drops abap_false. For the same reason a
"! number where 0 or a fraction counts (ticks-step_size, scale-suggested_min,
"! the tension animation's from and to) is a ty_number text.
"!
"! The chart types of the plugins sankey, treemap, matrix and geo (cs_type)
"! take their data from a component of their own - data_flow, tree,
"! data_matrix, data_geo - and the control fills in what ABAP cannot send:
"! the colours of nodes, groups and cells, the size of a cell, the
"! countries of the world atlas for a country code. z2ui5_cl_cci_chartjs_cfg
"! builds all five from typed tables. A box plot or a violin (plugin
"! boxplot) takes the raw values of each box from data_lists, a funnel
"! (plugin funnel) its values from data.
"!
"! A colour per bar or per point - background_color_t, border_color_t,
"! point_background_color_t, point_border_color_t - is sent as the option
"! without _t: set the one or the other.
"!
"! Ported from abap2UI5-addons/js-libraries-obsolet (z2ui5_cl_cc_chartjs). The type
"! tree is carried over unchanged, the JavaScript is now a real module in this
"! repository (app/webapp/cc) instead of a string built in ABAP.
CLASS /z2ui5/cl_cci_chartjs DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! A Chart.js option whose default is TRUE (or depends on the chart
    "! type): `false`, `true` (abap_true works as well) or empty for the
    "! Chart.js default. Not abap_bool, because omit_initial drops an
    "! abap_false - the initial value - and Chart.js would fall back to
    "! true: a legend, a tooltip or responsiveness could not be switched off.
    "! Use cs_flag. Any other text (`auto` of datalabels-display) is passed on.
    TYPES ty_flag TYPE string.
    "! A fraction such as a line tension or an opacity, 0 to 1
    TYPES ty_fraction TYPE p LENGTH 3 DECIMALS 2.
    "! A dash pattern - Chart.js takes an array of segment lengths, e.g.
    "! VALUE #( ( 5 ) ( 5 ) ) for `[5, 5]`
    TYPES ty_dash TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    "! A number where 0 or a fraction means something, as text: `0.5`, `0`,
    "! or empty for the Chart.js default. Not a number type, because
    "! omit_initial drops a 0 - the initial value. The control sends a number.
    TYPES ty_number TYPE string.

    " Data
    TYPES:
      BEGIN OF ty_x_y_r_data,
        x TYPE string,
        y TYPE string,
        r TYPE string,
      END OF ty_x_y_r_data.

    TYPES ty_x_y_r_data_t TYPE STANDARD TABLE OF ty_x_y_r_data WITH DEFAULT KEY.
    TYPES:
      "! A floating bar of a horizontal bar chart: x from where to where
      "! (two values), y the label of its row
      BEGIN OF ty_span_data,
        x TYPE string_table,
        y TYPE string,
      END OF ty_span_data.
    TYPES ty_span_data_t TYPE STANDARD TABLE OF ty_span_data WITH DEFAULT KEY.
    TYPES ty_bg_color TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    TYPES:
      "! A flow of a sankey chart: flow from the node from to the node to -
      "! numbers as text, see ty_number
      BEGIN OF ty_flow_data,
        from TYPE string,
        to   TYPE string,
        flow TYPE string,
      END OF ty_flow_data.
    TYPES ty_flow_data_t TYPE STANDARD TABLE OF ty_flow_data WITH DEFAULT KEY.
    TYPES:
      "! A node of a sankey chart: the text shown for its key, its colour
      BEGIN OF ty_node,
        key   TYPE string,
        text  TYPE string,
        color TYPE string,
      END OF ty_node.
    TYPES ty_node_t TYPE STANDARD TABLE OF ty_node WITH DEFAULT KEY.
    TYPES:
      "! A cell of a matrix chart: x and y a label of the category axes, v
      "! the value, d what the tooltip names it by (a date)
      BEGIN OF ty_matrix_data,
        x TYPE string,
        y TYPE string,
        v TYPE string,
        d TYPE string,
      END OF ty_matrix_data.
    TYPES ty_matrix_data_t TYPE STANDARD TABLE OF ty_matrix_data WITH DEFAULT KEY.
    TYPES:
      "! A country of a choropleth (key: ISO 3166-1 alpha-2 code such as DE,
      "! the numeric code or the English name; value) or a point of a
      "! bubbleMap (latitude, longitude, value). The control turns a key into
      "! the country of the world atlas that ships with this repository.
      BEGIN OF ty_geo_data,
        key         TYPE string,
        value       TYPE string,
        latitude    TYPE string,
        longitude   TYPE string,
        description TYPE string,
      END OF ty_geo_data.
    TYPES ty_geo_data_t TYPE STANDARD TABLE OF ty_geo_data WITH DEFAULT KEY.
    TYPES:
      "! A leaf of a treemap: its group (empty: no groups), its name, its
      "! value and - empty for the colour of its group - its colour
      BEGIN OF ty_tree_data,
        group TYPE string,
        name  TYPE string,
        value TYPE string,
        color TYPE string,
      END OF ty_tree_data.
    TYPES ty_tree_data_t TYPE STANDARD TABLE OF ty_tree_data WITH DEFAULT KEY.
    "! The data of a box plot or a violin: per label the raw values of its
    "! box - numbers as text, see ty_number
    TYPES ty_list_data_t TYPE STANDARD TABLE OF string_table WITH DEFAULT KEY.
    TYPES:
      "! Which property of a data object is read for which axis: x_axis_key
      "! `y` and y_axis_key `x` draw the floating bars of data_span upright
      BEGIN OF ty_parsing,
        x_axis_key TYPE string,
        y_axis_key TYPE string,
      END OF ty_parsing.

    TYPES:
      BEGIN OF ty_padding,
        bottom TYPE string,
        top    TYPE string,
        left   TYPE string,
        right  TYPE string,
      END OF ty_padding .

    TYPES:
      BEGIN OF ty_font,
        size        TYPE i,
        family      TYPE string,
        weight      TYPE string,
        style       TYPE string,
        line_height TYPE string,
      END OF ty_font .

    TYPES:
      BEGIN OF ty_datalabels_lbl,
        color TYPE string,
        font  TYPE ty_font,
      END OF ty_datalabels_lbl .

    TYPES:
      BEGIN OF ty_datalabels_labels,
        title TYPE ty_datalabels_lbl,
        value TYPE ty_datalabels_lbl,
      END OF ty_datalabels_labels .

    TYPES:
      BEGIN OF ty_datalabels,
        align             TYPE string,
        anchor            TYPE string,
        background_color  TYPE string,
        border_color      TYPE string,
        border_radius     TYPE i,
        border_width      TYPE i,
        clamp             TYPE abap_bool,
        clip              TYPE abap_bool,
        color             TYPE string,
        display           TYPE ty_flag,
        font              TYPE ty_font,
        formatter         TYPE string,
        labels            TYPE ty_datalabels_labels,
        listeners         TYPE string,
        offset            TYPE i,
        opacity           TYPE ty_fraction,
        padding           TYPE ty_padding,
        rotation          TYPE i,
        text_align        TYPE string,
        text_stroke_color TYPE string,
        text_stroke_width TYPE i,
        text_shadow_blur  TYPE i,
        text_shadow_color TYPE string,
      END OF ty_datalabels .

    TYPES:
      BEGIN OF ty_data_venn,
        sets   TYPE string_table,
        value  TYPE string,
        values TYPE string_table,
      END OF ty_data_venn .

    TYPES ty_data_venn_t TYPE STANDARD TABLE OF ty_data_venn WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_dataset,
        label                    TYPE string,
        type                     TYPE string,
        data                     TYPE string_table,
        data_venn                TYPE ty_data_venn_t,
        data_radial              TYPE ty_x_y_r_data_t,
        "! floating bars, see ty_span_data - sent as data
        data_span                TYPE ty_span_data_t,
        "! the flows of a sankey chart - sent as data
        data_flow                TYPE ty_flow_data_t,
        "! the cells of a matrix chart - sent as data
        data_matrix              TYPE ty_matrix_data_t,
        "! the countries of a choropleth, the points of a bubbleMap
        data_geo                 TYPE ty_geo_data_t,
        "! the raw values of the boxes of a box plot or a violin - sent as
        "! data
        data_lists               TYPE ty_list_data_t,
        "! the leaves of a treemap
        tree                     TYPE ty_tree_data_t,
        "! sankey: the texts and colours of the nodes
        nodes                    TYPE ty_node_t,
        "! sankey: gradient (default), from or to
        color_mode               TYPE string,
        "! matrix: a colour whose opacity follows the value of a cell
        value_color              TYPE string,
        "! choropleth, bubbleMap: the outline of the countries
        show_outline             TYPE ty_flag,
        "! choropleth, bubbleMap: the lines of latitude and longitude
        show_graticule           TYPE abap_bool,
        border_width             TYPE i,
        border_color             TYPE string,
        border_radius            TYPE i,
        border_skipped           TYPE abap_bool,
        show_line                TYPE ty_flag,
        "! a colour per bar, sent as background_color
        background_color_t       TYPE ty_bg_color,
        background_color         TYPE string,
        "! a colour per bar, sent as border_color
        border_color_t           TYPE ty_bg_color,
        "! a dashed line - the segment lengths
        border_dash              TYPE ty_dash,
        "! a colour per point, sent as point_background_color
        point_background_color_t TYPE ty_bg_color,
        "! a colour per point, sent as point_border_color
        point_border_color_t     TYPE ty_bg_color,
        "! the scale of the values - y1 for a second axis on the right
        y_axis_id                TYPE string,
        "! see ty_parsing
        parsing                  TYPE ty_parsing,
        hover_offset             TYPE i,
        order                    TYPE i,
        fill                     TYPE string,
        hidden                   TYPE abap_bool,
        point_style              TYPE string,
        point_border_color       TYPE string,
        point_radius             TYPE i,
        point_hover_radius       TYPE i,
        rtl                      TYPE abap_bool,
        datalabels               TYPE ty_datalabels,
        tension                  TYPE string,
      END OF ty_dataset.

    TYPES ty_datasets TYPE STANDARD TABLE OF ty_dataset WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_data,
        labels   TYPE string_table,
        datasets TYPE ty_datasets,
      END OF ty_data .

    " Options
    TYPES:
      BEGIN OF ty_custom_canvas_bg_color,
        color TYPE string,
      END OF ty_custom_canvas_bg_color.

    TYPES:
      BEGIN OF ty_autocolors_plugin,
        enabled TYPE ty_flag,
        mode    TYPE string,
        offset  TYPE i,
        repeat  TYPE i,
      END OF ty_autocolors_plugin .

    TYPES:
      BEGIN OF ty_title,
        text      TYPE string,
        display   TYPE abap_bool,
        align     TYPE string,
        color     TYPE string,
        full_size TYPE ty_flag,
        position  TYPE string,
        font      TYPE ty_font,
        padding   TYPE ty_padding,
      END OF ty_title .

    TYPES:
      BEGIN OF ty_labels,
        box_width         TYPE i,
        box_height        TYPE i,
        color             TYPE string,
        font              TYPE ty_font,
        padding           TYPE i,
        generate_labels   TYPE string,
        filter            TYPE string,
        sort              TYPE string,
        point_style       TYPE string,
        text_align        TYPE string,
        use_point_style   TYPE abap_bool,
        point_style_width TYPE i,
        use_border_radius TYPE abap_bool,
        border_radius     TYPE i,
      END OF ty_labels .

    TYPES:
      BEGIN OF ty_legend,
        position       TYPE string,
        align          TYPE string,
        display        TYPE ty_flag,
        max_height     TYPE i,
        max_width      TYPE i,
        full_size      TYPE ty_flag,
        on_click       TYPE string,
        on_hover       TYPE string,
        on_leave       TYPE string,
        reverse        TYPE abap_bool,
        labels         TYPE ty_labels,
        rtl            TYPE abap_bool,
        text_direction TYPE string,
        title          TYPE ty_title,
      END OF ty_legend .

    TYPES:
      BEGIN OF ty_subtitle,
        text    TYPE string,
        display TYPE abap_bool,
        color   TYPE string,
        font    TYPE ty_font,
        padding TYPE ty_padding,
      END OF ty_subtitle .

    TYPES:
      BEGIN OF ty_callback,
        label             TYPE string,
        footer            TYPE string,
        before_title      TYPE string,
        after_title       TYPE string,
        title             TYPE string,
        before_body       TYPE string,
        before_label      TYPE string,
        label_color       TYPE string,
        label_text_color  TYPE string,
        label_point_style TYPE string,
        after_label       TYPE string,
        after_body        TYPE string,
        before_footer     TYPE string,
        after_footer      TYPE string,
      END OF ty_callback .

    TYPES:
      BEGIN OF ty_tooltip,
        callbacks            TYPE ty_callback,
        mode                 TYPE string,
        intersect            TYPE ty_flag,
        use_point_style      TYPE abap_bool,
        enabled              TYPE ty_flag,
        display_colors       TYPE ty_flag,
        rtl                  TYPE abap_bool,
        external             TYPE string,
        position             TYPE string,
        item_sort            TYPE string,
        filter               TYPE string,
        background_color     TYPE string,
        title_color          TYPE string,
        title_align          TYPE string,
        border_color         TYPE string,
        text_direction       TYPE string,
        x_align              TYPE string,
        y_align              TYPE string,
        title_font           TYPE ty_font,
        body_font            TYPE ty_font,
        footer_font          TYPE ty_font,
        border_width         TYPE i,
        box_width            TYPE i,
        box_height           TYPE i,
        box_padding          TYPE i,
        title_spacing        TYPE i,
        title_margin_bottom  TYPE i,
        body_spacing         TYPE i,
        footer_spacing       TYPE i,
        footer_margin_top    TYPE i,
        caret_padding        TYPE i,
        caret_size           TYPE i,
        corner_radius        TYPE i,
        body_color           TYPE string,
        multi_key_background TYPE string,
        body_align           TYPE string,
        footer_color         TYPE string,
        footer_align         TYPE string,
        padding              TYPE ty_padding,
      END OF ty_tooltip .

    TYPES:
      BEGIN OF ty_filler,
        propagate TYPE ty_flag,
      END OF ty_filler .

    TYPES:
      BEGIN OF ty_deferred,
        delay    TYPE i,
        x_offset TYPE string,
        y_offset TYPE string,
      END OF ty_deferred.

    TYPES:
      BEGIN OF ty_label,
        background_color TYPE string,
        content          TYPE string,
        display          TYPE abap_bool,
        font             TYPE ty_font,
        x_value          TYPE string,
        y_value          TYPE string,
        position         TYPE string,
      END OF ty_label.

    TYPES:
      BEGIN OF ty_annotations,
        type                    TYPE string,
        border_color            TYPE string,
        border_width            TYPE string,
        background_shadow_color TYPE string,
        background_color        TYPE string,
        click                   TYPE string,
        enter                   TYPE string,
        leave                   TYPE string,
        scaleid                 TYPE string,
        value                   TYPE string,
        draw_time               TYPE string,
        x_max                   TYPE string,
        x_min                   TYPE string,
        x_scaleid               TYPE string,
        y_scaleid               TYPE string,
        y_max                   TYPE string,
        y_min                   TYPE string,
        label                   TYPE ty_label,
        sides                   TYPE string,
        radius                  TYPE string,
        font                    TYPE ty_font,
        x_value                 TYPE string,
        y_value                 TYPE string,
        rotation                TYPE string,
        shadow_blur             TYPE string,
        shadow_offset_x         TYPE string,
        shadow_offset_y         TYPE string,
      END OF ty_annotations.

    TYPES:
      BEGIN OF ty_shapes,
        shape1 TYPE ty_annotations,
        shape2 TYPE ty_annotations,
        shape3 TYPE ty_annotations,
        shape4 TYPE ty_annotations,
        shape5 TYPE ty_annotations,
      END OF ty_shapes.

    TYPES:
      BEGIN OF ty_annotation,
        annotations TYPE ty_shapes,
      END OF ty_annotation.

    TYPES:
      BEGIN OF ty_plugins,
        deferred                       TYPE ty_deferred,
        datalabels                     TYPE ty_datalabels,
        autocolors                     TYPE ty_autocolors_plugin,
        custom_canvas_background_color TYPE ty_custom_canvas_bg_color,
        legend                         TYPE ty_legend,
        title                          TYPE ty_title,
        tooltip                        TYPE ty_tooltip,
        filler                         TYPE ty_filler,
        subtitle                       TYPE ty_subtitle,
        annotation                     TYPE ty_annotation,
      END OF ty_plugins .

    TYPES:
      BEGIN OF ty_point_label,
        display             TYPE ty_flag,
        center_point_labels TYPE abap_bool,
        font                TYPE ty_font,
        backdrop_color      TYPE string,
        backdrop_padding    TYPE ty_padding,
        border_radius       TYPE i,
        callback            TYPE string,
        padding             TYPE i,
      END OF ty_point_label .

    TYPES:
      BEGIN OF ty_ticks,
        step_size           TYPE ty_number,
        count               TYPE i,
        color               TYPE string,
        align               TYPE string,
        cross_align         TYPE string,
        sample_size         TYPE i,
        auto_skip           TYPE ty_flag,
        include_bounds      TYPE ty_flag,
        mirror              TYPE abap_bool,
        auto_skip_padding   TYPE i,
        label_offset        TYPE i,
        max_rotation        TYPE i,
        min_rotation        TYPE i,
        padding             TYPE i,
        max_ticks_limit     TYPE i,
        backdrop_color      TYPE string,
        backdrop_padding    TYPE ty_padding,
        callback            TYPE string,
        display             TYPE ty_flag,
        show_label_backdrop TYPE ty_flag,
        text_stroke_color   TYPE string,
        font                TYPE ty_font,
        text_stroke_width   TYPE i,
        z                   TYPE i,
        precision           TYPE i,
      END OF ty_ticks .

    TYPES:
      BEGIN OF ty_border,
        color       TYPE string,
        display     TYPE ty_flag,
        width       TYPE i,
        dash        TYPE ty_dash,
        dash_offset TYPE i,
        z           TYPE i,
      END OF ty_border .

    TYPES:
      BEGIN OF ty_grid,
        color                   TYPE string,
        border_color            TYPE string,
        tick_color              TYPE string,
        border_dash             TYPE ty_dash,
        border_dash_offset      TYPE p LENGTH 3 DECIMALS 2,
        circular                TYPE abap_bool,
        line_width              TYPE i,
        draw_on_chart_area      TYPE ty_flag,
        draw_ticks              TYPE ty_flag,
        offset                  TYPE ty_flag,
        tick_border_dash        TYPE ty_dash,
        tick_border_dash_offset TYPE i,
        tick_length             TYPE i,
        tick_width              TYPE i,
        z                       TYPE i,
      END OF ty_grid .

    TYPES:
      BEGIN OF ty_angle_lines,
        color              TYPE string,
        border_color       TYPE string,
        display            TYPE ty_flag,
        line_width         TYPE i,
        border_dash        TYPE ty_dash,
        border_dash_offset TYPE i,
      END OF ty_angle_lines .

    TYPES:
      "! The legend of the color scale of a choropleth
      BEGIN OF ty_scale_legend,
        "! top-left, bottom-right (default), ...
        position TYPE string,
        align    TYPE string,
      END OF ty_scale_legend.

    TYPES:
      BEGIN OF ty_scale,
        begin_at_zero    TYPE abap_bool,
        min              TYPE string,
        max              TYPE string,
        point_labels     TYPE ty_point_label,
        stacked          TYPE abap_bool,
        reverse          TYPE abap_bool,
        align_to_pixels  TYPE abap_bool,
        clip             TYPE ty_flag,
        bounds           TYPE string,
        background_color TYPE string,
        type             TYPE string,
        title            TYPE ty_title,
        weight           TYPE i,
        suggested_min    TYPE ty_number,
        suggested_max    TYPE ty_number,
        stack_weight     TYPE i,
        stack            TYPE string,
        position         TYPE string,
        ticks            TYPE ty_ticks,
        border           TYPE ty_border,
        grid             TYPE ty_grid,
        offset           TYPE ty_flag,
        axis             TYPE string,
        labels           TYPE string_table,
        angle_lines      TYPE ty_angle_lines,
        start_angle      TYPE i,
        "! scale projection of a geo chart: equalEarth (default), mercator,
        "! naturalEarth1, ...
        projection       TYPE string,
        "! scale color of a choropleth: the number of colour steps (default 5)
        quantize         TYPE i,
        "! scale color: the d3 colour scheme - blues, greens, reds, ...
        interpolate      TYPE string,
        "! scale color: the colour of a country without a value
        missing          TYPE string,
        "! scale color: where its legend sits
        legend           TYPE ty_scale_legend,
        "! scale size of a bubbleMap: the smallest and largest radius in px
        range            TYPE string_table,
      END OF ty_scale .

    TYPES:
      BEGIN OF ty_scales,
        y          TYPE ty_scale,
        x          TYPE ty_scale,
        r          TYPE ty_scale,
        "! geo charts: how the globe is drawn flat
        projection TYPE ty_scale,
        "! a second value axis, on the right - a dataset names it in
        "! y_axis_id
        y1         TYPE ty_scale,
        "! choropleth: value to colour
        color      TYPE ty_scale,
        "! bubbleMap: value to radius
        size       TYPE ty_scale,
      END OF ty_scales .

    TYPES:
      BEGIN OF ty_interaction,
        mode              TYPE string,
        intersect         TYPE ty_flag,
        include_invisible TYPE abap_bool,
        axis              TYPE string,
      END OF ty_interaction .

    TYPES:
      BEGIN OF ty_tension,
        duration TYPE i,
        easing   TYPE string,
        from     TYPE ty_number,
        to       TYPE ty_number,
        loop     TYPE abap_bool,
      END OF ty_tension .

    TYPES:
      BEGIN OF ty_animations,
        tension TYPE ty_tension,
      END OF ty_animations .

    TYPES:
      BEGIN OF ty_hover,
        mode      TYPE string,
        intersect TYPE ty_flag,
      END OF ty_hover .

    TYPES:
      BEGIN OF ty_layout,
        auto_padding TYPE ty_flag,
        padding      TYPE ty_padding,
      END OF ty_layout .

    TYPES:
      BEGIN OF ty_point,
        radius             TYPE i,
        rotation           TYPE i,
        border_width       TYPE i,
        hit_radius         TYPE i,
        hover_radius       TYPE i,
        hover_border_width TYPE i,
        point_style        TYPE string,
        background_color   TYPE string,
        border_color       TYPE string,
      END OF ty_point .

    TYPES:
      BEGIN OF ty_line,
        tension                  TYPE ty_fraction,
        border_cap_style         TYPE string,
        border_width             TYPE i,
        fill                     TYPE string,
        border_dash              TYPE ty_dash,
        border_dash_offset       TYPE i,
        border_join_style        TYPE string,
        cubic_interpolation_mode TYPE string,
        cap_bezier_points        TYPE ty_flag,
        stepped                  TYPE abap_bool,
        background_color         TYPE string,
        border_color             TYPE string,
      END OF ty_line .

    TYPES:
      BEGIN OF ty_bar,
        border_width     TYPE i,
        background_color TYPE string,
        border_color     TYPE string,
        border_skipped   TYPE string,
        border_radius    TYPE i,
        inflate_amount   TYPE i,
        point_style      TYPE string,
      END OF ty_bar.

    TYPES:
      BEGIN OF ty_arc,
        border_width       TYPE i,
        background_color   TYPE string,
        border_color       TYPE string,
        border_align       TYPE string,
        border_dash        TYPE ty_dash,
        border_dash_offset TYPE i,
        border_join_style  TYPE string,
        circular           TYPE ty_flag,
        angle              TYPE i,
      END OF ty_arc.

    TYPES:
      BEGIN OF ty_elements,
        point TYPE ty_point,
        line  TYPE ty_line,
        bar   TYPE ty_bar,
        arc   TYPE ty_arc,
      END OF ty_elements .

    TYPES:
      BEGIN OF ty_options,
        scales                TYPE ty_scales,
        responsive            TYPE ty_flag,
        "! cs_flag-false: the chart fills the height of the control
        maintain_aspect_ratio TYPE ty_flag,
        plugins               TYPE ty_plugins,
        hover                 TYPE ty_hover,
        interaction           TYPE ty_interaction,
        animations            TYPE ty_animations,
        layout                TYPE ty_layout,
        elements              TYPE ty_elements,
        index_axis            TYPE string,
        events                TYPE string_table,
      END OF ty_options .

    "ChartJS Configuration
    TYPES:
      BEGIN OF ty_chart ##NEEDED,
        type    TYPE string,
        data    TYPE ty_data,
        options TYPE ty_options,
      END OF ty_chart.

    CONSTANTS:
      "! The values of a ty_flag field
      BEGIN OF cs_flag,
        true  TYPE ty_flag VALUE `true`,
        false TYPE ty_flag VALUE `false`,
      END OF cs_flag.

    CONSTANTS:
      "! Plugin names the control knows, for the `plugins` parameter of
      "! render( ). Pass them comma separated - they are loaded in that order,
      "! after Chart.js itself, and handed to this one chart; a chart that
      "! names no plugin is not touched by another chart's.
      BEGIN OF cs_plugin,
        "! value labels on the data points
        datalabels TYPE string VALUE `datalabels`,
        "! automatic colour per dataset
        autocolors TYPE string VALUE `autocolors`,
        "! animate a chart only once it scrolls into view
        deferred   TYPE string VALUE `deferred`,
        "! lines, boxes and labels drawn over the chart area
        annotation TYPE string VALUE `annotation`,
        "! the `venn` chart type
        venn       TYPE string VALUE `venn`,
        "! the `wordCloud` chart type
        wordcloud  TYPE string VALUE `wordcloud`,
        "! the `sankey` chart type - flows between nodes
        sankey     TYPE string VALUE `sankey`,
        "! the `treemap` chart type - rectangles by value, in groups
        treemap    TYPE string VALUE `treemap`,
        "! the `matrix` chart type - a calendar heatmap
        matrix     TYPE string VALUE `matrix`,
        "! the `choropleth` and `bubbleMap` chart types, with the world
        "! atlas (countries at 1:110m) they draw on
        geo        TYPE string VALUE `geo`,
        "! the `boxplot` and `violin` chart types - the spread of values
        boxplot    TYPE string VALUE `boxplot`,
        "! the `funnel` chart type - steps that get narrower
        funnel     TYPE string VALUE `funnel`,
      END OF cs_plugin.

    CONSTANTS:
      "! The chart types the plugins of cs_plugin bring, for ty_chart-type
      BEGIN OF cs_type,
        sankey     TYPE string VALUE `sankey`,
        treemap    TYPE string VALUE `treemap`,
        matrix     TYPE string VALUE `matrix`,
        choropleth TYPE string VALUE `choropleth`,
        bubble_map TYPE string VALUE `bubbleMap`,
        boxplot    TYPE string VALUE `boxplot`,
        violin     TYPE string VALUE `violin`,
        funnel     TYPE string VALUE `funnel`,
      END OF cs_type.

    "! Emit &lt;z2ui5_cci:ChartJs/&gt; into an existing view.
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter config       | bind of a ty_chart structure, see above
    "! @parameter width        | CSS width of the canvas, e.g. `600px`
    "! @parameter height       | CSS height of the canvas
    "! @parameter plugins      | comma separated plugin names, see cs_plugin
    "! @parameter liburl       | overrides where Chart.js is loaded from
    "! @parameter elementpress | client->_event( ... ) fired on a click into
    "!                           the chart
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        config        TYPE string
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        plugins       TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        elementpress  TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_chartjs IMPLEMENTATION.

  METHOD render.

    DATA temp1 TYPE /z2ui5/cl_cci=>ty_t_attr.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    DATA temp5 LIKE LINE OF temp1.
    DATA temp6 LIKE LINE OF temp1.
    DATA temp7 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |config={ config }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |width={ width }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |height={ height }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |plugins={ plugins }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |libUrl={ liburl }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |elementPress={ elementpress }|.
    INSERT temp7 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag(
        view = view
        name = `ChartJs`
        a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
