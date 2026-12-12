"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - DiffView demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_46</em>
"!
"! Two things a purchasing department compares. The general terms of
"! purchase in four versions: pick two and see what changed between them -
"! side by side or inline, around the changes or the whole text. The lines
"! the newer version adds and deletes come back into ABAP.
"!
"! And a change in a transport: a unified diff of two source files, made
"! elsewhere and handed over as it is.
"!
"! The company, the terms and the code are made up.
CLASS /z2ui5/cl_cci_sample_46 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_version,
        key  TYPE string,
        text TYPE string,
      END OF ty_s_version.
    TYPES ty_t_version TYPE STANDARD TABLE OF ty_s_version WITH DEFAULT KEY.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_version   TYPE ty_t_version.
    DATA old_key     TYPE string.
    DATA new_key     TYPE string.
    DATA old_text    TYPE string.
    DATA new_text    TYPE string.
    DATA old_name    TYPE string.
    DATA new_name    TYPE string.
    DATA layout      TYPE string.
    DATA whole       TYPE abap_bool.
    DATA context     TYPE i.
    DATA added       TYPE i.
    DATA deleted     TYPE i.
    DATA source      TYPE string.
    DATA patch       TYPE string.

  PROTECTED SECTION.
    TYPES:
      BEGIN OF ty_s_terms,
        key  TYPE string,
        name TYPE string,
        text TYPE string,
      END OF ty_s_terms.
    TYPES ty_t_terms TYPE STANDARD TABLE OF ty_s_terms WITH DEFAULT KEY.

    DATA client  TYPE REF TO /z2ui5/if_client.
    " the four versions of the terms - not bound, so not PUBLIC
    DATA t_terms TYPE ty_t_terms.

    METHODS view_display.
    METHODS on_event.
    METHODS terms_build.
    METHODS patch_build.
    "! the two versions picked into old_text and new_text
    METHODS compare.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_46 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      terms_build( ).
      patch_build( ).
      old_key = `V3`.
      new_key = `V4`.
      layout  = /z2ui5/cl_cci_diff_view=>cs_layout-side_by_side.
      source  = `TERMS`.
      compare( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.
      WHEN `COMPARE`.
        compare( ).
      WHEN `SOURCE`.
        view_display( ).
    ENDCASE.

  ENDMETHOD.

  METHOD compare.

    DATA temp1 TYPE /z2ui5/cl_cci_sample_46=>ty_s_terms.
    DATA temp2 TYPE /z2ui5/cl_cci_sample_46=>ty_s_terms.
    DATA ls_old LIKE temp1.
    DATA temp3 TYPE /z2ui5/cl_cci_sample_46=>ty_s_terms.
    DATA temp4 TYPE /z2ui5/cl_cci_sample_46=>ty_s_terms.
    DATA ls_new LIKE temp3.
    CLEAR temp1.
    READ TABLE t_terms INTO temp2 WITH KEY key = old_key.
    IF sy-subrc = 0.
      temp1 = temp2.
    ENDIF.
    ls_old = temp1.
    CLEAR temp3.
    READ TABLE t_terms INTO temp4 WITH KEY key = new_key.
    IF sy-subrc = 0.
      temp3 = temp4.
    ENDIF.
    ls_new = temp3.
    old_text = ls_old-text.
    new_text = ls_new-text.
    old_name = ls_old-name.
    new_name = ls_new-name.
    IF whole = abap_true.
      context = -1.
    ELSE.
      context = 3.
    ENDIF.

  ENDMETHOD.

  METHOD terms_build.

    DATA lv_head TYPE string.
    DATA lv_v1 TYPE string.
    DATA lv_v2 TYPE string.
    DATA lv_v3 TYPE string.
    DATA lv_v4 TYPE string.
    DATA temp5 TYPE /z2ui5/cl_cci_sample_46=>ty_t_terms.
    DATA temp6 LIKE LINE OF temp5.
    DATA temp7 TYPE /z2ui5/cl_cci_sample_46=>ty_t_version.
    DATA ls_terms LIKE LINE OF t_terms.
      DATA temp8 LIKE LINE OF temp7.
    lv_head = |General Terms of Purchase - Nordhafen Logistik GmbH\n\n|.

    lv_v1 = lv_head
      && |1. Scope\n|
      && |These terms apply to all purchase orders of Nordhafen Logistik GmbH.\n|
      && |Terms of the supplier apply only if we agree to them in writing.\n\n|
      && |2. Prices and payment\n|
      && |Prices are fixed and include packaging.\n|
      && |Invoices are paid within 30 days net.\n\n|
      && |3. Delivery\n|
      && |Delivery is made ex works.\n|
      && |The supplier informs us at once of any delay.\n\n|
      && |4. Warranty\n|
      && |The warranty period is 12 months from delivery.\n\n|
      && |5. Place of jurisdiction\n|
      && |The place of jurisdiction is the seat of the supplier.\n|.

    lv_v2 = replace( val  = lv_v1
                           sub  = |Invoices are paid within 30 days net.|
                           with = |Invoices are paid within 14 days with 2% discount or within 30 days net.| ).

    lv_v3 = replace( val  = lv_v2
                           sub  = |Delivery is made ex works.\n|
                           with = |Delivery is made DDP to the receiving point named in the order (Incoterms 2020).\n|
                               && |Partial deliveries need our consent.\n| ).
    lv_v3 = replace( val  = lv_v3
                     sub  = |The warranty period is 12 months from delivery.|
                     with = |The warranty period is 24 months from delivery.| ).

    lv_v4 = replace( val  = lv_v3
                           sub  = |The place of jurisdiction is the seat of the supplier.|
                           with = |The place of jurisdiction is Hamburg. German law applies; the UN Convention on Contracts for the International Sale of Goods does not.| ).
    lv_v4 = replace( val  = lv_v4
                     sub  = |Prices are fixed and include packaging.\n|
                     with = |Prices are fixed and include packaging and freight.\n| ).
    lv_v4 = lv_v4
      && |\n6. Supplier code of conduct\n|
      && |The supplier accepts our code of conduct, in the version of the order date.\n|.

    CLEAR temp5.
    temp6-key = `V1`.
    temp6-name = `Version 1 - 2019-03-01`.
    temp6-text = lv_v1.
    INSERT temp6 INTO TABLE temp5.
    temp6-key = `V2`.
    temp6-name = `Version 2 - 2021-07-15`.
    temp6-text = lv_v2.
    INSERT temp6 INTO TABLE temp5.
    temp6-key = `V3`.
    temp6-name = `Version 3 - 2023-01-01`.
    temp6-text = lv_v3.
    INSERT temp6 INTO TABLE temp5.
    temp6-key = `V4`.
    temp6-name = `Version 4 - 2025-10-01`.
    temp6-text = lv_v4.
    INSERT temp6 INTO TABLE temp5.
    t_terms = temp5.

    CLEAR temp7.
    LOOP AT t_terms INTO ls_terms.
      temp8-key = ls_terms-key.
      temp8-text = ls_terms-name.
      INSERT temp8 INTO TABLE temp7.
    ENDLOOP.
    t_version = temp7.

  ENDMETHOD.

  METHOD patch_build.

    patch = |diff --git a/src/zcl_price_rule.clas.abap b/src/zcl_price_rule.clas.abap\n|
         && |--- a/src/zcl_price_rule.clas.abap\n|
         && |+++ b/src/zcl_price_rule.clas.abap\n|
         && |@@ -12,9 +12,12 @@ CLASS zcl_price_rule IMPLEMENTATION.\n|
         && |   METHOD discount.\n|
         && | \n|
         && |-    IF quantity >= 100.\n|
         && |-      result = 5.\n|
         && |+    IF quantity >= 500.\n|
         && |+      result = 8.\n|
         && |+    ELSEIF quantity >= 100.\n|
         && |+      result = 5.\n|
         && |     ELSEIF quantity >= 50.\n|
         && |       result = 2.\n|
         && |     ENDIF.\n|
         && |+    result = nmin( val1 = result val2 = max_discount ).\n|
         && | \n|
         && |   ENDMETHOD.\n|
         && |diff --git a/src/zcl_price_rule.clas.testclasses.abap b/src/zcl_price_rule.clas.testclasses.abap\n|
         && |--- a/src/zcl_price_rule.clas.testclasses.abap\n|
         && |+++ b/src/zcl_price_rule.clas.testclasses.abap\n|
         && |@@ -20,4 +20,9 @@ CLASS ltcl_discount IMPLEMENTATION.\n|
         && |     cl_abap_unit_assert=>assert_equals( act = cut->discount( 100 ) exp = 5 ).\n|
         && |   ENDMETHOD.\n|
         && | \n|
         && |+  METHOD large_order.\n|
         && |+    cl_abap_unit_assert=>assert_equals( act = cut->discount( 500 ) exp = 8 ).\n|
         && |+  ENDMETHOD.\n|
         && |+\n|
         && | ENDCLASS.\n|.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA sources TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA layouts TYPE REF TO /z2ui5/cl_ui5_view_builder.
      DATA pick TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = `xmlns:core`
              v = `sap.ui.core` ).

    /z2ui5/cl_cci=>xmlns( root ).

    page = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - DiffView` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    sources = bar->ele( `SegmentedButton`
        )->a( n = `width`
              v = `20rem`
        )->a( n = `selectedKey`
              v = client->_bind( source )
        )->a( n = `selectionChange`
              v = client->_event( `SOURCE` )
        )->a( n = `class`
              v = `sapUiSmallMarginEnd`
        )->ele( `items` ).
    sources->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = `TERMS`
        )->a( n = `text`
              v = `Terms of purchase` ).
    sources->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = `PATCH`
        )->a( n = `text`
              v = `Transport` ).

    layouts = bar->ele( `SegmentedButton`
        )->a( n = `width`
              v = `14rem`
        )->a( n = `selectedKey`
              v = client->_bind( layout )
        )->ele( `items` ).
    layouts->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = /z2ui5/cl_cci_diff_view=>cs_layout-side_by_side
        )->a( n = `text`
              v = `Side by side` ).
    layouts->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = /z2ui5/cl_cci_diff_view=>cs_layout-inline
        )->a( n = `text`
              v = `Inline` ).

    IF source = `PATCH`.

      box->tag( `Text`
          )->a( n = `text`
                v = `A change of a price rule and its unit test, as a transport comparison hands it over:`
          )->a( n = `class`
                v = `sapUiSmallMarginBottom` ).

      /z2ui5/cl_cci_diff_view=>render( view   = box
                                      diff   = client->_bind( patch )
                                      layout = client->_bind( layout ) ).

    ELSE.

      pick = box->ele( `HBox`
          )->a( n = `alignItems`
                v = `Center`
          )->a( n = `wrap`
                v = `Wrap`
          )->a( n = `class`
                v = `sapUiSmallMarginBottom` ).

      pick->tag( `Label`
          )->a( n = `text`
                v = `Compare`
          )->a( n = `class`
                v = `sapUiTinyMarginEnd` ).
      pick->ele( `Select`
          )->a( n = `selectedKey`
                v = client->_bind( old_key )
          )->a( n = `items`
                v = client->_bind( t_version )
          )->a( n = `change`
                v = client->_event( `COMPARE` )
          )->ele( `items`
              )->tag( n  = `Item`
                      ns = `core`
                  )->a( n = `key`
                        v = `{KEY}`
                  )->a( n = `text`
                        v = `{TEXT}` ).
      pick->tag( `Label`
          )->a( n = `text`
                v = `with`
          )->a( n = `class`
                v = `sapUiTinyMarginBegin sapUiTinyMarginEnd` ).
      pick->ele( `Select`
          )->a( n = `selectedKey`
                v = client->_bind( new_key )
          )->a( n = `items`
                v = client->_bind( t_version )
          )->a( n = `change`
                v = client->_event( `COMPARE` )
          )->ele( `items`
              )->tag( n  = `Item`
                      ns = `core`
                  )->a( n = `key`
                        v = `{KEY}`
                  )->a( n = `text`
                        v = `{TEXT}` ).
      pick->tag( `CheckBox`
          )->a( n = `text`
                v = `Whole text`
          )->a( n = `selected`
                v = client->_bind( whole )
          )->a( n = `select`
                v = client->_event( `COMPARE` )
          )->a( n = `class`
                v = `sapUiSmallMarginBegin` ).
      pick->tag( `ObjectStatus`
          )->a( n = `text`
                v = |{ client->_bind( added ) } lines added|
          )->a( n = `state`
                v = `Success`
          )->a( n = `class`
                v = `sapUiSmallMarginBegin` ).
      pick->tag( `ObjectStatus`
          )->a( n = `text`
                v = |{ client->_bind( deleted ) } deleted|
          )->a( n = `state`
                v = `Error`
          )->a( n = `class`
                v = `sapUiSmallMarginBegin` ).

      /z2ui5/cl_cci_diff_view=>render( view     = box
                                      oldvalue = client->_bind( old_text )
                                      newvalue = client->_bind( new_text )
                                      oldname  = client->_bind( old_name )
                                      newname  = client->_bind( new_name )
                                      layout   = client->_bind( layout )
                                      context  = client->_bind( context )
                                      added    = client->_bind( added )
                                      deleted  = client->_bind( deleted ) ).

    ENDIF.

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
