"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ImageCrop</p>
"!
"! The ABAP half of the z2ui5_cci.cc.ImageCrop custom control: the view
"! builder that emits its XML element.
"!
"! A picture picked from the device or taken with the camera of a phone, cut
"! to a frame of a fixed or free aspect ratio, turned if needed, made at most
"! so many pixels and bytes - and written back into the bound value as a data
"! URL (data:image/jpeg;base64,...), ready to be stored as an attachment. The
"! photo of an employee for the badge, of a damaged part for a complaint, of
"! a meter reading.
"!
"! The picture is cut with Cropper.js 2 and made small with Compressor.js;
"! both ship with this repository as classes under src/01 and are served by
"! the abap2UI5 core. Nothing is uploaded before the user applies, and a
"! bound value is shown only when it is a data URL of a picture - an http(s)
"! URL is never requested.
CLASS /z2ui5/cl_cci_image_crop DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of the parameter mimetype
      BEGIN OF cs_type,
        jpeg TYPE string VALUE `image/jpeg`,
        png  TYPE string VALUE `image/png`,
        webp TYPE string VALUE `image/webp`,
      END OF cs_type.

    CONSTANTS:
      "! Values of the parameter capture
      BEGIN OF cs_capture,
        "! the camera at the back of a phone
        environment TYPE string VALUE `environment`,
        "! the camera at the front
        user        TYPE string VALUE `user`,
      END OF cs_capture.

    "! Emit &lt;z2ui5_cci:ImageCrop/&gt; into an existing view.
    "!
    "! @parameter view          | the builder positioned at the parent element
    "! @parameter value         | bind of a string: the picture as a data URL,
    "!                            written back when the user applies
    "! @parameter aspectratio   | width to height of the frame: `1`, `4:3`,
    "!                            `16/9`; empty: free
    "! @parameter maxwidth      | the largest cut-out in pixels, default 1024;
    "!                            `0`: as large as the picture is
    "! @parameter maxheight     | the same for the height, default 1024
    "! @parameter maxbytes      | the largest result in bytes; lower qualities
    "!                            and smaller sizes are tried until it fits
    "! @parameter mimetype      | a value of cs_type, default JPEG
    "! @parameter quality       | 0.1 to 1 for JPEG and WebP, default 0.85
    "! @parameter capture       | a value of cs_capture; empty: the phone asks
    "!                            for the camera or the gallery
    "! @parameter editable      | `false`: the picture is only shown
    "! @parameter change        | event raised when a cut-out was applied or
    "!                            the picture removed, e.g. client-&gt;_event( )
    "! @parameter width         | CSS width, default 100%
    "! @parameter height        | CSS height, default 24rem
    "! @parameter liburl        | overrides where Cropper.js is loaded from
    "! @parameter compressorurl | overrides where Compressor.js is loaded from
    "! @parameter result        | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        value         TYPE string OPTIONAL
        aspectratio   TYPE string OPTIONAL
        maxwidth      TYPE string OPTIONAL
        maxheight     TYPE string OPTIONAL
        maxbytes      TYPE string OPTIONAL
        mimetype      TYPE string OPTIONAL
        quality       TYPE string OPTIONAL
        capture       TYPE string OPTIONAL
        editable      TYPE string OPTIONAL
        change        TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        compressorurl TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_image_crop IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |value={ value }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |aspectRatio={ aspectratio }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |maxWidth={ maxwidth }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |maxHeight={ maxheight }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |maxBytes={ maxbytes }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |mimeType={ mimetype }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |quality={ quality }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |capture={ capture }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |editable={ editable }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |change={ change }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |width={ width }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |height={ height }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |libUrl={ liburl }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |compressorUrl={ compressorurl }|.
    INSERT temp15 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `ImageCrop`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
