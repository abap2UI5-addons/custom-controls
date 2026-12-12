"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ModelViewer</p>
"!
"! The ABAP half of the z2ui5_cci.cc.ModelViewer custom control: the view
"! builder that emits its XML element, plus the types of its parts table.
"!
"! A 3D model of a product or a spare part - glTF 2.0 (.glb, or .gltf with
"! its buffers as data URIs), STL or OBJ - turned, zoomed and panned in the
"! browser with the mouse or two fingers. For sales, the variant the customer
"! chose; for maintenance, the part the technician clicks: a click raises a
"! normal abap2UI5 event with the name of the part, which ABAP maps to an
"! equipment or a material.
"!
"! The parts are the named nodes of the model. Once the model is loaded the
"! control writes their names into the table bound to partnames, and the
"! parts table names them back to colour a part by a state of the theme,
"! hide it or make it see-through, and to give it the label of its tooltip.
"!
"! The JavaScript draws with three.js (WebGL 2), shipped with this repository
"! as a class under src/01 and served by the abap2UI5 core - the same
"! library Hall3D loads. Nothing of the model is fetched: a data URL, base64
"! or the text of the file is decoded in the browser. Where WebGL is not
"! available the control says so instead of drawing.
CLASS /z2ui5/cl_cci_model_viewer DEFINITION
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
      "! Values of the parameter format; empty: detected from the data URL,
      "! the ending of the URL or the bytes
      BEGIN OF cs_format,
        glb  TYPE string VALUE `glb`,
        gltf TYPE string VALUE `gltf`,
        stl  TYPE string VALUE `stl`,
        obj  TYPE string VALUE `obj`,
      END OF cs_format.

    "! An opacity from 0 to 1
    TYPES ty_opacity TYPE p LENGTH 3 DECIMALS 2.

    TYPES:
      "! How one part of the model is shown.
      BEGIN OF ty_s_part,
        "! the name of the node in the model, as partnames lists it; a row
        "! of a node styles every mesh below it
        name    TYPE string,
        "! any CSS colour; overrides the colour of the state
        color   TYPE string,
        "! a value of cs_state; with neither color nor state the part keeps
        "! the colour of the model
        state   TYPE string,
        "! takes the part away
        hidden  TYPE abap_bool,
        "! between 0 and 1: see-through (ghosted), a click goes through it;
        "! 0 - the initial value - and 1: solid
        opacity TYPE ty_opacity,
        "! what the tooltip says, and partpress hands over; empty: the name
        label   TYPE string,
      END OF ty_s_part.
    TYPES ty_t_part TYPE STANDARD TABLE OF ty_s_part WITH DEFAULT KEY.

    TYPES:
      "! A part the model contains - written by the control.
      BEGIN OF ty_s_part_name,
        name   TYPE string,
        "! the node it belongs to; empty for one at the top
        parent TYPE string,
      END OF ty_s_part_name.
    TYPES ty_t_part_name TYPE STANDARD TABLE OF ty_s_part_name WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:ModelViewer/&gt; into an existing view.
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter value        | bind of the model: a data URL, base64 or the
    "!                           text of the file, or a URL of the same origin
    "! @parameter format       | a value of cs_format; empty: detected
    "! @parameter parts        | bind of a ty_t_part table
    "! @parameter selectedpart | bind two-way; the name of the selected part
    "! @parameter partnames    | bind of a ty_t_part_name table; receives the
    "!                           parts of the model once it is loaded
    "! @parameter upaxis       | `Y` or `Z`, the axis that is up in the file;
    "!                           empty: Z for an STL, Y otherwise
    "! @parameter autorotate   | the model turns by itself, default false
    "! @parameter showgrid     | a grid on the floor, default false
    "! @parameter showshadow   | the shadow of the model on the floor,
    "!                           default true
    "! @parameter showcontrols | the button that resets the camera, default true
    "! @parameter resettrigger | bind of an integer; raise it to bring the
    "!                           camera back, 0 never does
    "! @parameter width        | CSS width, default 100%
    "! @parameter height       | CSS height, default 500px
    "! @parameter partpress    | client->_event( ... ) on a click on a part;
    "!                           parameters name and label
    "! @parameter load         | client->_event( ... ) once the model is loaded
    "!                           or could not be; parameters parts (the
    "!                           number of names) and error
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        value         TYPE string
        format        TYPE string OPTIONAL
        parts         TYPE string OPTIONAL
        selectedpart  TYPE string OPTIONAL
        partnames     TYPE string OPTIONAL
        upaxis        TYPE string OPTIONAL
        autorotate    TYPE string OPTIONAL
        showgrid      TYPE string OPTIONAL
        showshadow    TYPE string OPTIONAL
        showcontrols  TYPE string OPTIONAL
        resettrigger  TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        partpress     TYPE string OPTIONAL
        load          TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_model_viewer IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |value={ value }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |format={ format }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |parts={ parts }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |selectedPart={ selectedpart }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |partNames={ partnames }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |upAxis={ upaxis }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |autoRotate={ autorotate }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |showGrid={ showgrid }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |showShadow={ showshadow }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |showControls={ showcontrols }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |resetTrigger={ resettrigger }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |width={ width }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |height={ height }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |partPress={ partpress }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |load={ load }|.
    INSERT temp16 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `ModelViewer`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
