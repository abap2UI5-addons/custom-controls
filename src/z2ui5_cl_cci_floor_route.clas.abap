"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - FloorPlan route</p>
"!
"! The shortest way between two places of a z2ui5_cl_cci_floor_plan plan,
"! around its boxes - as the points of a line the plan draws
"! (z2ui5_cl_cci_floor_plan=>ty_s_line-points) and as a distance, so that ABAP
"! can compare ways: which forklift is nearest, which lane is the closest one
"! with room.
"!
"! The plan is laid out as a grid of square cells. Every item is an obstacle,
"! grown by half a cell on each side: a gap between two items that is narrower
"! than one cell is closed, so a way never squeezes through between two lanes
"! that stand next to each other. An aisle has to be about two cells wide to
"! be driven through - make <em>cell</em> roughly the width of what drives.
"! A wall is an item like any other; an area is an outline and stops nothing.
"!
"! Where the plan has areas, they are the ground: no way leaves the rectangle
"! around them, so a wall that reaches the edge of a hall cannot be passed on
"! the outside. A plan without areas gets two cells of ground around its
"! items instead.
"!
"! A way starts and ends at an item (its key - the way then begins at the
"! free cells around it and is drawn from its centre) or at a point. On the
"! grid it is found by a breadth-first search, which is the shortest way in
"! steps; its corners are then pulled straight wherever nothing is in between,
"! so the line does not run in stairs.
"!
"! Nothing here needs a browser: the class works on the tables an app binds
"! to the control anyway.
CLASS z2ui5_cl_cci_floor_route DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE .

  PUBLIC SECTION.

    TYPES ty_number TYPE z2ui5_cl_cci_floor_plan=>ty_number.
    TYPES:
      BEGIN OF ty_s_route,
        "! abap_false: no way - an unknown key, no place given, or a place
        "! that is walled in
        found    TYPE abap_bool,
        "! the length of the line, in plan units
        distance TYPE ty_number,
        "! the line: at least two points when found
        points   TYPE z2ui5_cl_cci_floor_plan=>ty_t_point,
      END OF ty_s_route.

    "! The shortest way from one place to another.
    "!
    "! Give each end as an item key or as a point; a key wins. The point of an
    "! end is used as it is, also inside an item.
    "!
    "! @parameter items      | the boxes of the plan - every one an obstacle
    "! @parameter areas      | the outlines of the plan: the rectangle around
    "!                         them is the ground no way leaves
    "! @parameter from       | key of the item the way starts at
    "! @parameter from_point | or the point it starts at
    "! @parameter to         | key of the item the way ends at
    "! @parameter to_point   | or the point it ends at
    "! @parameter cell       | side of a grid cell in plan units; initial:
    "!                         1/150 of the longer side of the plan
    "! @parameter result     | found, distance and the points of the line
    CLASS-METHODS shortest
      IMPORTING
        items         TYPE z2ui5_cl_cci_floor_plan=>ty_t_item
        areas         TYPE z2ui5_cl_cci_floor_plan=>ty_t_area OPTIONAL
        from          TYPE string OPTIONAL
        from_point    TYPE z2ui5_cl_cci_floor_plan=>ty_s_point OPTIONAL
        to            TYPE string OPTIONAL
        to_point      TYPE z2ui5_cl_cci_floor_plan=>ty_s_point OPTIONAL
        cell          TYPE ty_number OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_s_route.

  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_xy,
        x TYPE f,
        y TYPE f,
      END OF ty_s_xy.
    TYPES ty_t_xy TYPE STANDARD TABLE OF ty_s_xy WITH EMPTY KEY.
    TYPES ty_t_index TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    TYPES ty_t_flag TYPE STANDARD TABLE OF abap_bool WITH EMPTY KEY.
    TYPES:
      "! one end of the way
      BEGIN OF ty_s_end,
        ok    TYPE abap_bool,
        "! where the line starts or ends
        at    TYPE ty_s_xy,
        "! the free cells the search may start from or arrive at
        cells TYPE ty_t_index,
      END OF ty_s_end.
    TYPES:
      "! the cells an item covers, grown by half a cell: columns and rows
      "! from 0
      BEGIN OF ty_s_span,
        col1 TYPE i,
        col2 TYPE i,
        row1 TYPE i,
        row2 TYPE i,
      END OF ty_s_span.

    "! a grid larger than this is made coarser
    CONSTANTS c_max_cells TYPE i VALUE 90000.

    "! the ground the grid covers
    DATA mv_any     TYPE abap_bool.
    "! cells of ground around it: none where areas say where it ends
    DATA mv_margin  TYPE i.
    DATA mv_x1      TYPE f.
    DATA mv_y1      TYPE f.
    DATA mv_x2      TYPE f.
    DATA mv_y2      TYPE f.
    "! the grid: its corner, the side of a cell, columns and rows
    DATA mv_x0      TYPE f.
    DATA mv_y0      TYPE f.
    DATA mv_cell    TYPE f.
    DATA mv_cols    TYPE i.
    DATA mv_rows    TYPE i.
    DATA mt_blocked TYPE ty_t_flag.
    "! the search: 0 not seen, -1 a start, else the cell it came from
    DATA mt_from    TYPE ty_t_index.
    DATA mt_goal    TYPE ty_t_flag.
    DATA mt_queue   TYPE ty_t_index.

    "! the ground grows to hold a rectangle
    METHODS ground_add
      IMPORTING
        x      TYPE f
        y      TYPE f
        width  TYPE f DEFAULT 0
        height TYPE f DEFAULT 0.

    "! the ground everything stands on; abap_false when there is none
    METHODS ground_measure
      IMPORTING
        items         TYPE z2ui5_cl_cci_floor_plan=>ty_t_item
        areas         TYPE z2ui5_cl_cci_floor_plan=>ty_t_area
        from_point    TYPE z2ui5_cl_cci_floor_plan=>ty_s_point
        to_point      TYPE z2ui5_cl_cci_floor_plan=>ty_s_point
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! lays the grid over the ground and marks the cells the items cover
    METHODS grid_build
      IMPORTING
        items TYPE z2ui5_cl_cci_floor_plan=>ty_t_item
        cell  TYPE ty_number.

    METHODS span_of
      IMPORTING
        item          TYPE z2ui5_cl_cci_floor_plan=>ty_s_item
      RETURNING
        VALUE(result) TYPE ty_s_span.

    "! an end of the way as a place and the cells that belong to it
    METHODS end_of
      IMPORTING
        items         TYPE z2ui5_cl_cci_floor_plan=>ty_t_item
        key           TYPE string
        point         TYPE z2ui5_cl_cci_floor_plan=>ty_s_point
      RETURNING
        VALUE(result) TYPE ty_s_end.

    "! the end at a point: the cell it lies in
    METHODS end_at_point
      IMPORTING
        point         TYPE z2ui5_cl_cci_floor_plan=>ty_s_point
      RETURNING
        VALUE(result) TYPE ty_s_end.

    "! the free cells around an item: the ring one cell outside of what it
    "! covers
    METHODS ring_of
      IMPORTING
        span          TYPE ty_s_span
      RETURNING
        VALUE(result) TYPE ty_t_index.

    "! index of the cell in mt_blocked, 0 outside the grid
    METHODS index_of
      IMPORTING
        col           TYPE i
        row           TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! index of the cell when it is on the grid and free, else 0
    METHODS free_index_of
      IMPORTING
        col           TYPE i
        row           TYPE i
      RETURNING
        VALUE(result) TYPE i.

    METHODS centre_of
      IMPORTING
        index         TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_xy.

    "! index of the free cell a point lies in, 0 when there is none
    METHODS free_cell_at
      IMPORTING
        x             TYPE f
        y             TYPE f
      RETURNING
        VALUE(result) TYPE i.

    "! breadth-first from every start cell to the first goal cell reached:
    "! the cells of the way, start first; empty when there is none
    METHODS search
      IMPORTING
        starts        TYPE ty_t_index
        goals         TYPE ty_t_index
      RETURNING
        VALUE(result) TYPE ty_t_index.

    "! the search steps from one cell onto a neighbour, if it may
    METHODS search_step
      IMPORTING
        from TYPE i
        col  TYPE i
        row  TYPE i.

    "! nothing stands between two points
    METHODS is_clear
      IMPORTING
        a             TYPE ty_s_xy
        b             TYPE ty_s_xy
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! leaves out every point the way does not need
    METHODS straighten
      IMPORTING
        points        TYPE ty_t_xy
      RETURNING
        VALUE(result) TYPE ty_t_xy.

    "! the way as the line the plan draws, with its length
    METHODS line_of
      IMPORTING
        way           TYPE ty_t_xy
      RETURNING
        VALUE(result) TYPE ty_s_route.

ENDCLASS.


CLASS z2ui5_cl_cci_floor_route IMPLEMENTATION.

  METHOD shortest.

    DATA lt_way TYPE ty_t_xy.

    DATA(lo_route) = NEW z2ui5_cl_cci_floor_route( ).

    IF lo_route->ground_measure( items      = items
                                 areas      = areas
                                 from_point = from_point
                                 to_point   = to_point ) = abap_false.
      RETURN.
    ENDIF.
    lo_route->grid_build( items = items
                          cell  = cell ).

    DATA(ls_from) = lo_route->end_of( items = items
                                      key   = from
                                      point = from_point ).
    DATA(ls_to) = lo_route->end_of( items = items
                                    key   = to
                                    point = to_point ).
    IF ls_from-ok = abap_false OR ls_to-ok = abap_false.
      RETURN.
    ENDIF.

    DATA(lt_cells) = lo_route->search( starts = ls_from-cells
                                       goals  = ls_to-cells ).
    IF lt_cells IS INITIAL.
      RETURN.
    ENDIF.

    " the line is drawn from place to place, not from cell to cell - and
    " straightened with its ends, so that it does not bend to the centre of
    " the first and the last cell where nothing is in between
    INSERT ls_from-at INTO TABLE lt_way.
    LOOP AT lt_cells INTO DATA(lv_index).
      INSERT lo_route->centre_of( lv_index ) INTO TABLE lt_way.
    ENDLOOP.
    INSERT ls_to-at INTO TABLE lt_way.
    lt_way = lo_route->straighten( lt_way ).

    result = lo_route->line_of( lt_way ).

  ENDMETHOD.

  METHOD line_of.

    DATA lv_length TYPE f.
    DATA ls_last TYPE ty_s_xy.

    LOOP AT way INTO DATA(ls_xy).
      IF sy-tabix > 1.
        IF ls_xy = ls_last.
          CONTINUE.
        ENDIF.
        lv_length = lv_length + sqrt( ( ls_xy-x - ls_last-x ) ** 2 + ( ls_xy-y - ls_last-y ) ** 2 ).
      ENDIF.
      INSERT VALUE #( x = round( val = ls_xy-x
                                 dec = 3 )
                      y = round( val = ls_xy-y
                                 dec = 3 ) ) INTO TABLE result-points.
      ls_last = ls_xy.
    ENDLOOP.

    " both ends at the same place: still a line of two points
    IF lines( result-points ) = 1.
      INSERT result-points[ 1 ] INTO TABLE result-points.
    ENDIF.

    result-distance = round( val = lv_length
                             dec = 3 ).
    result-found    = abap_true.

  ENDMETHOD.

  METHOD ground_add.

    IF mv_any = abap_false.
      mv_x1  = x.
      mv_y1  = y.
      mv_x2  = x + width.
      mv_y2  = y + height.
      mv_any = abap_true.
      RETURN.
    ENDIF.

    mv_x1 = nmin( val1 = mv_x1
                  val2 = x ).
    mv_y1 = nmin( val1 = mv_y1
                  val2 = y ).
    mv_x2 = nmax( val1 = mv_x2
                  val2 = x + width ).
    mv_y2 = nmax( val1 = mv_y2
                  val2 = y + height ).

  ENDMETHOD.

  METHOD ground_measure.

    LOOP AT items INTO DATA(ls_item) WHERE width > 0 AND height > 0.
      ground_add( x      = CONV #( ls_item-x )
                  y      = CONV #( ls_item-y )
                  width  = CONV #( ls_item-width )
                  height = CONV #( ls_item-height ) ).
    ENDLOOP.

    LOOP AT areas INTO DATA(ls_area) WHERE width > 0 AND height > 0.
      ground_add( x      = CONV #( ls_area-x )
                  y      = CONV #( ls_area-y )
                  width  = CONV #( ls_area-width )
                  height = CONV #( ls_area-height ) ).
    ENDLOOP.

    " points alone are no plan
    IF mv_any = abap_false.
      RETURN.
    ENDIF.

    " without areas nobody said where the ground ends: two cells around the
    " items, so that a way can pass the one that stands at the edge
    mv_margin = COND #( WHEN areas IS INITIAL THEN 2 ELSE 0 ).

    " a point somebody starts from lies on the ground as well
    IF from_point IS NOT INITIAL.
      ground_add( x = CONV #( from_point-x )
                  y = CONV #( from_point-y ) ).
    ENDIF.
    IF to_point IS NOT INITIAL.
      ground_add( x = CONV #( to_point-x )
                  y = CONV #( to_point-y ) ).
    ENDIF.

    result = xsdbool( mv_x2 > mv_x1 OR mv_y2 > mv_y1 ).

  ENDMETHOD.

  METHOD grid_build.

    mv_cell = cell.
    IF mv_cell <= 0.
      mv_cell = nmax( val1 = mv_x2 - mv_x1
                      val2 = mv_y2 - mv_y1 ) / 150.
    ENDIF.

    DO.
      mv_x0   = mv_x1 - mv_margin * mv_cell.
      mv_y0   = mv_y1 - mv_margin * mv_cell.
      mv_cols = ceil( ( mv_x2 - mv_x1 ) / mv_cell ) + 2 * mv_margin.
      mv_rows = ceil( ( mv_y2 - mv_y1 ) / mv_cell ) + 2 * mv_margin.
      IF mv_cols * mv_rows <= c_max_cells.
        EXIT.
      ENDIF.
      " too fine for the plan: coarser, until it fits
      mv_cell = mv_cell * 2.
    ENDDO.

    CLEAR mt_blocked.
    DO mv_cols * mv_rows TIMES.
      INSERT abap_false INTO TABLE mt_blocked.
    ENDDO.

    LOOP AT items INTO DATA(ls_item) WHERE width > 0 AND height > 0.
      DATA(ls_span) = span_of( ls_item ).
      DATA(lv_row) = ls_span-row1.
      WHILE lv_row <= ls_span-row2.
        DATA(lv_col) = ls_span-col1.
        WHILE lv_col <= ls_span-col2.
          DATA(lv_index) = index_of( col = lv_col
                                     row = lv_row ).
          IF lv_index > 0.
            mt_blocked[ lv_index ] = abap_true.
          ENDIF.
          lv_col = lv_col + 1.
        ENDWHILE.
        lv_row = lv_row + 1.
      ENDWHILE.
    ENDLOOP.

  ENDMETHOD.

  METHOD span_of.

    " the cells whose centre lies in the item grown by half a cell
    result-col1 = ceil( ( item-x - mv_x0 ) / mv_cell - 1 ).
    result-col2 = floor( ( item-x + item-width - mv_x0 ) / mv_cell ).
    result-row1 = ceil( ( item-y - mv_y0 ) / mv_cell - 1 ).
    result-row2 = floor( ( item-y + item-height - mv_y0 ) / mv_cell ).

  ENDMETHOD.

  METHOD end_of.

    IF key IS INITIAL.
      result = end_at_point( point ).
      RETURN.
    ENDIF.

    DATA(ls_item) = VALUE #( items[ key = key ] OPTIONAL ).
    IF ls_item-width <= 0 OR ls_item-height <= 0.
      " an unknown key, or an item without a size
      RETURN.
    ENDIF.

    result-at-x  = ls_item-x + ls_item-width / 2.
    result-at-y  = ls_item-y + ls_item-height / 2.
    result-cells = ring_of( span_of( ls_item ) ).
    " walled in on every side: no way to it
    result-ok    = xsdbool( result-cells IS NOT INITIAL ).

  ENDMETHOD.

  METHOD end_at_point.

    IF point IS INITIAL.
      RETURN.
    ENDIF.

    result-at-x = point-x.
    result-at-y = point-y.

    " a point inside an item starts at the cell it lies in all the same
    DATA(lv_col) = CONV i( floor( ( result-at-x - mv_x0 ) / mv_cell ) ).
    DATA(lv_row) = CONV i( floor( ( result-at-y - mv_y0 ) / mv_cell ) ).
    DATA(lv_index) = index_of( col = lv_col
                               row = lv_row ).
    IF lv_index = 0.
      RETURN.
    ENDIF.

    INSERT lv_index INTO TABLE result-cells.
    result-ok = abap_true.

  ENDMETHOD.

  METHOD ring_of.

    DATA(lv_row) = span-row1.
    WHILE lv_row <= span-row2.
      DATA(lv_index) = free_index_of( col = span-col1 - 1
                                row = lv_row ).
      IF lv_index > 0.
        INSERT lv_index INTO TABLE result.
      ENDIF.
      lv_index = free_index_of( col = span-col2 + 1
                                row = lv_row ).
      IF lv_index > 0.
        INSERT lv_index INTO TABLE result.
      ENDIF.
      lv_row = lv_row + 1.
    ENDWHILE.

    DATA(lv_col) = span-col1.
    WHILE lv_col <= span-col2.
      lv_index = free_index_of( col = lv_col
                                row = span-row1 - 1 ).
      IF lv_index > 0.
        INSERT lv_index INTO TABLE result.
      ENDIF.
      lv_index = free_index_of( col = lv_col
                                row = span-row2 + 1 ).
      IF lv_index > 0.
        INSERT lv_index INTO TABLE result.
      ENDIF.
      lv_col = lv_col + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD index_of.

    IF col < 0 OR row < 0 OR col >= mv_cols OR row >= mv_rows.
      RETURN.
    ENDIF.
    result = row * mv_cols + col + 1.

  ENDMETHOD.

  METHOD free_index_of.

    DATA(lv_index) = index_of( col = col
                               row = row ).
    IF lv_index = 0.
      RETURN.
    ENDIF.
    DATA(lv_blocked) = mt_blocked[ lv_index ].
    IF lv_blocked = abap_false.
      result = lv_index.
    ENDIF.

  ENDMETHOD.

  METHOD centre_of.

    DATA(lv_row) = ( index - 1 ) DIV mv_cols.
    DATA(lv_col) = ( index - 1 ) MOD mv_cols.
    result-x = mv_x0 + ( lv_col + '0.5' ) * mv_cell.
    result-y = mv_y0 + ( lv_row + '0.5' ) * mv_cell.

  ENDMETHOD.

  METHOD free_cell_at.

    DATA(lv_col) = CONV i( floor( ( x - mv_x0 ) / mv_cell ) ).
    DATA(lv_row) = CONV i( floor( ( y - mv_y0 ) / mv_cell ) ).
    result = free_index_of( col = lv_col
                            row = lv_row ).

  ENDMETHOD.

  METHOD search.

    CLEAR mt_from.
    CLEAR mt_goal.
    CLEAR mt_queue.
    DO lines( mt_blocked ) TIMES.
      INSERT 0 INTO TABLE mt_from.
      INSERT abap_false INTO TABLE mt_goal.
    ENDDO.

    LOOP AT goals INTO DATA(lv_index).
      mt_goal[ lv_index ] = abap_true.
    ENDLOOP.

    LOOP AT starts INTO lv_index.
      DATA(lv_seen) = mt_from[ lv_index ].
      IF lv_seen <> 0.
        CONTINUE.
      ENDIF.
      mt_from[ lv_index ] = -1.
      INSERT lv_index INTO TABLE mt_queue.
    ENDLOOP.

    " the queue grows while it is read
    DATA(lv_found) = 0.
    DATA(lv_read) = 1.
    WHILE lines( mt_queue ) >= lv_read.
      lv_index = mt_queue[ lv_read ].
      lv_read = lv_read + 1.

      DATA(lv_is_goal) = mt_goal[ lv_index ].
      IF lv_is_goal = abap_true.
        lv_found = lv_index.
        EXIT.
      ENDIF.

      DATA(lv_row) = ( lv_index - 1 ) DIV mv_cols.
      DATA(lv_col) = ( lv_index - 1 ) MOD mv_cols.
      search_step( from = lv_index
                   col  = lv_col + 1
                   row  = lv_row ).
      search_step( from = lv_index
                   col  = lv_col - 1
                   row  = lv_row ).
      search_step( from = lv_index
                   col  = lv_col
                   row  = lv_row + 1 ).
      search_step( from = lv_index
                   col  = lv_col
                   row  = lv_row - 1 ).
    ENDWHILE.

    " back from the goal to the start it was reached from
    lv_index = lv_found.
    WHILE lv_index > 0.
      INSERT lv_index INTO result INDEX 1.
      lv_index = mt_from[ lv_index ].
    ENDWHILE.

  ENDMETHOD.

  METHOD search_step.

    DATA(lv_next) = index_of( col = col
                              row = row ).
    IF lv_next = 0.
      RETURN.
    ENDIF.

    DATA(lv_seen) = mt_from[ lv_next ].
    IF lv_seen <> 0.
      RETURN.
    ENDIF.

    " a goal is entered even when an item covers it: the point of an end
    " may lie inside one
    DATA(lv_blocked) = mt_blocked[ lv_next ].
    DATA(lv_is_goal) = mt_goal[ lv_next ].
    IF lv_blocked = abap_true AND lv_is_goal = abap_false.
      RETURN.
    ENDIF.

    mt_from[ lv_next ] = from.
    INSERT lv_next INTO TABLE mt_queue.

  ENDMETHOD.

  METHOD is_clear.

    DATA(lv_length) = sqrt( ( b-x - a-x ) ** 2 + ( b-y - a-y ) ** 2 ).
    " a look every quarter of a cell: nothing a cell wide is stepped over
    DATA(lv_steps) = CONV i( ceil( lv_length / ( mv_cell / 4 ) ) ).

    result = abap_true.
    DO lv_steps TIMES.
      DATA(lv_share) = CONV f( sy-index / lv_steps ).
      DATA(lv_x) = CONV f( a-x + ( b-x - a-x ) * lv_share ).
      DATA(lv_y) = CONV f( a-y + ( b-y - a-y ) * lv_share ).
      IF free_cell_at( x = lv_x
                       y = lv_y ) = 0.
        result = abap_false.
        RETURN.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD straighten.

    DATA(lv_count) = lines( points ).
    IF lv_count <= 2.
      result = points.
      RETURN.
    ENDIF.

    " from each point straight to the farthest one that can be seen
    DATA(lv_at) = 1.
    DATA(ls_at) = points[ 1 ].
    INSERT ls_at INTO TABLE result.

    WHILE lv_at < lv_count.
      DATA(lv_far) = lv_count.
      WHILE lv_at + 1 < lv_far.
        IF is_clear( a = ls_at
                     b = points[ lv_far ] ) = abap_true.
          EXIT.
        ENDIF.
        lv_far = lv_far - 1.
      ENDWHILE.
      lv_at = lv_far.
      ls_at = points[ lv_at ].
      INSERT ls_at INTO TABLE result.
    ENDWHILE.

  ENDMETHOD.

ENDCLASS.
