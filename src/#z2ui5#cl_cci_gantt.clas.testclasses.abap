CLASS ltcl_gantt DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    METHODS date_and_datetime FOR TESTING.
    METHODS read_back FOR TESTING.
    METHODS read_back_compact FOR TESTING.
    METHODS nothing_to_read FOR TESTING.

ENDCLASS.


CLASS ltcl_gantt IMPLEMENTATION.

  METHOD date_and_datetime.

    cl_abap_unit_assert=>assert_equals( exp = `2026-12-04`
                                        act = /z2ui5/cl_cci_gantt=>date( '20261204' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2026-12-04 06:30`
                                        act = /z2ui5/cl_cci_gantt=>datetime( date = '20261204'
                                                                            time = '063015' ) ).

  ENDMETHOD.

  METHOD read_back.

    cl_abap_unit_assert=>assert_equals( exp = '20261204'
                                        act = /z2ui5/cl_cci_gantt=>to_date( `2026-12-04 06:30` ) ).
    cl_abap_unit_assert=>assert_equals( exp = '063000'
                                        act = /z2ui5/cl_cci_gantt=>to_time( `2026-12-04 06:30` ) ).
    cl_abap_unit_assert=>assert_equals( exp = '20261205'
                                        act = /z2ui5/cl_cci_gantt=>to_date( `2026-12-05` ) ).
    cl_abap_unit_assert=>assert_equals( exp = '000000'
                                        act = /z2ui5/cl_cci_gantt=>to_time( `2026-12-05` ) ).

  ENDMETHOD.

  METHOD read_back_compact.

    cl_abap_unit_assert=>assert_equals( exp = '20261204'
                                        act = /z2ui5/cl_cci_gantt=>to_date( `20261204063015` ) ).
    cl_abap_unit_assert=>assert_equals( exp = '063015'
                                        act = /z2ui5/cl_cci_gantt=>to_time( `20261204063015` ) ).

  ENDMETHOD.

  METHOD nothing_to_read.

    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_gantt=>to_date( `` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_gantt=>to_date( `tomorrow` ) ).
    cl_abap_unit_assert=>assert_initial( /z2ui5/cl_cci_gantt=>to_time( `2026-12-04` ) ).

  ENDMETHOD.

ENDCLASS.
