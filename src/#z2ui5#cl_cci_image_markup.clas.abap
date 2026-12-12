"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ImageMarkup</p>
"!
"! The ABAP half of the z2ui5_cci.cc.ImageMarkup custom control: the view
"! builder that emits its XML element.
"!
"! Marks drawn on a picture - arrows, ellipses, rectangles, freehand strokes
"! and text in a colour of the user's choice: the damage on a photo of a
"! pallet, the wrong field on a scanned delivery note. A toolbar above the
"! picture picks the tool and the colour, takes the last mark back and clears
"! them all. After every mark the picture WITH the marks arrives in the bound
"! value as a base64 PNG data URL - the shape SignaturePad and the camera of
"! abap2UI5 hand a picture over in - and the change event is raised. With no
"! mark left the value is empty.
"!
"! Clearing is backend-driven too: set the bound value to empty and the marks
"! are gone after the next roundtrip. A new src starts a new picture.
"!
"! The JavaScript draws with Konva, shipped with this repository as a class
"! under src/01 and served by the abap2UI5 core.
CLASS /z2ui5/cl_cci_image_markup DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of the parameter tool
      BEGIN OF cs_tool,
        arrow   TYPE string VALUE `arrow`,
        ellipse TYPE string VALUE `ellipse`,
        rect    TYPE string VALUE `rect`,
        pen     TYPE string VALUE `pen`,
        text    TYPE string VALUE `text`,
      END OF cs_tool.

    "! Emit &lt;z2ui5_cci:ImageMarkup/&gt; into an existing view.
    "!
    "! Boolean parameters take `true` / `false` - pass an ABAP flag through
    "! z2ui5_cl_cci=>bool( ).
    "!
    "! @parameter view           | the builder positioned at the parent element
    "! @parameter src            | the picture: a data URL or an address of
    "!                             the same origin; empty is a white board
    "! @parameter value          | bind two-way to receive the PNG data URL
    "! @parameter tool           | a value of cs_tool, default arrow - bind
    "!                             it to drive the tool from the app
    "! @parameter color          | the colour of the next mark, any CSS colour
    "! @parameter colors         | the colours the toolbar offers, comma separated
    "! @parameter strokewidth    | the width of a line in pixels, default 4
    "! @parameter fontsize       | the size of a text in pixels, default 22
    "! @parameter showtoolbar    | the toolbar above the picture, default true
    "! @parameter editable       | `false`: the picture is only shown
    "! @parameter maxexportwidth | the exported PNG is at most this wide,
    "!                             default 1600; 0 = the picture's own size
    "! @parameter width          | CSS width, default 100%
    "! @parameter height         | CSS height, default 400px
    "! @parameter change         | client->_event( ... ) fired after every
    "!                             mark, undo and clear
    "! @parameter result         | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view           TYPE REF TO /z2ui5/cl_ui5_view_builder
        src            TYPE string OPTIONAL
        value          TYPE string OPTIONAL
        tool           TYPE string OPTIONAL
        color          TYPE string OPTIONAL
        colors         TYPE string OPTIONAL
        strokewidth    TYPE string OPTIONAL
        fontsize       TYPE string OPTIONAL
        showtoolbar    TYPE string OPTIONAL
        editable       TYPE string OPTIONAL
        maxexportwidth TYPE string OPTIONAL
        width          TYPE string OPTIONAL
        height         TYPE string OPTIONAL
        change         TYPE string OPTIONAL
      RETURNING
        VALUE(result)  TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_image_markup IMPLEMENTATION.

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
    temp3 = |value={ value }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |tool={ tool }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |color={ color }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |colors={ colors }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |strokeWidth={ strokewidth }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |fontSize={ fontsize }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |showToolbar={ showtoolbar }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |editable={ editable }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |maxExportWidth={ maxexportwidth }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |width={ width }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |height={ height }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |change={ change }|.
    INSERT temp14 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `ImageMarkup`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
