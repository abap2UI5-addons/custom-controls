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

    result = VALUE #( key    = key
                      x      = x
                      y      = y
                      width  = 3
                      depth  = 2
                      height = 2
                      weight = 100
                      loaded = abap_true ).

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

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( item( `A` ) )
                                                             ( item( key = `B`
                                                                     x   = 3 ) ) ).

    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = lt_item[ 2 ] ) ).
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
    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = lt_item[ 1 ] ) ).

  ENDMETHOD.

  METHOD dock_is_not_in_the_way.

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( item( `A` ) )
                                                             ( item( key = `B`
                                                                     x   = 5 ) ) ).
    lt_item[ 1 ]-loaded = abap_false.

    cl_abap_unit_assert=>assert_initial( reason( items = lt_item
                                                 item  = item( `B` ) ) ).

  ENDMETHOD.

  METHOD payload_counts_the_load.

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( item( `A` ) )
                                                             ( item( key = `B`
                                                                     x   = 3 ) )
                                                             ( item( `C` ) ) ).
    lt_item[ 1 ]-weight = 600.
    lt_item[ 2 ]-weight = 300.
    lt_item[ 3 ]-loaded = abap_false.

    DATA(ls_new) = item( key = `C`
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

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( item( `A` ) )
                                                             ( item( key = `B`
                                                                     x   = 3 ) )
                                                             ( item( key = `C`
                                                                     x   = 6 ) )
                                                             ( item( key = `D`
                                                                     x   = 6 ) ) ).
    lt_item[ 2 ]-width = 2.
    lt_item[ 4 ]-on = `C`.

    DATA(ls_new) = item( `E` ).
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

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( item( `A` ) )
                                                             ( item( `B` ) ) ).
    lt_item[ 2 ]-on = `A`.

    DATA(ls_new) = item( `C` ).
    ls_new-on = `B`.

    cl_abap_unit_assert=>assert_equals( exp = /z2ui5/cl_cci_cargo_load=>cs_reason-support
                                        act = reason( items = lt_item
                                                      item  = ls_new ) ).
    cl_abap_unit_assert=>assert_initial( reason( items  = lt_item
                                                 item   = ls_new
                                                 levels = 3 ) ).

  ENDMETHOD.

  METHOD covered_stays.

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( item( `A` ) )
                                                             ( item( `B` ) ) ).
    lt_item[ 2 ]-on = `A`.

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

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( item( `A` ) )
                                                             ( item( key = `B`
                                                                     x   = 7
                                                                     y   = 3 ) )
                                                             ( item( `C` ) )
                                                             ( item( `D` ) ) ).
    lt_item[ 1 ]-weight = 300.
    lt_item[ 3 ]-on = `A`.
    lt_item[ 4 ]-loaded = abap_false.
    lt_item[ 4 ]-weight = 999.

    " moment along: 300 * 1.5 + 100 * 8.5 + 100 * 1.5 = 1450
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE /z2ui5/cl_cci_cargo_load=>ty_s_balance( count  = 3
                                                           weight = 500
                                                           front  = 355
                                                           rear   = 145
                                                           x      = '2.9'
                                                           y      = '1.6'
                                                           fill   = 24 )
        act = /z2ui5/cl_cci_cargo_load=>balance( items      = lt_item
                                                floorwidth = c_width
                                                floordepth = c_depth ) ).

  ENDMETHOD.

  METHOD balance_of_nothing.

    " the centre of an empty floor is its middle
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE /z2ui5/cl_cci_cargo_load=>ty_s_balance( x = 5
                                                           y = '2.5' )
        act = /z2ui5/cl_cci_cargo_load=>balance( items      = VALUE #( )
                                                floorwidth = c_width
                                                floordepth = c_depth ) ).

  ENDMETHOD.

  METHOD plan_from_the_front.

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( item( key = `A`
                                                                     x   = 3 ) )
                                                             ( item( `B` ) )
                                                             ( item( `C` ) )
                                                             ( item( `D` ) ) ).
    lt_item[ 2 ]-loaded = abap_false.
    lt_item[ 3 ]-loaded = abap_false.
    lt_item[ 4 ]-loaded = abap_false.

    DATA(lt_plan) = /z2ui5/cl_cci_cargo_load=>plan( items      = lt_item
                                                   floorwidth = c_width
                                                   floordepth = c_depth ).

    " what is loaded stays, the others fill the floor from the front
    cl_abap_unit_assert=>assert_equals( exp = lt_item[ 1 ]
                                        act = lt_plan[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = item( `B` )
                                        act = lt_plan[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = item( key = `C`
                                                    y   = 2 )
                                        act = lt_plan[ 3 ] ).
    cl_abap_unit_assert=>assert_equals( exp = item( key = `D`
                                                    x   = 3
                                                    y   = 2 )
                                        act = lt_plan[ 4 ] ).

  ENDMETHOD.

  METHOD plan_turns_an_item.

    " 5 x 1 goes across a floor of 4 x 5 only
    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( key = `L` width = 5 depth = 1 weight = 10 ) ).

    DATA(lt_plan) = /z2ui5/cl_cci_cargo_load=>plan( items      = lt_item
                                                   floorwidth = 4
                                                   floordepth = 5 ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE /z2ui5/cl_cci_cargo_load=>ty_s_item( key = `L` width = 1 depth = 5 weight = 10 loaded = abap_true )
        act = lt_plan[ 1 ] ).

  ENDMETHOD.

  METHOD plan_balanced.

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( key = `LIGHT` width = 2 depth = 1 weight = 10 )
                                                             ( key = `HEAVY` width = 2 depth = 1 weight = 500 ) ).

    DATA(lt_plan) = /z2ui5/cl_cci_cargo_load=>plan( items      = lt_item
                                                   floorwidth = c_width
                                                   floordepth = c_depth
                                                   strategy   = /z2ui5/cl_cci_cargo_load=>cs_strategy-balanced ).

    " the heavy one takes the middle of the floor, in the order of the table
    cl_abap_unit_assert=>assert_equals( exp = `HEAVY`
                                        act = lt_plan[ 2 ]-key ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lt_plan[ 2 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lt_plan[ 2 ]-y ).
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = lt_plan[ 1 ]-loaded ).
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lt_plan[ 1 ]-x ).

  ENDMETHOD.

  METHOD plan_leaves_what_is_too_heavy.

    DATA(lt_item) = VALUE /z2ui5/cl_cci_cargo_load=>ty_t_item( ( key = `A` width = 1 depth = 1 weight = 700 )
                                                             ( key = `B` width = 1 depth = 1 weight = 700 )
                                                             ( key = `C` width = 1 depth = 1 weight = 300 ) ).

    DATA(lt_plan) = /z2ui5/cl_cci_cargo_load=>plan( items      = lt_item
                                                   floorwidth = c_width
                                                   floordepth = c_depth
                                                   payload    = c_payload ).

    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = lt_plan[ 1 ]-loaded ).
    cl_abap_unit_assert=>assert_equals( exp = abap_false
                                        act = lt_plan[ 2 ]-loaded ).
    cl_abap_unit_assert=>assert_equals( exp = abap_true
                                        act = lt_plan[ 3 ]-loaded ).

  ENDMETHOD.

ENDCLASS.
