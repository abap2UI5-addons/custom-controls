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
    DATA(lt_band) = VALUE /z2ui5/cl_cci_band=>ty_t_band(
        ( upto = 0      state = /z2ui5/cl_cci_floor_plan=>cs_state-none )
        ( upto = '0.25' state = /z2ui5/cl_cci_floor_plan=>cs_state-warning )
        ( upto = 1      state = /z2ui5/cl_cci_floor_plan=>cs_state-success ) ).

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

    DO 6 TIMES.
      INSERT VALUE #( key = |L{ sy-index }| value = 70 - sy-index * 10 ) INTO TABLE lt_value.
    ENDDO.

    DATA(lt_level) = /z2ui5/cl_cci_band=>levels( lt_value ).

    " ascending: L6 (10) first
    cl_abap_unit_assert=>assert_equals( exp = `L6`
                                        act = lt_level[ 1 ]-key ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lt_level[ 2 ]-level ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lt_level[ 3 ]-level ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lt_level[ 4 ]-level ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lt_level[ 6 ]-level ).
    cl_abap_unit_assert=>assert_equals( exp = `L1`
                                        act = lt_level[ 6 ]-key ).

  ENDMETHOD.

  METHOD zero_left_out.

    DATA(lt_value) = VALUE /z2ui5/cl_cci_band=>ty_t_value( ( key = `A` value = 0 )
                                                          ( key = `B` value = 4 ) ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lines( /z2ui5/cl_cci_band=>levels( lt_value ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( /z2ui5/cl_cci_band=>levels( values    = lt_value
                                                                                keep_zero = abap_true ) ) ).

  ENDMETHOD.

  METHOD fewer_values_than_levels.

    DATA(lt_level) = /z2ui5/cl_cci_band=>levels( VALUE #( ( key = `A` value = 1 )
                                                         ( key = `B` value = 2 ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = lt_level[ 1 ]-level ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lt_level[ 2 ]-level ).

  ENDMETHOD.

ENDCLASS.
