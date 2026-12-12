"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - FloorPlan</p>
"!
"! The ABAP half of the z2ui5_cci.cc.FloorPlan custom control: the view
"! builder that emits its XML element, plus the types of an item and an area.
"!
"! A plan of boxes seen from above, that the user zooms and pans. Every row of
"! the bound table is one box at a fixed place - position and size in plan
"! units, a state, a share that is filled, up to three lines of text. A click
"! raises a normal abap2UI5 event with the key of the box.
"!
"! Use it for anything with a few hundred places and a level: the lanes of a
"! block storage, the bins of a hall, tanks, parking spaces, machines.
"!
"! The control draws plain SVG and loads no library. Two things it decides in
"! the browser, because only the browser knows them:
"!
"! <ul><li>the level of detail - how much of an item's text is shown depends
"! on how many pixels the item has at the current zoom. Send all three lines;
"! zoomed out none of them is drawn, closer the title, closer still the
"! rest</li>
"! <li>the viewport - zoom and position stay where the user left them when the
"! table changes. Only <em>fitkeys</em> moves them from ABAP</li></ul>
"!
"! Above the boxes the plan draws two optional tables: <em>lines</em> - a
"! way through the hall, a move from one lane to another, with an arrow head
"! and a word about it - and <em>markers</em>, dots of a fixed size for
"! what is AT a place and moves: a forklift, "you are here". A change of
"! either table redraws only that layer; boxes, viewport and selection stay.
"! z2ui5_cl_cci_floor_route works a way around the boxes out, as the points
"! of a line.
"!
"! The plan units are yours: metres, millimetres, grid cells. <em>x</em> grows
"! to the right and <em>y</em> downwards, like on a screen.
CLASS /z2ui5/cl_cci_floor_plan DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_item-state: the semantic colours of the UI5 theme
      BEGIN OF cs_state,
        none        TYPE string VALUE ``,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    CONSTANTS:
      "! Values of ty_s_item-dir: the side an item fills up towards
      BEGIN OF cs_dir,
        "! along the longer side - from the bottom or from the left
        auto  TYPE string VALUE ``,
        up    TYPE string VALUE `up`,
        down  TYPE string VALUE `down`,
        left  TYPE string VALUE `left`,
        right TYPE string VALUE `right`,
      END OF cs_dir.

    CONSTANTS:
      "! Values of the parameter selectionmode
      BEGIN OF cs_selection_mode,
        "! a click raises itempress and selects nothing
        none   TYPE string VALUE `None`,
        single TYPE string VALUE `Single`,
        multi  TYPE string VALUE `Multi`,
      END OF cs_selection_mode.

    "! A length or a position in plan units, or a share from 0 to 1
    TYPES ty_number TYPE p LENGTH 9 DECIMALS 3.

    TYPES:
      "! One box of the plan.
      BEGIN OF ty_s_item,
        "! unique in the table; what itempress, selectedkeys, highlightkeys
        "! and fitkeys name the item by
        key      TYPE string,
        "! left edge
        x        TYPE ty_number,
        "! top edge
        y        TYPE ty_number,
        width    TYPE ty_number,
        height   TYPE ty_number,
        "! the filled share, 0 to 1 - drawn as a bar in the colour of the
        "! state
        fill     TYPE ty_number,
        "! a value of cs_dir
        dir      TYPE string,
        "! a value of cs_state
        state    TYPE string,
        "! any CSS colour; overrides the colour of the state
        color    TYPE string,
        "! drawn hatched: locked, out of use
        blocked  TYPE abap_bool,
        "! takes no click: no itempress and no selection. It is drawn as
        "! every other item - combine it with blocked or a colour to show it
        disabled TYPE abap_bool,
        "! first line, bold - shown first when the user zooms in
        title    TYPE string,
        "! second line
        text     TYPE string,
        "! third line
        info     TYPE string,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

    TYPES:
      "! An outline behind the items - a hall, a zone - with its name in the
      "! top left corner. Not clickable.
      BEGIN OF ty_s_area,
        key    TYPE string,
        x      TYPE ty_number,
        y      TYPE ty_number,
        width  TYPE ty_number,
        height TYPE ty_number,
        title  TYPE string,
      END OF ty_s_area.
    TYPES ty_t_area TYPE STANDARD TABLE OF ty_s_area WITH DEFAULT KEY.
    TYPES:
      "! A point of the plan, in plan units
      BEGIN OF ty_s_point,
        x TYPE ty_number,
        y TYPE ty_number,
      END OF ty_s_point.
    TYPES ty_t_point TYPE STANDARD TABLE OF ty_s_point WITH DEFAULT KEY.
    TYPES:
      "! A line above the items: a way, a move. Not clickable. It runs along
      "! <em>points</em> when there are at least two, else straight from
      "! <em>from</em> to <em>to</em> (item keys, taken at their centre), else
      "! from (x1, y1) to (x2, y2).
      BEGIN OF ty_s_line,
        key    TYPE string,
        "! key of the item the line starts at
        from   TYPE string,
        "! key of the item the line ends at
        to     TYPE string,
        x1     TYPE ty_number,
        y1     TYPE ty_number,
        x2     TYPE ty_number,
        y2     TYPE ty_number,
        "! the line with its corners, e.g. from z2ui5_cl_cci_floor_route
        points TYPE ty_t_point,
        "! a value of cs_state
        state  TYPE string,
        "! any CSS colour; overrides the colour of the state
        color  TYPE string,
        "! in pixels, the same at every zoom; initial is 3
        width  TYPE i,
        dashed TYPE abap_bool,
        "! an arrow head at the end
        arrow  TYPE abap_bool,
        "! a word about the line, shown at its middle
        title  TYPE string,
      END OF ty_s_line.
    TYPES ty_t_line TYPE STANDARD TABLE OF ty_s_line WITH DEFAULT KEY.
    TYPES:
      "! A dot of a fixed size above the items: what is AT a place and moves.
      "! It sits at the centre of the item <em>at</em> names, else at (x, y).
      BEGIN OF ty_s_marker,
        "! what markerpress names the marker by
        key      TYPE string,
        "! key of the item the marker is at
        at       TYPE string,
        x        TYPE ty_number,
        y        TYPE ty_number,
        "! a value of cs_state
        state    TYPE string,
        "! any CSS colour; overrides the colour of the state
        color    TYPE string,
        "! one or two characters inside the dot
        text     TYPE string,
        "! shown beside the dot
        title    TYPE string,
        "! takes no click
        disabled TYPE abap_bool,
      END OF ty_s_marker.
    TYPES ty_t_marker TYPE STANDARD TABLE OF ty_s_marker WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:FloorPlan/&gt; into an existing view.
    "!
    "! Boolean parameters take `true` / `false` - pass an ABAP flag through
    "! z2ui5_cl_cci=>bool( ): abap_true arrives as X, and abap_false turns into
    "! an empty string, which drops the attribute, so the default stays.
    "!
    "! @parameter view          | the builder positioned at the parent element
    "! @parameter items         | bind of a ty_t_item table
    "! @parameter areas         | bind of a ty_t_area table
    "! @parameter lines         | bind of a ty_t_line table
    "! @parameter markers       | bind of a ty_t_marker table
    "! @parameter selectedkeys  | bind two-way; comma separated item keys
    "! @parameter highlightkeys | comma separated item keys to point out -
    "!                            every other item is dimmed; empty dims none
    "! @parameter fitkeys       | comma separated item keys the viewport
    "!                            flies to whenever the value changes; empty
    "!                            shows the whole plan
    "! @parameter selectionmode | a value of cs_selection_mode, default Single
    "! @parameter showcontrols  | the zoom buttons in the corner, default true
    "! @parameter zoomable      | `false`: a fixed picture of the whole plan - no
    "!                            wheel, no drag, no pinch, no keys, no buttons;
    "!                            a click still selects. Default true
    "! @parameter width         | CSS width, default 100%
    "! @parameter height        | CSS height, default 500px. The plan has no
    "!                            height of its own - give it one
    "! @parameter itempress     | client->_event( ... ) fired on a click on
    "!                            an item; parameters key, selected, keys
    "! @parameter markerpress   | client->_event( ... ) fired on a click on
    "!                            a marker; parameter key
    "! @parameter result        | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        items         TYPE string
        areas         TYPE string OPTIONAL
        selectedkeys  TYPE string OPTIONAL
        highlightkeys TYPE string OPTIONAL
        fitkeys       TYPE string OPTIONAL
        selectionmode TYPE string OPTIONAL
        showcontrols  TYPE string OPTIONAL
        zoomable      TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        itempress     TYPE string OPTIONAL
        lines         TYPE string OPTIONAL
        markers       TYPE string OPTIONAL
        markerpress   TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_floor_plan IMPLEMENTATION.

  METHOD render.

    " an attribute the caller left empty is dropped by tag( ) - it would
    " override the control's own default with an empty string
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
    temp2 = |items={ items }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |areas={ areas }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |selectedKeys={ selectedkeys }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |highlightKeys={ highlightkeys }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |fitKeys={ fitkeys }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |selectionMode={ selectionmode }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |showControls={ showcontrols }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |zoomable={ zoomable }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |width={ width }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |height={ height }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |itemPress={ itempress }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |lines={ lines }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |markers={ markers }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |markerPress={ markerpress }|.
    INSERT temp15 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `FloorPlan`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
