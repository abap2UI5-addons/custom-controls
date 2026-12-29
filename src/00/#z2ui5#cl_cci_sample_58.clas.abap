"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ImageInspect demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_58</em>
"!
"! Two inspections in the browser, decided in ABAP.
"!
"! On the left a flange is compared with its reference: the scratched part
"! differs, the control frames the region, and ABAP holds the lot. On the
"! right the cartons on a table are counted, and the one with the red sticker
"! is told apart.
"!
"! The pictures are drawn in ABAP as SVG and handed over as data URLs - in a
"! real app they are photos: a data URL from the camera or an upload goes into
"! the same attribute. The part and the cartons are made up.
CLASS /z2ui5/cl_cci_sample_58 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA part_src      TYPE string.
    DATA part_ref      TYPE string.
    DATA t_deviation   TYPE /z2ui5/cl_cci_img_inspect=>ty_t_region.
    DATA part_result   TYPE string.
    DATA part_state    TYPE string.
    DATA parcel_src    TYPE string.
    DATA t_parcel      TYPE /z2ui5/cl_cci_img_inspect=>ty_t_region.
    DATA parcel_result TYPE string.
    DATA parcel_state  TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    "! the flange as an SVG data URL, with or without a scratch
    METHODS part_picture
      IMPORTING
        scratched     TYPE abap_bool
      RETURNING
        VALUE(result) TYPE string.
    "! six cartons on a table as an SVG data URL, one of them marked or none
    METHODS parcel_picture
      IMPORTING
        marked        TYPE abap_bool
      RETURNING
        VALUE(result) TYPE string.
    "! an SVG of 480 x 270 as the address of a picture
    METHODS data_url
      IMPORTING
        shapes        TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_58 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      part_ref = part_picture( abap_false ).
      part_src = part_picture( abap_true ).
      parcel_src = parcel_picture( abap_true ).
      part_result = `Inspecting ...`.
      part_state = `None`.
      parcel_result = `Counting ...`.
      parcel_state = `None`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
          FIELD-SYMBOLS <temp1> LIKE LINE OF t_deviation.
          DATA temp2 LIKE sy-tabix.
          FIELD-SYMBOLS <temp2> LIKE LINE OF t_deviation.
          DATA temp5 LIKE sy-tabix.
          FIELD-SYMBOLS <temp3> LIKE LINE OF t_deviation.
          DATA temp6 LIKE sy-tabix.
        DATA temp3 TYPE i.
        DATA n TYPE i.
        DATA ls_parcel LIKE LINE OF t_parcel.
        DATA lv_marked LIKE temp3.
        DATA temp4 TYPE string.

    CASE client->get_event( ).

      WHEN `SCRATCHED`.
        part_src = part_picture( abap_true ).

      WHEN `CLEAN`.
        part_src = part_picture( abap_false ).

      WHEN `PART`.
        " the control has written what it found into t_deviation
        IF t_deviation IS INITIAL.
          part_result = `Pass - no deviation from the reference. The lot is released.`.
          part_state = `Success`.
        ELSE.
          temp2 = sy-tabix.
          READ TABLE t_deviation INDEX 1 ASSIGNING <temp1>.
          sy-tabix = temp2.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp5 = sy-tabix.
          READ TABLE t_deviation INDEX 1 ASSIGNING <temp2>.
          sy-tabix = temp5.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp6 = sy-tabix.
          READ TABLE t_deviation INDEX 1 ASSIGNING <temp3>.
          sy-tabix = temp6.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          part_result = |Review - { lines( t_deviation ) } region differs, | &&
                        |{ <temp1>-pixels } pixels at { <temp2>-x } / { <temp3>-y }. | &&
                        |The lot is held.|.
          part_state = `Error`.
        ENDIF.

      WHEN `MARKED`.
        parcel_src = parcel_picture( abap_true ).

      WHEN `UNMARKED`.
        parcel_src = parcel_picture( abap_false ).

      WHEN `PARCELS`.
        n = 0.
        LOOP AT t_parcel INTO ls_parcel WHERE marked = abap_true.
          n = n + 1.
        ENDLOOP.
        temp3 = n.
        lv_marked = temp3.
        parcel_result = |{ lines( t_parcel ) } cartons counted, { lv_marked } marked as damaged.|.
        IF lv_marked > 0.
          temp4 = `Warning`.
        ELSE.
          temp4 = `Success`.
        ENDIF.
        parcel_state = temp4.

      WHEN `ERROR`.
        client->message_box_display( client->get_event_arg( ) ).

    ENDCASE.

  ENDMETHOD.

  METHOD data_url.

    " a # would end the address: it is written as %23
    result = replace( val  = |data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" width="480" height="270" | &&
                             |viewBox="0 0 480 270">{ shapes }</svg>|
                      sub  = `#`
                      with = `%23`
                      occ  = 0 ).

  ENDMETHOD.

  METHOD part_picture.

    DATA lv_shapes TYPE string.
    lv_shapes = `<rect width="480" height="270" fill="#e9f2fb"/>` &&
                      `<circle cx="240" cy="135" r="116" fill="#334966"/>` &&
                      `<circle cx="240" cy="135" r="111" fill="#839bb4"/>` &&
                      `<circle cx="240" cy="135" r="102" fill="#b6cbda"/>` &&
                      `<circle cx="240" cy="135" r="67" fill="#7896ad"/>` &&
                      `<circle cx="240" cy="135" r="59" fill="#394f61"/>` &&
                      `<circle cx="240" cy="135" r="49" fill="#e9f2fb"/>`.

    " eight bolt holes on a circle of radius 85: 60 is 85 / sqrt( 2 )
    lv_shapes = lv_shapes &&
                `<g fill="#284260">` &&
                `<circle cx="325" cy="135" r="9"/><circle cx="300" cy="195" r="9"/>` &&
                `<circle cx="240" cy="220" r="9"/><circle cx="180" cy="195" r="9"/>` &&
                `<circle cx="155" cy="135" r="9"/><circle cx="180" cy="75" r="9"/>` &&
                `<circle cx="240" cy="50" r="9"/><circle cx="300" cy="75" r="9"/>` &&
                `</g>`.

    IF scratched = abap_true.
      lv_shapes = lv_shapes &&
                  `<polyline points="277,38 272,76 292,70 281,96" fill="none" stroke="#111111" stroke-width="4"/>`.
    ENDIF.

    result = data_url( lv_shapes ).

  ENDMETHOD.

  METHOD parcel_picture.

    DATA lv_shapes TYPE string.
      DATA lv_x TYPE i.
      DATA lv_y TYPE i.
    lv_shapes = `<rect width="480" height="270" fill="#eff5fc"/>`.

    DO 6 TIMES.
      lv_x = 26 + ( ( sy-index - 1 ) MOD 3 ) * 150.
      lv_y = 24 + ( ( sy-index - 1 ) DIV 3 ) * 124.
      lv_shapes = lv_shapes &&
                  |<rect x="{ lv_x }" y="{ lv_y }" width="124" height="94" fill="#b0763e"/>| &&
                  |<rect x="{ lv_x }" y="{ lv_y }" width="124" height="86" fill="#da9c5e"/>| &&
                  |<rect x="{ lv_x + 52 }" y="{ lv_y }" width="20" height="86" fill="#f1ca94"/>| &&
                  |<rect x="{ lv_x + 9 }" y="{ lv_y + 52 }" width="32" height="22" fill="#ffffff"/>|.
      IF marked = abap_true AND sy-index = 2.
        lv_shapes = lv_shapes &&
                    |<rect x="{ lv_x + 82 }" y="{ lv_y + 12 }" width="30" height="30" fill="#d51a30"/>|.
      ENDIF.
    ENDDO.

    result = data_url( lv_shapes ).

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA row TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA left TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA left_bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA right TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA right_bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc` ).

    /z2ui5/cl_cci=>xmlns( root ).

    page = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - ImageInspect` ).

    row = page->ele( `HBox`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    " ---- compare ---------------------------------------------------------
    left = row->ele( `VBox`
        )->a( n = `width`
              v = `30rem`
        )->a( n = `class`
              v = `sapUiSmallMarginEnd sapUiSmallMarginBottom` ).

    left->tag( `Title`
        )->a( n = `text`
              v = `Compare with a reference` ).

    left_bar = left->ele( `HBox`
        )->a( n = `class`
              v = `sapUiTinyMarginTopBottom` ).
    left_bar->tag( `Button`
        )->a( n = `text`
              v = `Scratched part`
        )->a( n = `press`
              v = client->_event( `SCRATCHED` ) ).
    left_bar->tag( `Button`
        )->a( n = `text`
              v = `Clean part`
        )->a( n = `class`
              v = `sapUiTinyMarginBegin`
        )->a( n = `press`
              v = client->_event( `CLEAN` ) ).

    /z2ui5/cl_cci_img_inspect=>render( view      = left
                                      src       = client->_bind( part_src )
                                      reference = client->_bind( part_ref )
                                      regions   = client->_bind( t_deviation )
                                      mode      = /z2ui5/cl_cci_img_inspect=>cs_mode-compare
                                      title     = `Flange compared with its reference`
                                      inspect   = client->_event( `PART` )
                                      error     = client->_event( val = `ERROR`
                                                                  arg = `${$parameters>/message}` ) ).

    left->tag( `ObjectStatus`
        )->a( n = `text`
              v = client->_bind( part_result )
        )->a( n = `state`
              v = client->_bind( part_state )
        )->a( n = `class`
              v = `sapUiTinyMarginTop` ).

    " ---- count -----------------------------------------------------------
    right = row->ele( `VBox`
        )->a( n = `width`
              v = `30rem`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    right->tag( `Title`
        )->a( n = `text`
              v = `Count and tell the marked ones` ).

    right_bar = right->ele( `HBox`
        )->a( n = `class`
              v = `sapUiTinyMarginTopBottom` ).
    right_bar->tag( `Button`
        )->a( n = `text`
              v = `One carton marked`
        )->a( n = `press`
              v = client->_event( `MARKED` ) ).
    right_bar->tag( `Button`
        )->a( n = `text`
              v = `None marked`
        )->a( n = `class`
              v = `sapUiTinyMarginBegin`
        )->a( n = `press`
              v = client->_event( `UNMARKED` ) ).

    /z2ui5/cl_cci_img_inspect=>render( view    = right
                                      src     = client->_bind( parcel_src )
                                      regions = client->_bind( t_parcel )
                                      mode    = /z2ui5/cl_cci_img_inspect=>cs_mode-count
                                      title   = `Cartons on a table`
                                      inspect = client->_event( `PARCELS` )
                                      error   = client->_event( val = `ERROR`
                                                                arg = `${$parameters>/message}` ) ).

    right->tag( `ObjectStatus`
        )->a( n = `text`
              v = client->_bind( parcel_result )
        )->a( n = `state`
              v = client->_bind( parcel_state )
        )->a( n = `class`
              v = `sapUiTinyMarginTop` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
