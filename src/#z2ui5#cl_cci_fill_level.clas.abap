"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - FillLevel</p>
"!
"! The ABAP half of the z2ui5_cci.cc.FillLevel custom control: the view
"! builder that emits its XML element.
"!
"! A silo, a tank or a rack that fills up to <em>value</em> of <em>max</em>
"! (100 by default - a percentage), coloured the way an ObjectStatus next to
"! it is. The state, in this order: <em>state</em> when the app sets one;
"! else the first of <em>bands</em> the percentage is in (a
"! z2ui5_cl_cci_band=&gt;ty_t_band table, the rules of
"! z2ui5_cl_cci_band=&gt;state_by_bands, <em>above</em> beyond the last band);
"! else the thresholds <em>warning</em> and <em>error</em> (the rules of
"! z2ui5_cl_cci_band=&gt;state, <em>lowisbad</em> for the lower the worse);
"! else the theme's informative colour. The same rules in ABAP and in the
"! browser, so a FillLevel agrees with a state worked out by
"! z2ui5_cl_cci_band.
"!
"! The level rises and falls smoothly when the value changes. Plain SVG, no
"! library.
CLASS /z2ui5/cl_cci_fill_level DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! The values of <em>shape</em>
      BEGIN OF cs_shape,
        "! a cylinder with a roof and a cone - bulk goods
        silo TYPE string VALUE `silo`,
        "! a cylinder with rounded ends - liquids
        tank TYPE string VALUE `tank`,
        "! shelves filled bottom up - pallets, bins
        rack TYPE string VALUE `rack`,
      END OF cs_shape.

    "! Emit &lt;z2ui5_cci:FillLevel/&gt; into an existing view.
    "!
    "! @parameter view      | the builder positioned at the parent element
    "! @parameter value     | the level - a bind or a number as text
    "! @parameter max       | what is full, default 100
    "! @parameter shape     | cs_shape; default silo
    "! @parameter levels    | the shelves of a rack, default 4
    "! @parameter label     | shown below the shape
    "! @parameter bands     | bind of a z2ui5_cl_cci_band=&gt;ty_t_band table,
    "!                        in percent, ascending
    "! @parameter above     | the state above the last band, default Error
    "! @parameter warning   | threshold of a warning in percent, as text
    "! @parameter error     | threshold of an error in percent, as text
    "! @parameter lowisbad  | `true` / `false` - the lower the worse
    "! @parameter state     | z2ui5_cl_cci_floor_plan=&gt;cs_state - wins over
    "!                        bands and thresholds
    "! @parameter color     | any CSS colour for the content
    "! @parameter showvalue | `true` / `false` - the percentage on the shape,
    "!                        default true
    "! @parameter animate   | `true` / `false` - a smooth change, default true
    "! @parameter width     | CSS width, default 6rem
    "! @parameter height    | CSS height, default 9rem
    "! @parameter press     | client-&gt;_event( ... ) fired on a click
    "! @parameter result    | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        value         TYPE string
        max           TYPE string OPTIONAL
        shape         TYPE string OPTIONAL
        levels        TYPE string OPTIONAL
        label         TYPE string OPTIONAL
        bands         TYPE string OPTIONAL
        above         TYPE string OPTIONAL
        warning       TYPE string OPTIONAL
        error         TYPE string OPTIONAL
        lowisbad      TYPE string OPTIONAL
        state         TYPE string OPTIONAL
        color         TYPE string OPTIONAL
        showvalue     TYPE string OPTIONAL
        animate       TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        press         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_fill_level IMPLEMENTATION.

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
    DATA temp16 LIKE LINE OF temp1.
    DATA temp17 LIKE LINE OF temp1.
    DATA temp18 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |value={ value }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |max={ max }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |shape={ shape }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |levels={ levels }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |label={ label }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |bands={ bands }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |above={ above }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |warning={ warning }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |error={ error }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |lowIsBad={ lowisbad }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |state={ state }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |color={ color }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |showValue={ showvalue }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |animate={ animate }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |width={ width }|.
    INSERT temp16 INTO TABLE temp1.
    temp17 = |height={ height }|.
    INSERT temp17 INTO TABLE temp1.
    temp18 = |press={ press }|.
    INSERT temp18 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `FillLevel`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
