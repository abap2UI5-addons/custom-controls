"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Ocr</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Ocr custom control: the view builder that
"! emits its XML element.
"!
"! A button that opens the camera (on a phone) or a file dialog and reads the
"! printed text of the picture into the bound string - a type plate, a
"! delivery note, a label. The text is recognised in the browser by
"! tesseract.js, Tesseract OCR compiled to WebAssembly; no picture is
"! transferred. English and German ship with this library.
"!
"! What the page has to allow, see the README: WebAssembly needs
"! 'wasm-unsafe-eval' in the script-src of the Content-Security-Policy. The
"! first picture loads about 8 MB (English), German adds 1.8 MB; the browser
"! keeps them.
CLASS /z2ui5/cl_cci_ocr DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! The languages that ship, for the `lang` parameter of render( ).
      BEGIN OF cs_lang,
        "! English (the default)
        english        TYPE string VALUE `eng`,
        "! German
        german         TYPE string VALUE `deu`,
        "! both - slower, for text that mixes them
        english_german TYPE string VALUE `eng+deu`,
      END OF cs_lang.

    CONSTANTS:
      "! Where the picture comes from on a phone, for the `capture` parameter.
      BEGIN OF cs_capture,
        "! the back camera (the default)
        back_camera  TYPE string VALUE `environment`,
        "! the front camera
        front_camera TYPE string VALUE `user`,
      END OF cs_capture.

    "! Emit &lt;z2ui5_cci:Ocr/&gt; into an existing view - a button that takes
    "! a picture and reads its text.
    "!
    "! @parameter view       | the builder positioned at the parent element
    "! @parameter value      | client->_bind( ) of a string; receives the
    "!                         text of every picture, lines separated by
    "!                         cl_abap_char_utilities=>newline
    "! @parameter lang       | a cs_lang value; empty is cs_lang-english
    "! @parameter capture    | a cs_capture value; empty: the phone offers its
    "!                         photo library and files as well
    "! @parameter text       | button text
    "! @parameter icon       | button icon, sap-icon://camera by default
    "! @parameter type       | button type, e.g. `Emphasized`
    "! @parameter enabled    | `true` / `false` - pass z2ui5_cl_cci=>bool( flag )
    "! @parameter liburl     | overrides where tesseract.js is loaded from
    "! @parameter workerurl  | overrides where its worker is loaded from
    "! @parameter coreurl    | overrides where its engine is loaded from
    "! @parameter recognized | client->_event( ... ) fired when the text of a
    "!                         picture is in `value`; the event parameter
    "!                         `confidence` is Tesseract's mean word confidence,
    "!                         0 to 100
    "! @parameter error      | client->_event( ... ) fired when the engine could
    "!                         not start or the picture could not be read; the
    "!                         reason is the event parameter `message`
    "! @parameter result     | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        value         TYPE string
        lang          TYPE string OPTIONAL
        capture       TYPE string OPTIONAL
        text          TYPE string OPTIONAL
        icon          TYPE string OPTIONAL
        type          TYPE string OPTIONAL
        enabled       TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        workerurl     TYPE string OPTIONAL
        coreurl       TYPE string OPTIONAL
        recognized    TYPE string OPTIONAL
        error         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_ocr IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |value={ value }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |lang={ lang }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |capture={ capture }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |text={ text }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |icon={ icon }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |type={ type }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |enabled={ enabled }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |libUrl={ liburl }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |workerUrl={ workerurl }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |coreUrl={ coreurl }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |recognized={ recognized }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |error={ error }|.
    INSERT temp13 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag(
        view = view
        name = `Ocr`
        a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
