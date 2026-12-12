CLASS ltcl_band DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    METHODS high_is_bad FOR TESTING.
    METHODS low_is_bad FOR TESTING.
    METHODS bands_of_a_fill_level FOR TESTING.
    METHODS terciles FOR TESTING.
    METHODS zero_left_out FOR TESTING.
    METHODS fewer_values_than_levels FOR TESTING.

ENDCLASS.


CLASS ltcl_band IMPLEMENTATION.

  METHOD high_is_bad.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-success
                                        act = /z2ui5/cl_cci_band=>state( val     = 0
                                                                        warning = 0
                                                                        error   = '0.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-warning
                                        act = /z2ui5/cl_cci_band=>state( val     = '0.5'
                                                                        warning = 0
                                                                        error   = '0.5' ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-error
                                        act = /z2ui5/cl_cci_band=>state( val     = '0.501'
                                                                        warning = 0
                                                                        error   = '0.5' ) ).

  ENDMETHOD.

  METHOD low_is_bad.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-error
                                        act = /z2ui5/cl_cci_band=>state( val        = 5
                                                                        warning    = 20
                                                                        error      = 10
                                                                        low_is_bad = abap_true ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-warning
                                        act = /z2ui5/cl_cci_band=>state( val        = 10
                                                                        warning    = 20
                                                                        error      = 10
                                                                        low_is_bad = abap_true ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-success
                                        act = /z2ui5/cl_cci_band=>state( val        = 20
                                                                        warning    = 20
                                                                        error      = 10
                                                                        low_is_bad = abap_true ) ).

  ENDMETHOD.

  METHOD bands_of_a_fill_level.

    " empty: nothing to show; nearly empty: a warning; above full: an error
    DATA temp1 TYPE /z2ui5/cl_cci_band=>ty_t_band.
    DATA temp2 LIKE LINE OF temp1.
    DATA lt_band LIKE temp1.
    CLEAR temp1.
    temp2-upto = 0.
    temp2-state = /z2ui5/cl_cci_floor_plan=>cs_state-none.
    INSERT temp2 INTO TABLE temp1.
    temp2-upto = '0.25'.
    temp2-state = /z2ui5/cl_cci_floor_plan=>cs_state-warning.
    INSERT temp2 INTO TABLE temp1.
    temp2-upto = 1.
    temp2-state = /z2ui5/cl_cci_floor_plan=>cs_state-success.
    INSERT temp2 INTO TABLE temp1.
    lt_band = temp1.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-none
                                        act = /z2ui5/cl_cci_band=>state_by_bands( val   = 0
                                                                                 bands = lt_band ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-warning
                                        act = /z2ui5/cl_cci_band=>state_by_bands( val   = '0.25'
                                                                                 bands = lt_band ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-success
                                        act = /z2ui5/cl_cci_band=>state_by_bands( val   = 1
                                                                                 bands = lt_band ) ).
    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_floor_plan=>cs_state-error
                                        act = /z2ui5/cl_cci_band=>state_by_bands( val   = '1.1'
                                                                                 bands = lt_band ) ).

  ENDMETHOD.

  METHOD terciles.

    DATA lt_value TYPE /z2ui5/cl_cci_band=>ty_t_value.
      DATA temp3 TYPE /z2ui5/cl_cci_band=>ty_s_value.
    DATA lt_level TYPE /z2ui5/cl_cci_band=>ty_t_level.
    FIELD-SYMBOLS <temp4> LIKE LINE OF lt_level.
    DATA temp5 LIKE sy-tabix.
    FIELD-SYMBOLS <temp6> LIKE LINE OF lt_level.
    DATA temp7 LIKE sy-tabix.
    FIELD-SYMBOLS <temp8> LIKE LINE OF lt_level.
    DATA temp9 LIKE sy-tabix.
    FIELD-SYMBOLS <temp10> LIKE LINE OF lt_level.
    DATA temp11 LIKE sy-tabix.
    FIELD-SYMBOLS <temp12> LIKE LINE OF lt_level.
    DATA temp13 LIKE sy-tabix.
    FIELD-SYMBOLS <temp14> LIKE LINE OF lt_level.
    DATA temp15 LIKE sy-tabix.

    DO 6 TIMES.
      CLEAR temp3.
      temp3-key = |L{ sy-index }|.
      temp3-value = 70 - sy-index * 10.
      INSERT temp3 INTO TABLE lt_value.
    ENDDO.

    lt_level = /z2ui5/cl_cci_band=>levels( lt_value ).

    " ascending: L6 (10) first
    temp5 = sy-tabix.
    READ TABLE lt_level INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `L6`
                                        act = <temp4>-key ).
    temp7 = sy-tabix.
    READ TABLE lt_level INDEX 2 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = <temp6>-level ).
    temp9 = sy-tabix.
    READ TABLE lt_level INDEX 3 ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp8>-level ).
    temp11 = sy-tabix.
    READ TABLE lt_level INDEX 4 ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp10>-level ).
    temp13 = sy-tabix.
    READ TABLE lt_level INDEX 6 ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = <temp12>-level ).
    temp15 = sy-tabix.
    READ TABLE lt_level INDEX 6 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `L1`
                                        act = <temp14>-key ).

  ENDMETHOD.

  METHOD zero_left_out.

    DATA temp16 TYPE /z2ui5/cl_cci_band=>ty_t_value.
    DATA temp17 LIKE LINE OF temp16.
    DATA lt_value LIKE temp16.
    CLEAR temp16.
    temp17-key = `A`.
    temp17-value = 0.
    INSERT temp17 INTO TABLE temp16.
    temp17-key = `B`.
    temp17-value = 4.
    INSERT temp17 INTO TABLE temp16.
    lt_value = temp16.

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( /z2ui5/cl_cci_band=>levels( lt_value ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( /z2ui5/cl_cci_band=>levels( values    = lt_value
                                                                                keep_zero = abap_true ) ) ).

  ENDMETHOD.

  METHOD fewer_values_than_levels.

    DATA temp18 TYPE /z2ui5/cl_cci_band=>ty_t_value.
    DATA temp19 LIKE LINE OF temp18.
    DATA lt_level TYPE /z2ui5/cl_cci_band=>ty_t_level.
    FIELD-SYMBOLS <temp20> LIKE LINE OF lt_level.
    DATA temp21 LIKE sy-tabix.
    FIELD-SYMBOLS <temp22> LIKE LINE OF lt_level.
    DATA temp23 LIKE sy-tabix.
    CLEAR temp18.
    temp19-key = `A`.
    temp19-value = 1.
    INSERT temp19 INTO TABLE temp18.
    temp19-key = `B`.
    temp19-value = 2.
    INSERT temp19 INTO TABLE temp18.
    lt_level = /z2ui5/cl_cci_band=>levels( temp18 ).

    temp21 = sy-tabix.
    READ TABLE lt_level INDEX 1 ASSIGNING <temp20>.
    sy-tabix = temp21.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = <temp20>-level ).
    temp23 = sy-tabix.
    READ TABLE lt_level INDEX 2 ASSIGNING <temp22>.
    sy-tabix = temp23.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp22>-level ).

  ENDMETHOD.

ENDCLASS.
