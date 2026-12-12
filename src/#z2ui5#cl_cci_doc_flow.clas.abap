"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - DocFlow</p>
"!
"! The ABAP half of the z2ui5_cci.cc.DocFlow custom control: the view builder
"! that emits its XML element, plus the types of a node and an edge.
"!
"! A document flow: one box per document, one arrow per link between two of
"! them, laid out from left to right by the graph layout dagre - sales order,
"! delivery, warehouse tasks, handling unit, goods issue, invoice. A box shows
"! its type with a short icon text in front, a title, a subtitle and the
"! colour of its state as a stripe on the left; an arrow can carry a word. The
"! user zooms and pans; a click on a box raises a normal abap2UI5 event with
"! its key.
"!
"! The JavaScript draws with Cytoscape.js and cytoscape-dagre, both shipped
"! with this repository as classes under src/01 and served by the abap2UI5
"! core - nothing is loaded from another host.
CLASS /z2ui5/cl_cci_doc_flow DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_node-state and ty_s_edge-state: the semantic colours
      "! of the UI5 theme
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
        left_to_right TYPE string VALUE `LR`,
        top_down      TYPE string VALUE `TB`,
      END OF cs_direction.

    TYPES:
      "! One document of the flow.
      BEGIN OF ty_s_node,
        "! unique in the table; what nodepress and selectedkey name it by
        key      TYPE string,
        "! the first line: Sales order, Delivery, Warehouse task ...
        type     TYPE string,
        "! one to three characters in front of the type: SO, DL, WT
        icon     TYPE string,
        "! the second line, e.g. the document number
        title    TYPE string,
        "! the third line, e.g. the status in words
        subtitle TYPE string,
        "! a value of cs_state - the colour of the stripe on the left
        state    TYPE string,
        "! any CSS colour; overrides the colour of the state
        color    TYPE string,
        "! drawn pale and takes no click
        disabled TYPE abap_bool,
      END OF ty_s_node.
    TYPES ty_t_node TYPE STANDARD TABLE OF ty_s_node WITH DEFAULT KEY.

    TYPES:
      "! An arrow from one document to the next. An edge whose ends are not
      "! both keys of the node table is left out.
      BEGIN OF ty_s_edge,
        "! key of the node the arrow starts at
        from   TYPE string,
        "! key of the node the arrow points to
        to     TYPE string,
        "! a word at the middle of the arrow: a quantity, a date
        label  TYPE string,
        "! a value of cs_state - the colour of the arrow
        state  TYPE string,
        "! any CSS colour; overrides the colour of the state
        color  TYPE string,
        "! drawn dashed: planned, not yet happened
        dashed TYPE abap_bool,
      END OF ty_s_edge.
    TYPES ty_t_edge TYPE STANDARD TABLE OF ty_s_edge WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:DocFlow/&gt; into an existing view.
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter nodes        | bind of a ty_t_node table
    "! @parameter edges        | bind of a ty_t_edge table
    "! @parameter selectedkey  | bind two-way; the key of the selected node
    "! @parameter direction    | a value of cs_direction, default LR
    "! @parameter showcontrols | the zoom buttons in the corner, `true` / `false`, default true
    "! @parameter width        | CSS width, default 100%
    "! @parameter height       | CSS height, default 400px
    "! @parameter nodepress    | client->_event( ... ) fired on a click on a
    "!                           node; parameter key
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        nodes         TYPE string
        edges         TYPE string OPTIONAL
        selectedkey   TYPE string OPTIONAL
        direction     TYPE string OPTIONAL
        showcontrols  TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        nodepress     TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_doc_flow IMPLEMENTATION.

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
    temp3 = |edges={ edges }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |selectedKey={ selectedkey }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |direction={ direction }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |showControls={ showcontrols }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |width={ width }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |height={ height }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |nodePress={ nodepress }|.
    INSERT temp9 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `DocFlow`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
