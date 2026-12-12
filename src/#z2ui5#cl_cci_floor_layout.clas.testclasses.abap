CLASS ltcl_layout DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    METHODS placed_stay FOR TESTING.
    METHODS below_the_placed FOR TESTING.
    METHODS rows_of_n FOR TESTING.
    METHODS new_group_new_block FOR TESTING.
    METHODS start_without_placed FOR TESTING.
    METHODS area_around_a_group FOR TESTING.
    METHODS one_area_per_group FOR TESTING.

ENDCLASS.


CLASS ltcl_layout IMPLEMENTATION.

  METHOD placed_stay.

    DATA temp1 TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    DATA temp2 LIKE LINE OF temp1.
    DATA lt_box LIKE temp1.
    CLEAR temp1.
    temp2-key = `A`.
    temp2-x = 5.
    temp2-y = 7.
    temp2-width = 2.
    temp2-height = 3.
    temp2-placed = abap_true.
    INSERT temp2 INTO TABLE temp1.
    lt_box = temp1.

    cl_abap_unit_assert=>assert_equals( exp = lt_box
                                        act = /z2ui5/cl_cci_floor_layout=>flow( lt_box ) ).

  ENDMETHOD.

  METHOD below_the_placed.

    DATA temp3 TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    DATA temp4 LIKE LINE OF temp3.
    DATA lt_box TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_box.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_box.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_box.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_box.
    DATA temp12 LIKE sy-tabix.
    CLEAR temp3.
    CLEAR temp4.
    temp4-key = `A`.
    temp4-x = 4.
    temp4-y = 0.
    temp4-width = 2.
    temp4-height = 10.
    temp4-placed = abap_true.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-key = `B`.
    temp4-x = 9.
    temp4-y = 2.
    temp4-width = 2.
    temp4-height = 10.
    temp4-placed = abap_true.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-key = `C`.
    temp4-width = 3.
    temp4-height = 5.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp4.
    temp4-key = `D`.
    temp4-width = '1.5'.
    temp4-height = 5.
    INSERT temp4 INTO TABLE temp3.
    lt_box = /z2ui5/cl_cci_floor_layout=>flow(
        boxes     = temp3
        gap       = '0.5'
        group_gap = 6 ).

    " the left edge of the placed boxes, group_gap below the lowest one
    temp6 = sy-tabix.
    READ TABLE lt_box INDEX 3 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = <temp5>-x ).
    temp8 = sy-tabix.
    READ TABLE lt_box INDEX 3 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 18
                                        act = <temp7>-y ).
    temp10 = sy-tabix.
    READ TABLE lt_box INDEX 4 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = '7.5'
                                        act = <temp9>-x ).
    temp12 = sy-tabix.
    READ TABLE lt_box INDEX 4 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 18
                                        act = <temp11>-y ).

  ENDMETHOD.

  METHOD rows_of_n.

    DATA lt_in TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
      DATA temp13 TYPE /z2ui5/cl_cci_floor_layout=>ty_s_box.
      DATA temp1 TYPE /z2ui5/cl_cci_floor_layout=>ty_number.
    DATA lt_box TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_box.
    DATA temp15 LIKE sy-tabix.
    FIELD-SYMBOLS <temp16> LIKE LINE OF lt_box.
    DATA temp17 LIKE sy-tabix.
    FIELD-SYMBOLS <temp18> LIKE LINE OF lt_box.
    DATA temp19 LIKE sy-tabix.
    FIELD-SYMBOLS <temp20> LIKE LINE OF lt_box.
    DATA temp21 LIKE sy-tabix.
    FIELD-SYMBOLS <temp22> LIKE LINE OF lt_box.
    DATA temp23 LIKE sy-tabix.

    DO 5 TIMES.
      CLEAR temp13.
      temp13-key = |{ sy-index }|.
      temp13-group = `T`.
      temp13-width = 2.
      IF sy-index = 2.
        temp1 = 4.
      ELSE.
        temp1 = 3.
      ENDIF.
      temp13-height = temp1.
      INSERT temp13
             INTO TABLE lt_in.
    ENDDO.

    lt_box = /z2ui5/cl_cci_floor_layout=>flow( boxes   = lt_in
                                                    per_row = 2
                                                    gap     = 1
                                                    row_gap = 1 ).

    temp15 = sy-tabix.
    READ TABLE lt_box INDEX 1 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = <temp14>-y ).
    temp17 = sy-tabix.
    READ TABLE lt_box INDEX 2 ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = <temp16>-x ).
    " the first row is as high as its highest box
    temp19 = sy-tabix.
    READ TABLE lt_box INDEX 3 ASSIGNING <temp18>.
    sy-tabix = temp19.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = <temp18>-x ).
    temp21 = sy-tabix.
    READ TABLE lt_box INDEX 3 ASSIGNING <temp20>.
    sy-tabix = temp21.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = <temp20>-y ).
    temp23 = sy-tabix.
    READ TABLE lt_box INDEX 5 ASSIGNING <temp22>.
    sy-tabix = temp23.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 9
                                        act = <temp22>-y ).

  ENDMETHOD.

  METHOD new_group_new_block.

    DATA temp24 TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    DATA temp25 LIKE LINE OF temp24.
    DATA lt_box TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    FIELD-SYMBOLS <temp26> LIKE LINE OF lt_box.
    DATA temp27 LIKE sy-tabix.
    FIELD-SYMBOLS <temp28> LIKE LINE OF lt_box.
    DATA temp29 LIKE sy-tabix.
    CLEAR temp24.
    temp25-key = `1`.
    temp25-group = `A`.
    temp25-width = 2.
    temp25-height = 3.
    INSERT temp25 INTO TABLE temp24.
    temp25-key = `2`.
    temp25-group = `B`.
    temp25-width = 2.
    temp25-height = 3.
    INSERT temp25 INTO TABLE temp24.
    lt_box = /z2ui5/cl_cci_floor_layout=>flow(
        boxes     = temp24
        group_gap = 6 ).

    temp27 = sy-tabix.
    READ TABLE lt_box INDEX 2 ASSIGNING <temp26>.
    sy-tabix = temp27.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = <temp26>-x ).
    temp29 = sy-tabix.
    READ TABLE lt_box INDEX 2 ASSIGNING <temp28>.
    sy-tabix = temp29.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 9
                                        act = <temp28>-y ).

  ENDMETHOD.

  METHOD start_without_placed.

    DATA temp30 TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    DATA temp31 LIKE LINE OF temp30.
    DATA temp2 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA lt_box TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    FIELD-SYMBOLS <temp32> LIKE LINE OF lt_box.
    DATA temp33 LIKE sy-tabix.
    FIELD-SYMBOLS <temp34> LIKE LINE OF lt_box.
    DATA temp35 LIKE sy-tabix.
    CLEAR temp30.
    temp31-key = `1`.
    temp31-width = 2.
    temp31-height = 3.
    INSERT temp31 INTO TABLE temp30.
    CLEAR temp2.
    temp2-x = 2.
    temp2-y = 2.
    lt_box = /z2ui5/cl_cci_floor_layout=>flow(
        boxes = temp30
        start = temp2 ).

    temp33 = sy-tabix.
    READ TABLE lt_box INDEX 1 ASSIGNING <temp32>.
    sy-tabix = temp33.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp32>-x ).
    temp35 = sy-tabix.
    READ TABLE lt_box INDEX 1 ASSIGNING <temp34>.
    sy-tabix = temp35.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp34>-y ).

  ENDMETHOD.

  METHOD area_around_a_group.

    DATA temp36 TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    DATA temp37 LIKE LINE OF temp36.
    DATA lt_area TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.
    DATA temp38 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.
    DATA temp39 LIKE LINE OF temp38.
    CLEAR temp36.
    temp37-key = `1`.
    temp37-group = `A`.
    temp37-x = 2.
    temp37-y = 4.
    temp37-width = 3.
    temp37-height = 5.
    INSERT temp37 INTO TABLE temp36.
    temp37-key = `2`.
    temp37-group = `A`.
    temp37-x = 8.
    temp37-y = 6.
    temp37-width = 2.
    temp37-height = 5.
    INSERT temp37 INTO TABLE temp36.
    lt_area = /z2ui5/cl_cci_floor_layout=>areas(
        boxes       = temp36
        margin      = 2
        title_space = 2 ).

    CLEAR temp38.
    temp39-key = `A`.
    temp39-title = `A`.
    temp39-x = 0.
    temp39-y = 0.
    temp39-width = 12.
    temp39-height = 13.
    INSERT temp39 INTO TABLE temp38.
    cl_abap_unit_assert=>assert_equals(
        exp = temp38
        act = lt_area ).

  ENDMETHOD.

  METHOD one_area_per_group.

    DATA temp40 TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
    DATA temp41 LIKE LINE OF temp40.
    DATA lt_area TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.
    FIELD-SYMBOLS <temp42> LIKE LINE OF lt_area.
    DATA temp43 LIKE sy-tabix.
    FIELD-SYMBOLS <temp44> LIKE LINE OF lt_area.
    DATA temp45 LIKE sy-tabix.
    CLEAR temp40.
    temp41-key = `1`.
    temp41-group = `B`.
    temp41-x = 0.
    temp41-y = 0.
    temp41-width = 1.
    temp41-height = 1.
    INSERT temp41 INTO TABLE temp40.
    temp41-key = `2`.
    temp41-group = `A`.
    temp41-x = 10.
    temp41-y = 0.
    temp41-width = 1.
    temp41-height = 1.
    INSERT temp41 INTO TABLE temp40.
    temp41-key = `3`.
    temp41-group = `B`.
    temp41-x = 3.
    temp41-y = 0.
    temp41-width = '1.5'.
    temp41-height = 1.
    INSERT temp41 INTO TABLE temp40.
    lt_area = /z2ui5/cl_cci_floor_layout=>areas(
        temp40 ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_area ) ).
    temp43 = sy-tabix.
    READ TABLE lt_area INDEX 1 ASSIGNING <temp42>.
    sy-tabix = temp43.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `B`
                                        act = <temp42>-key ).
    temp45 = sy-tabix.
    READ TABLE lt_area INDEX 1 ASSIGNING <temp44>.
    sy-tabix = temp45.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = '6.5'
                                        act = <temp44>-width ).

  ENDMETHOD.

ENDCLASS.
