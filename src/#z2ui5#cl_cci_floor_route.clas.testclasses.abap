CLASS ltcl_route DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.

    "! a ground of 20 x 10 with a wall across it from the top, open at the
    "! bottom: x 9 to 11, y 0 to 7
    METHODS wall
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_floor_plan=>ty_t_item.

    METHODS straight_where_nothing_stands FOR TESTING.
    METHODS around_a_wall FOR TESTING.
    METHODS from_item_to_item FOR TESTING.
    METHODS no_way_into_a_closed_room FOR TESTING.
    METHODS narrow_gap_is_closed FOR TESTING.
    METHODS unknown_key_is_no_way FOR TESTING.
    METHODS nothing_given_is_no_way FOR TESTING.
    METHODS nearer_is_shorter FOR TESTING.
    METHODS without_areas_around_the_edge FOR TESTING.

ENDCLASS.


CLASS ltcl_route IMPLEMENTATION.

  METHOD wall.

    result = VALUE #( ( key = `WALL` x = 9 y = 0 width = 2 height = 7 ) ).

  ENDMETHOD.

  METHOD straight_where_nothing_stands.

    DATA(ls_route) = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        areas      = VALUE #( ( key = `HALL` x = 0 y = 0 width = 20 height = 10 ) )
        from_point = VALUE #( x = 2 y = 9 )
        to_point   = VALUE #( x = 8 y = 9 )
        cell       = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    " nothing in between: one straight line from end to end
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = ls_route-distance ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_route-points ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = ls_route-points[ 1 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = ls_route-points[ lines( ls_route-points ) ]-x ).

  ENDMETHOD.

  METHOD around_a_wall.

    DATA(ls_route) = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        areas      = VALUE #( ( key = `HALL` x = 0 y = 0 width = 20 height = 10 ) )
        from_point = VALUE #( x = 5 y = 2 )
        to_point   = VALUE #( x = 15 y = 2 )
        cell       = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    " straight through the wall it would be 10; around its lower end it is
    " down to y > 7 and up again
    cl_abap_unit_assert=>assert_true( xsdbool( ls_route-distance > 15 ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( ls_route-distance < 22 ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lines( ls_route-points ) > 2 ) ).

    " the wall reaches the upper edge of the hall, so the way is the one
    " around its lower end: it comes below y = 7
    DATA(lv_lowest) = REDUCE /z2ui5/cl_cci_floor_plan=>ty_number(
        INIT y = ls_route-points[ 1 ]-y
        FOR ls_corner IN ls_route-points
        NEXT y = nmax( val1 = y
                       val2 = ls_corner-y ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_lowest > 7 ) ).

    " no point of the way lies in the wall
    LOOP AT ls_route-points INTO DATA(ls_point).
      cl_abap_unit_assert=>assert_false(
          xsdbool( ls_point-x > 9 AND ls_point-x < 11 AND ls_point-y < 7 ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD from_item_to_item.

    DATA(lt_item) = VALUE /z2ui5/cl_cci_floor_plan=>ty_t_item(
        ( key = `A` x = 0  y = 0 width = 2 height = 2 )
        ( key = `B` x = 10 y = 0 width = 2 height = 2 ) ).

    DATA(ls_route) = /z2ui5/cl_cci_floor_route=>shortest( items = lt_item
                                                     from  = `A`
                                                     to    = `B`
                                                     cell  = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    " the line runs from centre to centre
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = ls_route-points[ 1 ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = 11
                                        act = ls_route-points[ lines( ls_route-points ) ]-x ).
    cl_abap_unit_assert=>assert_equals( exp = 10
                                        act = ls_route-distance
                                        tol = '1.5' ).

  ENDMETHOD.

  METHOD no_way_into_a_closed_room.

    " four walls around the target, no door
    DATA(lt_item) = VALUE /z2ui5/cl_cci_floor_plan=>ty_t_item(
        ( key = `N` x = 10 y = 0 width = 6 height = 1 )
        ( key = `S` x = 10 y = 5 width = 6 height = 1 )
        ( key = `W` x = 10 y = 0 width = 1 height = 6 )
        ( key = `E` x = 15 y = 0 width = 1 height = 6 ) ).

    DATA(ls_route) = /z2ui5/cl_cci_floor_route=>shortest( items      = lt_item
                                                     from_point = VALUE #( x = 2 y = 3 )
                                                     to_point   = VALUE #( x = 13 y = 3 )
                                                     cell       = '0.5' ).

    cl_abap_unit_assert=>assert_false( ls_route-found ).
    cl_abap_unit_assert=>assert_initial( ls_route-points ).

  ENDMETHOD.

  METHOD narrow_gap_is_closed.

    " two walls with 0.3 between them, cells of 1: the gap is no way, the
    " way leads around the lower end
    DATA(lt_item) = VALUE /z2ui5/cl_cci_floor_plan=>ty_t_item(
        ( key = `UP`   x = 9 y = 0     width = 2 height = 4 )
        ( key = `DOWN` x = 9 y = '4.3' width = 2 height = 4 ) ).

    DATA(ls_route) = /z2ui5/cl_cci_floor_route=>shortest(
        items      = lt_item
        areas      = VALUE #( ( key = `HALL` x = 0 y = 0 width = 20 height = 12 ) )
        from_point = VALUE #( x = 5 y = '4.15' )
        to_point   = VALUE #( x = 15 y = '4.15' )
        cell       = 1 ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    cl_abap_unit_assert=>assert_true( xsdbool( ls_route-distance > 12 ) ).

  ENDMETHOD.

  METHOD unknown_key_is_no_way.

    DATA(ls_route) = /z2ui5/cl_cci_floor_route=>shortest( items    = wall( )
                                                     from     = `NOBODY`
                                                     to_point = VALUE #( x = 15 y = 2 ) ).

    cl_abap_unit_assert=>assert_false( ls_route-found ).

  ENDMETHOD.

  METHOD nothing_given_is_no_way.

    cl_abap_unit_assert=>assert_false(
        /z2ui5/cl_cci_floor_route=>shortest( items = wall( ) )-found ).
    cl_abap_unit_assert=>assert_false(
        /z2ui5/cl_cci_floor_route=>shortest(
            items      = VALUE #( )
            from_point = VALUE #( x = 1 y = 1 )
            to_point   = VALUE #( x = 2 y = 2 ) )-found ).

  ENDMETHOD.

  METHOD nearer_is_shorter.

    " what the distance is for: of two starts the one on the same side of
    " the wall is the nearer one, although the other is closer as the crow
    " flies
    DATA(lt_area) = VALUE /z2ui5/cl_cci_floor_plan=>ty_t_area(
        ( key = `HALL` x = 0 y = 0 width = 20 height = 10 ) ).

    DATA(ls_same_side) = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        areas      = lt_area
        from_point = VALUE #( x = 18 y = 9 )
        to_point   = VALUE #( x = 12 y = 1 )
        cell       = '0.5' ).
    DATA(ls_other_side) = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        areas      = lt_area
        from_point = VALUE #( x = 8 y = 1 )
        to_point   = VALUE #( x = 12 y = 1 )
        cell       = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_same_side-found ).
    cl_abap_unit_assert=>assert_true( ls_other_side-found ).
    cl_abap_unit_assert=>assert_true( xsdbool( ls_same_side-distance < ls_other_side-distance ) ).

  ENDMETHOD.

  METHOD without_areas_around_the_edge.

    " nobody said where the ground ends: the way passes the wall above its
    " upper end, on the two cells of ground around the items
    DATA(ls_route) = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        from_point = VALUE #( x = 8 y = 1 )
        to_point   = VALUE #( x = 12 y = 1 )
        cell       = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    cl_abap_unit_assert=>assert_true( xsdbool( ls_route-distance < 9 ) ).

  ENDMETHOD.

ENDCLASS.
