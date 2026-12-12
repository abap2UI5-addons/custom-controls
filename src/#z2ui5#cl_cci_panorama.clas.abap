"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Panorama</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Panorama custom control: the type of
"! its hot spots and the view builder that emits its XML element.
"!
"! A 360-degree photo the user turns and zooms: a warehouse aisle, a plant,
"! a building site, a room before a handover. Give the photo as a data URL
"! (equirectangular, as a 360-degree camera takes it, twice as wide as
"! high) or as a path on the same server; a URL of another host is not
"! loaded. Hot spots from a table mark findings - pressing one raises
"! hot_spot_press, a click on the photo raises pick with the pitch and yaw
"! there, to place a new one. Bind pitch, yaw and hfov two-way to keep the
"! view.
"!
"! Drawn with Pannellum, which ships with this repository as a class under
"! src/01 and is served by the abap2UI5 core. It needs WebGL; without it
"! the control says so. The text of a hot spot is text, never HTML.
CLASS /z2ui5/cl_cci_panorama DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_hot_spot-state: the colour of the mark
      BEGIN OF cs_state,
        none        TYPE string VALUE ``,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    "! An angle in degrees, to a tenth
    TYPES ty_angle TYPE p LENGTH 4 DECIMALS 1.

    TYPES:
      "! One mark on the photo
      BEGIN OF ty_s_hot_spot,
        "! unique in the table; named by the event hot_spot_press
        key   TYPE string,
        "! degrees up (positive) or down (negative) from the horizon
        pitch TYPE ty_angle,
        "! degrees right (positive) or left (negative) of the centre
        yaw   TYPE ty_angle,
        "! shown when the pointer rests on the mark, and read out
        text  TYPE string,
        "! a value of cs_state
        state TYPE string,
      END OF ty_s_hot_spot.
    TYPES ty_t_hot_spot TYPE STANDARD TABLE OF ty_s_hot_spot WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Panorama/&gt; into an existing view.
    "!
    "! @parameter view           | the builder positioned at the parent element
    "! @parameter src            | the photo: a data URL of a JPEG, PNG or WebP,
    "!                             or a path on the same server
    "! @parameter pitch          | the view up or down (bind two-way to keep it)
    "! @parameter yaw            | the view left or right (two-way)
    "! @parameter hfov           | the field of view in degrees, 30 to 120,
    "!                             default 100 - smaller is closer (two-way)
    "! @parameter auto_rotate    | degrees per second it turns until touched
    "! @parameter hot_spots      | bind of a ty_t_hot_spot table
    "! @parameter hot_spot_press | event raised when a hot spot is pressed;
    "!                             $parameters>/key names it
    "! @parameter pick           | event raised when the photo is clicked;
    "!                             $parameters>/pitch and /yaw say where
    "! @parameter error          | event raised when the photo cannot be shown;
    "!                             $parameters>/message says why
    "! @parameter width          | CSS width, default 100%
    "! @parameter height         | CSS height, default 28rem
    "! @parameter liburl         | overrides where Pannellum is loaded from
    "! @parameter cssurl         | overrides where its stylesheet is loaded from
    "! @parameter result         | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view           TYPE REF TO /z2ui5/cl_ui5_view_builder
        src            TYPE string OPTIONAL
        pitch          TYPE string OPTIONAL
        yaw            TYPE string OPTIONAL
        hfov           TYPE string OPTIONAL
        auto_rotate    TYPE string OPTIONAL
        hot_spots      TYPE string OPTIONAL
        hot_spot_press TYPE string OPTIONAL
        pick           TYPE string OPTIONAL
        error          TYPE string OPTIONAL
        width          TYPE string OPTIONAL
        height         TYPE string OPTIONAL
        liburl         TYPE string OPTIONAL
        cssurl         TYPE string OPTIONAL
      RETURNING
        VALUE(result)  TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_panorama IMPLEMENTATION.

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
    temp2 = |src={ src }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |pitch={ pitch }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |yaw={ yaw }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |hfov={ hfov }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |autoRotate={ auto_rotate }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |hotSpots={ hot_spots }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |hotSpotPress={ hot_spot_press }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |pick={ pick }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |error={ error }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |width={ width }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |height={ height }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |libUrl={ liburl }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |cssUrl={ cssurl }|.
    INSERT temp14 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Panorama`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
