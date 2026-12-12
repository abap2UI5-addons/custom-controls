"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - FlowEditor</p>
"!
"! The ABAP half of the z2ui5_cci.cc.FlowEditor custom control: the types
"! of its two tables and the view builder that emits its XML element.
"!
"! Steps and the links between them, moved and linked by the user: an
"! approval workflow, the operations of a routing, an onboarding process,
"! the interfaces data flows through. Bind the steps and the links two-way;
"! when the user moves a step, draws or removes a link or removes a step,
"! both tables come back as they are drawn and change is raised. Add a step
"! by adding a row.
"!
"! Drawn with Drawflow, which ships with this repository as a class under
"! src/01 and is served by the abap2UI5 core. The texts of a step are
"! escaped and cleaned by DOMPurify before they reach the page.
CLASS /z2ui5/cl_cci_flow_editor DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_node-state: the colour of the stripe on the left
      BEGIN OF cs_state,
        none        TYPE string VALUE ``,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    CONSTANTS:
      "! Values of the kind of the event change
      BEGIN OF cs_change,
        move   TYPE string VALUE `move`,
        link   TYPE string VALUE `link`,
        unlink TYPE string VALUE `unlink`,
        remove TYPE string VALUE `remove`,
      END OF cs_change.

    TYPES:
      "! One step.
      BEGIN OF ty_s_node,
        "! unique in the table; what the links and the events name it by
        key     TYPE string,
        "! the first line, bold
        title   TYPE string,
        "! a second line, e.g. who does it
        text    TYPE string,
        "! a value of cs_state
        state   TYPE string,
        "! where it stands, in pixels from the top left - written back
        x       TYPE i,
        y       TYPE i,
        "! how many inputs (left) and outputs (right), 1 to 8; 0 is 1
        inputs  TYPE i,
        outputs TYPE i,
        "! the flow starts here: no input
        start   TYPE abap_bool,
        "! the flow ends here: no output
        finish  TYPE abap_bool,
      END OF ty_s_node.
    TYPES ty_t_node TYPE STANDARD TABLE OF ty_s_node WITH DEFAULT KEY.

    TYPES:
      "! One link, from an output of a step to an input of another.
      BEGIN OF ty_s_link,
        from   TYPE string,
        "! the output, counted from 1 from the top
        output TYPE i,
        to     TYPE string,
        "! the input, counted from 1
        input  TYPE i,
      END OF ty_s_link.
    TYPES ty_t_link TYPE STANDARD TABLE OF ty_s_link WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:FlowEditor/&gt; into an existing view.
    "!
    "! @parameter view      | the builder positioned at the parent element
    "! @parameter nodes     | bind of a ty_t_node table (two-way)
    "! @parameter links     | bind of a ty_t_link table (two-way)
    "! @parameter editable  | `false`: only shown
    "! @parameter zoom      | the zoom it starts with, 0.5 to 1.6
    "! @parameter change    | event raised after a change; $parameters>/kind
    "!                        (a value of cs_change) and /key name it
    "! @parameter steppress | event raised when a step is clicked;
    "!                        $parameters>/key names it
    "! @parameter width     | CSS width, default 100%
    "! @parameter height    | CSS height, default 28rem
    "! @parameter liburl    | overrides where Drawflow is loaded from
    "! @parameter cssurl    | overrides where its stylesheet is loaded from
    "! @parameter purifyurl | overrides where DOMPurify is loaded from
    "! @parameter result    | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        nodes         TYPE string OPTIONAL
        links         TYPE string OPTIONAL
        editable      TYPE string OPTIONAL
        zoom          TYPE string OPTIONAL
        change        TYPE string OPTIONAL
        steppress     TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        cssurl        TYPE string OPTIONAL
        purifyurl     TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_flow_editor IMPLEMENTATION.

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
    temp2 = |nodes={ nodes }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |links={ links }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |editable={ editable }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |zoom={ zoom }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |change={ change }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |stepPress={ steppress }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |width={ width }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |height={ height }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |libUrl={ liburl }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |cssUrl={ cssurl }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |purifyUrl={ purifyurl }|.
    INSERT temp12 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `FlowEditor`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
