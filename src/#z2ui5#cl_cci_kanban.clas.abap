"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Kanban</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Kanban custom control: the view builder
"! that emits its XML element, plus the types of a column and a card.
"!
"! A board of columns with cards - opportunities from lead to won, orders from
"! open to shipped. The user drags a card into another column or up and down
"! inside one, with the mouse, a finger or the keyboard (Ctrl and an arrow
"! key). The control writes the move back into the bound card table - the row
"! gets the new column and moves to its new place among the rows - and raises
"! one normal abap2UI5 event per drop with the key, the old and the new column
"! and the position. A column header counts its cards against a WIP limit and
"! turns to the colour of a warning when the limit is reached, of an error
"! when it is exceeded.
"!
"! The board is plain HTML; the dragging is SortableJS, shipped with this
"! repository as a class under src/01 and served by the abap2UI5 core -
"! nothing is loaded from another host.
CLASS /z2ui5/cl_cci_kanban DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_column-state and ty_s_card-state: the semantic
      "! colours of the UI5 theme
      BEGIN OF cs_state,
        none        TYPE string VALUE ``,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    TYPES:
      "! One column of the board, from left to right in the order of the rows.
      BEGIN OF ty_s_column,
        "! unique in the table; what ty_s_card-column names it by
        key       TYPE string,
        "! the header
        title     TYPE string,
        "! a line under the header, e.g. the total of the column
        info      TYPE string,
        "! a value of cs_state - the colour of the line along the top
        state     TYPE string,
        "! any CSS colour; overrides the colour of the state
        color     TYPE string,
        "! the WIP limit: the header shows count / limit and turns to a
        "! warning at the limit, to an error above it; 0 = no limit
        limit     TYPE i,
        "! folded to a narrow strip; the user toggles it in the header and
        "! the control writes it back
        collapsed TYPE abap_bool,
      END OF ty_s_column.
    TYPES ty_t_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.

    TYPES:
      "! One card. The cards of a column are shown in the order of their rows;
      "! a card whose column is not in the column table is not shown.
      BEGIN OF ty_s_card,
        "! unique in the table; what cardmove and cardpress name it by
        key      TYPE string,
        "! the key of its column - written back after a move
        column   TYPE string,
        "! the first line, bold
        title    TYPE string,
        "! the second line, e.g. the customer
        subtitle TYPE string,
        "! a longer text under it
        text     TYPE string,
        "! a line at the bottom: a due date, an amount
        info     TYPE string,
        "! a value of cs_state - the colour of the stripe on the left
        state    TYPE string,
        "! any CSS colour; overrides the colour of the state
        color    TYPE string,
        "! comma separated labels shown as small tags
        tags     TYPE string,
        "! stays where it is: cannot be dragged, still raises cardpress
        disabled TYPE abap_bool,
      END OF ty_s_card.
    TYPES ty_t_card TYPE STANDARD TABLE OF ty_s_card WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Kanban/&gt; into an existing view.
    "!
    "! @parameter view        | the builder positioned at the parent element
    "! @parameter columns     | bind of a ty_t_column table (two-way, for collapsed)
    "! @parameter cards       | bind of a ty_t_card table (two-way, for the moves)
    "! @parameter editable    | cards can be moved, `true` / `false`, default true
    "! @parameter columnwidth | CSS width of a column, default 16rem
    "! @parameter width       | CSS width, default 100%
    "! @parameter height      | CSS height; empty: as high as the cards need
    "! @parameter cardmove    | client->_event( ... ) fired once per drop;
    "!                          parameters key, from, to, index (from 0)
    "! @parameter cardpress   | client->_event( ... ) fired on a click on a
    "!                          card; parameter key
    "! @parameter result      | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        columns       TYPE string
        cards         TYPE string
        editable      TYPE string OPTIONAL
        columnwidth   TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        cardmove      TYPE string OPTIONAL
        cardpress     TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_kanban IMPLEMENTATION.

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
    temp2 = |columns={ columns }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |cards={ cards }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |editable={ editable }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |columnWidth={ columnwidth }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |width={ width }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |height={ height }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |cardMove={ cardmove }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |cardPress={ cardpress }|.
    INSERT temp9 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Kanban`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
