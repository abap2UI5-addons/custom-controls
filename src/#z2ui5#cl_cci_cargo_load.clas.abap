"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - CargoLoad</p>
"!
"! The ABAP half of the z2ui5_cci.cc.CargoLoad custom control: the view
"! builder that emits its XML element, the type of an item, and the rules of
"! loading - what may stand where, how the load is balanced, and a plan that
"! loads what waits.
"!
"! A load floor in 3D that the user loads by hand: the floor of a truck, a
"! container, a pallet or a shelf as a grid of cells, and the items of a table
"! on it. An item that is not <em>loaded</em> waits on the dock beside the
"! floor. The user drags an item onto the floor, to another place, onto another
"! item or back to the dock - with the mouse, a finger or the keyboard; the
"! control writes the place into the bound table and raises <em>change</em>.
"! A drop that is not allowed puts the item back and raises <em>reject</em>
"! with a value of cs_reason.
"!
"! The floor is measured in cells: x along it from its front, y across it,
"! both from 0. What a cell is - 40 cm, a pallet place, a carton - is up to the
"! app.
"!
"! The control refuses what refusal( ) refuses, so the user sees at once what
"! does not go. The table that comes back is still input: check it with
"! refusal( ) before it is posted.
"!
"! The JavaScript draws with three.js (WebGL 2), shipped with this repository
"! as a class under src/01 and served by the abap2UI5 core. Where WebGL is not
"! available the control says so instead of drawing.
CLASS /z2ui5/cl_cci_cargo_load DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of the field state: the semantic colours of the UI5 theme
      BEGIN OF cs_state,
        none        TYPE string VALUE ``,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    CONSTANTS:
      "! Why an item may not stand where it is put: the result of refusal( )
      "! and the parameter reason of the event reject
      BEGIN OF cs_reason,
        "! it may
        none     TYPE string VALUE ``,
        "! another item stands on it - that one has to go first
        covered  TYPE string VALUE `covered`,
        "! the load would weigh more than the floor carries
        payload  TYPE string VALUE `payload`,
        "! the item below is missing, smaller, already carries one, or the
        "! stack would be higher than allowed
        support  TYPE string VALUE `support`,
        "! not, or not fully, on the floor
        outside  TYPE string VALUE `outside`,
        "! another item is in the way
        occupied TYPE string VALUE `occupied`,
      END OF cs_reason.

    CONSTANTS:
      "! Values of the parameter action of the event change
      BEGIN OF cs_action,
        "! from the dock onto the floor
        load   TYPE string VALUE `load`,
        "! to another place on the floor
        move   TYPE string VALUE `move`,
        "! onto another item
        stack  TYPE string VALUE `stack`,
        "! turned by a quarter
        turn   TYPE string VALUE `turn`,
        "! back to the dock
        unload TYPE string VALUE `unload`,
      END OF cs_action.

    CONSTANTS:
      "! How plan( ) loads
      BEGIN OF cs_strategy,
        "! every item as far to the front as it goes
        front    TYPE string VALUE `front`,
        "! the heaviest first, around the middle of the floor
        balanced TYPE string VALUE `balanced`,
      END OF cs_strategy.

    "! A weight, a height in cells or a place of the centre of mass
    TYPES ty_number TYPE p LENGTH 9 DECIMALS 3.

    TYPES:
      "! One item of the load: a pallet, a carton, a crate.
      BEGIN OF ty_s_item,
        "! unique in the table
        key    TYPE string,
        "! the cell its front left corner stands on
        x      TYPE i,
        y      TYPE i,
        "! the cells it takes along and across the floor
        width  TYPE i,
        depth  TYPE i,
        "! how high it is, in cells; initial: one
        height TYPE ty_number,
        weight TYPE ty_number,
        "! the key of the item it stands on; initial: on the floor
        on     TYPE string,
        "! on the floor - else it waits on the dock
        loaded TYPE abap_bool,
        "! a value of cs_state
        state  TYPE string,
        "! any CSS colour; overrides the colour of the state
        color  TYPE string,
        "! first line of the tooltip, default the key
        title  TYPE string,
        "! second line of the tooltip
        text   TYPE string,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

    TYPES:
      "! The load as a whole.
      BEGIN OF ty_s_balance,
        "! how many items are loaded
        count  TYPE i,
        weight TYPE ty_number,
        "! the weight that rests on the front and on the rear end of the floor
        front  TYPE ty_number,
        rear   TYPE ty_number,
        "! the centre of mass, in cells; the middle of the floor when empty
        x      TYPE ty_number,
        y      TYPE ty_number,
        "! the share of the floor that is covered, in percent
        fill   TYPE i,
      END OF ty_s_balance.

    "! Emit &lt;z2ui5_cci:CargoLoad/&gt; into an existing view.
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter items        | bind two-way of a ty_t_item table
    "! @parameter floorwidth   | the cells of the floor along it, default 10
    "! @parameter floordepth   | the cells of the floor across it, default 5
    "! @parameter payload      | the weight the floor carries; empty: any
    "! @parameter levels       | how many items may stand on one another, the
    "!                           one on the floor counted, default 2
    "! @parameter vehicle      | the truck around the floor - cab, frame and wheels, default true
    "! @parameter showbalance  | the dot at the centre of mass, default true
    "! @parameter editable     | the user may move the items, default true
    "! @parameter selectedkey  | bind two-way; the key of the selected item
    "! @parameter azimuth      | degrees the camera stands around the floor,
    "!                           default 30: seen from the rear end
    "! @parameter tilt         | degrees the camera stands above the floor, default 32
    "! @parameter showcontrols | the buttons that zoom and reset the camera, default true
    "! @parameter title        | what a screen reader calls the picture
    "! @parameter width        | CSS width, default 100%
    "! @parameter height       | CSS height, default 460px
    "! @parameter change       | client->_event( ... ) once an item stands
    "!                           elsewhere; parameters key and action (cs_action)
    "! @parameter reject       | client->_event( ... ) on a drop that is not
    "!                           allowed; parameters key and reason (cs_reason)
    "! @parameter select       | client->_event( ... ) on a click on an item; parameter key
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        items         TYPE string
        floorwidth    TYPE string OPTIONAL
        floordepth    TYPE string OPTIONAL
        payload       TYPE string OPTIONAL
        levels        TYPE string OPTIONAL
        vehicle       TYPE string OPTIONAL
        showbalance   TYPE string OPTIONAL
        editable      TYPE string OPTIONAL
        selectedkey   TYPE string OPTIONAL
        azimuth       TYPE string OPTIONAL
        tilt          TYPE string OPTIONAL
        showcontrols  TYPE string OPTIONAL
        title         TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        change        TYPE string OPTIONAL
        reject        TYPE string OPTIONAL
        select        TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

    "! Why an item may not stand where its fields say, among the other loaded
    "! items of the table - the row of its own key in items is ignored, so both
    "! a row of the table and a place that is only tried can be asked.
    "!
    "! @parameter items      | the load
    "! @parameter item       | the item and the place to check
    "! @parameter floorwidth | the cells of the floor along it
    "! @parameter floordepth | the cells of the floor across it
    "! @parameter payload    | the weight the floor carries; 0: any
    "! @parameter levels     | how many items may stand on one another
    "! @parameter result     | a value of cs_reason; initial: it may
    CLASS-METHODS refusal
      IMPORTING
        items         TYPE ty_t_item
        item          TYPE ty_s_item
        floorwidth    TYPE i
        floordepth    TYPE i
        payload       TYPE ty_number DEFAULT 0
        levels        TYPE i DEFAULT 2
      RETURNING
        VALUE(result) TYPE string.

    "! The weight of the load, how it rests on the two ends of the floor, its
    "! centre of mass and the share of the floor it covers.
    "!
    "! @parameter items      | the load; what is not loaded does not count
    "! @parameter floorwidth | the cells of the floor along it
    "! @parameter floordepth | the cells of the floor across it
    "! @parameter result     | the balance
    CLASS-METHODS balance
      IMPORTING
        items         TYPE ty_t_item
        floorwidth    TYPE i
        floordepth    TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_balance.

    "! Load what waits on the dock: every item that is not loaded gets the best
    "! free place on the floor, as it stands or turned by a quarter. What is
    "! loaded stays where it is; what finds no place, or would exceed the
    "! payload, stays on the dock. Nothing is stacked.
    "!
    "! @parameter items      | the load
    "! @parameter floorwidth | the cells of the floor along it
    "! @parameter floordepth | the cells of the floor across it
    "! @parameter payload    | the weight the floor carries; 0: any
    "! @parameter strategy   | a value of cs_strategy
    "! @parameter result     | the items, in their order, with their places
    CLASS-METHODS plan
      IMPORTING
        items         TYPE ty_t_item
        floorwidth    TYPE i
        floordepth    TYPE i
        payload       TYPE ty_number DEFAULT 0
        strategy      TYPE string DEFAULT cs_strategy-front
      RETURNING
        VALUE(result) TYPE ty_t_item.

  PROTECTED SECTION.
  PRIVATE SECTION.

    "! On which level an item stands: 1 on the floor, 2 on an item on the
    "! floor, and so on.
    CLASS-METHODS level
      IMPORTING
        items         TYPE ty_t_item
        key           TYPE string
      RETURNING
        VALUE(result) TYPE i.

    "! The best free place on the floor for one item, as it stands or turned
    "! by a quarter; without one the result is not loaded.
    CLASS-METHODS place
      IMPORTING
        items         TYPE ty_t_item
        item          TYPE ty_s_item
        floorwidth    TYPE i
        floordepth    TYPE i
        payload       TYPE ty_number
        strategy      TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_item.

ENDCLASS.


CLASS /z2ui5/cl_cci_cargo_load IMPLEMENTATION.

  METHOD balance.

    DATA temp84 TYPE ty_number.
    DATA lv_along LIKE temp84.
    DATA temp85 TYPE ty_number.
    DATA lv_across LIKE temp85.
    DATA lv_area TYPE i.
    DATA ls_item LIKE LINE OF items.
    temp84 = 0.
    lv_along = temp84.
    temp85 = 0.
    lv_across = temp85.
    lv_area = 0.

    LOOP AT items INTO ls_item WHERE loaded = abap_true.
      result-count = result-count + 1.
      result-weight = result-weight + ls_item-weight.
      lv_along = lv_along + ls_item-weight * ( 2 * ls_item-x + ls_item-width ) / 2.
      lv_across = lv_across + ls_item-weight * ( 2 * ls_item-y + ls_item-depth ) / 2.
      IF ls_item-on IS INITIAL.
        lv_area = lv_area + ls_item-width * ls_item-depth.
      ENDIF.
    ENDLOOP.

    result-x = floorwidth / 2.
    result-y = floordepth / 2.
    IF floorwidth <= 0 OR floordepth <= 0.
      RETURN.
    ENDIF.

    " the moment about the front end, taken at the rear end
    result-rear = round( val = lv_along / floorwidth
                         dec = 0 ).
    result-front = result-weight - result-rear.
    result-fill = round( val = 100 * lv_area / ( floorwidth * floordepth )
                         dec = 0 ).
    IF result-weight > 0.
      result-x = lv_along / result-weight.
      result-y = lv_across / result-weight.
    ENDIF.

  ENDMETHOD.

  METHOD level.

    DATA lv_key LIKE key.
      DATA temp86 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item-on.
      DATA temp87 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
      DATA lv_below LIKE temp86.
    lv_key = key.

    " a stack is a few items high; the limit ends a chain that runs in a circle
    WHILE result < 99.
      result = result + 1.
      CLEAR temp86.
      READ TABLE items INTO temp87 WITH KEY key = lv_key.
      IF sy-subrc = 0.
        temp86 = temp87-on.
      ENDIF.
      lv_below = temp86.
      IF lv_below IS INITIAL.
        RETURN.
      ENDIF.
      lv_key = lv_below.
    ENDWHILE.

  ENDMETHOD.

  METHOD place.

    DATA temp88 TYPE ty_number.
    DATA lv_best LIKE temp88.
      DATA ls_try LIKE item.
          DATA temp89 TYPE ty_number.
          DATA lv_score LIKE temp89.
    temp88 = 0.
    lv_best = temp88.

    " as it stands, then turned by a quarter
    DO 2 TIMES.
      ls_try = item.
      ls_try-on = ``.
      ls_try-loaded = abap_true.
      IF sy-index = 2.
        IF item-width = item-depth.
          RETURN.
        ENDIF.
        ls_try-width = item-depth.
        ls_try-depth = item-width.
      ENDIF.

      ls_try-x = 0.
      WHILE ls_try-x + ls_try-width <= floorwidth.
        ls_try-y = 0.
        WHILE ls_try-y + ls_try-depth <= floordepth.
          " how far from the front, or from the middle of the floor
          IF strategy = cs_strategy-balanced.
            temp89 = abs( 2 * ls_try-x + ls_try-width - floorwidth ) * 5
+ abs( 2 * ls_try-y + ls_try-depth - floordepth ) / 2.
          ELSE.
            temp89 = ls_try-x * 1000 + ls_try-y.
          ENDIF.
          lv_score = temp89.
          IF ( result-loaded = abap_false OR lv_score < lv_best )
             AND refusal( items      = items
                          item       = ls_try
                          floorwidth = floorwidth
                          floordepth = floordepth
                          payload    = payload ) IS INITIAL.
            result = ls_try.
            lv_best = lv_score.
          ENDIF.
          ls_try-y = ls_try-y + 1.
        ENDWHILE.
        ls_try-x = ls_try-x + 1.
      ENDWHILE.
    ENDDO.

  ENDMETHOD.

  METHOD plan.

    TYPES:
      BEGIN OF ty_s_job,
        index  TYPE i,
        weight TYPE ty_number,
      END OF ty_s_job.
    DATA lt_job TYPE STANDARD TABLE OF ty_s_job WITH DEFAULT KEY.
    DATA ls_item LIKE LINE OF result.
      DATA temp90 TYPE ty_s_job.
    DATA ls_job LIKE LINE OF lt_job.
      DATA ls_placed TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
      FIELD-SYMBOLS <temp6> LIKE LINE OF result.
      DATA temp7 LIKE sy-tabix.

    result = items.

    LOOP AT result INTO ls_item WHERE loaded = abap_false.
      CLEAR temp90.
      temp90-index = sy-tabix.
      temp90-weight = ls_item-weight.
      INSERT temp90 INTO TABLE lt_job.
    ENDLOOP.
    IF strategy = cs_strategy-balanced.
      SORT lt_job STABLE BY weight DESCENDING.
    ENDIF.

    LOOP AT lt_job INTO ls_job.
      temp7 = sy-tabix.
      READ TABLE result INDEX ls_job-index ASSIGNING <temp6>.
      sy-tabix = temp7.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_placed = place( items      = result
                               item       = <temp6>
                               floorwidth = floorwidth
                               floordepth = floordepth
                               payload    = payload
                               strategy   = strategy ).
      IF ls_placed-loaded = abap_true.
        MODIFY result FROM ls_placed INDEX ls_job-index.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD refusal.

    DATA lt_other LIKE items.
    DATA temp91 LIKE sy-subrc.
      DATA lv_weight LIKE item-weight.
      DATA ls_other LIKE LINE OF lt_other.
      DATA temp92 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
      DATA temp93 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
      DATA ls_base LIKE temp92.
      DATA temp94 LIKE sy-subrc.
    DATA lv_right TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item-x.
    DATA lv_front TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item-y.
      DATA lv_other_right TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item-x.
      DATA lv_other_front TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item-y.
    lt_other = items.
    DELETE lt_other WHERE key = item-key OR loaded = abap_false.

    READ TABLE lt_other WITH KEY on = item-key TRANSPORTING NO FIELDS.
    temp91 = sy-subrc.
    IF temp91 = 0.
      result = cs_reason-covered.
      RETURN.
    ENDIF.

    IF payload > 0.
      lv_weight = item-weight.
      LOOP AT lt_other INTO ls_other.
        lv_weight = lv_weight + ls_other-weight.
      ENDLOOP.
      IF lv_weight > payload.
        result = cs_reason-payload.
        RETURN.
      ENDIF.
    ENDIF.

    IF item-on IS NOT INITIAL.
      " fully carried by one item, alone on it, and not higher than allowed
      CLEAR temp92.
      READ TABLE lt_other INTO temp93 WITH KEY key = item-on.
      IF sy-subrc = 0.
        temp92 = temp93.
      ENDIF.
      ls_base = temp92.
      IF NOT ( ls_base-key IS INITIAL ).
        READ TABLE lt_other WITH KEY on = item-on TRANSPORTING NO FIELDS.
        temp94 = sy-subrc.
      ENDIF.
      IF ls_base-key IS INITIAL
         OR temp94 = 0
         OR item-x <> ls_base-x
         OR item-y <> ls_base-y
         OR item-width > ls_base-width
         OR item-depth > ls_base-depth
         OR level( items = lt_other
                   key   = ls_base-key ) >= levels.
        result = cs_reason-support.
      ENDIF.
      RETURN.
    ENDIF.

    lv_right = item-x + item-width.
    lv_front = item-y + item-depth.

    IF item-x < 0
       OR item-y < 0
       OR lv_right > floorwidth
       OR lv_front > floordepth.
      result = cs_reason-outside.
      RETURN.
    ENDIF.

    LOOP AT lt_other INTO ls_other WHERE on IS INITIAL.
      lv_other_right = ls_other-x + ls_other-width.
      lv_other_front = ls_other-y + ls_other-depth.
      IF item-x < lv_other_right
         AND lv_right > ls_other-x
         AND item-y < lv_other_front
         AND lv_front > ls_other-y.
        result = cs_reason-occupied.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD render.

    DATA temp95 TYPE /z2ui5/cl_cci=>ty_t_attr.
    DATA temp8 LIKE LINE OF temp95.
    DATA temp9 LIKE LINE OF temp95.
    DATA temp10 LIKE LINE OF temp95.
    DATA temp11 LIKE LINE OF temp95.
    DATA temp12 LIKE LINE OF temp95.
    DATA temp13 LIKE LINE OF temp95.
    DATA temp14 LIKE LINE OF temp95.
    DATA temp15 LIKE LINE OF temp95.
    DATA temp16 LIKE LINE OF temp95.
    DATA temp17 LIKE LINE OF temp95.
    DATA temp18 LIKE LINE OF temp95.
    DATA temp19 LIKE LINE OF temp95.
    DATA temp20 LIKE LINE OF temp95.
    DATA temp21 LIKE LINE OF temp95.
    DATA temp22 LIKE LINE OF temp95.
    DATA temp23 LIKE LINE OF temp95.
    DATA temp24 LIKE LINE OF temp95.
    DATA temp25 LIKE LINE OF temp95.
    CLEAR temp95.
    temp8 = |items={ items }|.
    INSERT temp8 INTO TABLE temp95.
    temp9 = |floorWidth={ floorwidth }|.
    INSERT temp9 INTO TABLE temp95.
    temp10 = |floorDepth={ floordepth }|.
    INSERT temp10 INTO TABLE temp95.
    temp11 = |payload={ payload }|.
    INSERT temp11 INTO TABLE temp95.
    temp12 = |levels={ levels }|.
    INSERT temp12 INTO TABLE temp95.
    temp13 = |vehicle={ vehicle }|.
    INSERT temp13 INTO TABLE temp95.
    temp14 = |showBalance={ showbalance }|.
    INSERT temp14 INTO TABLE temp95.
    temp15 = |editable={ editable }|.
    INSERT temp15 INTO TABLE temp95.
    temp16 = |selectedKey={ selectedkey }|.
    INSERT temp16 INTO TABLE temp95.
    temp17 = |azimuth={ azimuth }|.
    INSERT temp17 INTO TABLE temp95.
    temp18 = |tilt={ tilt }|.
    INSERT temp18 INTO TABLE temp95.
    temp19 = |showControls={ showcontrols }|.
    INSERT temp19 INTO TABLE temp95.
    temp20 = |title={ title }|.
    INSERT temp20 INTO TABLE temp95.
    temp21 = |width={ width }|.
    INSERT temp21 INTO TABLE temp95.
    temp22 = |height={ height }|.
    INSERT temp22 INTO TABLE temp95.
    temp23 = |change={ change }|.
    INSERT temp23 INTO TABLE temp95.
    temp24 = |reject={ reject }|.
    INSERT temp24 INTO TABLE temp95.
    temp25 = |select={ select }|.
    INSERT temp25 INTO TABLE temp95.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `CargoLoad`
                                a    = temp95 ).

  ENDMETHOD.

ENDCLASS.
