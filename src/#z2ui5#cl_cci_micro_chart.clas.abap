"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - MicroChart</p>
"!
"! The ABAP half of the z2ui5_cci.cc.MicroChart custom control: the view
"! builder that emits its XML element, plus the type of a value.
"!
"! A chart small enough for a table cell, coloured by a state of the theme:
"!
"! <ul><li><em>line</em> - the values as a line (a sparkline), the area under
"! it lightly filled, a dot on the last value</li>
"! <li><em>bar</em> - the values as columns from the zero line; a value may
"! have a state or colour of its own</li>
"! <li><em>bullet</em> - <em>actual</em> as a bar against <em>target</em>,
"! the <em>bands</em> of z2ui5_cl_cci_band behind it as quiet ranges; the bar
"! takes the state of the band the actual value is in</li></ul>
"!
"! No axis, no legend, no library: plain SVG that stretches over the width and
"! height of the control - on OpenUI5 as on SAPUI5, where
"! sap.suite.ui.microchart is not there.
CLASS /z2ui5/cl_cci_micro_chart DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES ty_value TYPE p LENGTH 16 DECIMALS 3.
    TYPES:
      "! A value of a line or a column
      BEGIN OF ty_s_value,
        value TYPE ty_value,
        "! a column's tooltip: `label: value`
        label TYPE string,
        "! a column's own state - z2ui5_cl_cci_floor_plan=&gt;cs_state
        state TYPE string,
        "! a column's own colour; wins over state
        color TYPE string,
      END OF ty_s_value.
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_s_value WITH DEFAULT KEY.

    CONSTANTS:
      "! The values of <em>type</em>
      BEGIN OF cs_type,
        line   TYPE string VALUE `line`,
        bar    TYPE string VALUE `bar`,
        bullet TYPE string VALUE `bullet`,
      END OF cs_type.

    "! Emit &lt;z2ui5_cci:MicroChart/&gt; into an existing view.
    "!
    "! In a table, bind to the fields of the row: values = `{VALUES}`,
    "! actual = `{ACTUAL}`. Bind tables WITHOUT omit_initial: 0 is a value.
    "!
    "! @parameter view      | the builder positioned at the parent element
    "! @parameter type      | cs_type; default line
    "! @parameter values    | line, bar: bind of a ty_t_value table, or a
    "!                        text `3,5,2`
    "! @parameter actual    | bullet: the value, as text
    "! @parameter target    | bullet: the target, as text; empty: none
    "! @parameter bands     | bullet: bind of a z2ui5_cl_cci_band=&gt;ty_t_band
    "!                        table, ascending
    "! @parameter min       | lower end of the scale as text; empty: the data
    "! @parameter max       | upper end of the scale as text; empty: the data
    "! @parameter state     | z2ui5_cl_cci_floor_plan=&gt;cs_state - the colour
    "! @parameter color     | any CSS colour; wins over state
    "! @parameter showvalue | `true` / `false` - the last (actual) value next
    "!                        to the chart, default false
    "! @parameter unit      | text after that value: `%`, `pcs`
    "! @parameter width     | CSS width, default 100%
    "! @parameter height    | CSS height, default 2rem
    "! @parameter press     | client-&gt;_event( ... ) fired on a click
    "! @parameter result    | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        type          TYPE string OPTIONAL
        values        TYPE string OPTIONAL
        actual        TYPE string OPTIONAL
        target        TYPE string OPTIONAL
        bands         TYPE string OPTIONAL
        min           TYPE string OPTIONAL
        max           TYPE string OPTIONAL
        state         TYPE string OPTIONAL
        color         TYPE string OPTIONAL
        showvalue     TYPE string OPTIONAL
        unit          TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        press         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_micro_chart IMPLEMENTATION.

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
    DATA temp12 LIKE LINE OF temp1.
    DATA temp13 LIKE LINE OF temp1.
    DATA temp14 LIKE LINE OF temp1.
    DATA temp15 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |type={ type }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |values={ values }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |actual={ actual }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |target={ target }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |bands={ bands }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |min={ min }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |max={ max }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |state={ state }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |color={ color }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |showValue={ showvalue }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |unit={ unit }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |width={ width }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |height={ height }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |press={ press }|.
    INSERT temp15 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `MicroChart`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
