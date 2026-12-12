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

    DATA(lt_box) = VALUE /z2ui5/cl_cci_floor_layout=>ty_t_box(
        ( key = `A` x = 5 y = 7 width = 2 height = 3 placed = abap_true ) ).

    cl_abap_unit_assert=>assert_equals( exp = lt_box
                                        act = /z2ui5/cl_cci_floor_layout=>flow( lt_box ) ).

  ENDMETHOD.

  METHOD below_the_placed.

    DATA(lt_box) = /z2ui5/cl_cci_floor_layout=>flow(
        boxes     = VALUE #( ( key = `A` x = 4 y = 0 width = 2 height = 10 placed = abap_true )
                             ( key = `B` x = 9 y = 2 width = 2 height = 10 placed = abap_true )
                             ( key = `C` width = 3 height = 5 )
                             ( key = `D` width = '1.5' height = 5 ) )
        gap       = '0.5'
        group_gap = 6 ).

    " the left edge of the placed boxes, group_gap below the lowest one
    cl_abap_unit_assert=>assert_equals( exp = 4
                                        act = lt_box[ 3 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = 18
                                        act = lt_box[ 3 ]-y ).
    cl_abap_unit_assert=>assert_equals( exp = '7.5'
                                        act = lt_box[ 4 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = 18
                                        act = lt_box[ 4 ]-y ).

  ENDMETHOD.

  METHOD rows_of_n.

    DATA lt_in TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.

    DO 5 TIMES.
      INSERT VALUE #( key = |{ sy-index }| group = `T` width = 2 height = COND #( WHEN sy-index = 2 THEN 4 ELSE 3 ) )
             INTO TABLE lt_in.
    ENDDO.

    DATA(lt_box) = /z2ui5/cl_cci_floor_layout=>flow( boxes   = lt_in
                                                    per_row = 2
                                                    gap     = 1
                                                    row_gap = 1 ).

    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lt_box[ 1 ]-y ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lt_box[ 2 ]-x ).
    " the first row is as high as its highest box
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lt_box[ 3 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = 5
                                        act = lt_box[ 3 ]-y ).
    cl_abap_unit_assert=>assert_equals( exp = 9
                                        act = lt_box[ 5 ]-y ).

  ENDMETHOD.

  METHOD new_group_new_block.

    DATA(lt_box) = /z2ui5/cl_cci_floor_layout=>flow(
        boxes     = VALUE #( ( key = `1` group = `A` width = 2 height = 3 )
                             ( key = `2` group = `B` width = 2 height = 3 ) )
        group_gap = 6 ).

    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = lt_box[ 2 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = 9
                                        act = lt_box[ 2 ]-y ).

  ENDMETHOD.

  METHOD start_without_placed.

    DATA(lt_box) = /z2ui5/cl_cci_floor_layout=>flow(
        boxes = VALUE #( ( key = `1` width = 2 height = 3 ) )
        start = VALUE #( x = 2 y = 2 ) ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lt_box[ 1 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lt_box[ 1 ]-y ).

  ENDMETHOD.

  METHOD area_around_a_group.

    DATA(lt_area) = /z2ui5/cl_cci_floor_layout=>areas(
        boxes       = VALUE #( ( key = `1` group = `A` x = 2 y = 4 width = 3 height = 5 )
                               ( key = `2` group = `A` x = 8 y = 6 width = 2 height = 5 ) )
        margin      = 2
        title_space = 2 ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE /z2ui5/cl_cci_floor_plan=>ty_t_area( ( key = `A` title = `A` x = 0 y = 0 width = 12 height = 13 ) )
        act = lt_area ).

  ENDMETHOD.

  METHOD one_area_per_group.

    DATA(lt_area) = /z2ui5/cl_cci_floor_layout=>areas(
        VALUE #( ( key = `1` group = `B` x = 0  y = 0 width = 1 height = 1 )
                 ( key = `2` group = `A` x = 10 y = 0 width = 1 height = 1 )
                 ( key = `3` group = `B` x = 3  y = 0 width = '1.5' height = 1 ) ) ).

    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_area ) ).
    cl_abap_unit_assert=>assert_equals( exp = `B`
                                        act = lt_area[ 1 ]-key ).
    cl_abap_unit_assert=>assert_equals( exp = '6.5'
                                        act = lt_area[ 1 ]-width ).

  ENDMETHOD.

ENDCLASS.
