"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Ocr demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_54</em>
"!
"! Reads the printed text of a photo into an ABAP string. On a phone the
"! button opens the back camera; on a desktop it opens the file dialog. The
"! panels at the bottom are something to read: a type plate and a delivery
"! note - open the demo on a second screen and photograph them, or take a
"! screenshot and pick that.
"!
"! The text arrives in mv_text, bound to the control and to the text area
"! below it; on the event RECOGNIZED the backend looks for a number and a
"! date in it, the way an app would fill its fields from a delivery note.
"!
"! The text is recognised in the browser - no picture is sent to the server.
"! The engine needs 'wasm-unsafe-eval' in the script-src of the
"! Content-Security-Policy; the first picture loads about 8 MB, German adds
"! 1.8 MB.
CLASS /z2ui5/cl_cci_sample_54 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA mv_text   TYPE string.
    DATA mv_lang   TYPE string.
    DATA mv_info   TYPE string.
    DATA mv_number TYPE string.
    DATA mv_date   TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS model_init.
    METHODS fields_from_text.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_54 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      model_init( ).
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA take TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA sheets TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA plate TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA note TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    page = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = |xmlns:{ /z2ui5/cl_cci=>c_ns }|
              v = /z2ui5/cl_cci=>c_ns_uri
        )->a( n = `displayBlock`
              v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - Ocr` ).

    box = page->ele( `VBox`
                    )->a( n = `class`
                          v = `sapUiMediumMargin` ).

    box->tag( `Label`
           )->a( n = `text`
                 v = `lang - the language of the text`
       )->ele( `SegmentedButton`
           )->a( n = `selectedKey`
                 v = client->_bind( mv_lang )
           )->a( n = `width`
                 v = `20rem`
           )->ele( `items`
               )->tag( `SegmentedButtonItem`
                   )->a( n = `key`
                         v = /z2ui5/cl_cci_ocr=>cs_lang-english
                   )->a( n = `text`
                         v = `English`
               )->tag( `SegmentedButtonItem`
                   )->a( n = `key`
                         v = /z2ui5/cl_cci_ocr=>cs_lang-german
                   )->a( n = `text`
                         v = `German`
               )->tag( `SegmentedButtonItem`
                   )->a( n = `key`
                         v = /z2ui5/cl_cci_ocr=>cs_lang-english_german
                   )->a( n = `text`
                         v = `both` ).

    take = box->ele( `HBox`
                     )->a( n = `class`
                           v = `sapUiSmallMarginTop` ).

    /z2ui5/cl_cci_ocr=>render(
        view       = take
        value      = client->_bind( mv_text )
        lang       = client->_bind( mv_lang )
        capture    = /z2ui5/cl_cci_ocr=>cs_capture-back_camera
        text       = `Take a photo`
        type       = `Emphasized`
        recognized = client->_event( val = `RECOGNIZED`
                                     arg = `${$parameters>/confidence}` )
        error      = client->_event( val = `ERROR`
                                     arg = `${$parameters>/message}` ) ).

    box->tag( `Text`
           )->a( n = `text`
                 v = client->_bind( mv_info )
           )->a( n = `class`
                 v = `sapUiSmallMarginTop`

       )->tag( `Label`
           )->a( n = `text`
                 v = `The text read - mv_text`
           )->a( n = `class`
                 v = `sapUiSmallMarginTop`
       )->tag( `TextArea`
           )->a( n = `value`
                 v = client->_bind( mv_text )
           )->a( n = `rows`
                 v = `10`
           )->a( n = `width`
                 v = `100%`
           )->a( n = `placeholder`
                 v = `Nothing read yet`

       )->tag( `Label`
           )->a( n = `text`
                 v = `Found in it by the backend - the first number after No. or Nr., and the first date`
           )->a( n = `class`
                 v = `sapUiSmallMarginTop`
       )->tag( `Input`
           )->a( n = `value`
                 v = client->_bind( mv_number )
           )->a( n = `description`
                 v = `number`
           )->a( n = `width`
                 v = `24rem`
       )->tag( `Input`
           )->a( n = `value`
                 v = client->_bind( mv_date )
           )->a( n = `description`
                 v = `date`
           )->a( n = `width`
                 v = `24rem` ).

    " Something to read: a type plate and a delivery note, as large plain
    " text - photograph them from a second screen.
    sheets = box->ele( `HBox`
                       )->a( n = `wrap`
                             v = `Wrap`
                       )->a( n = `class`
                             v = `sapUiMediumMarginTop` ).

    plate = sheets->ele( `Panel`
                        )->a( n = `headerText`
                              v = `Type plate - photograph it from a second screen`
                        )->a( n = `width`
                              v = `30rem`
                        )->a( n = `class`
                              v = `sapUiSmallMarginEnd sapUiSmallMarginBottom`
                        )->ele( `content`
                            )->ele( `VBox` ).

    plate->tag( `Title`
             )->a( n = `text`
                   v = `ACME DRIVES`
             )->a( n = `level`
                   v = `H2`
         )->tag( `Text`
             )->a( n = `text`
                   v = `Type: ASM 132 M-4    No. 2026-118842`
         )->tag( `Text`
             )->a( n = `text`
                   v = `3~ Motor   400 V   50 Hz   7.5 kW`
         )->tag( `Text`
             )->a( n = `text`
                   v = `15.2 A   1455 rpm   cos phi 0.83`
         )->tag( `Text`
             )->a( n = `text`
                   v = `IP55   Isol.Kl. F   S1   IEC 60034`
         )->tag( `Text`
             )->a( n = `text`
                   v = `Built: 07.12.2026` ).

    note = sheets->ele( `Panel`
                       )->a( n = `headerText`
                             v = `Delivery note - German, for the language deu`
                       )->a( n = `width`
                             v = `30rem`
                       )->a( n = `class`
                             v = `sapUiSmallMarginBottom`
                       )->ele( `content`
                           )->ele( `VBox` ).

    note->tag( `Title`
            )->a( n = `text`
                  v = `LIEFERSCHEIN`
            )->a( n = `level`
                  v = `H2`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Lieferschein-Nr. 80012346    Datum: 07.12.2026`
        )->tag( `Text`
            )->a( n = `text`
                  v = `10   MAT-4711   Sechskantschraube M12 x 60   250 ST`
        )->tag( `Text`
            )->a( n = `text`
                  v = `20   MAT-0815   Unterlegscheibe DIN 125   500 ST`
        )->tag( `Text`
            )->a( n = `text`
                  v = `30   MAT-2201   Lagerbock Grauguss   4 ST`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Bruttogewicht: 48,6 kg    Anzahl Pakete: 3` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `RECOGNIZED`.
        " mv_text already holds the text here - bound data is written back
        " into the attribute before the event handler runs
        fields_from_text( ).
        mv_info = |Read with a confidence of { client->get_event_arg( ) } %. Correct the text below if needed.|.

      WHEN `ERROR`.
        mv_info = client->get_event_arg( ).
        client->message_box_display( text = mv_info
                                     type = `error` ).

    ENDCASE.

  ENDMETHOD.

  METHOD fields_from_text.

    " What an app would do with the text: take the fields it knows out of it.
    " The number after No. or Nr. - a serial or a document number - and the
    " first date, written as on the sheets above.
    DATA number TYPE string.
    number = match( val   = mv_text
                          regex = `[Nn][OoRr]\.? *:? *[0-9][0-9A-Z-]*` ) ##REGEX_POSIX.
    mv_number = replace( val   = number
                         regex = `^[Nn][OoRr]\.? *:? *`
                         with  = `` ) ##REGEX_POSIX.
    mv_date = match( val   = mv_text
                     regex = `[0-9]{1,2}\.[0-9]{1,2}\.[0-9]{4}|[0-9]{4}-[0-9]{2}-[0-9]{2}` ) ##REGEX_POSIX.

  ENDMETHOD.

  METHOD model_init.

    mv_lang = /z2ui5/cl_cci_ocr=>cs_lang-english.
    mv_info = `Press Take a photo and point the camera at the type plate below, or pick a picture of it.`.

  ENDMETHOD.

ENDCLASS.
