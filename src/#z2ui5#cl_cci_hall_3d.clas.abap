"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Hall3D</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Hall3D custom control: the view builder
"! that emits its XML element, plus the types of what stands in the hall.
"!
"! A warehouse hall in 3D: the floor, the lanes and racks on it as boxes with
"! a height and a share that is full - the full part in the colour of its
"! state; a box with an elevation floats above the floor, so a rack is its
"! shelves one above the other - the doors, the forklifts as small markers with a label, and routes
"! as lines on the floor. The user turns, zooms and pans the hall with the
"! mouse or two fingers; hovering a box shows its title, its text and how
"! full it is, a click raises a normal abap2UI5 event with its key.
"!
"! The plan is the one of z2ui5_cl_cci_floor_plan: x to the right, y
"! downwards, in plan units of your choice (metres); height goes up. A
"! FloorPlan's items become boxes by adding a depth (its height) and a
"! height.
"!
"! The JavaScript draws with three.js (WebGL 2), shipped with this repository
"! as a class under src/01 and served by the abap2UI5 core. All boxes are two
"! instanced meshes, so a hall of a few hundred lanes stays smooth. Where
"! WebGL is not available the control says so instead of drawing.
CLASS /z2ui5/cl_cci_hall_3d DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of the field state: the semantic colours of the UI5 theme
      BEGIN OF cs_state,
        none        TYPE string VALUE ``,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    "! A length or a position in plan units, or a share from 0 to 1
    TYPES ty_number TYPE p LENGTH 9 DECIMALS 3.

    TYPES:
      "! A lane, a rack, a place: a box on the floor - or, with an elevation,
      "! above it: a shelf of a rack.
      BEGIN OF ty_s_box,
        "! unique in the table; what boxpress and selectedkey name it by
        key       TYPE string,
        "! left edge
        x         TYPE ty_number,
        "! back edge
        y         TYPE ty_number,
        width     TYPE ty_number,
        depth     TYPE ty_number,
        height    TYPE ty_number,
        "! the share that is full, 0 to 1 - drawn from the bottom of the box
        "! up in the colour of the state
        fill      TYPE ty_number,
        "! a value of cs_state
        state     TYPE string,
        "! any CSS colour; overrides the colour of the state
        color     TYPE string,
        "! first line of the tooltip
        title     TYPE string,
        "! second line of the tooltip
        text      TYPE string,
        "! takes no click
        disabled  TYPE abap_bool,
        "! how high the bottom of the box is above the floor - a shelf of a
        "! rack, a level of a stack; initial: it stands on the floor
        elevation TYPE ty_number,
        "! third line of the tooltip, instead of the share that is full in
        "! English - say it in the language of the app
        info      TYPE string,
      END OF ty_s_box.
    TYPES ty_t_box TYPE STANDARD TABLE OF ty_s_box WITH DEFAULT KEY.

    TYPES:
      "! A door: a coloured panel with its name above it.
      BEGIN OF ty_s_door,
        key    TYPE string,
        x      TYPE ty_number,
        y      TYPE ty_number,
        width  TYPE ty_number,
        depth  TYPE ty_number,
        height TYPE ty_number,
        "! a value of cs_state, default information
        state  TYPE string,
        color  TYPE string,
        title  TYPE string,
      END OF ty_s_door.
    TYPES ty_t_door TYPE STANDARD TABLE OF ty_s_door WITH DEFAULT KEY.

    TYPES:
      "! A forklift, a person, a robot: a small marker with a label.
      BEGIN OF ty_s_marker,
        "! what markerpress names it by
        key   TYPE string,
        "! where it is, in plan units
        x     TYPE ty_number,
        y     TYPE ty_number,
        "! a value of cs_state, default warning
        state TYPE string,
        color TYPE string,
        title TYPE string,
      END OF ty_s_marker.
    TYPES ty_t_marker TYPE STANDARD TABLE OF ty_s_marker WITH DEFAULT KEY.

    TYPES:
      "! A point of the plan
      BEGIN OF ty_s_point,
        x TYPE ty_number,
        y TYPE ty_number,
      END OF ty_s_point.
    TYPES ty_t_point TYPE STANDARD TABLE OF ty_s_point WITH DEFAULT KEY.

    TYPES:
      "! A way on the floor, along its points - e.g. from
      "! z2ui5_cl_cci_floor_route=>shortest( ).
      BEGIN OF ty_s_route,
        key    TYPE string,
        points TYPE ty_t_point,
        "! a value of cs_state, default information
        state  TYPE string,
        color  TYPE string,
      END OF ty_s_route.
    TYPES ty_t_route TYPE STANDARD TABLE OF ty_s_route WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Hall3D/&gt; into an existing view.
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter boxes        | bind of a ty_t_box table
    "! @parameter doors        | bind of a ty_t_door table
    "! @parameter markers      | bind of a ty_t_marker table
    "! @parameter routes       | bind of a ty_t_route table
    "! @parameter floorwidth   | the size of the floor in plan units; empty:
    "! @parameter floordepth   | what holds every box and door
    "! @parameter markersize   | the size of a marker in plan units, default 1.5
    "! @parameter selectedkey  | bind two-way; the key of the selected box
    "! @parameter showcontrols | the button that resets the camera, default true
    "! @parameter width        | CSS width, default 100%
    "! @parameter height       | CSS height, default 500px
    "! @parameter boxpress     | client->_event( ... ) on a click on a box;
    "!                           parameter key
    "! @parameter markerpress  | client->_event( ... ) on a click on a
    "!                           marker; parameter key
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        boxes         TYPE string
        doors         TYPE string OPTIONAL
        markers       TYPE string OPTIONAL
        routes        TYPE string OPTIONAL
        floorwidth    TYPE string OPTIONAL
        floordepth    TYPE string OPTIONAL
        markersize    TYPE string OPTIONAL
        selectedkey   TYPE string OPTIONAL
        showcontrols  TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        boxpress      TYPE string OPTIONAL
        markerpress   TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_hall_3d IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |boxes={ boxes }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |doors={ doors }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |markers={ markers }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |routes={ routes }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |floorWidth={ floorwidth }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |floorDepth={ floordepth }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |markerSize={ markersize }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |selectedKey={ selectedkey }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |showControls={ showcontrols }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |width={ width }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |height={ height }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |boxPress={ boxpress }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |markerPress={ markerpress }|.
    INSERT temp14 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Hall3D`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
