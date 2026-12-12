"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Formula</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Formula custom control: the view builder
"! that emits its XML element, plus the type of a macro.
"!
"! A formula written in TeX - the economic order quantity, a price rule, a
"! tolerance - drawn by KaTeX in the text colour of the UI5 theme:
"!
"!   z2ui5_cl_cci_formula=&gt;render( view  = box
"!                                 value = client-&gt;_bind( mv_tex ) ).
"!
"! The TeX is data, never markup: KaTeX builds the formula as DOM nodes with
"! its trust switched off - \href, \url, \includegraphics and the \html...
"! commands are errors - and DOMPurify cleans what it built. A TeX KaTeX
"! cannot read is shown as text with its message; texerror tells the app.
"!
"! KaTeX and its fonts ship with this repository as classes under src/01 and
"! are served by the abap2UI5 core. The fonts travel inside the stylesheet as
"! data: URLs - a Content-Security-Policy needs font-src data:.
CLASS /z2ui5/cl_cci_formula DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES:
      "! A macro: \name stands for its definition, #1 for its first argument.
      BEGIN OF ty_s_macro,
        "! e.g. `\EUR` - the backslash may be left out
        name       TYPE string,
        "! e.g. `\text{EUR}`, or `\frac{#1}{100}` for a macro with an argument
        definition TYPE string,
      END OF ty_s_macro.
    TYPES ty_t_macro TYPE STANDARD TABLE OF ty_s_macro WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Formula/&gt; into an existing view.
    "!
    "! @parameter view       | the builder positioned at the parent element
    "! @parameter value      | the TeX, usually client-&gt;_bind( ... )
    "! @parameter display    | `false`: inside a line of text instead of a
    "!                         centred block of its own; default true
    "! @parameter alignleft  | `true`: a block at the start of the line
    "! @parameter leqno      | `true`: the number of a \tag on the left
    "! @parameter size       | CSS font size, e.g. `1.5rem`
    "! @parameter macros     | bind of a ty_t_macro table
    "! @parameter width      | CSS width
    "! @parameter liburl     | overrides where KaTeX is loaded from
    "! @parameter cssurl     | overrides where its stylesheet is loaded from
    "! @parameter purifyurl  | overrides where DOMPurify is loaded from
    "! @parameter texerror   | client-&gt;_event( ... ) fired once per TeX that
    "!                         cannot be read; parameters message, position
    "! @parameter result     | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        value         TYPE string
        display       TYPE string OPTIONAL
        alignleft     TYPE string OPTIONAL
        leqno         TYPE string OPTIONAL
        size          TYPE string OPTIONAL
        macros        TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        cssurl        TYPE string OPTIONAL
        purifyurl     TYPE string OPTIONAL
        texerror      TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_formula IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |value={ value }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |display={ display }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |alignLeft={ alignleft }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |leqno={ leqno }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |size={ size }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |macros={ macros }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |width={ width }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |libUrl={ liburl }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |cssUrl={ cssurl }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |purifyUrl={ purifyurl }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |texError={ texerror }|.
    INSERT temp12 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Formula`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
