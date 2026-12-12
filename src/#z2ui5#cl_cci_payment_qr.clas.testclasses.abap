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

    LOOP AT lines INTO DATA(lv_line).
      IF sy-tabix > 1.
        result = |{ result }\r\n|.
      ENDIF.
      result = result && lv_line.
    ENDLOOP.

  ENDMETHOD.

  METHOD creditor.

    result = VALUE #( name        = `Max Muster & Soehne (sample company)`
                      street      = `Musterstrasse`
                      building    = `123`
                      postal_code = `8000`
                      town        = `Seldwyla`
                      country     = `CH` ).

  ENDMETHOD.

  METHOD char.

    FIELD-SYMBOLS <lv_character> TYPE ty_character.

    DATA(lv_bytes) = val.
    IF cl_abap_char_utilities=>endian = 'L'.
      lv_bytes(1) = val+1(1).
      lv_bytes+1(1) = val(1).
    ENDIF.
    ASSIGN lv_bytes TO <lv_character> CASTING.
    cl_abap_unit_assert=>assert_true( xsdbool( <lv_character> IS ASSIGNED ) ).
    result = <lv_character>.

  ENDMETHOD.

  METHOD has_message.

    result = xsdbool( line_exists( val-messages[ field = field ] ) ).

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
    DATA(lv_emoji) = |{ char( 'D83D' ) }{ char( 'DE00' ) }|.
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
    DATA(lv_euros) = repeat( val = char( '20AC' )
                             occ = 93 ).
    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( name = `Red Cross`
                                                                     iban = `DE89370400440532013000`
                                                                     text = |{ lv_euros }a| ) ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_equals( exp = 331
                                        act = /z2ui5/cl_cci_payment_qr=>utf8_length( ls_result-payload ) ).
    cl_abap_unit_assert=>assert_equals( exp = 145
                                        act = strlen( ls_result-payload ) ).

    " one byte more
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( name = `Red Cross`
                                                               iban = `DE89370400440532013000`
                                                               text = |{ lv_euros }ab| ) ).
    cl_abap_unit_assert=>assert_initial( ls_result-payload ).
    cl_abap_unit_assert=>assert_true( has_message( val   = ls_result
                                                   field = `` ) ).

  ENDMETHOD.

  METHOD epc_version_1.

    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( version   = `001`
                                                                     bic       = `BHBLDEHHXXX`
                                                                     name      = `Franz Mustermann`
                                                                     iban      = `DE71 1102 2033 0123 4567 89`
                                                                     amount    = '12.30'
                                                                     purpose   = `GDDS`
                                                                     reference = `RF18539007547034` ) ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    " the last populated element is not followed by a line feed
    cl_abap_unit_assert=>assert_equals(
        exp = |BCD\n001\n1\nSCT\nBHBLDEHHXXX\nFranz Mustermann\nDE71110220330123456789\nEUR12.30\nGDDS\nRF18539007547034|
        act = ls_result-payload ).

  ENDMETHOD.

  METHOD epc_version_2.

    " version 002 is the default and needs no BIC
    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( name   = `Francois D'Alsace S.A.`
                                                                     iban   = `FR1420041010050500013M02606`
                                                                     amount = '12.30'
                                                                     text   = `Client:Marie Louise La Lune` ) ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_equals(
        exp = |BCD\n002\n1\nSCT\n\nFrancois D'Alsace S.A.\nFR1420041010050500013M02606\nEUR12.30\n\n\nClient:Marie Louise La Lune|
        act = ls_result-payload ).

    " no amount: the payer enters it
    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( name        = `Red Cross`
                                                               iban        = `DE89370400440532013000`
                                                               information = `Thank you` ) ).
    cl_abap_unit_assert=>assert_equals( exp = |BCD\n002\n1\nSCT\n\nRed Cross\nDE89370400440532013000\n\n\n\n\nThank you|
                                        act = ls_result-payload ).

  ENDMETHOD.

  METHOD epc_refused.

    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( version   = `001`
                                                                     iban      = `DE89370400440532013001`
                                                                     amount    = '1000000000.00'
                                                                     purpose   = `GOODS`
                                                                     reference = `RF19539007547034`
                                                                     text      = `Invoice 4711` ) ).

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

    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( name = `A`
                                                               iban = `DE89370400440532013000`
                                                               bic  = `BHBLDE` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `bic` ) ).

    ls_result = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( name = |Line one\nline two|
                                                               iban = `DE89370400440532013000` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `name` ) ).

  ENDMETHOD.

  METHOD swiss_qr_reference.

    " example 1, table 17
    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        VALUE #( iban      = `CH64 3196 1000 0044 2155 7`
                 creditor  = creditor( )
                 amount    = 50
                 currency  = `CHF`
                 debtor    = VALUE #( name        = `Simon Muster`
                                      street      = `Musterstrasse`
                                      building    = `1`
                                      postal_code = `8000`
                                      town        = `Seldwyla`
                                      country     = `CH` )
                 reference = `00 00082 07791 22585 74212 86694`
                 message   = `Payment of travel` ) ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_equals(
        exp = crlf( VALUE #( ( `SPC` ) ( `0200` ) ( `1` ) ( `CH6431961000004421557` )
                             ( `S` ) ( `Max Muster & Soehne (sample company)` ) ( `Musterstrasse` ) ( `123` )
                             ( `8000` ) ( `Seldwyla` ) ( `CH` )
                             ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` )
                             ( `50.00` ) ( `CHF` )
                             ( `S` ) ( `Simon Muster` ) ( `Musterstrasse` ) ( `1` ) ( `8000` ) ( `Seldwyla` ) ( `CH` )
                             ( `QRR` ) ( `000008207791225857421286694` ) ( `Payment of travel` ) ( `EPD` ) ) )
        act = ls_result-payload ).

  ENDMETHOD.

  METHOD swiss_billing_and_procedure.

    " example 2, table 18 - the reference type given
    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        VALUE #( iban             = `CH4431999123000889012`
                 creditor         = creditor( )
                 amount           = '1949.75'
                 debtor           = VALUE #( name        = `Simon Muster`
                                             street      = `Musterstrasse`
                                             building    = `1`
                                             postal_code = `8000`
                                             town        = `Seldwyla`
                                             country     = `CH` )
                 reference_type   = `QRR`
                 reference        = `210000000003139471430009017`
                 message          = `Order from 15.10.2020`
                 bill_information = `//S1/10/1234/11/201021/30/102673386/32/7.7/40/0:30`
                 alternatives     = VALUE #( ( `eBill/B/simon.muster@example.com` ) ) ) ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_equals(
        exp = crlf( VALUE #( ( `SPC` ) ( `0200` ) ( `1` ) ( `CH4431999123000889012` )
                             ( `S` ) ( `Max Muster & Soehne (sample company)` ) ( `Musterstrasse` ) ( `123` )
                             ( `8000` ) ( `Seldwyla` ) ( `CH` )
                             ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` )
                             ( `1949.75` ) ( `CHF` )
                             ( `S` ) ( `Simon Muster` ) ( `Musterstrasse` ) ( `1` ) ( `8000` ) ( `Seldwyla` ) ( `CH` )
                             ( `QRR` ) ( `210000000003139471430009017` ) ( `Order from 15.10.2020` ) ( `EPD` )
                             ( `//S1/10/1234/11/201021/30/102673386/32/7.7/40/0:30` )
                             ( `eBill/B/simon.muster@example.com` ) ) )
        act = ls_result-payload ).

  ENDMETHOD.

  METHOD swiss_donation.

    " example 3, table 19: no amount, no debtor, no reference
    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        VALUE #( iban     = `CH52 0483 5012 3456 7100 0`
                 creditor = VALUE #( name        = `Muster Stiftung (sample foundation)`
                                     street      = `P.O. box`
                                     postal_code = `3001`
                                     town        = `Bern`
                                     country     = `CH` ) ) ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_equals(
        exp = crlf( VALUE #( ( `SPC` ) ( `0200` ) ( `1` ) ( `CH5204835012345671000` )
                             ( `S` ) ( `Muster Stiftung (sample foundation)` ) ( `P.O. box` ) ( `` )
                             ( `3001` ) ( `Bern` ) ( `CH` )
                             ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` )
                             ( `` ) ( `CHF` )
                             ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` )
                             ( `NON` ) ( `` ) ( `` ) ( `EPD` ) ) )
        act = ls_result-payload ).

  ENDMETHOD.

  METHOD swiss_creditor_reference.

    " example 5, table 21: a creditor in Liechtenstein, a creditor reference
    DATA(ls_creditor) = creditor( ).
    ls_creditor-postal_code = `9490`.
    ls_creditor-town        = `Vaduz`.
    ls_creditor-country     = `LI`.
    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        VALUE #( iban      = `CH5800791123000889012`
                 creditor  = ls_creditor
                 amount    = '199.95'
                 debtor    = VALUE #( name        = `Sarah Beispiel`
                                      street      = `Musterstrasse`
                                      building    = `1`
                                      postal_code = `8000`
                                      town        = `Seldwyla`
                                      country     = `CH` )
                 reference = `RF18 5390 0754 7034` ) ).

    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_equals(
        exp = crlf( VALUE #( ( `SPC` ) ( `0200` ) ( `1` ) ( `CH5800791123000889012` )
                             ( `S` ) ( `Max Muster & Soehne (sample company)` ) ( `Musterstrasse` ) ( `123` )
                             ( `9490` ) ( `Vaduz` ) ( `LI` )
                             ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` ) ( `` )
                             ( `199.95` ) ( `CHF` )
                             ( `S` ) ( `Sarah Beispiel` ) ( `Musterstrasse` ) ( `1` ) ( `8000` ) ( `Seldwyla` ) ( `CH` )
                             ( `SCOR` ) ( `RF18539007547034` ) ( `` ) ( `EPD` ) ) )
        act = ls_result-payload ).

    " in EUR: an IBAN with a creditor reference is fine
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( VALUE #( iban      = `CH5800791123000889012`
                                                                 creditor  = creditor( )
                                                                 currency  = `EUR`
                                                                 reference = `RF18539007547034` ) ).
    cl_abap_unit_assert=>assert_initial( ls_result-messages ).

  ENDMETHOD.

  METHOD swiss_guideline_bad_rf.

    " example 4, table 20 of the guideline prints RF720191230100405JSH0438 -
    " its check digits do not fit (modulo 97 gives 49, not 1), so it is
    " refused; RF24 would fit
    cl_abap_unit_assert=>assert_false(
        /z2ui5/cl_cci_payment_qr=>creditor_reference_valid( `RF720191230100405JSH0438` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `RF240191230100405JSH0438`
                                        act = /z2ui5/cl_cci_payment_qr=>creditor_reference( `0191230100405JSH0438` ) ).

    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>swiss_payload( VALUE #( iban      = `CH5800791123000889012`
                                                                       creditor  = creditor( )
                                                                       reference = `RF720191230100405JSH0438` ) ).
    cl_abap_unit_assert=>assert_initial( ls_result-payload ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference` ) ).

  ENDMETHOD.

  METHOD swiss_account_and_reference.

    " a QR-IBAN with a creditor reference
    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>swiss_payload( VALUE #( iban           = `CH4431999123000889012`
                                                                       creditor       = creditor( )
                                                                       reference_type = `SCOR`
                                                                       reference      = `RF18539007547034` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference_type` ) ).

    " a QR reference with an IBAN
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( VALUE #( iban           = `CH5800791123000889012`
                                                                 creditor       = creditor( )
                                                                 reference_type = `QRR`
                                                                 reference      = `210000000003139471430009017` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference_type` ) ).

    " a QR-IBAN in EUR (2.4: CHF only), a QR reference that does not fit
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( VALUE #( iban      = `CH4431999123000889012`
                                                                 creditor  = creditor( )
                                                                 currency  = `EUR`
                                                                 reference = `210000000003139471430009018` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `currency` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference` ) ).

    " a German IBAN, a currency that is not allowed, NON with a reference
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( VALUE #( iban           = `DE89370400440532013000`
                                                                 creditor       = creditor( )
                                                                 currency       = `USD`
                                                                 reference_type = `NON`
                                                                 reference      = `4711` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `iban` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `currency` ) ).
    cl_abap_unit_assert=>assert_true( has_message( val    = ls_result
                                                   field  = `reference` ) ).
    cl_abap_unit_assert=>assert_initial( ls_result-payload ).

  ENDMETHOD.

  METHOD swiss_address_and_texts.

    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>swiss_payload(
        VALUE #( iban             = `CH5800791123000889012`
                 creditor         = VALUE #( name    = `Muster AG`
                                             country = `Switzerland` )
                 debtor           = VALUE #( name = `Sarah Beispiel` )
                 amount           = '-1.00'
                 message          = repeat( val = `x`
                                            occ = 100 )
                 bill_information = repeat( val = `y`
                                            occ = 41 )
                 alternatives     = VALUE #( ( `a` ) ( `b` ) ( `c` ) ) ) ).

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
    DATA(ls_swiss) = VALUE /z2ui5/cl_cci_payment_qr=>ty_s_swiss(
        iban     = `CH5800791123000889012`
        creditor = VALUE #( name        = |M{ char( '00FC' ) }ller { char( '0218' ) }tefan|
                            postal_code = `8000`
                            town        = |Z{ char( '00FC' ) }rich|
                            country     = `CH` )
        amount   = 50
        currency = `EUR`
        message  = |{ char( '20AC' ) } 50 for { char( '0141' ) }{ char( '00F3' ) }d{ char( '017A' ) }| ).
    DATA(ls_result) = /z2ui5/cl_cci_payment_qr=>swiss_payload( ls_swiss ).
    cl_abap_unit_assert=>assert_initial( ls_result-messages ).
    cl_abap_unit_assert=>assert_not_initial( ls_result-payload ).

    " Cyrillic, a Greek letter, an emoji: not
    ls_swiss-creditor-name = |Ivan { char( '0416' ) }ukov|.
    ls_swiss-creditor-town = |{ char( '03A9' ) }mega|.
    ls_swiss-message = |Thanks { char( 'D83D' ) }{ char( 'DE00' ) }|.
    ls_result = /z2ui5/cl_cci_payment_qr=>swiss_payload( ls_swiss ).
    cl_abap_unit_assert=>assert_initial( ls_result-payload ).
    cl_abap_unit_assert=>assert_equals( exp = `Only Latin characters - not U+0416`
                                        act = ls_result-messages[ field = `creditor-name` ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `Only Latin characters - not U+03A9`
                                        act = ls_result-messages[ field = `creditor-town` ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `Only Latin characters - not U+D83D U+DE00`
                                        act = ls_result-messages[ field = `message` ]-text ).

    " the EPC QR code takes all of UTF-8
    DATA(ls_epc) = /z2ui5/cl_cci_payment_qr=>epc_payload( VALUE #( name = |Ivan { char( '0416' ) }ukov|
                                                                  iban = `DE89370400440532013000` ) ).
    cl_abap_unit_assert=>assert_initial( ls_epc-messages ).

  ENDMETHOD.

ENDCLASS.
