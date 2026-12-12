"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - FloorPlan layout</p>
"!
"! Places for the boxes of a z2ui5_cl_cci_floor_plan plan that have none,
"! and the outlines around groups of boxes - so that a plan can be drawn
"! before anybody has measured every place.
"!
"! <ul><li><em>flow( )</em> keeps the boxes that are placed where they are
"! and puts the others below them, row by row: a block of rows per group, at
"! most <em>per_row</em> boxes a row</li>
"! <li><em>areas( )</em> works out one outline per group - the rectangle
"! around its boxes plus a margin, with room for the title on top</li></ul>
"!
"! A box is a key, a group and a rectangle; copy the result into the items
"! and areas of the plan (MOVE-CORRESPONDING takes key, x, y, width and
"! height). Nothing here needs a browser.
CLASS /z2ui5/cl_cci_floor_layout DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES ty_number TYPE /z2ui5/cl_cci_floor_plan=>ty_number.
    TYPES:
      "! One box of the plan
      BEGIN OF ty_s_box,
        "! the key of the item
        key    TYPE string,
        "! what the box belongs to - a hall, a storage type; one outline each
        group  TYPE string,
        "! left edge
        x      TYPE ty_number,
        "! top edge
        y      TYPE ty_number,
        width  TYPE ty_number,
        height TYPE ty_number,
        "! abap_true: x and y are known and stay; abap_false: flow( ) sets them
        placed TYPE abap_bool,
      END OF ty_s_box.
    TYPES ty_t_box TYPE STANDARD TABLE OF ty_s_box WITH DEFAULT KEY.

    "! The boxes, those without a place put below the placed ones.
    "!
    "! The boxes without a place are laid out in the order given, from left
    "! to right: a new row after per_row boxes, a new block of rows where the
    "! group changes - sort them by group first. A row is as high as its
    "! highest box.
    "!
    "! @parameter boxes     | the boxes - placed or not
    "! @parameter per_row   | boxes a row at most; 0 or less: one row a group
    "! @parameter gap       | room between two boxes of a row
    "! @parameter row_gap   | room between two rows of a group
    "! @parameter group_gap | room above a group - below the placed boxes and
    "!                        between two groups; room for an outline and its
    "!                        title
    "! @parameter start     | the top left corner of the first row when no box
    "!                        is placed; else the first row starts at the left
    "!                        edge of the placed boxes, group_gap below them
    "! @parameter result    | all boxes in the order given, every one placed
    CLASS-METHODS flow
      IMPORTING
        boxes         TYPE ty_t_box
        per_row       TYPE i DEFAULT 10
        gap           TYPE ty_number DEFAULT 1
        row_gap       TYPE ty_number DEFAULT 1
        group_gap     TYPE ty_number DEFAULT 6
        start         TYPE /z2ui5/cl_cci_floor_plan=>ty_s_point OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_box.

    "! One outline per group: the rectangle around its boxes, grown by
    "! margin on every side and by title_space more on top for the title.
    "! Key and title are the group; the areas come in the order the groups
    "! first appear. Boxes without a group make an outline as well.
    "!
    "! @parameter boxes       | the boxes, with their places
    "! @parameter margin      | room between the boxes and the outline
    "! @parameter title_space | further room on top, for the title
    "! @parameter result      | the areas of the plan
    CLASS-METHODS areas
      IMPORTING
        boxes         TYPE ty_t_box
        margin        TYPE ty_number DEFAULT 1
        title_space   TYPE ty_number DEFAULT 2
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.

  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_bounds,
        "! abap_false: no box is placed
        any    TYPE abap_bool,
        left   TYPE ty_number,
        bottom TYPE ty_number,
      END OF ty_s_bounds.

    "! the left and the bottom edge of the placed boxes
    CLASS-METHODS bounds
      IMPORTING
        boxes         TYPE ty_t_box
      RETURNING
        VALUE(result) TYPE ty_s_bounds.

ENDCLASS.


CLASS /z2ui5/cl_cci_floor_layout IMPLEMENTATION.

  METHOD flow.

    DATA lv_deep  TYPE ty_number.
    DATA lv_group TYPE string.
    DATA temp46 LIKE sy-subrc.
    DATA ls_bounds TYPE /z2ui5/cl_cci_floor_layout=>ty_s_bounds.
    DATA temp47 TYPE ty_number.
    DATA lv_x0 LIKE temp47.
    DATA temp48 TYPE ty_number.
    DATA lv_y LIKE temp48.
    DATA lv_x LIKE lv_x0.
    DATA lv_col TYPE i.
    DATA lv_first LIKE abap_true.
    FIELD-SYMBOLS <ls_box> LIKE LINE OF result.

    result = boxes.
    READ TABLE result WITH KEY placed = abap_false TRANSPORTING NO FIELDS.
    temp46 = sy-subrc.
    IF NOT temp46 = 0.
      RETURN.
    ENDIF.

    ls_bounds = bounds( result ).
    IF ls_bounds-any = abap_true.
      temp47 = ls_bounds-left.
    ELSE.
      temp47 = start-x.
    ENDIF.
    lv_x0 = temp47.
    IF ls_bounds-any = abap_true.
      temp48 = ls_bounds-bottom + group_gap.
    ELSE.
      temp48 = start-y.
    ENDIF.
    lv_y = temp48.
    lv_x = lv_x0.
    lv_col   = 0.
    lv_first = abap_true.

    LOOP AT result ASSIGNING <ls_box> WHERE placed = abap_false.

      IF lv_first = abap_false.
        IF <ls_box>-group <> lv_group.
          lv_y    = lv_y + lv_deep + group_gap.
          lv_col  = 0.
          lv_deep = 0.
        ELSEIF per_row > 0 AND lv_col >= per_row.
          lv_y    = lv_y + lv_deep + row_gap.
          lv_col  = 0.
          lv_deep = 0.
        ENDIF.
      ENDIF.
      lv_first = abap_false.
      lv_group = <ls_box>-group.

      IF lv_col = 0.
        lv_x = lv_x0.
      ENDIF.
      <ls_box>-x = lv_x.
      <ls_box>-y = lv_y.
      lv_x = lv_x + <ls_box>-width + gap.
      IF <ls_box>-height > lv_deep.
        lv_deep = <ls_box>-height.
      ENDIF.
      lv_col = lv_col + 1.

    ENDLOOP.

  ENDMETHOD.

  METHOD areas.

    DATA ls_box LIKE LINE OF boxes.
      DATA temp49 TYPE ty_number.
      DATA lv_left LIKE temp49.
      DATA temp50 TYPE ty_number.
      DATA lv_top LIKE temp50.
      DATA temp51 TYPE ty_number.
      DATA lv_right LIKE temp51.
      DATA temp52 TYPE ty_number.
      DATA lv_bottom LIKE temp52.
      DATA lv_index TYPE i.
      DATA temp3 LIKE sy-subrc.
        DATA temp53 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_area.
      DATA ls_area LIKE LINE OF result.
      FIELD-SYMBOLS <temp4> LIKE LINE OF result.
      DATA temp5 LIKE sy-tabix.
    LOOP AT boxes INTO ls_box.

      temp49 = ls_box-x - margin.
      lv_left = temp49.
      temp50 = ls_box-y - margin - title_space.
      lv_top = temp50.
      temp51 = ls_box-x + ls_box-width + margin.
      lv_right = temp51.
      temp52 = ls_box-y + ls_box-height + margin.
      lv_bottom = temp52.

      READ TABLE result WITH KEY key = ls_box-group TRANSPORTING NO FIELDS.
      IF sy-subrc = 0.
        temp3 = sy-tabix.
      ELSE.
        temp3 = 0.
      ENDIF.
      lv_index = temp3.
      IF lv_index = 0.
        CLEAR temp53.
        temp53-key = ls_box-group.
        temp53-title = ls_box-group.
        temp53-x = lv_left.
        temp53-y = lv_top.
        temp53-width = lv_right - lv_left.
        temp53-height = lv_bottom - lv_top.
        INSERT temp53 INTO TABLE result.
        CONTINUE.
      ENDIF.

      " grow the outline: right and bottom edge first - they need the old
      " corner
      temp5 = sy-tabix.
      READ TABLE result INDEX lv_index ASSIGNING <temp4>.
      sy-tabix = temp5.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_area = <temp4>.
      IF ls_area-x + ls_area-width > lv_right.
        lv_right = ls_area-x + ls_area-width.
      ENDIF.
      IF ls_area-y + ls_area-height > lv_bottom.
        lv_bottom = ls_area-y + ls_area-height.
      ENDIF.
      IF ls_area-x < lv_left.
        lv_left = ls_area-x.
      ENDIF.
      IF ls_area-y < lv_top.
        lv_top = ls_area-y.
      ENDIF.
      ls_area-x      = lv_left.
      ls_area-y      = lv_top.
      ls_area-width  = lv_right - lv_left.
      ls_area-height = lv_bottom - lv_top.
      MODIFY result FROM ls_area INDEX lv_index.

    ENDLOOP.

  ENDMETHOD.

  METHOD bounds.

    " plain comparisons: nmin and nmax lose the decimals in the transpiled
    " runtime the unit tests run on
    DATA ls_box LIKE LINE OF boxes.
    LOOP AT boxes INTO ls_box WHERE placed = abap_true.
      IF result-any = abap_false OR ls_box-x < result-left.
        result-left = ls_box-x.
      ENDIF.
      IF result-any = abap_false OR ls_box-y + ls_box-height > result-bottom.
        result-bottom = ls_box-y + ls_box-height.
      ENDIF.
      result-any = abap_true.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
