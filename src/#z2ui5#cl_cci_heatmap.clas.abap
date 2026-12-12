"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Heatmap</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Heatmap custom control: the view builder
"! that emits its XML element, plus the types of an axis entry and a cell.
"!
"! A table of cells, each the darker the larger its value: the load by weekday
"! and hour, the picks per aisle and shift, the errors per line and week. Two
"! axes, one number per crossing, and the question is where it is dense.
"!
"! <em>rows</em> and <em>columns</em> are the axes in the order they are drawn,
"! <em>cells</em> holds one row per crossing that has a value. The scale runs
"! from the smallest to the largest value, or from <em>min</em> to
"! <em>max</em> - set both to give two heatmaps the same scale. A click on a
"! cell raises a normal abap2UI5 event with its row, column and value.
"!
"! The control draws plain HTML and loads no library. A cell has ONE colour -
"! the theme's, <em>color</em>, or its own - and the value sets its opacity.
"!
"! The JavaScript ships with this repository as an ABAP class (src/01); see
"! z2ui5_cl_cci for how the abap2UI5 frontend finds it.
CLASS /z2ui5/cl_cci_heatmap DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES:
      "! One row or one column
      BEGIN OF ty_s_axis,
        "! what a cell names it by
        key  TYPE string,
        "! what is shown; initial shows the key
        text TYPE string,
      END OF ty_s_axis.
    TYPES ty_t_axis TYPE STANDARD TABLE OF ty_s_axis WITH DEFAULT KEY.
    "! The value of a cell
    TYPES ty_value TYPE p LENGTH 12 DECIMALS 3.
    TYPES:
      "! One crossing of a row and a column. A crossing without a cell stays
      "! empty and takes no click.
      BEGIN OF ty_s_cell,
        "! ty_s_axis-key of its row
        row    TYPE string,
        "! ty_s_axis-key of its column
        column TYPE string,
        value  TYPE ty_value,
        "! shown in the cell instead of the value
        text   TYPE string,
        "! any CSS colour; overrides the colour of the heatmap
        color  TYPE string,
      END OF ty_s_cell.
    TYPES ty_t_cell TYPE STANDARD TABLE OF ty_s_cell WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Heatmap/&gt; into an existing view.
    "!
    "! Bind the three tables WITHOUT omit_initial: a value of 0 is a value.
    "!
    "! Mirrors z2ui5_cl_ui5_view_builder=>tag: the element is added as a child and the
    "! cursor stays on the current node, so the caller can keep chaining.
    "!
    "! @parameter view       | the builder positioned at the parent element
    "! @parameter rows       | bind of a ty_t_axis table, top to bottom
    "! @parameter columns    | bind of a ty_t_axis table, left to right
    "! @parameter cells      | bind of a ty_t_cell table
    "! @parameter min        | lower end of the scale as text; empty: the
    "!                         smallest value of the cells
    "! @parameter max        | upper end of the scale as text; empty: the
    "!                         largest value of the cells
    "! @parameter color      | any CSS colour; default: the theme's
    "!                         informative colour
    "! @parameter showvalues | `true` / `false` - the value inside each cell,
    "!                         default true
    "! @parameter width      | CSS width, default 100%
    "! @parameter cellheight | CSS height of one row of cells, default 2rem
    "! @parameter cellpress  | client->_event( ... ) fired on a click on a
    "!                         cell; parameters row, column, value
    "! @parameter result     | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        rows          TYPE string
        columns       TYPE string
        cells         TYPE string
        min           TYPE string OPTIONAL
        max           TYPE string OPTIONAL
        color         TYPE string OPTIONAL
        showvalues    TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        cellheight    TYPE string OPTIONAL
        cellpress     TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_heatmap IMPLEMENTATION.

  METHOD render.

    DATA temp1 TYPE /z2ui5/cl_cci=>ty_t_attr.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    DATA temp5 LIKE LINE OF temp1.
    DATA temp6 LIKE LINE OF temp1.
    DATA temp7 LIKE LINE OF temp1.
    DATA temp8 LIKE LINE OF temp1.
    DATA temp9 LIKE LINE OF temp1.
    DATA temp10 LIKE LINE OF temp1.
    DATA temp11 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |rows={ rows }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |columns={ columns }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |cells={ cells }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |min={ min }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |max={ max }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |color={ color }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |showValues={ showvalues }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |width={ width }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |cellHeight={ cellheight }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |cellPress={ cellpress }|.
    INSERT temp11 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Heatmap`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
