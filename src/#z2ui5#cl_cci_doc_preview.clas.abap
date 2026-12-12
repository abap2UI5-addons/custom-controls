"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - DocPreview</p>
"!
"! The ABAP half of the z2ui5_cci.cc.DocPreview custom control: the view
"! builder that emits its XML element, the type of a picture of a gallery and
"! the MIME types it knows.
"!
"! An attachment shown on the page, without a download: a Word document
"! (.docx), a picture - zoomed, turned, in full screen, several as a gallery -,
"! a PDF in the browser's own viewer, a text, a CSV, an XML or a JSON as
"! text. Any other file shows its name, its size and a download button. The
"! app hands the file over as a data: URL or as base64 with a MIME type and
"! a file name - the base64 of the xstring it has of the attachment.
"!
"! The JavaScript draws a .docx with docx-preview and JSZip and a picture
"! with Viewer.js, shipped with this repository as classes under src/01 and
"! served by the abap2UI5 core; a PDF needs no library.
CLASS /z2ui5/cl_cci_doc_preview DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! MIME types of the files the control shows
      BEGIN OF cs_mime,
        docx TYPE string VALUE `application/vnd.openxmlformats-officedocument.wordprocessingml.document`,
        pdf  TYPE string VALUE `application/pdf`,
        png  TYPE string VALUE `image/png`,
        jpeg TYPE string VALUE `image/jpeg`,
        gif  TYPE string VALUE `image/gif`,
        webp TYPE string VALUE `image/webp`,
        svg  TYPE string VALUE `image/svg+xml`,
        text TYPE string VALUE `text/plain`,
        csv  TYPE string VALUE `text/csv`,
        xml  TYPE string VALUE `application/xml`,
        json TYPE string VALUE `application/json`,
      END OF cs_mime.

    TYPES:
      "! One picture of a gallery.
      BEGIN OF ty_s_item,
        "! the name under the picture
        name  TYPE string,
        "! its MIME type; empty: from the data URL or the name
        mime  TYPE string,
        "! the picture as a data: URL or as base64
        value TYPE string,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:DocPreview/&gt; into an existing view.
    "!
    "! Boolean parameters take `true` / `false` - pass an ABAP flag through
    "! z2ui5_cl_cci=>bool( ).
    "!
    "! @parameter view       | the builder positioned at the parent element
    "! @parameter value      | the file: a data: URL, or base64 together with
    "!                         mimetype or filename
    "! @parameter mimetype   | a value of cs_mime or any other MIME type;
    "!                         default from the data URL, else from the name
    "! @parameter filename   | the name in the bar and of a download; its
    "!                         extension tells the kind without a MIME type
    "! @parameter items      | bind of a ty_t_item table: pictures shown as
    "!                         a gallery while value is empty
    "! @parameter showheader | the bar with name, size and download, default
    "!                         true
    "! @parameter nodatatext | what is shown without a file
    "! @parameter height     | CSS height, default 400px
    "! @parameter width      | CSS width, default 100%
    "! @parameter loaded     | client->_event( ... ) when the file is shown;
    "!                         parameter kind (docx, image, gallery, pdf,
    "!                         text, other)
    "! @parameter error      | client->_event( ... ) when it cannot be shown;
    "!                         parameter message
    "! @parameter result     | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        value         TYPE string OPTIONAL
        mimetype      TYPE string OPTIONAL
        filename      TYPE string OPTIONAL
        items         TYPE string OPTIONAL
        showheader    TYPE string OPTIONAL
        nodatatext    TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        loaded        TYPE string OPTIONAL
        error         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_doc_preview IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |value={ value }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |mimeType={ mimetype }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |fileName={ filename }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |items={ items }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |showHeader={ showheader }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |noDataText={ nodatatext }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |height={ height }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |width={ width }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |loaded={ loaded }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |error={ error }|.
    INSERT temp11 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `DocPreview`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
