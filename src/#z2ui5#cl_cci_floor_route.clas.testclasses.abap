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

    DATA temp1 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_item.
    DATA temp2 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2-key = `WALL`.
    temp2-x = 9.
    temp2-y = 0.
    temp2-width = 2.
    temp2-height = 7.
    INSERT temp2 INTO TABLE temp1.
    result = temp1.

  ENDMETHOD.

  METHOD straight_where_nothing_stands.

    DATA temp3 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.
    DATA temp4 LIKE LINE OF temp3.
    DATA temp1 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA temp2 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA ls_route TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    FIELD-SYMBOLS <temp5> LIKE LINE OF ls_route-points.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF ls_route-points.
    DATA temp8 LIKE sy-tabix.
    CLEAR temp3.
    temp4-key = `HALL`.
    temp4-x = 0.
    temp4-y = 0.
    temp4-width = 20.
    temp4-height = 10.
    INSERT temp4 INTO TABLE temp3.
    CLEAR temp1.
    temp1-x = 2.
    temp1-y = 9.
    CLEAR temp2.
    temp2-x = 8.
    temp2-y = 9.
    ls_route = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        areas      = temp3
        from_point = temp1
        to_point   = temp2
        cell       = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    " nothing in between: one straight line from end to end
    cl_abap_unit_assert=>assert_equals( exp = 6
                                        act = ls_route-distance ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( ls_route-points ) ).
    temp6 = sy-tabix.
    READ TABLE ls_route-points INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = <temp5>-x ).
    temp8 = sy-tabix.
    READ TABLE ls_route-points INDEX lines( ls_route-points ) ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 8
                                        act = <temp7>-x ).

  ENDMETHOD.

  METHOD around_a_wall.

    DATA temp9 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp2 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA temp3 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA ls_route TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    DATA temp1 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA temp11 TYPE /z2ui5/cl_cci_floor_plan=>ty_number.
    DATA y TYPE /z2ui5/cl_cci_floor_plan=>ty_number.
    FIELD-SYMBOLS <temp4> LIKE LINE OF ls_route-points.
    DATA temp5 LIKE sy-tabix.
    DATA ls_corner LIKE LINE OF ls_route-points.
    DATA lv_lowest LIKE temp11.
    DATA temp7 TYPE xsdboolean.
    DATA ls_point LIKE LINE OF ls_route-points.
      DATA temp8 TYPE xsdboolean.
    CLEAR temp9.
    temp10-key = `HALL`.
    temp10-x = 0.
    temp10-y = 0.
    temp10-width = 20.
    temp10-height = 10.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp2.
    temp2-x = 5.
    temp2-y = 2.
    CLEAR temp3.
    temp3-x = 15.
    temp3-y = 2.
    ls_route = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        areas      = temp9
        from_point = temp2
        to_point   = temp3
        cell       = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    " straight through the wall it would be 10; around its lower end it is
    " down to y > 7 and up again
    temp1 = boolc( ls_route-distance > 15 ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    temp4 = boolc( ls_route-distance < 22 ).
    cl_abap_unit_assert=>assert_true( temp4 ).
    temp6 = boolc( lines( ls_route-points ) > 2 ).
    cl_abap_unit_assert=>assert_true( temp6 ).

    " the wall reaches the upper edge of the hall, so the way is the one
    " around its lower end: it comes below y = 7
    temp5 = sy-tabix.
    READ TABLE ls_route-points INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    y = <temp4>-y.
    LOOP AT ls_route-points INTO ls_corner.
      y = nmax( val1 = y val2 = ls_corner-y ).
    ENDLOOP.
    temp11 = y.
    lv_lowest = temp11.
    temp7 = boolc( lv_lowest > 7 ).
    cl_abap_unit_assert=>assert_true( temp7 ).

    " no point of the way lies in the wall
    LOOP AT ls_route-points INTO ls_point.
      temp8 = boolc( ls_point-x > 9 AND ls_point-x < 11 AND ls_point-y < 7 ).
      cl_abap_unit_assert=>assert_false(
          temp8 ).
    ENDLOOP.

  ENDMETHOD.

  METHOD from_item_to_item.

    DATA temp12 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_item.
    DATA temp13 LIKE LINE OF temp12.
    DATA lt_item LIKE temp12.
    DATA ls_route TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    FIELD-SYMBOLS <temp14> LIKE LINE OF ls_route-points.
    DATA temp15 LIKE sy-tabix.
    FIELD-SYMBOLS <temp16> LIKE LINE OF ls_route-points.
    DATA temp17 LIKE sy-tabix.
    CLEAR temp12.
    temp13-key = `A`.
    temp13-x = 0.
    temp13-y = 0.
    temp13-width = 2.
    temp13-height = 2.
    INSERT temp13 INTO TABLE temp12.
    temp13-key = `B`.
    temp13-x = 10.
    temp13-y = 0.
    temp13-width = 2.
    temp13-height = 2.
    INSERT temp13 INTO TABLE temp12.
    lt_item = temp12.

    ls_route = /z2ui5/cl_cci_floor_route=>shortest( items = lt_item
                                                     from  = `A`
                                                     to    = `B`
                                                     cell  = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    " the line runs from centre to centre
    temp15 = sy-tabix.
    READ TABLE ls_route-points INDEX 1 ASSIGNING <temp14>.
    sy-tabix = temp15.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = <temp14>-x ).
    temp17 = sy-tabix.
    READ TABLE ls_route-points INDEX lines( ls_route-points ) ASSIGNING <temp16>.
    sy-tabix = temp17.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = 11
                                        act = <temp16>-x ).
    cl_abap_unit_assert=>assert_equals( exp = 10
                                        act = ls_route-distance
                                        tol = '1.5' ).

  ENDMETHOD.

  METHOD no_way_into_a_closed_room.

    " four walls around the target, no door
    DATA temp18 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_item.
    DATA temp19 LIKE LINE OF temp18.
    DATA lt_item LIKE temp18.
    DATA temp20 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA temp3 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA ls_route TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    CLEAR temp18.
    temp19-key = `N`.
    temp19-x = 10.
    temp19-y = 0.
    temp19-width = 6.
    temp19-height = 1.
    INSERT temp19 INTO TABLE temp18.
    temp19-key = `S`.
    temp19-x = 10.
    temp19-y = 5.
    temp19-width = 6.
    temp19-height = 1.
    INSERT temp19 INTO TABLE temp18.
    temp19-key = `W`.
    temp19-x = 10.
    temp19-y = 0.
    temp19-width = 1.
    temp19-height = 6.
    INSERT temp19 INTO TABLE temp18.
    temp19-key = `E`.
    temp19-x = 15.
    temp19-y = 0.
    temp19-width = 1.
    temp19-height = 6.
    INSERT temp19 INTO TABLE temp18.
    lt_item = temp18.

    CLEAR temp20.
    temp20-x = 2.
    temp20-y = 3.
    CLEAR temp3.
    temp3-x = 13.
    temp3-y = 3.
    ls_route = /z2ui5/cl_cci_floor_route=>shortest( items      = lt_item
                                                     from_point = temp20
                                                     to_point   = temp3
                                                     cell       = '0.5' ).

    cl_abap_unit_assert=>assert_false( ls_route-found ).
    cl_abap_unit_assert=>assert_initial( ls_route-points ).

  ENDMETHOD.

  METHOD narrow_gap_is_closed.

    " two walls with 0.3 between them, cells of 1: the gap is no way, the
    " way leads around the lower end
    DATA temp21 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_item.
    DATA temp22 LIKE LINE OF temp21.
    DATA lt_item LIKE temp21.
    DATA temp23 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.
    DATA temp24 LIKE LINE OF temp23.
    DATA temp4 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA temp6 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA ls_route TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    DATA temp9 TYPE xsdboolean.
    CLEAR temp21.
    temp22-key = `UP`.
    temp22-x = 9.
    temp22-y = 0.
    temp22-width = 2.
    temp22-height = 4.
    INSERT temp22 INTO TABLE temp21.
    temp22-key = `DOWN`.
    temp22-x = 9.
    temp22-y = '4.3'.
    temp22-width = 2.
    temp22-height = 4.
    INSERT temp22 INTO TABLE temp21.
    lt_item = temp21.

    CLEAR temp23.
    temp24-key = `HALL`.
    temp24-x = 0.
    temp24-y = 0.
    temp24-width = 20.
    temp24-height = 12.
    INSERT temp24 INTO TABLE temp23.
    CLEAR temp4.
    temp4-x = 5.
    temp4-y = '4.15'.
    CLEAR temp6.
    temp6-x = 15.
    temp6-y = '4.15'.
    ls_route = /z2ui5/cl_cci_floor_route=>shortest(
        items      = lt_item
        areas      = temp23
        from_point = temp4
        to_point   = temp6
        cell       = 1 ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    temp9 = boolc( ls_route-distance > 12 ).
    cl_abap_unit_assert=>assert_true( temp9 ).

  ENDMETHOD.

  METHOD unknown_key_is_no_way.

    DATA temp25 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA ls_route TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    CLEAR temp25.
    temp25-x = 15.
    temp25-y = 2.
    ls_route = /z2ui5/cl_cci_floor_route=>shortest( items    = wall( )
                                                     from     = `NOBODY`
                                                     to_point = temp25 ).

    cl_abap_unit_assert=>assert_false( ls_route-found ).

  ENDMETHOD.

  METHOD nothing_given_is_no_way.
    DATA temp26 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_item.
    DATA temp5 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA temp7 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.

    cl_abap_unit_assert=>assert_false(
        /z2ui5/cl_cci_floor_route=>shortest( items = wall( ) )-found ).
    CLEAR temp26.
    CLEAR temp5.
    temp5-x = 1.
    temp5-y = 1.
    CLEAR temp7.
    temp7-x = 2.
    temp7-y = 2.
    cl_abap_unit_assert=>assert_false(
        /z2ui5/cl_cci_floor_route=>shortest(
            items      = temp26
            from_point = temp5
            to_point   = temp7 )-found ).

  ENDMETHOD.

  METHOD nearer_is_shorter.

    " what the distance is for: of two starts the one on the same side of
    " the wall is the nearer one, although the other is closer as the crow
    " flies
    DATA temp27 TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.
    DATA temp28 LIKE LINE OF temp27.
    DATA lt_area LIKE temp27.
    DATA temp29 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA temp6 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA ls_same_side TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    DATA temp30 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA temp7 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA ls_other_side TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    DATA temp10 TYPE xsdboolean.
    CLEAR temp27.
    temp28-key = `HALL`.
    temp28-x = 0.
    temp28-y = 0.
    temp28-width = 20.
    temp28-height = 10.
    INSERT temp28 INTO TABLE temp27.
    lt_area = temp27.

    CLEAR temp29.
    temp29-x = 18.
    temp29-y = 9.
    CLEAR temp6.
    temp6-x = 12.
    temp6-y = 1.
    ls_same_side = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        areas      = lt_area
        from_point = temp29
        to_point   = temp6
        cell       = '0.5' ).
    CLEAR temp30.
    temp30-x = 8.
    temp30-y = 1.
    CLEAR temp7.
    temp7-x = 12.
    temp7-y = 1.
    ls_other_side = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        areas      = lt_area
        from_point = temp30
        to_point   = temp7
        cell       = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_same_side-found ).
    cl_abap_unit_assert=>assert_true( ls_other_side-found ).
    temp10 = boolc( ls_same_side-distance < ls_other_side-distance ).
    cl_abap_unit_assert=>assert_true( temp10 ).

  ENDMETHOD.

  METHOD without_areas_around_the_edge.

    " nobody said where the ground ends: the way passes the wall above its
    " upper end, on the two cells of ground around the items
    DATA temp31 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA temp8 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point.
    DATA ls_route TYPE /z2ui5/cl_cci_floor_route=>ty_s_route.
    DATA temp11 TYPE xsdboolean.
    CLEAR temp31.
    temp31-x = 8.
    temp31-y = 1.
    CLEAR temp8.
    temp8-x = 12.
    temp8-y = 1.
    ls_route = /z2ui5/cl_cci_floor_route=>shortest(
        items      = wall( )
        from_point = temp31
        to_point   = temp8
        cell       = '0.5' ).

    cl_abap_unit_assert=>assert_true( ls_route-found ).
    temp11 = boolc( ls_route-distance < 9 ).
    cl_abap_unit_assert=>assert_true( temp11 ).

  ENDMETHOD.

ENDCLASS.
