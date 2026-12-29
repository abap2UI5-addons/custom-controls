"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ImageInspect</p>
"!
"! The ABAP half of the z2ui5_cci.cc.ImageInspect custom control: the view
"! builder that emits its XML element, plus the type of a finding.
"!
"! A picture inspected in the browser. The control looks at the pixels of the
"! picture in <em>src</em> - a photo from the camera, an upload, a drawing the
"! backend made - frames what it finds on it, writes the findings into the
"! bound table <em>regions</em> and raises <em>inspect</em>. The picture does
"! not leave the browser; ABAP gets the table and decides what it means: hold
"! the lot, post the count, raise a notification.
"!
"! <ul><li><em>compare</em>: where does the picture differ from its
"! <em>reference</em>? A scratch on a part, a missing screw, a label that is
"! not where it belongs. Both pictures have to show the same view at the same
"! scale</li>
"! <li><em>count</em>: how many things of one colour are on the picture, and
"! which of them carry a mark of another colour? Cartons on a table, and the
"! red stickers on the damaged ones</li></ul>
"!
"! This is arithmetic on pixels, not a trained model: it needs an even light
"! and things that stand apart, and it says what differs, not what it is.
"!
"! The JavaScript uses no library - a canvas and its pixels. A picture of
"! another origin may not be read by the browser; the control then raises
"! <em>error</em>.
CLASS /z2ui5/cl_cci_img_inspect DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of the attribute mode
      BEGIN OF cs_mode,
        "! where the picture differs from its reference
        compare TYPE string VALUE `compare`,
        "! the things of one colour, and the marked ones among them
        count   TYPE string VALUE `count`,
      END OF cs_mode.

    TYPES:
      "! One finding, in pixels of the analysed picture - the event inspect
      "! names its size.
      BEGIN OF ty_s_region,
        "! its number on the picture
        key    TYPE string,
        "! the top left corner of its frame
        x      TYPE i,
        y      TYPE i,
        width  TYPE i,
        height TYPE i,
        "! compare: the pixels that differ; count: the pixels of the thing
        pixels TYPE i,
        "! count: the thing carries the mark; compare: always set
        marked TYPE abap_bool,
      END OF ty_s_region.
    TYPES ty_t_region TYPE STANDARD TABLE OF ty_s_region WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:ImageInspect/&gt; into an existing view.
    "!
    "! @parameter view          | the builder positioned at the parent element
    "! @parameter src           | the picture to inspect: a data URL or an
    "!                            address of the same origin, usually a bind
    "! @parameter regions       | bind two-way of a ty_t_region table: what was found
    "! @parameter reference     | compare: the picture as it should be
    "! @parameter mode          | a value of cs_mode, default compare
    "! @parameter threshold     | compare: how far the three colour channels of
    "!                            a pixel are apart, together, to differ: 0 to
    "!                            765, default 200
    "! @parameter cellsize      | compare: the side of a cell in pixels, default 10
    "! @parameter minpixels     | compare: the pixels of a cell that have to
    "!                            differ, default 8
    "! @parameter objectcolor   | count: the colour of the things, any CSS
    "!                            colour, default cardboard
    "! @parameter markcolor     | count: the colour of the mark, default red
    "! @parameter tolerance     | count: how far a pixel may be from a colour,
    "!                            in percent, default 30
    "! @parameter minshare      | count: the share of the picture a thing
    "!                            takes at least, in percent, default 0.4
    "! @parameter analysiswidth | the picture is analysed at most this many
    "!                            pixels wide, default 480
    "! @parameter showregions   | frame the findings on the picture, default true
    "! @parameter shownumbers   | number the frames, default true
    "! @parameter title         | what a screen reader calls the picture
    "! @parameter width         | CSS width, default 100%
    "! @parameter inspect       | client->_event( ... ) once a picture was
    "!                            inspected; parameters count, marked, width, height
    "! @parameter error         | client->_event( ... ) when the picture could
    "!                            not be loaded or read; parameter message
    "! @parameter result        | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        src           TYPE string
        regions       TYPE string OPTIONAL
        reference     TYPE string OPTIONAL
        mode          TYPE string OPTIONAL
        threshold     TYPE string OPTIONAL
        cellsize      TYPE string OPTIONAL
        minpixels     TYPE string OPTIONAL
        objectcolor   TYPE string OPTIONAL
        markcolor     TYPE string OPTIONAL
        tolerance     TYPE string OPTIONAL
        minshare      TYPE string OPTIONAL
        analysiswidth TYPE string OPTIONAL
        showregions   TYPE string OPTIONAL
        shownumbers   TYPE string OPTIONAL
        title         TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        inspect       TYPE string OPTIONAL
        error         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_img_inspect IMPLEMENTATION.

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
    temp2 = |src={ src }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |regions={ regions }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |reference={ reference }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |mode={ mode }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |threshold={ threshold }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |cellSize={ cellsize }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |minPixels={ minpixels }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |objectColor={ objectcolor }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |markColor={ markcolor }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |tolerance={ tolerance }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |minShare={ minshare }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |analysisWidth={ analysiswidth }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |showRegions={ showregions }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |showNumbers={ shownumbers }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |title={ title }|.
    INSERT temp16 INTO TABLE temp1.
    temp17 = |width={ width }|.
    INSERT temp17 INTO TABLE temp1.
    temp18 = |inspect={ inspect }|.
    INSERT temp18 INTO TABLE temp1.
    temp19 = |error={ error }|.
    INSERT temp19 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `ImageInspect`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
