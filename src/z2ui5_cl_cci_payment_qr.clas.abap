"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - payment QR codes</p>
"!
"! The text of the two QR codes an invoice carries for a payment - pure
"! ABAP, no browser needed. Draw the result with z2ui5_cl_cci_barcode
"! (cs_bcid names the symbology, c_options the error correction):
"!
"! <ul><li><em>epc_payload( )</em> - the EPC QR code (GiroCode) of the
"! European Payments Council, EPC069-12 version 002 or 001: a SEPA credit
"! transfer in euros - BIC, name, IBAN, amount, purpose, a creditor reference
"! or a text, a note to the payer. Character set 1 (UTF-8), the elements
"! separated by LF, the empty elements at the end left out</li>
"! <li><em>swiss_payload( )</em> - the Swiss QR Code of the QR-bill,
"! Swiss Implementation Guidelines QR-bill 2.4 (valid from 14 November
"! 2026; 2.3 of 21 November 2025 made the structured address type S the
"! only one - the combined type K is refused): header SPC 0200 1, the IBAN
"! or QR-IBAN of a CH or LI account, the creditor, amount and currency
"! (CHF or EUR), the debtor, the reference (QRR, SCOR or NON), a message,
"! the trailer EPD, billing information and up to two alternative
"! procedures. Separated by CR LF. A QR-IBAN and a QR reference only for
"! CHF (2.4)</li></ul>
"!
"! Wrong input is no exception: the result carries one message per
"! problem, naming the field, and no payload - so a code that a bank app
"! would refuse is never drawn. The helpers check and create what goes
"! into the codes: iban_valid( ) (ISO 13616, modulo 97), qr_iban( ) (the
"! institution id 30000 to 31999), qrr_create( ) and qrr_valid( ) (the QR
"! reference, check digit modulo 10 recursive), creditor_reference( ) and
"! creditor_reference_valid( ) (ISO 11649, RF and modulo 97).
"!
"! The checks are those of the two standards that a program can make: the
"! 331 bytes of the EPC QR code counted in UTF-8, the 997 characters of the
"! QR-bill, and the character set of the QR-bill (Latin, chapter 4.1.1)
"! character by character in every text field.
CLASS z2ui5_cl_cci_payment_qr DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! An amount, 0.01 to 999999999.99 - initial: none, the payer enters it
    TYPES ty_amount TYPE p LENGTH 8 DECIMALS 2.
    TYPES:
      "! What is wrong with the input: the field (a component of the input
      "! structure, creditor-town for the town of the creditor) and why
      BEGIN OF ty_s_message,
        field TYPE string,
        text  TYPE string,
      END OF ty_s_message.
    TYPES ty_t_message TYPE STANDARD TABLE OF ty_s_message WITH DEFAULT KEY.
    TYPES:
      "! The text of the code - empty when there are messages
      BEGIN OF ty_s_result,
        payload  TYPE string,
        messages TYPE ty_t_message,
      END OF ty_s_result.
    TYPES:
      "! A SEPA credit transfer for the EPC QR code
      BEGIN OF ty_s_epc,
        "! 002 (default: BIC optional) or 001 (BIC mandatory)
        version     TYPE string,
        "! the BIC of the bank of the beneficiary, 8 or 11 characters
        bic         TYPE string,
        "! the beneficiary, at most 70 characters
        name        TYPE string,
        iban        TYPE string,
        "! in euros; initial: the payer enters it
        amount      TYPE ty_amount,
        "! ISO 20022 purpose code, 4 letters (GDDS), optional
        purpose     TYPE string,
        "! structured remittance information, at most 35 characters - an
        "! RF creditor reference is checked; either this or text
        reference   TYPE string,
        "! unstructured remittance information, at most 140 characters
        text        TYPE string,
        "! beneficiary to originator information, at most 70 characters
        information TYPE string,
      END OF ty_s_epc.
    TYPES:
      "! A structured address (type S) of the QR-bill
      BEGIN OF ty_s_address,
        "! at most 70 characters
        name        TYPE string,
        "! street or P.O. box, at most 70 characters
        street      TYPE string,
        "! at most 16 characters
        building    TYPE string,
        "! without the country, at most 16 characters
        postal_code TYPE string,
        "! at most 35 characters
        town        TYPE string,
        "! ISO 3166-1 alpha-2
        country     TYPE string,
      END OF ty_s_address.
    TYPES:
      "! A QR-bill
      BEGIN OF ty_s_swiss,
        "! IBAN or QR-IBAN of an account in CH or LI
        iban             TYPE string,
        creditor         TYPE ty_s_address,
        "! initial: the payer enters it
        amount           TYPE ty_amount,
        "! CHF (default) or EUR
        currency         TYPE string,
        "! the ultimate debtor; initial: the payer fills it in
        debtor           TYPE ty_s_address,
        "! cs_reference_type; empty: QRR for a QR-IBAN, SCOR for a
        "! reference, else NON
        reference_type   TYPE string,
        "! a QR reference (27 digits) or a creditor reference (RF...);
        "! spaces are removed
        reference        TYPE string,
        "! the unstructured message
        message          TYPE string,
        "! coded billing information (//S1/...) - with message at most 140
        "! characters
        bill_information TYPE string,
        "! alternative procedures, at most two of at most 100 characters
        alternatives     TYPE string_table,
      END OF ty_s_swiss.

    CONSTANTS:
      "! The reference types of the QR-bill
      BEGIN OF cs_reference_type,
        "! QR reference - with a QR-IBAN only
        qrr  TYPE string VALUE `QRR`,
        "! creditor reference ISO 11649 - with an IBAN
        scor TYPE string VALUE `SCOR`,
        "! no reference - with an IBAN
        non  TYPE string VALUE `NON`,
      END OF cs_reference_type.

    CONSTANTS:
      "! The bcid of z2ui5_cl_cci_barcode=>render( ) for the codes
      BEGIN OF cs_bcid,
        "! a plain QR code
        epc   TYPE string VALUE `qrcode`,
        "! a QR code with the Swiss cross in the middle
        swiss TYPE string VALUE `swissqrcode`,
      END OF cs_bcid.

    "! The options of z2ui5_cl_cci_barcode=>render( ) - both standards ask
    "! for error correction level M
    CONSTANTS c_options TYPE string VALUE `eclevel=M`.

    "! The text of an EPC QR code (GiroCode) - checked, see ty_s_epc.
    "!
    "! @parameter val    | the credit transfer
    "! @parameter result | the payload, or the messages and no payload
    CLASS-METHODS epc_payload
      IMPORTING
        val           TYPE ty_s_epc
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! The text of the Swiss QR Code of a QR-bill - checked, see ty_s_swiss.
    "!
    "! @parameter val    | the bill
    "! @parameter result | the payload, or the messages and no payload
    CLASS-METHODS swiss_payload
      IMPORTING
        val           TYPE ty_s_swiss
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! An IBAN as the codes carry it: no spaces, upper case
    CLASS-METHODS iban_normalize
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Whether an IBAN is well formed and its check digits fit (ISO 13616:
    "! modulo 97 is 1). Spaces are allowed, CH93 0076 2011 6238 5295 7.
    CLASS-METHODS iban_valid
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Whether an IBAN is a QR-IBAN: a valid IBAN of CH or LI whose
    "! institution id (positions 5 to 9) is 30000 to 31999. A QR-IBAN takes
    "! a QR reference and nothing else.
    CLASS-METHODS qr_iban
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The QR reference of a number: up to 26 digits, filled with zeros from
    "! the left, and the check digit (modulo 10 recursive) as the 27th.
    "! Empty for anything else.
    CLASS-METHODS qrr_create
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Whether a QR reference has 27 digits and its check digit fits
    CLASS-METHODS qrr_valid
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The creditor reference (ISO 11649) of a reference of the creditor:
    "! RF, two check digits (modulo 97) and the reference - 1 to 21 letters
    "! and digits. Empty for anything else.
    CLASS-METHODS creditor_reference
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Whether a creditor reference (ISO 11649) is well formed and its check
    "! digits fit. Spaces are allowed, RF18 5390 0754 7034.
    CLASS-METHODS creditor_reference_valid
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! An amount as both codes write it: 1949.75, 50.00
    CLASS-METHODS amount_text
      IMPORTING
        val           TYPE ty_amount
      RETURNING
        VALUE(result) TYPE string.

    "! The number of bytes of a text in UTF-8 - the EPC QR code holds 331.
    "! Counted, not converted, from the UTF-16 code units: below U+0080 one
    "! byte, below U+0800 two, a surrogate pair (an emoji) four, any other
    "! three (the euro sign).
    CLASS-METHODS utf8_length
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CONSTANTS c_digits TYPE string VALUE `0123456789`.
    CONSTANTS c_letters TYPE string VALUE `ABCDEFGHIJKLMNOPQRSTUVWXYZ`.
    CONSTANTS c_epc_max_bytes TYPE i VALUE 331.
    CONSTANTS c_swiss_max_length TYPE i VALUE 997.
    "! a UTF-16 code unit as two bytes
    TYPES ty_code_unit TYPE x LENGTH 2.
    "! room for the code unit of one character: two where a character is
    "! one byte
    TYPES ty_characters TYPE c LENGTH 2.

    "! no spaces, upper case
    CLASS-METHODS compact
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! without leading and trailing blanks
    CLASS-METHODS trimmed
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! letters as 10 to 35, digits as they are - empty for any other character
    CLASS-METHODS digits_of
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! a number of any length, given as digits, modulo 97
    CLASS-METHODS mod97
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

    "! the check digit of digits, modulo 10 recursive
    CLASS-METHODS mod10
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! whether a reference with its first four characters moved to the end
    "! is 1 modulo 97 - an IBAN, a creditor reference
    CLASS-METHODS mod97_fits
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS add
      IMPORTING
        field    TYPE string
        text     TYPE string
      CHANGING
        messages TYPE ty_t_message.

    "! a text field: mandatory or not, at most max characters, one line;
    "! latin: only the character set of the QR-bill
    CLASS-METHODS check_text
      IMPORTING
        field     TYPE string
        val       TYPE string
        max       TYPE i
        mandatory TYPE abap_bool DEFAULT abap_false
        latin     TYPE abap_bool DEFAULT abap_false
      CHANGING
        messages  TYPE ty_t_message.

    "! the first character outside the character set of the QR-bill
    "! (IG QR-bill 2.4, chapter 4.1.1), as U+20AC - initial when there is
    "! none. Line breaks and tabs are left to check_text
    CLASS-METHODS not_latin
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! the UTF-16 code unit of the first character, 0 to 65535 - in a
    "! system that is not Unicode the byte of the code page
    CLASS-METHODS code_unit
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

    CLASS-METHODS check_amount
      IMPORTING
        val      TYPE ty_amount
      CHANGING
        messages TYPE ty_t_message.

    CLASS-METHODS check_bic
      IMPORTING
        val      TYPE ty_s_epc
      CHANGING
        messages TYPE ty_t_message.

    CLASS-METHODS check_epc_remittance
      IMPORTING
        val      TYPE ty_s_epc
      CHANGING
        messages TYPE ty_t_message.

    CLASS-METHODS check_address
      IMPORTING
        field    TYPE string
        val      TYPE ty_s_address
      CHANGING
        messages TYPE ty_t_message.

    CLASS-METHODS check_swiss_account
      IMPORTING
        val      TYPE ty_s_swiss
      CHANGING
        messages TYPE ty_t_message.

    CLASS-METHODS check_swiss_reference
      IMPORTING
        val      TYPE ty_s_swiss
      CHANGING
        messages TYPE ty_t_message.

    CLASS-METHODS check_swiss_texts
      IMPORTING
        val      TYPE ty_s_swiss
      CHANGING
        messages TYPE ty_t_message.

    "! the reference type of a bill - given, or derived from the account
    CLASS-METHODS reference_type_of
      IMPORTING
        val           TYPE ty_s_swiss
      RETURNING
        VALUE(result) TYPE string.

    "! the seven lines of an address of the QR-bill - seven empty ones for
    "! none
    CLASS-METHODS address_lines
      IMPORTING
        val           TYPE ty_s_address
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS swiss_lines
      IMPORTING
        val           TYPE ty_s_swiss
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS epc_lines
      IMPORTING
        val           TYPE ty_s_epc
      RETURNING
        VALUE(result) TYPE string_table.

    "! the lines joined by a separator, without the separator at the end
    CLASS-METHODS joined
      IMPORTING
        lines         TYPE string_table
        separator     TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS z2ui5_cl_cci_payment_qr IMPLEMENTATION.

  METHOD epc_payload.

    DATA lv_version TYPE string.
    lv_version = trimmed( val-version ).
    IF lv_version IS NOT INITIAL AND lv_version <> `001` AND lv_version <> `002`.
      add( EXPORTING field    = `version`
                     text     = `The version is 001 or 002`
           CHANGING  messages = result-messages ).
    ENDIF.
    check_bic( EXPORTING val      = val
               CHANGING  messages = result-messages ).
    check_text( EXPORTING field     = `name`
                          val       = val-name
                          max       = 70
                          mandatory = abap_true
                CHANGING  messages  = result-messages ).
    IF iban_valid( val-iban ) = abap_false OR strlen( iban_normalize( val-iban ) ) > 34.
      add( EXPORTING field    = `iban`
                     text     = `The IBAN is not valid - a country code, two check digits and the account`
           CHANGING  messages = result-messages ).
    ENDIF.
    check_amount( EXPORTING val      = val-amount
                  CHANGING  messages = result-messages ).
    check_epc_remittance( EXPORTING val      = val
                          CHANGING  messages = result-messages ).
    IF result-messages IS NOT INITIAL.
      RETURN.
    ENDIF.

    result-payload = joined( lines     = epc_lines( val )
                             separator = |\n| ).
    IF utf8_length( result-payload ) > c_epc_max_bytes.
      add( EXPORTING field    = ``
                     text     = |The code holds { c_epc_max_bytes } bytes - shorten the texts|
           CHANGING  messages = result-messages ).
      CLEAR result-payload.
    ENDIF.

  ENDMETHOD.

  METHOD epc_lines.

    DATA lv_version TYPE string.
      DATA temp37 LIKE LINE OF result.
    FIELD-SYMBOLS <temp38> LIKE LINE OF result.
    DATA temp39 LIKE sy-tabix.
    lv_version = trimmed( val-version ).
    IF lv_version IS INITIAL.
      lv_version = `002`.
    ENDIF.
    INSERT `BCD` INTO TABLE result.
    INSERT lv_version INTO TABLE result.
    " 1: UTF-8
    INSERT `1` INTO TABLE result.
    INSERT `SCT` INTO TABLE result.
    INSERT compact( val-bic ) INTO TABLE result.
    INSERT trimmed( val-name ) INTO TABLE result.
    INSERT iban_normalize( val-iban ) INTO TABLE result.
    IF val-amount IS INITIAL.
      INSERT `` INTO TABLE result.
    ELSE.
      temp37 = |EUR{ amount_text( val-amount ) }|.
      INSERT temp37 INTO TABLE result.
    ENDIF.
    INSERT compact( val-purpose ) INTO TABLE result.
    INSERT trimmed( val-reference ) INTO TABLE result.
    INSERT trimmed( val-text ) INTO TABLE result.
    INSERT trimmed( val-information ) INTO TABLE result.

    " the last populated element is not followed by a separator
    temp39 = sy-tabix.
    READ TABLE result INDEX lines( result ) ASSIGNING <temp38>.
    sy-tabix = temp39.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    WHILE lines( result ) > 0 AND <temp38> IS INITIAL.
      DELETE result INDEX lines( result ).
    ENDWHILE.

  ENDMETHOD.

  METHOD check_bic.

    DATA lv_bic TYPE string.
    lv_bic = compact( val-bic ).
    IF lv_bic IS INITIAL.
      IF trimmed( val-version ) = `001`.
        add( EXPORTING field    = `bic`
                       text     = `Version 001 needs the BIC`
             CHANGING  messages = messages ).
      ENDIF.
      RETURN.
    ENDIF.

    " bank (4) and country (2) letters, location (2) and branch (3, optional)
    " letters or digits
    IF ( strlen( lv_bic ) <> 8 AND strlen( lv_bic ) <> 11 )
        OR substring( val = lv_bic
                      len = 6 ) CN c_letters
        OR substring( val = lv_bic
                      off = 6 ) CN |{ c_letters }{ c_digits }|.
      add( EXPORTING field    = `bic`
                     text     = `The BIC has 8 or 11 characters: bank, country, location, branch`
           CHANGING  messages = messages ).
    ENDIF.

  ENDMETHOD.

  METHOD check_epc_remittance.

    DATA lv_purpose TYPE string.
    DATA lv_reference TYPE string.
    lv_purpose = compact( val-purpose ).
    IF lv_purpose IS NOT INITIAL AND ( strlen( lv_purpose ) > 4 OR lv_purpose CN c_letters ).
      add( EXPORTING field    = `purpose`
                     text     = `The purpose is a code of up to 4 letters, GDDS`
           CHANGING  messages = messages ).
    ENDIF.
    IF trimmed( val-reference ) IS NOT INITIAL AND trimmed( val-text ) IS NOT INITIAL.
      add( EXPORTING field    = `text`
                     text     = `Either a reference or a text, not both`
           CHANGING  messages = messages ).
    ENDIF.
    check_text( EXPORTING field    = `reference`
                          val      = val-reference
                          max      = 35
                CHANGING  messages = messages ).
    lv_reference = compact( val-reference ).
    IF strlen( lv_reference ) > 2 AND substring( val = lv_reference
                                                 len = 2 ) = `RF`
        AND creditor_reference_valid( lv_reference ) = abap_false.
      add( EXPORTING field    = `reference`
                     text     = `The creditor reference (RF) does not fit its check digits`
           CHANGING  messages = messages ).
    ENDIF.
    check_text( EXPORTING field    = `text`
                          val      = val-text
                          max      = 140
                CHANGING  messages = messages ).
    check_text( EXPORTING field    = `information`
                          val      = val-information
                          max      = 70
                CHANGING  messages = messages ).

  ENDMETHOD.

  METHOD swiss_payload.

    check_swiss_account( EXPORTING val      = val
                         CHANGING  messages = result-messages ).
    check_address( EXPORTING field    = `creditor`
                             val      = val-creditor
                   CHANGING  messages = result-messages ).
    check_amount( EXPORTING val      = val-amount
                  CHANGING  messages = result-messages ).
    IF val-debtor IS NOT INITIAL.
      check_address( EXPORTING field    = `debtor`
                               val      = val-debtor
                     CHANGING  messages = result-messages ).
    ENDIF.
    check_swiss_reference( EXPORTING val      = val
                           CHANGING  messages = result-messages ).
    check_swiss_texts( EXPORTING val      = val
                       CHANGING  messages = result-messages ).
    IF result-messages IS NOT INITIAL.
      RETURN.
    ENDIF.

    result-payload = joined( lines     = swiss_lines( val )
                             separator = |\r\n| ).
    IF strlen( result-payload ) > c_swiss_max_length.
      add( EXPORTING field    = ``
                     text     = |The code holds { c_swiss_max_length } characters - shorten the texts|
           CHANGING  messages = result-messages ).
      CLEAR result-payload.
    ENDIF.

  ENDMETHOD.

  METHOD swiss_lines.

    DATA lv_currency TYPE string.
    DATA lv_type TYPE string.
    DATA temp40 TYPE string_table.
    DATA lv_alternative LIKE LINE OF val-alternatives.
    lv_currency = compact( val-currency ).
    IF lv_currency IS INITIAL.
      lv_currency = `CHF`.
    ENDIF.
    lv_type = reference_type_of( val ).

    CLEAR temp40.
    INSERT `SPC` INTO TABLE temp40.
    INSERT `0200` INTO TABLE temp40.
    INSERT `1` INTO TABLE temp40.
    INSERT iban_normalize( val-iban ) INTO TABLE temp40.
    result = temp40.
    INSERT LINES OF address_lines( val-creditor ) INTO TABLE result.
    " the ultimate creditor: reserved, always empty
    DO 7 TIMES.
      INSERT `` INTO TABLE result.
    ENDDO.
    IF val-amount IS INITIAL.
      INSERT `` INTO TABLE result.
    ELSE.
      INSERT amount_text( val-amount ) INTO TABLE result.
    ENDIF.
    INSERT lv_currency INTO TABLE result.
    INSERT LINES OF address_lines( val-debtor ) INTO TABLE result.
    INSERT lv_type INTO TABLE result.
    INSERT compact( val-reference ) INTO TABLE result.
    INSERT trimmed( val-message ) INTO TABLE result.
    INSERT `EPD` INTO TABLE result.

    " billing information and the alternative procedures are additional:
    " left out with the line break before them when not used
    IF val-bill_information IS NOT INITIAL OR val-alternatives IS NOT INITIAL.
      INSERT trimmed( val-bill_information ) INTO TABLE result.
    ENDIF.
    LOOP AT val-alternatives INTO lv_alternative.
      INSERT trimmed( lv_alternative ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD address_lines.
    DATA temp42 TYPE string_table.

    IF val IS INITIAL.
      DO 7 TIMES.
        INSERT `` INTO TABLE result.
      ENDDO.
      RETURN.
    ENDIF.

    " structured, the only type since 2.3
    CLEAR temp42.
    INSERT `S` INTO TABLE temp42.
    INSERT trimmed( val-name ) INTO TABLE temp42.
    INSERT trimmed( val-street ) INTO TABLE temp42.
    INSERT trimmed( val-building ) INTO TABLE temp42.
    INSERT trimmed( val-postal_code ) INTO TABLE temp42.
    INSERT trimmed( val-town ) INTO TABLE temp42.
    INSERT compact( val-country ) INTO TABLE temp42.
    result = temp42.

  ENDMETHOD.

  METHOD check_swiss_account.

    DATA lv_iban TYPE string.
    DATA lv_currency TYPE string.
    lv_iban = iban_normalize( val-iban ).
    IF iban_valid( lv_iban ) = abap_false
        OR strlen( lv_iban ) <> 21
        OR ( substring( val = lv_iban
                        len = 2 ) <> `CH` AND substring( val = lv_iban
                                                         len = 2 ) <> `LI` ).
      add( EXPORTING field    = `iban`
                     text     = `The IBAN is not a valid IBAN of an account in CH or LI (21 characters)`
           CHANGING  messages = messages ).
    ENDIF.

    lv_currency = compact( val-currency ).
    IF lv_currency IS NOT INITIAL AND lv_currency <> `CHF` AND lv_currency <> `EUR`.
      add( EXPORTING field    = `currency`
                     text     = `The currency is CHF or EUR`
           CHANGING  messages = messages ).
    ENDIF.

  ENDMETHOD.

  METHOD reference_type_of.

    result = compact( val-reference_type ).
    IF result IS NOT INITIAL.
      RETURN.
    ENDIF.
    IF qr_iban( val-iban ) = abap_true.
      result = cs_reference_type-qrr.
    ELSEIF compact( val-reference ) IS NOT INITIAL.
      result = cs_reference_type-scor.
    ELSE.
      result = cs_reference_type-non.
    ENDIF.

  ENDMETHOD.

  METHOD check_swiss_reference.

    DATA lv_type TYPE string.
    DATA lv_reference TYPE string.
    DATA lv_qr_iban TYPE abap_bool.
    lv_type = reference_type_of( val ).
    lv_reference = compact( val-reference ).
    lv_qr_iban = qr_iban( val-iban ).

    IF lv_qr_iban = abap_true AND lv_type <> cs_reference_type-qrr.
      add( EXPORTING field    = `reference_type`
                     text     = `A QR-IBAN takes a QR reference (QRR) and nothing else`
           CHANGING  messages = messages ).
    ELSEIF lv_qr_iban = abap_false AND lv_type = cs_reference_type-qrr.
      add( EXPORTING field    = `reference_type`
                     text     = `A QR reference (QRR) needs a QR-IBAN`
           CHANGING  messages = messages ).
    ENDIF.
    IF lv_type = cs_reference_type-qrr AND compact( val-currency ) = `EUR`.
      add( EXPORTING field    = `currency`
                     text     = `A QR-IBAN and a QR reference are for CHF only - for EUR an IBAN with SCOR or NON`
           CHANGING  messages = messages ).
    ENDIF.

    CASE lv_type.
      WHEN cs_reference_type-qrr.
        IF qrr_valid( lv_reference ) = abap_false.
          add( EXPORTING field    = `reference`
                         text     = `The QR reference has 27 digits, the last a check digit that fits`
               CHANGING  messages = messages ).
        ENDIF.
      WHEN cs_reference_type-scor.
        IF creditor_reference_valid( lv_reference ) = abap_false.
          add( EXPORTING field    = `reference`
                         text     = `The creditor reference is RF, two check digits that fit and up to 21 characters`
               CHANGING  messages = messages ).
        ENDIF.
      WHEN cs_reference_type-non.
        IF lv_reference IS NOT INITIAL.
          add( EXPORTING field    = `reference`
                         text     = `Without a reference type (NON) the reference stays empty`
               CHANGING  messages = messages ).
        ENDIF.
      WHEN OTHERS.
        add( EXPORTING field    = `reference_type`
                       text     = `The reference type is QRR, SCOR or NON`
             CHANGING  messages = messages ).
    ENDCASE.

  ENDMETHOD.

  METHOD check_swiss_texts.
    DATA lv_alternative LIKE LINE OF val-alternatives.

    check_text( EXPORTING field    = `message`
                          val      = val-message
                          max      = 140
                          latin    = abap_true
                CHANGING  messages = messages ).
    check_text( EXPORTING field    = `bill_information`
                          val      = val-bill_information
                          max      = 140
                          latin    = abap_true
                CHANGING  messages = messages ).
    IF strlen( trimmed( val-message ) ) + strlen( trimmed( val-bill_information ) ) > 140.
      add( EXPORTING field    = `message`
                     text     = `Message and billing information have 140 characters together`
           CHANGING  messages = messages ).
    ENDIF.
    IF lines( val-alternatives ) > 2.
      add( EXPORTING field    = `alternatives`
                     text     = `At most two alternative procedures`
           CHANGING  messages = messages ).
    ENDIF.
    LOOP AT val-alternatives INTO lv_alternative.
      check_text( EXPORTING field    = `alternatives`
                            val      = lv_alternative
                            max      = 100
                            latin    = abap_true
                  CHANGING  messages = messages ).
    ENDLOOP.

  ENDMETHOD.

  METHOD check_address.
    DATA lv_country TYPE string.

    check_text( EXPORTING field     = |{ field }-name|
                          val       = val-name
                          max       = 70
                          mandatory = abap_true
                          latin     = abap_true
                CHANGING  messages  = messages ).
    check_text( EXPORTING field    = |{ field }-street|
                          val      = val-street
                          max      = 70
                          latin    = abap_true
                CHANGING  messages = messages ).
    check_text( EXPORTING field    = |{ field }-building|
                          val      = val-building
                          max      = 16
                          latin    = abap_true
                CHANGING  messages = messages ).
    " postal code and town: mandatory in a structured address
    check_text( EXPORTING field     = |{ field }-postal_code|
                          val       = val-postal_code
                          max       = 16
                          mandatory = abap_true
                          latin     = abap_true
                CHANGING  messages  = messages ).
    check_text( EXPORTING field     = |{ field }-town|
                          val       = val-town
                          max       = 35
                          mandatory = abap_true
                          latin     = abap_true
                CHANGING  messages  = messages ).
    lv_country = compact( val-country ).
    IF strlen( lv_country ) <> 2 OR lv_country CN c_letters.
      add( EXPORTING field    = |{ field }-country|
                     text     = `The country is a code of two letters, CH`
           CHANGING  messages = messages ).
    ENDIF.

  ENDMETHOD.

  METHOD check_text.

    DATA lv_text TYPE string.
    DATA lv_character TYPE string.
    lv_text = trimmed( val ).
    IF mandatory = abap_true AND lv_text IS INITIAL.
      add( EXPORTING field    = field
                     text     = `Fill this in`
           CHANGING  messages = messages ).
    ENDIF.
    IF strlen( lv_text ) > max.
      add( EXPORTING field    = field
                     text     = |At most { max } characters, not { strlen( lv_text ) }|
           CHANGING  messages = messages ).
    ENDIF.
    " a line break would shift every element after it
    IF lv_text CA |\r\n\t|.
      add( EXPORTING field    = field
                     text     = `One line, no line breaks or tabs`
           CHANGING  messages = messages ).
    ENDIF.
    IF latin = abap_false.
      RETURN.
    ENDIF.
    lv_character = not_latin( lv_text ).
    IF lv_character IS NOT INITIAL.
      add( EXPORTING field    = field
                     text     = |Only Latin characters - not { lv_character }|
           CHANGING  messages = messages ).
    ENDIF.

  ENDMETHOD.

  METHOD check_amount.

    IF val IS NOT INITIAL AND ( val < '0.01' OR val > '999999999.99' ).
      add( EXPORTING field    = `amount`
                     text     = `The amount is 0.01 to 999999999.99 - or empty`
           CHANGING  messages = messages ).
    ENDIF.

  ENDMETHOD.

  METHOD add.

    DATA temp44 TYPE z2ui5_cl_cci_payment_qr=>ty_s_message.
    CLEAR temp44.
    temp44-field = field.
    temp44-text = text.
    INSERT temp44 INTO TABLE messages.

  ENDMETHOD.

  METHOD iban_normalize.

    result = compact( val ).

  ENDMETHOD.

  METHOD iban_valid.

    DATA lv_iban TYPE string.
    lv_iban = compact( val ).
    IF strlen( lv_iban ) < 15 OR strlen( lv_iban ) > 34.
      RETURN.
    ENDIF.
    IF substring( val = lv_iban
                  len = 2 ) CN c_letters
        OR substring( val = lv_iban
                      off = 2
                      len = 2 ) CN c_digits.
      RETURN.
    ENDIF.
    result = mod97_fits( lv_iban ).

  ENDMETHOD.

  METHOD qr_iban.

    DATA lv_iban TYPE string.
    DATA lv_country TYPE string.
    DATA lv_iid TYPE string.
    lv_iban = compact( val ).
    IF strlen( lv_iban ) <> 21 OR iban_valid( lv_iban ) = abap_false.
      RETURN.
    ENDIF.
    lv_country = substring( val = lv_iban
                                  len = 2 ).
    lv_iid = substring( val = lv_iban
                              off = 4
                              len = 5 ).
    IF ( lv_country = `CH` OR lv_country = `LI` ) AND lv_iid CO c_digits
        AND lv_iid >= `30000` AND lv_iid <= `31999`.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD qrr_create.

    DATA lv_number TYPE string.
    lv_number = compact( val ).
    IF lv_number IS INITIAL OR lv_number CN c_digits OR strlen( lv_number ) > 26.
      RETURN.
    ENDIF.
    WHILE strlen( lv_number ) < 26.
      lv_number = |0{ lv_number }|.
    ENDWHILE.
    result = |{ lv_number }{ mod10( lv_number ) }|.

  ENDMETHOD.

  METHOD qrr_valid.

    DATA lv_reference TYPE string.
    lv_reference = compact( val ).
    IF strlen( lv_reference ) <> 27 OR lv_reference CN c_digits.
      RETURN.
    ENDIF.
    IF qrr_create( substring( val = lv_reference
                              len = 26 ) ) = lv_reference.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD creditor_reference.

    DATA lv_reference TYPE string.
    DATA lv_digits TYPE string.
    DATA lv_check TYPE i.
    lv_reference = compact( val ).
    IF lv_reference IS INITIAL OR strlen( lv_reference ) > 21.
      RETURN.
    ENDIF.
    lv_digits = digits_of( |{ lv_reference }RF00| ).
    IF lv_digits IS INITIAL.
      RETURN.
    ENDIF.
    lv_check = 98 - mod97( lv_digits ).
    IF lv_check < 10.
      result = |RF0{ lv_check }{ lv_reference }|.
    ELSE.
      result = |RF{ lv_check }{ lv_reference }|.
    ENDIF.

  ENDMETHOD.

  METHOD creditor_reference_valid.

    DATA lv_reference TYPE string.
    lv_reference = compact( val ).
    IF strlen( lv_reference ) < 5 OR strlen( lv_reference ) > 25.
      RETURN.
    ENDIF.
    IF substring( val = lv_reference
                  len = 2 ) <> `RF`
        OR substring( val = lv_reference
                      off = 2
                      len = 2 ) CN c_digits.
      RETURN.
    ENDIF.
    result = mod97_fits( lv_reference ).

  ENDMETHOD.

  METHOD mod97_fits.

    DATA lv_digits TYPE string.
    lv_digits = digits_of( |{ substring( val = val
                                               off = 4 ) }{ substring( val = val
                                                                       len = 4 ) }| ).
    IF lv_digits IS NOT INITIAL AND mod97( lv_digits ) = 1.
      result = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD digits_of.
      DATA lv_char TYPE string.
      DATA lv_position TYPE i.

    DO strlen( val ) TIMES.
      lv_char = substring( val = val
                                 off = sy-index - 1
                                 len = 1 ).
      IF lv_char CO c_digits.
        result = result && lv_char.
        CONTINUE.
      ENDIF.
      lv_position = find( val = c_letters
                                sub = lv_char ).
      IF lv_position < 0.
        CLEAR result.
        RETURN.
      ENDIF.
      result = |{ result }{ lv_position + 10 }|.
    ENDDO.

  ENDMETHOD.

  METHOD mod97.

    " seven digits at a time: 96 * 10^7 + 9999999 still fits into an i
    DATA lv_rest LIKE val.
      DATA lv_length TYPE i.
      DATA temp45 TYPE i.
    lv_rest = val.
    WHILE lv_rest IS NOT INITIAL.
      lv_length = nmin( val1 = 7
                              val2 = strlen( lv_rest ) ).
      temp45 = substring( val = lv_rest len = lv_length ).
      result = ( result * ipow( base = 10
                                exp  = lv_length ) + temp45 ) MOD 97.
      lv_rest = substring( val = lv_rest
                           off = lv_length ).
    ENDWHILE.

  ENDMETHOD.

  METHOD mod10.

    " the table of the recursive modulo 10 of the Swiss payment standards
    CONSTANTS lc_table TYPE string VALUE `0946827135`.

    DATA lv_carry TYPE i.
      DATA temp46 TYPE i.
      DATA lv_digit LIKE temp46.
    lv_carry = 0.
    DO strlen( val ) TIMES.
      temp46 = substring( val = val off = sy-index - 1 len = 1 ).
      lv_digit = temp46.
      lv_carry = substring( val = lc_table
                            off = ( lv_carry + lv_digit ) MOD 10
                            len = 1 ).
    ENDDO.
    result = |{ ( 10 - lv_carry ) MOD 10 }|.

  ENDMETHOD.

  METHOD amount_text.

    result = |{ val DECIMALS = 2 }|.

  ENDMETHOD.

  METHOD utf8_length.

    " counted rather than converted: the converter is another class on each
    " release (cl_abap_conv_codepage, cl_abap_conv_out_ce) and calling it by
    " name is not allowed in this repository
    DATA lv_length TYPE i.
    DATA lv_off TYPE i.
      DATA lv_unit TYPE i.
    lv_length = strlen( val ).
    lv_off = 0.
    WHILE lv_off < lv_length.
      lv_unit = code_unit( substring( val = val
                                            off = lv_off
                                            len = 1 ) ).
      lv_off = lv_off + 1.
      " below U+0080 one byte, below U+0800 two
      IF lv_unit < 128.
        result = result + 1.
      ELSEIF lv_unit < 2048.
        result = result + 2.
      ELSEIF lv_unit BETWEEN 55296 AND 56319 AND lv_off < lv_length.
        " a high surrogate (U+D800 to U+DBFF) - with the low one after it
        " (U+DC00 to U+DFFF) a character beyond U+FFFF, four bytes
        lv_unit = code_unit( substring( val = val
                                        off = lv_off
                                        len = 1 ) ).
        IF lv_unit BETWEEN 56320 AND 57343.
          lv_off = lv_off + 1.
          result = result + 4.
        ELSE.
          result = result + 3.
        ENDIF.
      ELSE.
        " a surrogate alone is no character - the converter writes three
        " bytes for it too, its replacement character
        result = result + 3.
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD not_latin.

    DATA lv_length TYPE i.
    DATA lv_off TYPE i.
      DATA lv_character TYPE string.
      DATA lv_unit TYPE i.
      DATA temp47 TYPE ty_code_unit.
      DATA lv_hex LIKE temp47.
    lv_length = strlen( val ).
    lv_off = 0.
    WHILE lv_off < lv_length.
      lv_character = substring( val = val
                                      off = lv_off
                                      len = 1 ).
      lv_off = lv_off + 1.
      lv_unit = code_unit( lv_character ).
      " Basic Latin U+0020 to U+007E, Latin-1 Supplement U+00A0 to U+00FF,
      " Latin Extended-A U+0100 to U+017F, S and T with comma below
      " U+0218 to U+021B, the euro sign U+20AC
      IF lv_unit BETWEEN 32 AND 126 OR lv_unit BETWEEN 160 AND 383
          OR lv_unit BETWEEN 536 AND 539 OR lv_unit = 8364
          OR lv_character CA |\r\n\t|.
        CONTINUE.
      ENDIF.
      temp47 = lv_unit.
      lv_hex = temp47.
      result = |U+{ lv_hex }|.
      IF lv_unit BETWEEN 55296 AND 56319 AND lv_off < lv_length.
        " a character beyond U+FFFF, written as its surrogate pair
        lv_hex = code_unit( substring( val = val
                                       off = lv_off
                                       len = 1 ) ).
        result = |{ result } U+{ lv_hex }|.
      ENDIF.
      RETURN.
    ENDWHILE.

  ENDMETHOD.

  METHOD code_unit.

    " the character seen as the bytes it is stored in: UTF-16 in the byte
    " order of the system (cl_abap_char_utilities=>endian). A static cast,
    " no conversion class - the same statement on 7.02, 7.50 and ABAP Cloud
    FIELD-SYMBOLS <lv_bytes> TYPE ty_code_unit.

    DATA temp48 TYPE ty_characters.
    DATA lv_characters LIKE temp48.
    DATA temp49 TYPE ty_code_unit.
    DATA lv_bytes LIKE temp49.
      DATA lv_swapped LIKE lv_bytes.
    temp48 = val.
    lv_characters = temp48.
    ASSIGN lv_characters TO <lv_bytes> CASTING.
    IF <lv_bytes> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    " through the hex text: on a system the same two bytes; the transpiled
    " runtime of the unit tests gives a cast as lower case hex, which a move
    " to x reads as no digits at all
    temp49 = to_upper( |{ <lv_bytes> }| ).
    lv_bytes = temp49.
    IF cl_abap_char_utilities=>charsize = 1.
      result = lv_bytes(1).
    ELSEIF cl_abap_char_utilities=>endian = 'L'.
      lv_swapped = lv_bytes.
      lv_swapped(1) = lv_bytes+1(1).
      lv_swapped+1(1) = lv_bytes(1).
      result = lv_swapped.
    ELSE.
      result = lv_bytes.
    ENDIF.

  ENDMETHOD.

  METHOD compact.

    result = replace( val  = to_upper( val )
                      sub  = ` `
                      with = ``
                      occ  = 0 ).

  ENDMETHOD.

  METHOD trimmed.

    DATA lv_first TYPE i.
    DATA lv_last TYPE i.
    lv_first = find_any_not_of( val = val
                                      sub = ` ` ).
    IF lv_first < 0.
      RETURN.
    ENDIF.
    lv_last = find_any_not_of( val = val
                                     sub = ` `
                                     occ = -1 ).
    result = substring( val = val
                        off = lv_first
                        len = lv_last - lv_first + 1 ).

  ENDMETHOD.

  METHOD joined.

    DATA lv_line LIKE LINE OF lines.
    LOOP AT lines INTO lv_line.
      IF sy-tabix > 1.
        result = result && separator.
      ENDIF.
      result = result && lv_line.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
