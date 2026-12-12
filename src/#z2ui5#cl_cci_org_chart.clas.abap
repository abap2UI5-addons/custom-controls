"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - OrgChart</p>
"!
"! The ABAP half of the z2ui5_cci.cc.OrgChart custom control: the view
"! builder that emits its XML element, plus the type of a node.
"!
"! An organisation chart: one box per position under the position it reports
"! to, laid out top down by the graph layout dagre. A box shows a picture or
"! the initials, the name, the title and the org unit and the colour of its
"! state as a stripe along the top; a vacant position is dashed. A badge under
"! every manager counts the direct reports, and a click on it folds that part
"! of the tree away - the folded keys are bound two-way. A click on a box
"! raises a normal abap2UI5 event with its key; a key written into
"! selectedkey is unfolded, selected and moved into the middle.
"!
"! The JavaScript draws with Cytoscape.js and cytoscape-dagre, both shipped
"! with this repository as classes under src/01 and served by the abap2UI5
"! core - nothing is loaded from another host.
CLASS /z2ui5/cl_cci_org_chart DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_node-state: the semantic colours of the UI5 theme
      BEGIN OF cs_state,
        none        TYPE string VALUE ``,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    TYPES:
      "! One position of the chart.
      BEGIN OF ty_s_node,
        "! unique in the table; what nodepress, selectedkey and collapsed
        "! name it by
        key       TYPE string,
        "! the key of the position it reports to; empty for a top. An
        "! unknown key, the own key or a cycle make the row a top as well
        parent    TYPE string,
        "! the first line, bold
        name      TYPE string,
        "! the second line: the position
        title     TYPE string,
        "! the third line: the org unit
        unit      TYPE string,
        "! a picture: a data:image URL or an address of the same origin -
        "! any other address is left out
        photo     TYPE string,
        "! shown in a circle without a photo; empty: from the name
        initials  TYPE string,
        "! a value of cs_state - the colour of the stripe along the top
        state     TYPE string,
        "! any CSS colour; overrides the colour of the state
        color     TYPE string,
        "! an open position: dashed border, says Vacant
        vacant    TYPE abap_bool,
        "! an assistant: dotted border, a dashed line to the manager
        assistant TYPE abap_bool,
      END OF ty_s_node.
    TYPES ty_t_node TYPE STANDARD TABLE OF ty_s_node WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:OrgChart/&gt; into an existing view.
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter nodes        | bind of a ty_t_node table
    "! @parameter selectedkey  | bind two-way; the key of the selected node -
    "!                           set from ABAP, it is unfolded and centred
    "! @parameter collapsed    | bind two-way; the keys whose reports are
    "!                           hidden, comma separated
    "! @parameter showcontrols | the zoom buttons in the corner, `true` / `false`, default true
    "! @parameter width        | CSS width, default 100%
    "! @parameter height       | CSS height, default 500px
    "! @parameter nodepress    | client->_event( ... ) fired on a click on a
    "!                           node; parameter key
    "! @parameter toggle       | client->_event( ... ) fired on a click on a
    "!                           badge; parameters key, collapsed (a flag:
    "!                           abap_true when the team was folded)
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        nodes         TYPE string
        selectedkey   TYPE string OPTIONAL
        collapsed     TYPE string OPTIONAL
        showcontrols  TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        nodepress     TYPE string OPTIONAL
        toggle        TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_org_chart IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |nodes={ nodes }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |selectedKey={ selectedkey }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |collapsed={ collapsed }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |showControls={ showcontrols }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |width={ width }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |height={ height }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |nodePress={ nodepress }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |toggle={ toggle }|.
    INSERT temp9 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `OrgChart`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
