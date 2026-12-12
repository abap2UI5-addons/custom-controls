"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - DocPreview demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_43</em>
"!
"! The attachments of an inbound delivery, shown on the page without a
"! download: pick one in the list on the left.
"!
"! <ul><li><em>Delivery note</em> - a Word document (.docx), drawn as pages
"! of HTML.</li>
"! <li><em>Photo of the carton</em> - a PNG in the picture viewer: zoom with
"! the wheel, turn, one to one, full screen.</li>
"! <li><em>Photos</em> - two pictures as a gallery.</li>
"! <li><em>Invoice</em> - a PDF in the browser's own viewer; a phone gets the
"! download instead.</li>
"! <li><em>Packing list</em> (CSV) and <em>Advance shipping notice</em>
"! (JSON) as text.</li>
"! <li><em>Scanner log</em> - a file of a kind the control does not know:
"! its name, its size and a download button.</li></ul>
"!
"! The files are small made-up ones written into this class: the .docx, the
"! PNG and the PDF as base64, the others as text in a data: URL. A real app
"! hands over the base64 of the xstring it read from the attachment.
CLASS /z2ui5/cl_cci_sample_43 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      "! a line of the list of attachments
      BEGIN OF ty_s_file,
        key  TYPE string,
        name TYPE string,
        info TYPE string,
        icon TYPE string,
      END OF ty_s_file.
    TYPES ty_t_file TYPE STANDARD TABLE OF ty_s_file WITH DEFAULT KEY.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_file    TYPE ty_t_file.
    DATA value     TYPE string.
    DATA mime_type TYPE string.
    DATA file_name TYPE string.
    DATA t_item    TYPE /z2ui5/cl_cci_doc_preview=>ty_t_item.
    DATA info      TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    "! show the attachment of the list with this key
    METHODS open
      IMPORTING
        key TYPE string.
    "! a delivery note, a small .docx, as base64
    METHODS docx
      RETURNING
        VALUE(result) TYPE string.
    "! a photo of a crushed carton, a small PNG, as base64
    METHODS png
      RETURNING
        VALUE(result) TYPE string.
    "! an invoice, a one-page PDF, as base64
    METHODS pdf
      RETURNING
        VALUE(result) TYPE string.
    "! a pallet, drawn as SVG, as a data URL
    METHODS svg
      RETURNING
        VALUE(result) TYPE string.
    "! a text as a data: URL of the MIME type
    METHODS text_url
      IMPORTING
        mime          TYPE string
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_43 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_cci_sample_43=>ty_t_file.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      CLEAR temp1.
      temp2-key = `DOCX`.
      temp2-name = `delivery-note-80004711.docx`.
      temp2-info = `Word document`.
      temp2-icon = `sap-icon://doc-attachment`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `PNG`.
      temp2-name = `carton-crushed.png`.
      temp2-info = `Photo`.
      temp2-icon = `sap-icon://attachment-photo`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `GALLERY`.
      temp2-name = `Photos of pallet 3`.
      temp2-info = `Two pictures`.
      temp2-icon = `sap-icon://camera`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `PDF`.
      temp2-name = `invoice-90004711.pdf`.
      temp2-info = `PDF`.
      temp2-icon = `sap-icon://pdf-attachment`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `CSV`.
      temp2-name = `packing-list.csv`.
      temp2-info = `CSV`.
      temp2-icon = `sap-icon://excel-attachment`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `JSON`.
      temp2-name = `asn-180004711.json`.
      temp2-info = `JSON`.
      temp2-icon = `sap-icon://attachment-text-file`.
      INSERT temp2 INTO TABLE temp1.
      temp2-key = `BIN`.
      temp2-name = `scanner-log.bin`.
      temp2-info = `Unknown kind of file`.
      temp2-icon = `sap-icon://document`.
      INSERT temp2 INTO TABLE temp1.
      t_file = temp1.
      open( `DOCX` ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `OPEN`.
        open( client->get_event_arg( ) ).

      WHEN `LOADED`.
        info = |{ file_name } shown ({ client->get_event_arg( ) }).|.

      WHEN `ERROR`.
        info = |{ file_name } cannot be shown: { client->get_event_arg( ) }|.

    ENDCASE.

  ENDMETHOD.

  METHOD open.
    DATA temp3 TYPE string.
    DATA temp4 TYPE /z2ui5/cl_cci_sample_43=>ty_s_file.
        DATA temp5 TYPE /z2ui5/cl_cci_doc_preview=>ty_t_item.
        DATA temp6 LIKE LINE OF temp5.

    CLEAR: value, mime_type, t_item.
    CLEAR temp3.
    READ TABLE t_file INTO temp4 WITH KEY key = key.
    IF sy-subrc = 0.
      temp3 = temp4-name.
    ENDIF.
    file_name = temp3.
    info = ``.

    CASE key.
      WHEN `DOCX`.
        value = docx( ).
        mime_type = /z2ui5/cl_cci_doc_preview=>cs_mime-docx.
      WHEN `PNG`.
        value = |data:{ /z2ui5/cl_cci_doc_preview=>cs_mime-png };base64,{ png( ) }|.
      WHEN `GALLERY`.
        " no value: the items are shown, as a gallery
        file_name = ``.
        CLEAR temp5.
        CLEAR temp6.
        temp6-name = `carton-crushed.png`.
        temp6-mime = /z2ui5/cl_cci_doc_preview=>cs_mime-png.
        temp6-value = png( ).
        INSERT temp6 INTO TABLE temp5.
        CLEAR temp6.
        temp6-name = `pallet-3.svg`.
        temp6-value = svg( ).
        INSERT temp6 INTO TABLE temp5.
        t_item = temp5.
      WHEN `PDF`.
        value = pdf( ).
        mime_type = /z2ui5/cl_cci_doc_preview=>cs_mime-pdf.
      WHEN `CSV`.
        value = text_url( mime = /z2ui5/cl_cci_doc_preview=>cs_mime-csv
                          val  = |Item;Material;Description;Quantity;Unit{ cl_abap_char_utilities=>newline }| &&
                                 |10;MAT-100200;Carton 40x30x30;120;PC{ cl_abap_char_utilities=>newline }| &&
                                 |20;MAT-100310;Pallet wrap;12;RL{ cl_abap_char_utilities=>newline }| &&
                                 |30;MAT-100420;Labels A6;500;PC{ cl_abap_char_utilities=>newline }| ).
      WHEN `JSON`.
        value = text_url( mime = /z2ui5/cl_cci_doc_preview=>cs_mime-json
                          val  = `{"asn":"180004711","supplier":"10001","date":"2026-12-04",` &&
                                 `"pallets":[{"sscc":"003400120000000031","items":[{"material":"MAT-100200","quantity":120}]},` &&
                                 `{"sscc":"003400120000000048","items":[{"material":"MAT-100310","quantity":12}]}]}` ).
      WHEN `BIN`.
        value = `AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=`.
        mime_type = `application/octet-stream`.
    ENDCASE.

  ENDMETHOD.

  METHOD text_url.

    " percent-encoded, so that a line break and a quote survive the URL
    result = |data:{ mime };charset=utf-8,{ escape( val    = val
                                                   format = cl_abap_format=>e_uri_full ) }|.

  ENDMETHOD.

  METHOD svg.

    " single quotes and no hash sign: the text goes into a data URL as it is
    DATA lv_svg TYPE string.
    lv_svg =
      `<svg xmlns='http://www.w3.org/2000/svg' width='480' height='320' viewBox='0 0 480 320'>` &&
      `<rect width='480' height='320' fill='rgb(226,229,232)'/>` &&
      `<rect y='260' width='480' height='60' fill='rgb(150,156,160)'/>` &&
      `<rect x='100' y='235' width='280' height='15' fill='rgb(181,135,84)'/>` &&
      `<g stroke='rgb(140,105,60)' stroke-width='2' fill='rgb(205,165,110)'>` &&
      `<rect x='105' y='165' width='88' height='70'/><rect x='196' y='165' width='88' height='70'/>` &&
      `<rect x='287' y='165' width='88' height='70'/><rect x='150' y='92' width='88' height='70'/>` &&
      `<rect x='241' y='92' width='88' height='70'/></g>` &&
      `<text x='12' y='24' font-family='Arial' font-size='14' fill='rgb(60,60,60)'>Pallet 3 of 4</text></svg>`.
    result = |data:image/svg+xml;utf8,{ lv_svg }|.

  ENDMETHOD.

  METHOD docx.

    result =
      `UEsDBBQAAAAIAAAAhF15bjPX6AAAAK0BAAATAAAAW0NvbnRlbnRfVHlwZXNdLnhtbH1QyU7DMBD9FWuuKHHggBCK0wPLETiUDxjZk8SqN3nc0v49Tlt6QIXjzFv1+tXeO7GjzDYGBbdtB4KCjsaGScHn+rV5AMEFg0EXAyk4EMNq6NeHRCyqNrCCuZT0KCXrmTxyGxOF` &&
      `iowxeyz1zJNMqDc4kbzrunupYygUSlMWDxj6Zxpx64p42df3qUcmxyCeTsQlSwGm5KzGUnG5C+ZXSnNOaKvyyOHZJr6pBJBXExbk74Cz7r0Ok60h8YG5vKGvLPkVs5Em6q2vyvZ/mys94zhaTRf94pZy1MRcF/euvSAebfjpL49zD99QSwMEFAAAAAgAAACEXZv9N+qt` &&
      `AAAAKQEAAAsAAABfcmVscy8ucmVsc43POw7CMAwG4KtE3mlaBoRQ0y4IqSsqB7ASN61oHkrCo7cnAwNFDIy2f3+W6/ZpZnanECdnBVRFCYysdGqyWsClP232wGJCq3B2lgQsFKFt6jPNmPJKHCcfWTZsFDCm5A+cRzmSwVg4TzZPBhcMplwGzT3KK2ri27Lc8fBpwNpk` &&
      `nRIQOlUB6xdP/9huGCZJRydvhmz6ceIrkWUMmpKAhwuKq3e7yCzwpuarF5sXUEsDBBQAAAAIAAAAhF12PqbGJgIAAO8IAAARAAAAd29yZC9kb2N1bWVudC54bWzNVm1v2yAQ/isnPncB21mWWnWqbd2btEndS7fPGF9iqxgQkLrJrx9+SbJKibpU2zJZOjjM3T08d+K4` &&
      `uLyvJdyhdZVWGYlGjAAqoYtKLTJy8+3tsykB57kquNQKM7JCRy5nF01aaLGsUXkIDpRLm4yU3puUUidKrLkbaYMq/JtrW3MfVLugjbaFsVqgc8F/LWnM2ITWvFKkdZnrYtWOphW2E9fdkNNWujU06R2XGUliElbo9n8HInWGi4DQWHRo75DMrlBW4WgrUNojTBlj4xdR` &&
      `1Nr53rqT5mHIA77eaV04sCiwMh70HMZwFZQ6RwsxiydnEAi5DUJbSEZ7Y/hcDsOAOpc/wokCc+cBGglTvzIhaHHPCR02vAqMheR0mjab87fsSWwt3Doj43YitNQ2I1PWfr25xLk/ziLX3uv6OBtbLcojw1TKVQW+f4rR92OM6EMK6a/c91L0clgTQzqSfemgu4176/PR` &&
      `avzgsd5TF3QH4x+C+bzkyld+9d8AuraVwMNo6DZlfyZxh1BwKTFUs+XmrzJzIHwUnyLqeBQzeHPz5eTsf+Q5SgcvJ6dg4TljpwjLRiz5LfLptoE86vNpHe51ieIWC8hX4EuEhlss9dJhCr7RILj1Wjlo0CIIu3QlFmfgELvNptRe7+96DoUfuFh8XfesRdE5m7S0lWE+` &&
      `mSbT/oo3i0/cQtfp2j1Jd6t3/WWn9i1qp7dNbtB65jfx6OY9QXdvldlPUEsBAhQDFAAAAAgAAACEXXluM9foAAAArQEAABMAAAAAAAAAAAAAAIABAAAAAFtDb250ZW50X1R5cGVzXS54bWxQSwECFAMUAAAACAAAAIRdm/036q0AAAApAQAACwAAAAAAAAAAAAAAgAEZ` &&
      `AQAAX3JlbHMvLnJlbHNQSwECFAMUAAAACAAAAIRddj6mxiYCAADvCAAAEQAAAAAAAAAAAAAAgAHvAQAAd29yZC9kb2N1bWVudC54bWxQSwUGAAAAAAMAAwC5AAAARAQAAAAA`.

  ENDMETHOD.

  METHOD png.

    result =
      `iVBORw0KGgoAAAANSUhEUgAAAKAAAABkCAIAAACO1KzYAAABHUlEQVR42u3dsQmEMBSAYWe6ERzjZjiudpJUV9g4jkscHNwC9hY2ggqiguTlC/8E+ZrkpUj1/f0VuMoWABZgARZgARZgAQYswAIswAIswAIMWIAFWIAFWIAFWIABC/BWzfOheQGB++6tKcCAAQPODji9` &&
      `6mWAswdedY0tXQrwTtp4zEUAH9ANYxwf+LBuDGPAgAEDBgwYMGCnaMDuwYBNssyizaK9JgEGDBgwYMCAAQMGDBgwYMCAAQMGDBgwYMCAAWfccG4BBgwYMGDAgAEDBgwYMGDAgAEDBgwYMGDAgAEDBgwYMGAP/oABAwYMGDBgwIABAy4DWPd/ypE+rQIHGLAAC7AAC7AA` &&
      `CzBgARZgARZgARZgwAIswAIswLquEYJMvFMQUlHwAAAAAElFTkSuQmCC`.

  ENDMETHOD.

  METHOD pdf.

    result =
      `JVBERi0xLjQKMSAwIG9iago8PCAvVHlwZSAvQ2F0YWxvZyAvUGFnZXMgMiAwIFIgPj4KZW5kb2JqCjIgMCBvYmoKPDwgL1R5cGUgL1BhZ2VzIC9LaWRzIFszIDAgUl0gL0NvdW50IDEgPj4KZW5kb2JqCjMgMCBvYmoKPDwgL1R5cGUgL1BhZ2UgL1BhcmVudCAyIDAg` &&
      `UiAvTWVkaWFCb3ggWzAgMCA1OTUgODQyXSAvQ29udGVudHMgNCAwIFIgL1Jlc291cmNlcyA8PCAvRm9udCA8PCAvRjEgNSAwIFIgPj4gPj4gPj4KZW5kb2JqCjQgMCBvYmoKPDwgL0xlbmd0aCAzMDAgPj4Kc3RyZWFtCkJUIC9GMSAyNCBUZiA3MiA3NjAgVGQgKElu` &&
      `dm9pY2UgOTAwMDQ3MTEpIFRqIEVUIEJUIC9GMSAxMiBUZiA3MiA3MzAgVGQgKERlbGl2ZXJ5IDgwMDA0NzExIG9mIDQgRGVjZW1iZXIgMjAyNikgVGogRVQgQlQgL0YxIDEyIFRmIDcyIDcwMCBUZCAoUGFsbGV0IHdyYXAgIDEyIHggNC4yMCBFVVIgIDUwLjQwIEVV` &&
      `UikgVGogRVQgQlQgL0YxIDEyIFRmIDcyIDY4MiBUZCAoTGFiZWxzIEE2ICA1MDAgeCAwLjAzIEVVUiAgMTUuMDAgRVVSKSBUaiBFVCBCVCAvRjEgMTQgVGYgNzIgNjUwIFRkIChUb3RhbCAgNjUuNDAgRVVSKSBUaiBFVAplbmRzdHJlYW0KZW5kb2JqCjUgMCBvYmoK` &&
      `PDwgL1R5cGUgL0ZvbnQgL1N1YnR5cGUgL1R5cGUxIC9CYXNlRm9udCAvSGVsdmV0aWNhID4+CmVuZG9iagp4cmVmCjAgNgowMDAwMDAwMDAwIDY1NTM1IGYgCjAwMDAwMDAwMDkgMDAwMDAgbiAKMDAwMDAwMDA1OCAwMDAwMCBuIAowMDAwMDAwMTE1IDAwMDAwIG4g` &&
      `CjAwMDAwMDAyNDEgMDAwMDAgbiAKMDAwMDAwMDU5MiAwMDAwMCBuIAp0cmFpbGVyCjw8IC9TaXplIDYgL1Jvb3QgMSAwIFIgPj4Kc3RhcnR4cmVmCjY2MgolJUVPRgo=`.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA right TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc` ).

    /z2ui5/cl_cci=>xmlns( root ).

    page = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - DocPreview` ).

    box = page->ele( `HBox`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    box->ele( `List`
        )->a( n = `headerText`
              v = `Attachments of inbound delivery 180004711`
        )->a( n = `items`
              v = client->_bind( t_file )
        )->a( n = `width`
              v = `20rem`
        )->a( n = `class`
              v = `sapUiSmallMarginEnd sapUiSmallMarginBottom`
        )->ele( `items`
            )->tag( `StandardListItem`
                )->a( n = `title`
                      v = `{NAME}`
                )->a( n = `description`
                      v = `{INFO}`
                )->a( n = `icon`
                      v = `{ICON}`
                )->a( n = `type`
                      v = `Active`
                )->a( n = `press`
                      v = client->_event( val = `OPEN`
                                          arg = `${KEY}` ) ).

    right = box->ele( `VBox`
        )->a( n = `width`
              v = `46rem` ).

    right->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiTinyMarginBottom` ).

    /z2ui5/cl_cci_doc_preview=>render(
        view     = right
        value    = client->_bind( value )
        mimetype = client->_bind( mime_type )
        filename = client->_bind( file_name )
        items    = client->_bind( t_item )
        height   = `560px`
        loaded   = client->_event( val = `LOADED`
                                   arg = `${$parameters>/kind}` )
        error    = client->_event( val = `ERROR`
                                   arg = `${$parameters>/message}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
