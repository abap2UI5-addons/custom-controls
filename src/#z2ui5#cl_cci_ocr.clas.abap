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

    result = /z2ui5/cl_cci=>tag(
        view = view
        name = `Ocr`
        a    = VALUE #( ( |value={ value }| )
                        ( |lang={ lang }| )
                        ( |capture={ capture }| )
                        ( |text={ text }| )
                        ( |icon={ icon }| )
                        ( |type={ type }| )
                        ( |enabled={ enabled }| )
                        ( |libUrl={ liburl }| )
                        ( |workerUrl={ workerurl }| )
                        ( |coreUrl={ coreurl }| )
                        ( |recognized={ recognized }| )
                        ( |error={ error }| ) ) ).

  ENDMETHOD.

ENDCLASS.
