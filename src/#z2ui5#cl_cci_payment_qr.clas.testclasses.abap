" The examples are those of the two standards: EPC069-12 version 3.0,
" chapter 2.3 (the guideline writes the amount EUR12.3, this class
" EUR12.30 - both are valid), and the Swiss Implementation Guidelines
" QR-bill version 2.4, appendix (tables 17 to 22). Their letters outside
" 7-bit ASCII are written out (Soehne), because the sources of this
" repository are 7-bit. The tests of characters beyond it build them from
" their UTF-16 code units with char( ), the cast the class counts with.
CLASS ltcl_payment_qr DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    "! the lines joined by CR LF
    METHODS crlf
      IMPORTING
        lines         TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

    "! the creditor of the Swiss examples
    METHODS creditor
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_payment_qr=>ty_s_address.

    TYPES ty_code_unit TYPE x LENGTH 2.
    TYPES ty_character TYPE c LENGTH 1.

    "! the character of a UTF-16 code unit, 20AC the euro sign - a static
    "! cast of its bytes in the byte order of the system
    METHODS char
      IMPORTING
        val           TYPE ty_code_unit
      RETURNING
        VALUE(result) TYPE string.

    "! whether a message names the field
    METHODS has_message
      IMPORTING
        val           TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result
        field         TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS iban_check_digits FOR TESTING.
    METHODS qr_iban_by_institution FOR TESTING.
    METHODS qr_reference FOR TESTING.
    METHODS creditor_reference FOR TESTING.
    METHODS amount_as_text FOR TESTING.
    METHODS utf8_bytes FOR TESTING.
    METHODS utf8_bytes_beyond_ascii FOR TESTING.
    METHODS epc_331_bytes FOR TESTING.
    METHODS epc_version_1 FOR TESTING.
    METHODS epc_version_2 FOR TESTING.
    METHODS epc_refused FOR TESTING.
    METHODS swiss_qr_reference FOR TESTING.
    METHODS swiss_billing_and_procedure FOR TESTING.
    METHODS swiss_donation FOR TESTING.
    METHODS swiss_creditor_reference FOR TESTING.
    METHODS swiss_guideline_bad_rf FOR TESTING.
    METHODS swiss_account_and_reference FOR TESTING.
    METHODS swiss_address_and_texts FOR TESTING.
    METHODS swiss_character_set FOR TESTING.

ENDCLASS.


CLASS ltcl_payment_qr IMPLEMENTATION.

  METHOD crlf.

    DATA lv_line LIKE LINE OF lines.
    LOOP AT lines INTO lv_line.
      IF sy-tabix > 1.
        result = |{ result }\r\n|.
      ENDIF.
      result = result && lv_line.
    ENDLOOP.

  ENDMETHOD.

  METHOD creditor.

    CLEAR result.
    result-name = `Max Muster & Soehne (sample company)`.
    result-street = `Musterstrasse`.
    result-building = `123`.
    result-postal_code = `8000`.
    result-town = `Seldwyla`.
    result-country = `CH`.

  ENDMETHOD.

  METHOD char.

    FIELD-SYMBOLS <lv_character> TYPE ty_character.

    DATA lv_bytes LIKE val.
    DATA temp1 TYPE xsdboolean.
    lv_bytes = val.
    IF cl_abap_char_utilities=>endian = 'L'.
      lv_bytes(1) = val+1(1).
      lv_bytes+1(1) = val(1).
    ENDIF.
    ASSIGN lv_bytes TO <lv_character> CASTING.
    temp1 = boolc( <lv_character> IS ASSIGNED ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    result = <lv_character>.

  ENDMETHOD.

  METHOD has_message.

    DATA temp1 LIKE sy-subrc.
    DATA temp2 TYPE xsdboolean.
    READ TABLE val-messages WITH KEY field = field TRANSPORTING NO FIELDS.
    temp1 = sy-subrc.
    temp2 = boolc( temp1 = 0 ).
    result = temp2.

  ENDMETHOD.

  METHOD iban_check_digits.

    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>iban_valid( `CH93 0076 2011 6238 5295 7` ) ).
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>iban_valid( `de89370400440532013000` ) ).
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>iban_valid( `FR1420041010050500013M02606` ) ).
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>iban_valid( `LI21088100002324013AA` ) ).
    " one digit off, two digits swapped
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>iban_valid( `CH9300762011623852958` ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>iban_valid( `CH9300762011623859257` ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>iban_valid( `CH93` ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>iban_valid( `CH93-0076-2011-6238-5295-7` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `CH9300762011623852957`
                                        act = /z2ui5/cl_cci_payment_qr=>iban_normalize( `ch93 0076 2011 6238 5295 7` ) ).

  ENDMETHOD.

  METHOD qr_iban_by_institution.

    " the QR-IBANs of the examples of the guideline: institution id 31961, 31999
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>qr_iban( `CH64 3196 1000 0044 2155 7` ) ).
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>qr_iban( `CH4431999123000889012` ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>qr_iban( `CH5800791123000889012` ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>qr_iban( `DE89370400440532013000` ) ).
    " institution id 31999, but a check digit off
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>qr_iban( `CH4431999123000889013` ) ).

  ENDMETHOD.

  METHOD qr_reference.

    cl_abap_unit_assert=>assert_equals( exp = `210000000003139471430009017`
                                        act = /z2ui5/cl_cci_payment_qr=>qrr_create( `21000000000313947143000901` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `000000000000000000000012347`
                                        act = /z2ui5/cl_cci_payment_qr=>qrr_create( `1234` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_payment_qr=>qrr_create( `12A4` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_payment_qr=>qrr_create( `123456789012345678901234567` ) ).
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>qrr_valid( `00 00082 07791 22585 74212 86694` ) ).
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>qrr_valid( `210000000003139471430009017` ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>qrr_valid( `210000000003139471430009018` ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>qrr_valid( `21000000000313947143000901` ) ).

  ENDMETHOD.

  METHOD creditor_reference.

    cl_abap_unit_assert=>assert_equals( exp = `RF18539007547034`
                                        act = /z2ui5/cl_cci_payment_qr=>creditor_reference( `539007547034` ) ).
    " a check digit below 10 keeps its leading zero
    cl_abap_unit_assert=>assert_equals( exp = `RF10INV2026001`
                                        act = /z2ui5/cl_cci_payment_qr=>creditor_reference( `inv2026001` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_payment_qr=>creditor_reference( `INV-1` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_payment_qr=>creditor_reference( `1234567890123456789012` ) ).
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>creditor_reference_valid( `RF18 5390 0754 7034` ) ).
    cl_abap_unit_assert=>assert_true( /z2ui5/cl_cci_payment_qr=>creditor_reference_valid( `RF10INV2026001` ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>creditor_reference_valid( `RF19539007547034` ) ).
    cl_abap_unit_assert=>assert_false( /z2ui5/cl_cci_payment_qr=>creditor_reference_valid( `RF18` ) ).

  ENDMETHOD.

  METHOD amount_as_text.

    cl_abap_unit_assert=>assert_equals( exp = `1949.75`
                                        act = /z2ui5/cl_cci_payment_qr=>amount_text( '1949.75' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `50.00`
                                        act = /z2ui5/cl_cci_payment_qr=>amount_text( 50 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `999999999.99`
                                        act = /z2ui5/cl_cci_payment_qr=>amount_text( '999999999.99' ) ).

  ENDMETHOD.

  METHOD utf8_bytes.

    cl_abap_unit_assert=>assert_equals( exp = 15
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( |BCD\n002\nEUR1.00| ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( `` ) ).

  ENDMETHOD.

  METHOD utf8_bytes_beyond_ascii.
    DATA lv_emoji TYPE string.

    " the umlauts: two bytes each - M, u umlaut, nchen
    cl_abap_unit_assert=>assert_equals(
        exp = 8
        act = /z2ui5/cl_cci_payment_qr=>utf8_length( |M{ char( '00FC' ) }nchen| ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = 6
        act = /z2ui5/cl_cci_payment_qr=>utf8_length( |{ char( '00E4' ) }{ char( '00F6' ) }{ char( '00DF' ) }| ) ).
    " the euro sign: three
    cl_abap_unit_assert=>assert_equals(
        exp = 7
        act = /z2ui5/cl_cci_payment_qr=>utf8_length( |EUR { char( '20AC' ) }| ) ).
    " an emoji (U+1F600) is a surrogate pair - two characters, four bytes
    lv_emoji = |{ char( 'D83D' ) }{ char( 'DE00' ) }|.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = strlen( lv_emoji ) ).
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( |a{ lv_emoji }b| ) ).
    " the edges of the ranges
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( char( '007F' ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( char( '0080' ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( char( '07FF' ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( char( '0800' ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( char( 'FFFD' ) ) ).
    " a surrogate alone: three, as the replacement character
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( |{ char( 'D83D' ) }a| ) ).

  ENDMETHOD.

  METHOD epc_331_bytes.

    " BCD 002 1 SCT, no BIC, the name, the IBAN, no amount, purpose or
    " reference: 51 bytes before the text. 93 euro signs (279 bytes) and
    " one letter make 331 - counted two bytes each, the signs fit 140 more
    DATA lv_euros TYPE string.
    DATA temp2 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_epc.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    DATA temp3 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_epc.
    lv_euros = repeat( val = char( '20AC' )
                             occ = 93 ).
    CLEAR temp2.
    temp2-name = `Red Cross`.
    temp2-iban = `DE89370400440532013000`.
    temp2-text = |{ lv_euros }a|.
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( temp2 ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_equals( exp = 331
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( ls_result-payload ) ).
    cl_abap_unit_assert=>assert_equals( exp = 145
                                        act = strlen( ls_result-payload ) ).

    " one byte more
    CLEAR temp3.
    temp3-name = `Red Cross`.
    temp3-iban = `DE89370400440532013000`.
    temp3-text = |{ lv_euros }ab|.
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( temp3 ).
    cl_abap_unit_assert=>assert_initial( ls_result-payload ).
    cl_abap_unit_assert=>assert_true( has_message( val   = ls_result
                                                   field = `` ) ).

  ENDMETHOD.

  METHOD epc_version_1.

    DATA temp4 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_epc.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    CLEAR temp4.
    temp4-version = `001`.
    temp4-bic = `BHBLDEHHXXX`.
    temp4-name = `Franz Mustermann`.
    temp4-iban = `DE71 1102 2033 0123 4567 89`.
    temp4-amount = '12.30'.
    temp4-purpose = `GDDS`.
    temp4-reference = `RF18539007547034`.
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( temp4 ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    " the last populated element is not followed by a line feed
    cl_abap_unit_assert=>assert_equals(
        exp = |BCD\n001\n1\nSCT\nBHBLDEHHXXX\nFranz Mustermann\nDE71110220330123456789\nEUR12.30\nGDDS\nRF18539007547034|
        act = ls_result-payload ).

  ENDMETHOD.

  METHOD epc_version_2.

    " version 002 is the default and needs no BIC
    DATA temp5 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_epc.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    DATA temp6 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_epc.
    CLEAR temp5.
    temp5-name = `Francois D'Alsace S.A.`.
    temp5-iban = `FR1420041010050500013M02606`.
    temp5-amount = '12.30'.
    temp5-text = `Client:Marie Louise La Lune`.
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( temp5 ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BCD\n002\n1\nSCT\n\nFrancois D'Alsace S.A.\nFR1420041010050500013M02606\nEUR12.30\n\n\nClient:Marie Louise La Lune|
        act = ls_result-payload ).

    " no amount: the payer enters it
    CLEAR temp6.
    temp6-name = `Red Cross`.
    temp6-iban = `DE89370400440532013000`.
    temp6-information = `Thank you`.
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( temp6 ).
    cl_abap_unit_assert=>assert_equals( exp = |BCD\n002\n1\nSCT\n\nRed Cross\nDE89370400440532013000\n\n\n\n\nThank you|
                                        act = ls_result-payload ).

  ENDMETHOD.

  METHOD epc_refused.

    DATA temp7 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_epc.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    DATA temp8 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_epc.
    DATA temp9 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_epc.
    CLEAR temp7.
    temp7-version = `001`.
    temp7-iban = `DE89370400440532013001`.
    temp7-amount = '1000000000.00'.
    temp7-purpose = `GOODS`.
    temp7-reference = `RF19539007547034`.
    temp7-text = `Invoice 4711`.
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( temp7 ).

    cl_abap_unit_assert=>assert_initial( ls_result-payload ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `bic` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `name` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `iban` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `amount` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `purpose` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference` ) ).
    " either a reference or a text
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `text` ) ).

    CLEAR temp8.
    temp8-name = `A`.
    temp8-iban = `DE89370400440532013000`.
    temp8-bic = `BHBLDE`.
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( temp8 ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `bic` ) ).

    CLEAR temp9.
    temp9-name = |Line one\nline two|.
    temp9-iban = `DE89370400440532013000`.
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( temp9 ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `name` ) ).

  ENDMETHOD.

  METHOD swiss_qr_reference.

    " example 1, table 17
    DATA temp10 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    DATA temp11 TYPE string_table.
    CLEAR temp10.
    temp10-iban = `CH64 3196 1000 0044 2155 7`.
    temp10-creditor = creditor( ).
    temp10-amount = 50.
    temp10-currency = `CHF`.
    CLEAR temp10-debtor.
    temp10-debtor-name = `Simon Muster`.
    temp10-debtor-street = `Musterstrasse`.
    temp10-debtor-building = `1`.
    temp10-debtor-postal_code = `8000`.
    temp10-debtor-town = `Seldwyla`.
    temp10-debtor-country = `CH`.
    temp10-reference = `00 00082 07791 22585 74212 86694`.
    temp10-message = `Payment of travel`.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        temp10 ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    CLEAR temp11.
    INSERT `SPC` INTO TABLE temp11.
    INSERT `0200` INTO TABLE temp11.
    INSERT `1` INTO TABLE temp11.
    INSERT `CH6431961000004421557` INTO TABLE temp11.
    INSERT `S` INTO TABLE temp11.
    INSERT `Max Muster & Soehne (sample company)` INTO TABLE temp11.
    INSERT `Musterstrasse` INTO TABLE temp11.
    INSERT `123` INTO TABLE temp11.
    INSERT `8000` INTO TABLE temp11.
    INSERT `Seldwyla` INTO TABLE temp11.
    INSERT `CH` INTO TABLE temp11.
    INSERT `` INTO TABLE temp11.
    INSERT `` INTO TABLE temp11.
    INSERT `` INTO TABLE temp11.
    INSERT `` INTO TABLE temp11.
    INSERT `` INTO TABLE temp11.
    INSERT `` INTO TABLE temp11.
    INSERT `` INTO TABLE temp11.
    INSERT `50.00` INTO TABLE temp11.
    INSERT `CHF` INTO TABLE temp11.
    INSERT `S` INTO TABLE temp11.
    INSERT `Simon Muster` INTO TABLE temp11.
    INSERT `Musterstrasse` INTO TABLE temp11.
    INSERT `1` INTO TABLE temp11.
    INSERT `8000` INTO TABLE temp11.
    INSERT `Seldwyla` INTO TABLE temp11.
    INSERT `CH` INTO TABLE temp11.
    INSERT `QRR` INTO TABLE temp11.
    INSERT `000008207791225857421286694` INTO TABLE temp11.
    INSERT `Payment of travel` INTO TABLE temp11.
    INSERT `EPD` INTO TABLE temp11.
    cl_abap_unit_assert=>assert_equals(
        exp = crlf( temp11 )
        act = ls_result-payload ).

  ENDMETHOD.

  METHOD swiss_billing_and_procedure.

    " example 2, table 18 - the reference type given
    DATA temp13 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA temp1 TYPE string_table.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    DATA temp14 TYPE string_table.
    CLEAR temp13.
    temp13-iban = `CH4431999123000889012`.
    temp13-creditor = creditor( ).
    temp13-amount = '1949.75'.
    CLEAR temp13-debtor.
    temp13-debtor-name = `Simon Muster`.
    temp13-debtor-street = `Musterstrasse`.
    temp13-debtor-building = `1`.
    temp13-debtor-postal_code = `8000`.
    temp13-debtor-town = `Seldwyla`.
    temp13-debtor-country = `CH`.
    temp13-reference_type = `QRR`.
    temp13-reference = `210000000003139471430009017`.
    temp13-message = `Order from 15.10.2020`.
    temp13-bill_information = `//S1/10/1234/11/201021/30/102673386/32/7.7/40/0:30`.
    CLEAR temp1.
    INSERT `eBill/B/simon.muster@example.com` INTO TABLE temp1.
    temp13-alternatives = temp1.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        temp13 ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    CLEAR temp14.
    INSERT `SPC` INTO TABLE temp14.
    INSERT `0200` INTO TABLE temp14.
    INSERT `1` INTO TABLE temp14.
    INSERT `CH4431999123000889012` INTO TABLE temp14.
    INSERT `S` INTO TABLE temp14.
    INSERT `Max Muster & Soehne (sample company)` INTO TABLE temp14.
    INSERT `Musterstrasse` INTO TABLE temp14.
    INSERT `123` INTO TABLE temp14.
    INSERT `8000` INTO TABLE temp14.
    INSERT `Seldwyla` INTO TABLE temp14.
    INSERT `CH` INTO TABLE temp14.
    INSERT `` INTO TABLE temp14.
    INSERT `` INTO TABLE temp14.
    INSERT `` INTO TABLE temp14.
    INSERT `` INTO TABLE temp14.
    INSERT `` INTO TABLE temp14.
    INSERT `` INTO TABLE temp14.
    INSERT `` INTO TABLE temp14.
    INSERT `1949.75` INTO TABLE temp14.
    INSERT `CHF` INTO TABLE temp14.
    INSERT `S` INTO TABLE temp14.
    INSERT `Simon Muster` INTO TABLE temp14.
    INSERT `Musterstrasse` INTO TABLE temp14.
    INSERT `1` INTO TABLE temp14.
    INSERT `8000` INTO TABLE temp14.
    INSERT `Seldwyla` INTO TABLE temp14.
    INSERT `CH` INTO TABLE temp14.
    INSERT `QRR` INTO TABLE temp14.
    INSERT `210000000003139471430009017` INTO TABLE temp14.
    INSERT `Order from 15.10.2020` INTO TABLE temp14.
    INSERT `EPD` INTO TABLE temp14.
    INSERT `//S1/10/1234/11/201021/30/102673386/32/7.7/40/0:30` INTO TABLE temp14.
    INSERT `eBill/B/simon.muster@example.com` INTO TABLE temp14.
    cl_abap_unit_assert=>assert_equals(
        exp = crlf( temp14 )
        act = ls_result-payload ).

  ENDMETHOD.

  METHOD swiss_donation.

    " example 3, table 19: no amount, no debtor, no reference
    DATA temp16 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    DATA temp17 TYPE string_table.
    CLEAR temp16.
    temp16-iban = `CH52 0483 5012 3456 7100 0`.
    CLEAR temp16-creditor.
    temp16-creditor-name = `Muster Stiftung (sample foundation)`.
    temp16-creditor-street = `P.O. box`.
    temp16-creditor-postal_code = `3001`.
    temp16-creditor-town = `Bern`.
    temp16-creditor-country = `CH`.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        temp16 ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    CLEAR temp17.
    INSERT `SPC` INTO TABLE temp17.
    INSERT `0200` INTO TABLE temp17.
    INSERT `1` INTO TABLE temp17.
    INSERT `CH5204835012345671000` INTO TABLE temp17.
    INSERT `S` INTO TABLE temp17.
    INSERT `Muster Stiftung (sample foundation)` INTO TABLE temp17.
    INSERT `P.O. box` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `3001` INTO TABLE temp17.
    INSERT `Bern` INTO TABLE temp17.
    INSERT `CH` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `CHF` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `NON` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `` INTO TABLE temp17.
    INSERT `EPD` INTO TABLE temp17.
    cl_abap_unit_assert=>assert_equals(
        exp = crlf( temp17 )
        act = ls_result-payload ).

  ENDMETHOD.

  METHOD swiss_creditor_reference.

    " example 5, table 21: a creditor in Liechtenstein, a creditor reference
    DATA ls_creditor TYPE /z2ui5/cl_cci_payment_qr=>ty_s_address.
    DATA temp19 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    DATA temp20 TYPE string_table.
    DATA temp22 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    ls_creditor = creditor( ).
    ls_creditor-postal_code = `9490`.
    ls_creditor-town        = `Vaduz`.
    ls_creditor-country     = `LI`.
    CLEAR temp19.
    temp19-iban = `CH5800791123000889012`.
    temp19-creditor = ls_creditor.
    temp19-amount = '199.95'.
    CLEAR temp19-debtor.
    temp19-debtor-name = `Sarah Beispiel`.
    temp19-debtor-street = `Musterstrasse`.
    temp19-debtor-building = `1`.
    temp19-debtor-postal_code = `8000`.
    temp19-debtor-town = `Seldwyla`.
    temp19-debtor-country = `CH`.
    temp19-reference = `RF18 5390 0754 7034`.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        temp19 ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    CLEAR temp20.
    INSERT `SPC` INTO TABLE temp20.
    INSERT `0200` INTO TABLE temp20.
    INSERT `1` INTO TABLE temp20.
    INSERT `CH5800791123000889012` INTO TABLE temp20.
    INSERT `S` INTO TABLE temp20.
    INSERT `Max Muster & Soehne (sample company)` INTO TABLE temp20.
    INSERT `Musterstrasse` INTO TABLE temp20.
    INSERT `123` INTO TABLE temp20.
    INSERT `9490` INTO TABLE temp20.
    INSERT `Vaduz` INTO TABLE temp20.
    INSERT `LI` INTO TABLE temp20.
    INSERT `` INTO TABLE temp20.
    INSERT `` INTO TABLE temp20.
    INSERT `` INTO TABLE temp20.
    INSERT `` INTO TABLE temp20.
    INSERT `` INTO TABLE temp20.
    INSERT `` INTO TABLE temp20.
    INSERT `` INTO TABLE temp20.
    INSERT `199.95` INTO TABLE temp20.
    INSERT `CHF` INTO TABLE temp20.
    INSERT `S` INTO TABLE temp20.
    INSERT `Sarah Beispiel` INTO TABLE temp20.
    INSERT `Musterstrasse` INTO TABLE temp20.
    INSERT `1` INTO TABLE temp20.
    INSERT `8000` INTO TABLE temp20.
    INSERT `Seldwyla` INTO TABLE temp20.
    INSERT `CH` INTO TABLE temp20.
    INSERT `SCOR` INTO TABLE temp20.
    INSERT `RF18539007547034` INTO TABLE temp20.
    INSERT `` INTO TABLE temp20.
    INSERT `EPD` INTO TABLE temp20.
    cl_abap_unit_assert=>assert_equals(
        exp = crlf( temp20 )
        act = ls_result-payload ).

    " in EUR: an IBAN with a creditor reference is fine
    CLEAR temp22.
    temp22-iban = `CH5800791123000889012`.
    temp22-creditor = creditor( ).
    temp22-currency = `EUR`.
    temp22-reference = `RF18539007547034`.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( temp22 ).
    cl_abap_unit_assert=>assert_initial( ls_result-messages ).

  ENDMETHOD.

  METHOD swiss_guideline_bad_rf.
    DATA temp23 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.

    " example 4, table 20 of the guideline prints RF720191230100405JSH0438 -
    " its check digits do not fit (modulo 97 gives 49, not 1), so it is
    " refused; RF24 would fit
    cl_abap_unit_assert=>assert_false(
        /z2ui5/cl_cci_payment_qr=>creditor_reference_valid( `RF720191230100405JSH0438` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `RF240191230100405JSH0438`
                                        act = /z2ui5/cl_cci_payment_qr=>creditor_reference( `0191230100405JSH0438` ) ).

    CLEAR temp23.
    temp23-iban = `CH5800791123000889012`.
    temp23-creditor = creditor( ).
    temp23-reference = `RF720191230100405JSH0438`.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( temp23 ).
    cl_abap_unit_assert=>assert_initial( ls_result-payload ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference` ) ).

  ENDMETHOD.

  METHOD swiss_account_and_reference.

    " a QR-IBAN with a creditor reference
    DATA temp24 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    DATA temp25 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA temp26 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA temp27 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    CLEAR temp24.
    temp24-iban = `CH4431999123000889012`.
    temp24-creditor = creditor( ).
    temp24-reference_type = `SCOR`.
    temp24-reference = `RF18539007547034`.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( temp24 ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference_type` ) ).

    " a QR reference with an IBAN
    CLEAR temp25.
    temp25-iban = `CH5800791123000889012`.
    temp25-creditor = creditor( ).
    temp25-reference_type = `QRR`.
    temp25-reference = `210000000003139471430009017`.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( temp25 ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference_type` ) ).

    " a QR-IBAN in EUR (2.4: CHF only), a QR reference that does not fit
    CLEAR temp26.
    temp26-iban = `CH4431999123000889012`.
    temp26-creditor = creditor( ).
    temp26-currency = `EUR`.
    temp26-reference = `210000000003139471430009018`.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( temp26 ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `currency` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference` ) ).

    " a German IBAN, a currency that is not allowed, NON with a reference
    CLEAR temp27.
    temp27-iban = `DE89370400440532013000`.
    temp27-creditor = creditor( ).
    temp27-currency = `USD`.
    temp27-reference_type = `NON`.
    temp27-reference = `4711`.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( temp27 ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `iban` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `currency` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference` ) ).
    cl_abap_unit_assert=>assert_initial( ls_result-payload ).

  ENDMETHOD.

  METHOD swiss_address_and_texts.

    DATA temp28 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA temp3 TYPE string_table.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    CLEAR temp28.
    temp28-iban = `CH5800791123000889012`.
    CLEAR temp28-creditor.
    temp28-creditor-name = `Muster AG`.
    temp28-creditor-country = `Switzerland`.
    CLEAR temp28-debtor.
    temp28-debtor-name = `Sarah Beispiel`.
    temp28-amount = '-1.00'.
    temp28-message = repeat( val = `x` occ = 100 ).
    temp28-bill_information = repeat( val = `y` occ = 41 ).
    CLEAR temp3.
    INSERT `a` INTO TABLE temp3.
    INSERT `b` INTO TABLE temp3.
    INSERT `c` INTO TABLE temp3.
    temp28-alternatives = temp3.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        temp28 ).

    cl_abap_unit_assert=>assert_initial( ls_result-payload ).
    " a structured address needs the postal code and the town
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `creditor-postal_code` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `creditor-town` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `creditor-country` ) ).
    " a debtor is optional - but complete once it is there
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `debtor-town` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `amount` ) ).
    " 100 + 41 characters of message and billing information
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `message` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `alternatives` ) ).

  ENDMETHOD.

  METHOD swiss_character_set.

    " umlauts, the euro sign and the S with comma below are Latin
    DATA temp29 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_swiss.
    DATA ls_swiss LIKE temp29.
    DATA ls_result TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    FIELD-SYMBOLS <temp30> LIKE LINE OF ls_result-messages.
    DATA temp31 LIKE sy-tabix.
    FIELD-SYMBOLS <temp32> LIKE LINE OF ls_result-messages.
    DATA temp33 LIKE sy-tabix.
    FIELD-SYMBOLS <temp34> LIKE LINE OF ls_result-messages.
    DATA temp35 LIKE sy-tabix.
    DATA temp36 TYPE /z2ui5/cl_cci_payment_qr=>ty_s_epc.
    DATA ls_epc TYPE /z2ui5/cl_cci_payment_qr=>ty_s_result.
    CLEAR temp29.
    temp29-iban = `CH5800791123000889012`.
    CLEAR temp29-creditor.
    temp29-creditor-name = |M{ char( '00FC' ) }ller { char( '0218' ) }tefan|.
    temp29-creditor-postal_code = `8000`.
    temp29-creditor-town = |Z{ char( '00FC' ) }rich|.
    temp29-creditor-country = `CH`.
    temp29-amount = 50.
    temp29-currency = `EUR`.
    temp29-message = |{ char( '20AC' ) } 50 for { char( '0141' ) }{ char( '00F3' ) }d{ char( '017A' ) }|.
    ls_swiss = temp29.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( ls_swiss ).
    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_not_initial( ls_result-payload ).

    " Cyrillic, a Greek letter, an emoji: not
    ls_swiss-creditor-name = |Ivan { char( '0416' ) }ukov|.
    ls_swiss-creditor-town = |{ char( '03A9' ) }mega|.
    ls_swiss-message = |Thanks { char( 'D83D' ) }{ char( 'DE00' ) }|.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( ls_swiss ).
    cl_abap_unit_assert=>assert_initial( ls_result-payload ).
    temp31 = sy-tabix.
    READ TABLE ls_result-messages WITH KEY field = `creditor-name` ASSIGNING <temp30>.
    sy-tabix = temp31.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Only Latin characters - not U+0416`
                                        act = <temp30>-text ).
    temp33 = sy-tabix.
    READ TABLE ls_result-messages WITH KEY field = `creditor-town` ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Only Latin characters - not U+03A9`
                                        act = <temp32>-text ).
    temp35 = sy-tabix.
    READ TABLE ls_result-messages WITH KEY field = `message` ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Only Latin characters - not U+D83D U+DE00`
                                        act = <temp34>-text ).

    " the EPC QR code takes all of UTF-8
    CLEAR temp36.
    temp36-name = |Ivan { char( '0416' ) }ukov|.
    temp36-iban = `DE89370400440532013000`.
    ls_epc = /z2ui5/cl_cci_payment_qr=>epc_payload( temp36 ).
    cl_abap_unit_assert=>assert_initial( ls_epc-messages ).

  ENDMETHOD.

ENDCLASS.
