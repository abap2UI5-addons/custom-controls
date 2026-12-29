"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Scene3D</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Scene3D custom control: the view builder
"! that emits its XML element, plus the types of what stands in the scene.
"!
"! A 3D scene from ABAP tables: whatever is built of boxes and cylinders - a
"! production line, a machine and its parts, a truck at a dock, a tank farm.
"! Every row of <em>parts</em> is one solid: where it stands on the plan, how
"! high above the floor, its size and its colour. Parts with one group are one
"! thing - hovered, pressed and moved together. <em>labels</em> are buttons
"! that float above a place.
"!
"! Two ways to move without a roundtrip per frame:
"!
"! <ul><li>a part whose row changed - another place, another size - glides
"! from where it was to where it is: the exploded view of an assembly, a pallet
"! set down somewhere else. Change the bound table, do not display the view
"! again</li>
"! <li>a group travels along the points of a <em>path</em> in a number of
"! seconds, once or in a loop: a carton on a conveyor, a forklift on its
"! round</li></ul>
"!
"! The user turns, zooms and pans the scene with the mouse or two fingers;
"! hovering a part shows its title and text, a click raises a normal abap2UI5
"! event with its group.
"!
"! The plan is the one of z2ui5_cl_cci_floor_plan and z2ui5_cl_cci_hall_3d: x
"! to the right, y downwards, in plan units of your choice (metres); elevation
"! and height go up.
"!
"! The JavaScript draws with three.js (WebGL 2), shipped with this repository
"! as a class under src/01 and served by the abap2UI5 core. All opaque parts
"! are two instanced meshes, so a scene of a few thousand parts stays smooth.
"! Where WebGL is not available the control says so instead of drawing.
CLASS /z2ui5/cl_cci_scene_3d DEFINITION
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

    CONSTANTS:
      "! Values of the field shape
      BEGIN OF cs_shape,
        box      TYPE string VALUE `box`,
        cylinder TYPE string VALUE `cylinder`,
      END OF cs_shape.

    CONSTANTS:
      "! Values of the field axis: along which side of its box a cylinder runs
      BEGIN OF cs_axis,
        "! upright - the default
        z TYPE string VALUE `z`,
        "! lying, along the plan's x
        x TYPE string VALUE `x`,
        "! lying, along the plan's y
        y TYPE string VALUE `y`,
      END OF cs_axis.

    "! A length or a position in plan units, degrees, seconds, or a share
    "! from 0 to 1
    TYPES ty_number TYPE p LENGTH 9 DECIMALS 3.

    TYPES:
      "! One solid: the box, or the cylinder, that fills the box given by its
      "! place and its size.
      BEGIN OF ty_s_part,
        "! unique in the table; a part of the same key glides to its new place
        key       TYPE string,
        "! parts of one group are hovered, pressed and moved together, and
        "! partpress names them by it; initial: the key
        group     TYPE string,
        "! a value of cs_shape; initial: a box
        shape     TYPE string,
        "! a value of cs_axis, of a cylinder; initial: upright
        axis      TYPE string,
        "! left edge
        x         TYPE ty_number,
        "! back edge
        y         TYPE ty_number,
        "! how high the bottom of the part is above the floor
        elevation TYPE ty_number,
        width     TYPE ty_number,
        depth     TYPE ty_number,
        height    TYPE ty_number,
        "! degrees the part is turned about the vertical through its middle,
        "! clockwise seen from above
        rotation  TYPE ty_number,
        "! a value of cs_state
        state     TYPE string,
        "! any CSS colour; overrides the colour of the state
        color     TYPE string,
        "! a share between 0 and 1: glass, a housing one looks into;
        "! initial: opaque
        opacity   TYPE ty_number,
        "! first line of the tooltip - of a group, the first part that has one
        title     TYPE string,
        "! second line of the tooltip
        text      TYPE string,
        "! takes no click
        disabled  TYPE abap_bool,
      END OF ty_s_part.
    TYPES ty_t_part TYPE STANDARD TABLE OF ty_s_part WITH DEFAULT KEY.

    TYPES:
      "! A button that floats above a place of the scene.
      BEGIN OF ty_s_label,
        "! what labelpress names it by
        key       TYPE string,
        x         TYPE ty_number,
        y         TYPE ty_number,
        elevation TYPE ty_number,
        title     TYPE string,
        "! a value of cs_state, default information
        state     TYPE string,
        color     TYPE string,
      END OF ty_s_label.
    TYPES ty_t_label TYPE STANDARD TABLE OF ty_s_label WITH DEFAULT KEY.

    TYPES:
      "! A point of a path
      BEGIN OF ty_s_point,
        x         TYPE ty_number,
        y         TYPE ty_number,
        elevation TYPE ty_number,
      END OF ty_s_point.
    TYPES ty_t_point TYPE STANDARD TABLE OF ty_s_point WITH DEFAULT KEY.

    TYPES:
      "! The way a group travels: the middle of its footprint goes from point
      "! to point.
      BEGIN OF ty_s_path,
        "! the group that travels
        key      TYPE string,
        points   TYPE ty_t_point,
        "! seconds from the first point to the last, default 4
        duration TYPE ty_number,
        "! seconds before the group sets off
        delay    TYPE ty_number,
        "! at the end, start over; else the group stays there
        loop     TYPE abap_bool,
        "! turn the group into the direction of travel - its front is where
        "! its x grows
        turn     TYPE abap_bool,
      END OF ty_s_path.
    TYPES ty_t_path TYPE STANDARD TABLE OF ty_s_path WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Scene3D/&gt; into an existing view.
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter parts        | bind of a ty_t_part table
    "! @parameter labels       | bind of a ty_t_label table
    "! @parameter paths        | bind of a ty_t_path table
    "! @parameter floorwidth   | the size of the floor in plan units; empty:
    "! @parameter floordepth   | what holds every part
    "! @parameter showfloor    | draw the floor, default true
    "! @parameter floorcolor   | any CSS colour, default the surface of the theme
    "! @parameter shadows      | the parts cast shadows, default false
    "! @parameter glide        | milliseconds a part glides to its new place,
    "!                           default 600; 0: it jumps
    "! @parameter azimuth      | degrees the camera stands around the scene,
    "!                           default -35 (0: in front of the plan's bottom edge)
    "! @parameter tilt         | degrees the camera stands above the floor, default 35
    "! @parameter selectedkey  | bind two-way; the group of the selected part
    "! @parameter showcontrols | the buttons that zoom and reset the camera, default true
    "! @parameter title        | what a screen reader calls the picture
    "! @parameter width        | CSS width, default 100%
    "! @parameter height       | CSS height, default 500px
    "! @parameter partpress    | client->_event( ... ) on a click on a part;
    "!                           parameters key (its group) and part (its key)
    "! @parameter labelpress   | client->_event( ... ) on a click on a label;
    "!                           parameter key
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        parts         TYPE string
        labels        TYPE string OPTIONAL
        paths         TYPE string OPTIONAL
        floorwidth    TYPE string OPTIONAL
        floordepth    TYPE string OPTIONAL
        showfloor     TYPE string OPTIONAL
        floorcolor    TYPE string OPTIONAL
        shadows       TYPE string OPTIONAL
        glide         TYPE string OPTIONAL
        azimuth       TYPE string OPTIONAL
        tilt          TYPE string OPTIONAL
        selectedkey   TYPE string OPTIONAL
        showcontrols  TYPE string OPTIONAL
        title         TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        partpress     TYPE string OPTIONAL
        labelpress    TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_scene_3d IMPLEMENTATION.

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
    DATA temp19 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |parts={ parts }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |labels={ labels }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |paths={ paths }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |floorWidth={ floorwidth }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |floorDepth={ floordepth }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |showFloor={ showfloor }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |floorColor={ floorcolor }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |shadows={ shadows }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |glide={ glide }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |azimuth={ azimuth }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |tilt={ tilt }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |selectedKey={ selectedkey }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |showControls={ showcontrols }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |title={ title }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |width={ width }|.
    INSERT temp16 INTO TABLE temp1.
    temp17 = |height={ height }|.
    INSERT temp17 INTO TABLE temp1.
    temp18 = |partPress={ partpress }|.
    INSERT temp18 INTO TABLE temp1.
    temp19 = |labelPress={ labelpress }|.
    INSERT temp19 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Scene3D`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
