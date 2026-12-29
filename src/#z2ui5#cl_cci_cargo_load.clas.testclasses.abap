CLASS ltcl_cargo DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    "! a floor of 10 x 5 cells that carries 1000
    CONSTANTS c_width   TYPE i VALUE 10.
    CONSTANTS c_depth   TYPE i VALUE 5.
    CONSTANTS c_payload TYPE /z2ui5/cl_cci_cargo_load=>ty_number VALUE 1000.

    "! a loaded item of 3 x 2 cells that weighs 100
    METHODS item
      IMPORTING
        key           TYPE string
        x             TYPE i DEFAULT 0
        y             TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.

    METHODS reason
      IMPORTING
        items         TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item
        item          TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item
        levels        TYPE i DEFAULT 2
      RETURNING
        VALUE(result) TYPE string.

    METHODS inside_and_free FOR TESTING.
    METHODS dock_is_not_in_the_way FOR TESTING.
    METHODS payload_counts_the_load FOR TESTING.
    METHODS carried_fully_and_alone FOR TESTING.
    METHODS not_too_high FOR TESTING.
    METHODS covered_stays FOR TESTING.
    METHODS balance_of_a_load FOR TESTING.
    METHODS balance_of_nothing FOR TESTING.
    METHODS plan_from_the_front FOR TESTING.
    METHODS plan_turns_an_item FOR TESTING.
    METHODS plan_balanced FOR TESTING.
    METHODS plan_leaves_what_is_too_heavy FOR TESTING.

ENDCLASS.


CLASS ltcl_cargo IMPLEMENTATION.

  METHOD item.

    CLEAR result.
    result-key = key.
    result-x = x.
    result-y = y.
    result-width = 3.
    result-depth = 2.
    result-height = 2.
    result-weight = 100.
    result-loaded = abap_true.

  ENDMETHOD.

  METHOD reason.

    result = /z2ui5/cl_cci_cargo_load=>refusal( items      = items
                                               item       = item
                                               floorwidth = c_width
                                               floordepth = c_depth
                                               payload    = c_payload
                                               levels     = levels ).

  ENDMETHOD.

  METHOD inside_and_free.

    DATA temp1 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA lt_item LIKE temp1.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_item.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_item.
    DATA temp6 LIKE sy-tabix.
    CLEAR temp1.
    INSERT item( `A` ) INTO TABLE temp1.
    INSERT item( key = `B`
x = 3 ) INTO TABLE temp1.
    lt_item = temp1.

    temp4 = sy-tabix.
    READ TABLE lt_item INDEX 2 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = <temp3> ) ).
    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = item( key = `B`
                                                               x   = 7
                                                               y   = 3 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-outside
                                        act = reason( items = lt_item
                                                      item  = item( key = `B`
                                                                    x   = 8 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-outside
                                        act = reason( items = lt_item
                                                      item  = item( key = `B`
                                                                    x   = 3
                                                                    y   = 4 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-outside
                                        act = reason( items = lt_item
                                                      item  = item( key = `B`
                                                                    x   = -1 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-occupied
                                        act = reason( items = lt_item
                                                      item  = item( key = `B`
                                                                    x   = 2
                                                                    y   = 1 ) ) ).
    " its own row is not in its way
    temp6 = sy-tabix.
    READ TABLE lt_item INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = <temp5> ) ).

  ENDMETHOD.

  METHOD dock_is_not_in_the_way.

    DATA temp7 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA lt_item LIKE temp7.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_item.
    DATA temp10 LIKE sy-tabix.
    CLEAR temp7.
    INSERT item( `A` ) INTO TABLE temp7.
    INSERT item( key = `B`
x = 5 ) INTO TABLE temp7.
    lt_item = temp7.
    temp10 = sy-tabix.
    READ TABLE lt_item INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp9>-loaded = abap_false.

    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = item( `B` ) ) ).

  ENDMETHOD.

  METHOD payload_counts_the_load.

    DATA temp11 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA lt_item LIKE temp11.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_item.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_item.
    DATA temp16 LIKE sy-tabix.
    FIELD-SYMBOLS <temp17> LIKE LINE OF lt_item.
    DATA temp18 LIKE sy-tabix.
    DATA ls_new TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
    CLEAR temp11.
    INSERT item( `A` ) INTO TABLE temp11.
    INSERT item( key = `B`
x = 3 ) INTO TABLE temp11.
    INSERT item( `C` ) INTO TABLE temp11.
    lt_item = temp11.
    temp14 = sy-tabix.
    READ TABLE lt_item INDEX 1 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp13>-weight = 600.
    temp16 = sy-tabix.
    READ TABLE lt_item INDEX 2 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp15>-weight = 300.
    temp18 = sy-tabix.
    READ TABLE lt_item INDEX 3 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp17>-loaded = abap_false.

    ls_new = item( key = `C`
                         x   = 6 ).
    ls_new-weight = 200.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-payload
                                        act = reason( items = lt_item
                                                      item  = ls_new ) ).
    " a floor without a payload carries anything
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_cargo_load=>refusal( items      = lt_item
                                                                           item       = ls_new
                                                                           floorwidth = c_width
                                                                           floordepth = c_depth ) ).
    ls_new-weight = 100.
    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = ls_new ) ).

  ENDMETHOD.

  METHOD carried_fully_and_alone.

    DATA temp19 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA lt_item LIKE temp19.
    FIELD-SYMBOLS <temp21> LIKE LINE OF lt_item.
    DATA temp22 LIKE sy-tabix.
    FIELD-SYMBOLS <temp23> LIKE LINE OF lt_item.
    DATA temp24 LIKE sy-tabix.
    DATA ls_new TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
    CLEAR temp19.
    INSERT item( `A` ) INTO TABLE temp19.
    INSERT item( key = `B`
x = 3 ) INTO TABLE temp19.
    INSERT item( key = `C`
x = 6 ) INTO TABLE temp19.
    INSERT item( key = `D`
x = 6 ) INTO TABLE temp19.
    lt_item = temp19.
    temp22 = sy-tabix.
    READ TABLE lt_item INDEX 2 ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp21>-width = 2.
    temp24 = sy-tabix.
    READ TABLE lt_item INDEX 4 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp23>-on = `C`.

    ls_new = item( `E` ).
    ls_new-on = `A`.
    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = ls_new ) ).

    " not at the place of the item below
    ls_new-x = 1.
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-support
                                        act = reason( items = lt_item
                                                      item  = ls_new ) ).

    " the item below is smaller
    ls_new-x = 3.
    ls_new-on = `B`.
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-support
                                        act = reason( items = lt_item
                                                      item  = ls_new ) ).

    " it already carries one
    ls_new-x = 6.
    ls_new-on = `C`.
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-support
                                        act = reason( items = lt_item
                                                      item  = ls_new ) ).

    " it is not there
    ls_new-on = `Z`.
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-support
                                        act = reason( items = lt_item
                                                      item  = ls_new ) ).

  ENDMETHOD.

  METHOD not_too_high.

    DATA temp25 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA lt_item LIKE temp25.
    FIELD-SYMBOLS <temp27> LIKE LINE OF lt_item.
    DATA temp28 LIKE sy-tabix.
    DATA ls_new TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
    CLEAR temp25.
    INSERT item( `A` ) INTO TABLE temp25.
    INSERT item( `B` ) INTO TABLE temp25.
    lt_item = temp25.
    temp28 = sy-tabix.
    READ TABLE lt_item INDEX 2 ASSIGNING <temp27>.
    sy-tabix = temp28.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp27>-on = `A`.

    ls_new = item( `C` ).
    ls_new-on = `B`.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-support
                                        act = reason( items = lt_item
                                                      item  = ls_new ) ).
    cl_abap_unit_assert=>assert_initial( reason( items  = lt_item
                                                 item   = ls_new
                                                 levels = 3 ) ).

  ENDMETHOD.

  METHOD covered_stays.

    DATA temp29 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA lt_item LIKE temp29.
    FIELD-SYMBOLS <temp31> LIKE LINE OF lt_item.
    DATA temp32 LIKE sy-tabix.
    CLEAR temp29.
    INSERT item( `A` ) INTO TABLE temp29.
    INSERT item( `B` ) INTO TABLE temp29.
    lt_item = temp29.
    temp32 = sy-tabix.
    READ TABLE lt_item INDEX 2 ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp31>-on = `A`.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-covered
                                        act = reason( items = lt_item
                                                      item  = item( key = `A`
                                                                    x   = 5 ) ) ).
    " the one on top may go
    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = item( key = `B`
                                                               x   = 5 ) ) ).

  ENDMETHOD.

  METHOD balance_of_a_load.

    DATA temp33 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA lt_item LIKE temp33.
    FIELD-SYMBOLS <temp35> LIKE LINE OF lt_item.
    DATA temp36 LIKE sy-tabix.
    FIELD-SYMBOLS <temp37> LIKE LINE OF lt_item.
    DATA temp38 LIKE sy-tabix.
    FIELD-SYMBOLS <temp39> LIKE LINE OF lt_item.
    DATA temp40 LIKE sy-tabix.
    FIELD-SYMBOLS <temp41> LIKE LINE OF lt_item.
    DATA temp42 LIKE sy-tabix.
    DATA temp43 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_balance.
    CLEAR temp33.
    INSERT item( `A` ) INTO TABLE temp33.
    INSERT item( key = `B`
x = 7
y = 3 ) INTO TABLE temp33.
    INSERT item( `C` ) INTO TABLE temp33.
    INSERT item( `D` ) INTO TABLE temp33.
    lt_item = temp33.
    temp36 = sy-tabix.
    READ TABLE lt_item INDEX 1 ASSIGNING <temp35>.
    sy-tabix = temp36.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp35>-weight = 300.
    temp38 = sy-tabix.
    READ TABLE lt_item INDEX 3 ASSIGNING <temp37>.
    sy-tabix = temp38.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp37>-on = `A`.
    temp40 = sy-tabix.
    READ TABLE lt_item INDEX 4 ASSIGNING <temp39>.
    sy-tabix = temp40.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp39>-loaded = abap_false.
    temp42 = sy-tabix.
    READ TABLE lt_item INDEX 4 ASSIGNING <temp41>.
    sy-tabix = temp42.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp41>-weight = 999.

    " moment along: 300 * 1.5 + 100 * 8.5 + 100 * 1.5 = 1450
    CLEAR temp43.
    temp43-count = 3.
    temp43-weight = 500.
    temp43-front = 355.
    temp43-rear = 145.
    temp43-x = '2.9'.
    temp43-y = '1.6'.
    temp43-fill = 24.
    cl_abap_unit_assert=>assert_equals(
        exp = temp43
        act = /z2ui5/cl_cci_cargo_load=>balance( items      = lt_item
                                                floorwidth = c_width
                                                floordepth = c_depth ) ).

  ENDMETHOD.

  METHOD balance_of_nothing.

    " the centre of an empty floor is its middle
    DATA temp44 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_balance.
    DATA temp1 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    CLEAR temp44.
    temp44-x = 5.
    temp44-y = '2.5'.
    CLEAR temp1.
    cl_abap_unit_assert=>assert_equals(
        exp = temp44
        act = /z2ui5/cl_cci_cargo_load=>balance( items      = temp1
                                                floorwidth = c_width
                                                floordepth = c_depth ) ).

  ENDMETHOD.

  METHOD plan_from_the_front.

    DATA temp45 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA lt_item LIKE temp45.
    FIELD-SYMBOLS <temp47> LIKE LINE OF lt_item.
    DATA temp48 LIKE sy-tabix.
    FIELD-SYMBOLS <temp49> LIKE LINE OF lt_item.
    DATA temp50 LIKE sy-tabix.
    FIELD-SYMBOLS <temp51> LIKE LINE OF lt_item.
    DATA temp52 LIKE sy-tabix.
    DATA lt_plan TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    FIELD-SYMBOLS <temp53> LIKE LINE OF lt_item.
    DATA temp54 LIKE sy-tabix.
    FIELD-SYMBOLS <temp2> LIKE LINE OF lt_plan.
    DATA temp3 LIKE sy-tabix.
    FIELD-SYMBOLS <temp55> LIKE LINE OF lt_plan.
    DATA temp56 LIKE sy-tabix.
    FIELD-SYMBOLS <temp57> LIKE LINE OF lt_plan.
    DATA temp58 LIKE sy-tabix.
    FIELD-SYMBOLS <temp59> LIKE LINE OF lt_plan.
    DATA temp60 LIKE sy-tabix.
    CLEAR temp45.
    INSERT item( key = `A`
x = 3 ) INTO TABLE temp45.
    INSERT item( `B` ) INTO TABLE temp45.
    INSERT item( `C` ) INTO TABLE temp45.
    INSERT item( `D` ) INTO TABLE temp45.
    lt_item = temp45.
    temp48 = sy-tabix.
    READ TABLE lt_item INDEX 2 ASSIGNING <temp47>.
    sy-tabix = temp48.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp47>-loaded = abap_false.
    temp50 = sy-tabix.
    READ TABLE lt_item INDEX 3 ASSIGNING <temp49>.
    sy-tabix = temp50.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp49>-loaded = abap_false.
    temp52 = sy-tabix.
    READ TABLE lt_item INDEX 4 ASSIGNING <temp51>.
    sy-tabix = temp52.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp51>-loaded = abap_false.

    lt_plan = /z2ui5/cl_cci_cargo_load=>plan( items      = lt_item
                                                   floorwidth = c_width
                                                   floordepth = c_depth ).

    " what is loaded stays, the others fill the floor from the front
    temp54 = sy-tabix.
    READ TABLE lt_item INDEX 1 ASSIGNING <temp53>.
    sy-tabix = temp54.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp3 = sy-tabix.
    READ TABLE lt_plan INDEX 1 ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = <temp53>
                                        act = <temp2> ).
    temp56 = sy-tabix.
    READ TABLE lt_plan INDEX 2 ASSIGNING <temp55>.
    sy-tabix = temp56.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = item( `B` )
                                        act = <temp55> ).
    temp58 = sy-tabix.
    READ TABLE lt_plan INDEX 3 ASSIGNING <temp57>.
    sy-tabix = temp58.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = item( key = `C`
                                                    y   = 2 )
                                        act = <temp57> ).
    temp60 = sy-tabix.
    READ TABLE lt_plan INDEX 4 ASSIGNING <temp59>.
    sy-tabix = temp60.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = item( key = `D`
                                                    x   = 3
                                                    y   = 2 )
                                        act = <temp59> ).

  ENDMETHOD.

  METHOD plan_turns_an_item.

    " 5 x 1 goes across a floor of 4 x 5 only
    DATA temp61 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA temp62 LIKE LINE OF temp61.
    DATA lt_item LIKE temp61.
    DATA lt_plan TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA temp63 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
    FIELD-SYMBOLS <temp4> LIKE LINE OF lt_plan.
    DATA temp5 LIKE sy-tabix.
    CLEAR temp61.
    temp62-key = `L`.
    temp62-width = 5.
    temp62-depth = 1.
    temp62-weight = 10.
    INSERT temp62 INTO TABLE temp61.
    lt_item = temp61.

    lt_plan = /z2ui5/cl_cci_cargo_load=>plan( items      = lt_item
                                                   floorwidth = 4
                                                   floordepth = 5 ).

    CLEAR temp63.
    temp63-key = `L`.
    temp63-width = 1.
    temp63-depth = 5.
    temp63-weight = 10.
    temp63-loaded = abap_true.
    temp5 = sy-tabix.
    READ TABLE lt_plan INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = temp63
        act = <temp4> ).

  ENDMETHOD.

  METHOD plan_balanced.

    DATA temp64 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA temp65 LIKE LINE OF temp64.
    DATA lt_item LIKE temp64.
    DATA lt_plan TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    FIELD-SYMBOLS <temp66> LIKE LINE OF lt_plan.
    DATA temp67 LIKE sy-tabix.
    FIELD-SYMBOLS <temp68> LIKE LINE OF lt_plan.
    DATA temp69 LIKE sy-tabix.
    FIELD-SYMBOLS <temp70> LIKE LINE OF lt_plan.
    DATA temp71 LIKE sy-tabix.
    FIELD-SYMBOLS <temp72> LIKE LINE OF lt_plan.
    DATA temp73 LIKE sy-tabix.
    FIELD-SYMBOLS <temp74> LIKE LINE OF lt_plan.
    DATA temp75 LIKE sy-tabix.
    CLEAR temp64.
    temp65-key = `LIGHT`.
    temp65-width = 2.
    temp65-depth = 1.
    temp65-weight = 10.
    INSERT temp65 INTO TABLE temp64.
    temp65-key = `HEAVY`.
    temp65-width = 2.
    temp65-depth = 1.
    temp65-weight = 500.
    INSERT temp65 INTO TABLE temp64.
    lt_item = temp64.

    lt_plan = /z2ui5/cl_cci_cargo_load=>plan( items      = lt_item
                                                   floorwidth = c_width
                                                   floordepth = c_depth
                                                   strategy   = /z2ui5/cl_cci_cargo_load=>cs_strategy-balanced ).

    " the heavy one takes the middle of the floor, in the order of the table
    temp67 = sy-tabix.
    READ TABLE lt_plan INDEX 2 ASSIGNING <temp66>.
    sy-tabix = temp67.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `HEAVY`
                                        act = <temp66>-key ).
    temp69 = sy-tabix.
    READ TABLE lt_plan INDEX 2 ASSIGNING <temp68>.
    sy-tabix = temp69.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = <temp68>-x ).
    temp71 = sy-tabix.
    READ TABLE lt_plan INDEX 2 ASSIGNING <temp70>.
    sy-tabix = temp71.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp70>-y ).
    temp73 = sy-tabix.
    READ TABLE lt_plan INDEX 1 ASSIGNING <temp72>.
    sy-tabix = temp73.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = <temp72>-loaded ).
    temp75 = sy-tabix.
    READ TABLE lt_plan INDEX 1 ASSIGNING <temp74>.
    sy-tabix = temp75.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = <temp74>-x ).

  ENDMETHOD.

  METHOD plan_leaves_what_is_too_heavy.

    DATA temp76 TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA temp77 LIKE LINE OF temp76.
    DATA lt_item LIKE temp76.
    DATA lt_plan TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    FIELD-SYMBOLS <temp78> LIKE LINE OF lt_plan.
    DATA temp79 LIKE sy-tabix.
    FIELD-SYMBOLS <temp80> LIKE LINE OF lt_plan.
    DATA temp81 LIKE sy-tabix.
    FIELD-SYMBOLS <temp82> LIKE LINE OF lt_plan.
    DATA temp83 LIKE sy-tabix.
    CLEAR temp76.
    temp77-key = `A`.
    temp77-width = 1.
    temp77-depth = 1.
    temp77-weight = 700.
    INSERT temp77 INTO TABLE temp76.
    temp77-key = `B`.
    temp77-width = 1.
    temp77-depth = 1.
    temp77-weight = 700.
    INSERT temp77 INTO TABLE temp76.
    temp77-key = `C`.
    temp77-width = 1.
    temp77-depth = 1.
    temp77-weight = 300.
    INSERT temp77 INTO TABLE temp76.
    lt_item = temp76.

    lt_plan = /z2ui5/cl_cci_cargo_load=>plan( items      = lt_item
                                                   floorwidth = c_width
                                                   floordepth = c_depth
                                                   payload    = c_payload ).

    temp79 = sy-tabix.
    READ TABLE lt_plan INDEX 1 ASSIGNING <temp78>.
    sy-tabix = temp79.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = <temp78>-loaded ).
    temp81 = sy-tabix.
    READ TABLE lt_plan INDEX 2 ASSIGNING <temp80>.
    sy-tabix = temp81.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = <temp80>-loaded ).
    temp83 = sy-tabix.
    READ TABLE lt_plan INDEX 3 ASSIGNING <temp82>.
    sy-tabix = temp83.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = <temp82>-loaded ).

  ENDMETHOD.

ENDCLASS.
