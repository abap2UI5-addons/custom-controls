"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - MindMap</p>
"!
"! The ABAP half of the z2ui5_cci.cc.MindMap custom control: the type of
"! its rows and the view builder that emits its XML element.
"!
"! A mind map of topics: the causes of a quality problem, the work of a
"! project kick-off, the parts of a product launch. Bind the topics as a
"! flat table - each row names its parent - two-way: when the user adds,
"! renames, moves, folds or removes a topic, the table comes back as it is
"! drawn and change is raised. With the keyboard: the arrow keys move
"! between topics, Tab adds a child, Enter a sibling, F2 renames, Delete
"! removes.
"!
"! Drawn with Mind Elixir, which ships with this repository as a class
"! under src/01 and is served by the abap2UI5 core. A topic is text, never
"! HTML; no picture or link of a topic is requested.
CLASS /z2ui5/cl_cci_mind_map DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_row-state: the colour of the text of a topic
      BEGIN OF cs_state,
        none        TYPE string VALUE ``,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    CONSTANTS:
      "! Values of the parameter direction
      BEGIN OF cs_direction,
        "! the main topics on both sides of the root
        side  TYPE string VALUE `Side`,
        right TYPE string VALUE `Right`,
        left  TYPE string VALUE `Left`,
      END OF cs_direction.

    CONSTANTS:
      "! Values of the kind of the event change
      BEGIN OF cs_change,
        add    TYPE string VALUE `add`,
        rename TYPE string VALUE `rename`,
        move   TYPE string VALUE `move`,
        remove TYPE string VALUE `remove`,
        fold   TYPE string VALUE `fold`,
      END OF cs_change.

    TYPES:
      "! One topic. The first row without a parent is the root; the
      "! children of a topic are shown in the order of their rows.
      BEGIN OF ty_s_row,
        "! unique in the table; a topic the user adds gets a key of Mind
        "! Elixir
        key       TYPE string,
        "! the key of the topic it hangs under; empty for the root
        parent    TYPE string,
        "! the text
        topic     TYPE string,
        "! a value of cs_state
        state     TYPE string,
        "! comma separated labels shown under the text
        tags      TYPE string,
        "! its children are folded away - written back
        collapsed TYPE abap_bool,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:MindMap/&gt; into an existing view.
    "!
    "! @parameter view      | the builder positioned at the parent element
    "! @parameter rows      | bind of a ty_t_row table (two-way)
    "! @parameter editable  | `false`: only shown
    "! @parameter direction | a value of cs_direction, default side
    "! @parameter toolbar   | `false`: without the bar for zoom and centre
    "! @parameter change    | event raised after a change; $parameters>/kind
    "!                        (a value of cs_change) and /key name it
    "! @parameter select    | event raised when a topic is selected;
    "!                        $parameters>/key names it
    "! @parameter width     | CSS width, default 100%
    "! @parameter height    | CSS height, default 30rem
    "! @parameter liburl    | overrides where Mind Elixir is loaded from
    "! @parameter cssurl    | overrides where its stylesheet is loaded from
    "! @parameter result    | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        rows          TYPE string OPTIONAL
        editable      TYPE string OPTIONAL
        direction     TYPE string OPTIONAL
        toolbar       TYPE string OPTIONAL
        change        TYPE string OPTIONAL
        select        TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        cssurl        TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_mind_map IMPLEMENTATION.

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
    temp3 = |editable={ editable }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |direction={ direction }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |toolbar={ toolbar }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |change={ change }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |select={ select }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |width={ width }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |height={ height }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |libUrl={ liburl }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |cssUrl={ cssurl }|.
    INSERT temp11 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `MindMap`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
