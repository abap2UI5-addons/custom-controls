"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - PaymentQr demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_37</em>
"!
"! The QR code of a payment on an invoice, built in ABAP by
"! z2ui5_cl_cci_payment_qr and drawn by the Barcode control: the EPC QR
"! code (GiroCode) of a SEPA credit transfer, or the Swiss QR Code of a
"! QR-bill with the Swiss cross in the middle. Fill in the creditor, the
"! IBAN, the amount, the reference and the text, and <em>Build</em> checks
"! the input against the standard - what is wrong is listed, and no code is
"! drawn - and shows the code and its text. <em>QR reference</em> and
"! <em>RF reference</em> turn the number in the reference field into a QR
"! reference (with its check digit) or an ISO 11649 creditor reference.
"!
"! The accounts are those of the examples of the two standards, the rest is
"! made up.
CLASS /z2ui5/cl_cci_sample_37 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    "! EPC or SWISS
    DATA kind        TYPE string.
    DATA name        TYPE string.
    DATA street      TYPE string.
    DATA building    TYPE string.
    DATA postal_code TYPE string.
    DATA town        TYPE string.
    DATA country     TYPE string.
    DATA iban        TYPE string.
    DATA bic         TYPE string.
    DATA amount      TYPE /z2ui5/cl_cci_payment_qr=>ty_amount.
    DATA currency    TYPE string.
    DATA reference   TYPE string.
    DATA text        TYPE string.
    DATA debtor      TYPE string.
    DATA swiss       TYPE abap_bool.
    DATA epc         TYPE abap_bool.
    DATA bcid        TYPE string.
    DATA payload     TYPE string.
    DATA t_message   TYPE /z2ui5/cl_cci_payment_qr=>ty_t_message.
    DATA info        TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS kind_apply.
    METHODS code_build.

    "! the address of the creditor for the Swiss QR Code
    METHODS creditor
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_payment_qr=>ty_s_address.

    "! a label and an input bound to a field
    METHODS field
      IMPORTING
        view    TYPE REF TO /z2ui5/cl_ui5_view_builder
        label   TYPE string
        value   TYPE string
        visible TYPE string OPTIONAL.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_37 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      kind = `SWISS`.
      kind_apply( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `KIND`.
        kind_apply( ).

      WHEN `BUILD`.
        code_build( ).

      WHEN `QRR`.
        DATA(lv_qrr) = /z2ui5/cl_cci_payment_qr=>qrr_create( reference ).
        IF lv_qrr IS INITIAL.
          info = `A QR reference is made of up to 26 digits.`.
        ELSE.
          reference = lv_qrr.
          code_build( ).
        ENDIF.

      WHEN `RF`.
        DATA(lv_rf) = /z2ui5/cl_cci_payment_qr=>creditor_reference( reference ).
        IF lv_rf IS INITIAL.
          info = `A creditor reference is made of up to 21 letters and digits.`.
        ELSE.
          reference = lv_rf.
          code_build( ).
        ENDIF.

    ENDCASE.

  ENDMETHOD.

  METHOD kind_apply.

    " each kind starts with the example of its standard
    swiss = xsdbool( kind = `SWISS` ).
    epc   = xsdbool( swiss = abap_false ).
    IF swiss = abap_true.
      name        = `Muster Krankenkasse`.
      street      = `Musterstrasse`.
      building    = `12`.
      postal_code = `8000`.
      town        = `Seldwyla`.
      country     = `CH`.
      iban        = `CH44 3199 9123 0008 8901 2`.
      bic         = ``.
      amount      = '1949.75'.
      currency    = `CHF`.
      reference   = `21 00000 00003 13947 14300 09017`.
      text        = `Order of 15 October 2026`.
      debtor      = `Simon Muster`.
    ELSE.
      name        = `Franz Mustermann`.
      iban        = `DE71 1102 2033 0123 4567 89`.
      bic         = `BHBLDEHHXXX`.
      amount      = '12.30'.
      currency    = `EUR`.
      reference   = `RF18 5390 0754 7034`.
      text        = ``.
    ENDIF.
    code_build( ).

  ENDMETHOD.

  METHOD creditor.

    result = VALUE #( name        = name
                      street      = street
                      building    = building
                      postal_code = postal_code
                      town        = town
                      country     = country ).

  ENDMETHOD.

  METHOD code_build.

    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.

    IF swiss = abap_true.
      bcid = /z2ui5/cl_cci_payment_qr=>cs_bcid-swiss.
      " the debtor in Seldwyla too - a made-up address
      ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload(
          VALUE #( iban      = iban
                   creditor  = creditor( )
                   amount    = amount
                   currency  = currency
                   debtor    = COND #( WHEN debtor IS NOT INITIAL
                                       THEN VALUE #( name        = debtor
                                                     street      = `Musterstrasse`
                                                     building    = `1`
                                                     postal_code = `8000`
                                                     town        = `Seldwyla`
                                                     country     = `CH` ) )
                   reference = reference
                   message   = text ) ).
    ELSE.
      bcid = /z2ui5/cl_cci_payment_qr=>cs_bcid-epc.
      ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( bic       = bic
                                                                 name      = name
                                                                 iban      = iban
                                                                 amount    = amount
                                                                 reference = reference
                                                                 text      = text ) ).
    ENDIF.

    payload   = ls_result-payload.
    t_message = ls_result-messages.
    IF t_message IS INITIAL.
      info = |{ strlen( payload ) } characters - scan the code with a banking app.|.
    ELSE.
      info = |{ lines( t_message ) } problem(s) - no code is drawn.|.
    ENDIF.

  ENDMETHOD.

  METHOD field.

    view->tag( `Label`
        )->a( n = `text`
              v = label ).
    IF visible IS NOT INITIAL.
      view->a( n = `visible`
               v = visible ).
    ENDIF.
    view->tag( `Input`
        )->a( n = `value`
              v = value ).
    IF visible IS NOT INITIAL.
      view->a( n = `visible`
               v = visible ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory( ).

    DATA(root) = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = `xmlns:form`
              v = `sap.ui.layout.form`
        )->a( n = `xmlns:core`
              v = `sap.ui.core` ).

    /z2ui5/cl_cci=>xmlns( root ).

    DATA(page) = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - PaymentQr` ).

    page->ele( `headerContent`
        )->ele( `SegmentedButton`
            )->a( n = `selectedKey`
                  v = client->_bind( kind )
            )->a( n = `selectionChange`
                  v = client->_event( `KIND` )
            )->ele( `items`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`
                          v = `SWISS`
                    )->a( n = `text`
                          v = `Swiss QR-bill`
                )->tag( `SegmentedButtonItem`
                    )->a( n = `key`
                          v = `EPC`
                    )->a( n = `text`
                          v = `EPC QR code (SEPA)` ).

    DATA(flex) = page->ele( `FlexBox`
        )->a( n = `wrap`
              v = `Wrap` ).

    DATA(content) = flex->ele( n  = `SimpleForm`
                               ns = `form`
        )->a( n = `editable`
              v = `true`
        )->a( n = `layout`
              v = `ResponsiveGridLayout`
        )->a( n = `width`
              v = `32rem`
        )->ele( n  = `content`
                ns = `form` ).

    content->tag( n  = `Title`
                  ns = `core`
        )->a( n = `text`
              v = `Creditor` ).
    field( view  = content
           label = `Name`
           value = client->_bind( name ) ).
    field( view    = content
           label   = `Street, building`
           value   = client->_bind( street )
           visible = client->_bind( swiss ) ).
    content->tag( `Input`
        )->a( n = `value`
              v = client->_bind( building )
        )->a( n = `visible`
              v = client->_bind( swiss ) ).
    field( view    = content
           label   = `Postal code, town, country`
           value   = client->_bind( postal_code )
           visible = client->_bind( swiss ) ).
    content->tag( `Input`
        )->a( n = `value`
              v = client->_bind( town )
        )->a( n = `visible`
              v = client->_bind( swiss )
        )->tag( `Input`
        )->a( n = `value`
              v = client->_bind( country )
        )->a( n = `visible`
              v = client->_bind( swiss ) ).
    field( view  = content
           label = `IBAN`
           value = client->_bind( iban ) ).
    field( view    = content
           label   = `BIC (optional)`
           value   = client->_bind( bic )
           visible = client->_bind( epc ) ).

    content->tag( n  = `Title`
                  ns = `core`
        )->a( n = `text`
              v = `Payment` ).
    content->tag( `Label`
        )->a( n = `text`
              v = `Amount, currency`
        )->tag( `StepInput`
            )->a( n = `value`
                  v = client->_bind( amount )
            )->a( n = `min`
                  v = `0`
            )->a( n = `max`
                  v = `999999999.99`
            )->a( n = `displayValuePrecision`
                  v = `2`
        )->ele( `Select`
            )->a( n = `selectedKey`
                  v = client->_bind( currency )
            )->a( n = `enabled`
                  v = client->_bind( swiss )
            )->ele( `items`
                )->tag( n  = `Item`
                        ns = `core`
                    )->a( n = `key`
                          v = `CHF`
                    )->a( n = `text`
                          v = `CHF`
                )->tag( n  = `Item`
                        ns = `core`
                    )->a( n = `key`
                          v = `EUR`
                    )->a( n = `text`
                          v = `EUR` ).
    field( view  = content
           label = `Reference`
           value = client->_bind( reference ) ).
    content->ele( `HBox`
        )->tag( `Button`
            )->a( n = `text`
                  v = `QR reference`
            )->a( n = `press`
                  v = client->_event( `QRR` )
            )->a( n = `visible`
                  v = client->_bind( swiss )
        )->tag( `Button`
            )->a( n = `text`
                  v = `RF reference`
            )->a( n = `press`
                  v = client->_event( `RF` )
            )->a( n = `class`
                  v = `sapUiTinyMarginBegin` ).
    field( view  = content
           label = `Text`
           value = client->_bind( text ) ).
    field( view    = content
           label   = `Debtor (optional)`
           value   = client->_bind( debtor )
           visible = client->_bind( swiss ) ).
    content->tag( `Label` ).
    content->tag( `Button`
        )->a( n = `text`
              v = `Build`
        )->a( n = `type`
              v = `Emphasized`
        )->a( n = `press`
              v = client->_event( `BUILD` ) ).

    DATA(result) = flex->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin`
        )->a( n = `width`
              v = `30rem` ).

    result->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info ) ).

    /z2ui5/cl_cci_barcode=>render( view    = result
                                  bcid    = client->_bind( bcid )
                                  text    = client->_bind( payload )
                                  options = /z2ui5/cl_cci_payment_qr=>c_options
                                  scale   = `4` ).

    result->ele( `List`
        )->a( n = `items`
              v = client->_bind( t_message )
        )->a( n = `noDataText`
              v = `The input is valid.`
        )->a( n = `class`
              v = `sapUiSmallMarginTop`
        )->tag( `StandardListItem`
            )->a( n = `title`
                  v = `{TEXT}`
            )->a( n = `description`
                  v = `{FIELD}`
            )->a( n = `icon`
                  v = `sap-icon://error` ).

    result->tag( `TextArea`
        )->a( n = `value`
              v = client->_bind( payload )
        )->a( n = `editable`
              v = `false`
        )->a( n = `rows`
              v = `12`
        )->a( n = `width`
              v = `100%`
        )->a( n = `class`
              v = `sapUiSmallMarginTop` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
