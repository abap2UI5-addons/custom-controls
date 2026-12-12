"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Terminal</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Terminal custom control: the view
"! builder that emits its XML element.
"!
"! A command line whose commands ABAP answers - a console for a support
"! tool, a scanner dialogue in the warehouse, a teaching aid. The user types
"! a command and presses Enter; the event command arrives with it in
"! $parameters>/command. Answer in the same roundtrip: set the bound output
"! to the text to add and count up the bound outputid - the control writes
"! the text under the command and shows the prompt again. Use |\n| for a
"! new line, and outputstate to colour the text (an error red). The text is
"! drawn, never run.
"!
"! Drawn with xterm.js, which ships with this repository as a class under
"! src/01 and is served by the abap2UI5 core.
CLASS /z2ui5/cl_cci_terminal DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of the parameter outputstate: the colour of the text, from
      "! the theme
      BEGIN OF cs_state,
        none        TYPE string VALUE `None`,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    "! Emit &lt;z2ui5_cci:Terminal/&gt; into an existing view.
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter output       | bind of a string: the text to add
    "! @parameter outputid     | bind of an integer: count it up with every
    "!                           output, also when the text is the same
    "! @parameter outputstate  | bind of a string: a value of cs_state, the
    "!                           colour of the output
    "! @parameter prompt       | what stands in front of the line, default
    "!                           `&gt; `
    "! @parameter editable     | `false`: shows output only, takes no command
    "! @parameter command      | event raised on Enter;
    "!                           $parameters>/command holds the line
    "! @parameter fontsize     | the size of the letters in pixels, default 14
    "! @parameter screenreader | `false`: without the text a screen reader
    "!                           reads
    "! @parameter width        | CSS width, default 100%
    "! @parameter height       | CSS height, default 24rem
    "! @parameter liburl       | overrides where xterm.js is loaded from
    "! @parameter cssurl       | overrides where its stylesheet is loaded from
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        output        TYPE string OPTIONAL
        outputid      TYPE string OPTIONAL
        outputstate   TYPE string OPTIONAL
        prompt        TYPE string OPTIONAL
        editable      TYPE string OPTIONAL
        command       TYPE string OPTIONAL
        fontsize      TYPE string OPTIONAL
        screenreader  TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        cssurl        TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_terminal IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |output={ output }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |outputId={ outputid }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |outputState={ outputstate }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |prompt={ prompt }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |editable={ editable }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |command={ command }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |fontSize={ fontsize }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |screenReader={ screenreader }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |width={ width }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |height={ height }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |libUrl={ liburl }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |cssUrl={ cssurl }|.
    INSERT temp13 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Terminal`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
