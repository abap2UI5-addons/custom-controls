"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - PdfDesigner</p>
"!
"! The ABAP half of the z2ui5_cci.cc.PdfDesigner custom control: the view
"! builder that emits its XML element, plus the types of what it is bound to.
"!
"! A page to draw a PDF form on - texts, lines, boxes, tables, images and
"! barcodes, each at a place of its own, which the user moves, resizes, adds and removes with the
"! mouse. The canvas is the Designer of pdfme, which ships with this
"! repository.
"!
"! The control knows a page and a table of elements, nothing of a PDF: what
"! prints the form is the app's. Bind <em>elements</em> to a table of
"! ty_s_element; the control draws the rows, writes what the user drew back
"! into them and raises <em>change</em>, so the handler finds the new places
"! in its own table. A row keeps every field the user did not change, and a
"! row the canvas cannot draw comes back as it went.
CLASS /z2ui5/cl_cci_pdf_designer DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES ty_number TYPE p LENGTH 8 DECIMALS 2.

    CONSTANTS:
      "! what an element is - ty_s_element-type. Every other value is a kind
      "! the canvas does not draw: the row stays in the table as it is
      BEGIN OF cs_type,
        text    TYPE string VALUE `TEXT`,
        line    TYPE string VALUE `LINE`,
        rect    TYPE string VALUE `RECT`,
        table   TYPE string VALUE `TABLE`,
        image   TYPE string VALUE `IMAGE`,
        barcode TYPE string VALUE `BARCODE`,
        "! the room of a block that is printed once per row: a tinted box
        repeat  TYPE string VALUE `REPEAT`,
      END OF cs_type.

    CONSTANTS:
      "! ty_s_element-symbology of a barcode; empty is Code 128
      BEGIN OF cs_symbology,
        code128    TYPE string VALUE `CODE128`,
        ean13      TYPE string VALUE `EAN13`,
        qr         TYPE string VALUE `QR`,
        datamatrix TYPE string VALUE `DATAMATRIX`,
      END OF cs_symbology.

    CONSTANTS:
      "! ty_s_element-align, and the alignment of a column
      BEGIN OF cs_align,
        left   TYPE string VALUE `L`,
        center TYPE string VALUE `C`,
        right  TYPE string VALUE `R`,
      END OF cs_align.

    TYPES:
      "! The page the elements are drawn on. <em>format</em> is A3, A4 (the
      "! default), A5, LETTER or LEGAL, or a size of its own in mm as
      "! <em>80x62</em>, <em>orientation</em> P (portrait, the default) or L
      "! (landscape). The margins are millimetres; the canvas
      "! shows them, it does not hold an element to them.
      BEGIN OF ty_s_page,
        format        TYPE string,
        orientation   TYPE string,
        margin_left   TYPE ty_number,
        margin_top    TYPE ty_number,
        margin_right  TYPE ty_number,
        margin_bottom TYPE ty_number,
      END OF ty_s_page.

    TYPES:
      "! One element of the page. Places and sizes are millimetres from the
      "! upper left corner of the page.
      "!
      "! <ul>
      "! <li><em>id</em> is the app's: whatever tells it which of its own
      "! objects a row is. The control never changes it, and a row the user
      "! drew has none.</li>
      "! <li><em>type</em> is one of cs_type. A line is drawn when it is
      "! horizontal (h = 0).</li>
      "! <li><em>name</em> is what the canvas calls the element; the user can
      "! change it there.</li>
      "! <li><em>every_page</em>: shown on the canvas, not to be changed
      "! there.</li>
      "! <li><em>text</em> of a text; a name in braces, {VBELN}, is a
      "! placeholder and shows the value of that path (ty_s_value).</li>
      "! <li><em>size</em> is the font size of a text or a table and the
      "! width of a line or of the border of a box, in points.</li>
      "! <li><em>color</em> and <em>fill</em> are RRGGBB, without a #.</li>
      "! <li><em>columns</em> of a table: one line per column,
      "! <em>name|title|width|align</em> - the name is the app's, the title
      "! and the width (mm, 0 shares what is left) can be changed on the
      "! canvas, align is one of cs_align.</li>
      "! <li><em>image</em> of an image: its bytes as a data URI
      "! (data:image/png;base64,... - a PNG, a JPEG or an SVG file);
      "! without one the canvas draws a grey square. A picture the user
      "! puts on it there comes back here.</li>
      "! <li><em>text</em> of a barcode: what it encodes, drawn in its
      "! <em>symbology</em> (cs_symbology; empty is Code 128) with the values
      "! in the place of its placeholders; GS1 data in the notation (00)... of
      "! Code 128 as its digits. <em>size</em> above 0 shows the text below
      "! the bars of Code 128 and EAN-13.</li>
      "! <li><em>angle</em> turns an element counter-clockwise, in degrees;
      "! <em>opacity</em> between 0 and 1 makes it see-through (0 is opaque);
      "! <em>radius</em> rounds the corners of a box, in mm.</li>
      "! <li>A row of type REPEAT is the room of a block: the rows whose
      "! <em>block</em> is its name are drawn once inside it, their y counted
      "! from its top - and come back so.</li>
      "! <li><em>font</em> and <em>source</em> are the app's alone: the canvas
      "! draws every text in one font and a table with rows of
      "! placeholders.</li>
      "! </ul>
      BEGIN OF ty_s_element,
        id         TYPE string,
        type       TYPE string,
        name       TYPE string,
        every_page TYPE abap_bool,
        x          TYPE ty_number,
        y          TYPE ty_number,
        w          TYPE ty_number,
        h          TYPE ty_number,
        text       TYPE string,
        font       TYPE string,
        size       TYPE ty_number,
        color      TYPE string,
        align      TYPE string,
        fill       TYPE string,
        source     TYPE string,
        columns    TYPE string,
        image      TYPE string,
        symbology  TYPE string,
        angle      TYPE ty_number,
        opacity    TYPE ty_number,
        radius     TYPE ty_number,
        block      TYPE string,
      END OF ty_s_element.
    TYPES ty_t_element TYPE STANDARD TABLE OF ty_s_element WITH DEFAULT KEY.

    TYPES:
      "! What a placeholder shows on the canvas: {VBELN} in a text is drawn
      "! as the value of the row whose path is VBELN. A placeholder without
      "! such a row shows itself.
      BEGIN OF ty_s_value,
        path  TYPE string,
        value TYPE string,
      END OF ty_s_value.
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_s_value WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:PdfDesigner/&gt; into an existing view.
    "!
    "! Mirrors z2ui5_cl_ui5_view_builder=>tag: the element is added as a child and the
    "! cursor stays on the current node, so the caller can keep chaining.
    "!
    "! The canvas takes the size of its parent by default - give the parent
    "! a height, or pass one here: in a container without a height there is
    "! nothing to see.
    "!
    "! @parameter view     | the builder positioned at the parent element
    "! @parameter page     | bind of a ty_s_page structure
    "! @parameter elements | bind of a ty_t_element table; the control writes
    "!                       what the user drew back into it before change is
    "!                       raised
    "! @parameter values   | bind of a ty_t_value table: what the placeholders show
    "! @parameter change   | raised when the user changed the drawing - once
    "!                       for a gesture, shortly after it ended
    "! @parameter select   | raised when the user clicked an element that is
    "!                       a row of the table; its parameter index is the
    "!                       position of that row, counted from 0
    "! @parameter selected | bind of an integer: the position of the row whose
    "!                       element the canvas shows as selected, counted
    "!                       from 0; -1 for none. Read, never written - select
    "!                       says what the user clicked
    "! @parameter width    | a CSS size, default 100%
    "! @parameter height   | a CSS size, default 100%
    "! @parameter liburl   | where to load pdfme from; default: see LibUrls
    "! @parameter result   | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        page          TYPE string OPTIONAL
        elements      TYPE string
        values        TYPE string OPTIONAL
        change        TYPE string OPTIONAL
        select        TYPE string OPTIONAL
        selected      TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_pdf_designer IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |page={ page }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |elements={ elements }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |values={ values }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |change={ change }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |select={ select }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |selected={ selected }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |width={ width }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |height={ height }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |libUrl={ liburl }|.
    INSERT temp10 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `PdfDesigner`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
