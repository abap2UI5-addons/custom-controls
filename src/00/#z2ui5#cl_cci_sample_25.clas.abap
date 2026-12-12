"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - FloorPlan layout demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_25</em>
"!
"! A plan of which only a part is measured: six lanes of the hall have a
"! place, the lanes of two storage types have none.
"! z2ui5_cl_cci_floor_layout=>flow( ) keeps the hall as it is and puts the
"! others below it, a block of rows per storage type, and areas( ) draws an
"! outline around every group. The colour of a lane is its fill level
"! through z2ui5_cl_cci_band=>state_by_bands( ): nearly empty a warning,
"! above full an error. <em>Rows of 5</em> / <em>Rows of 10</em> lays the
"! unmeasured lanes out anew.
"!
"! The lanes and their fill levels are made up.
CLASS /z2ui5/cl_cci_sample_25 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_item TYPE /z2ui5/cl_cci_floor_plan=>ty_t_item.
    DATA t_area TYPE /z2ui5/cl_cci_floor_plan=>ty_t_area.
    DATA info   TYPE string.

  PROTECTED SECTION.
    DATA client  TYPE REF TO /z2ui5/if_client.
    " not bound, so not PUBLIC - it survives the roundtrip here as well
    DATA per_row TYPE i.

    METHODS view_display.
    METHODS on_event.
    "! the lanes laid out and coloured, per_row of the unmeasured a row
    METHODS plan_build.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_25 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      per_row = 10.
      plan_build( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
      DATA temp1 TYPE i.

    IF client->get( )-event = `ROWS`.
      IF per_row = 10.
        temp1 = 5.
      ELSE.
        temp1 = 10.
      ENDIF.
      per_row = temp1.
      plan_build( ).
      view_display( ).
    ENDIF.

  ENDMETHOD.

  METHOD plan_build.

    DATA lt_box TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.
      DATA temp2 TYPE /z2ui5/cl_cci_floor_layout=>ty_s_box.
      DATA temp3 TYPE /z2ui5/cl_cci_floor_layout=>ty_s_box.
      DATA temp4 TYPE /z2ui5/cl_cci_floor_layout=>ty_s_box.
    DATA temp5 TYPE /z2ui5/cl_cci_band=>ty_t_band.
    DATA temp6 LIKE LINE OF temp5.
    DATA lt_band LIKE temp5.
    DATA ls_box LIKE LINE OF lt_box.
      DATA temp7 TYPE /z2ui5/cl_cci_floor_plan=>ty_number.
      DATA lv_fill LIKE temp7.
      DATA temp8 TYPE /z2ui5/cl_cci_floor_plan=>ty_s_item.
      DATA temp1 TYPE /z2ui5/cl_cci_floor_plan=>ty_number.

    " the hall: measured, six lanes side by side
    DO 6 TIMES.
      CLEAR temp2.
      temp2-key = |H{ sy-index }|.
      temp2-group = `Hall`.
      temp2-x = 2 + ( sy-index - 1 ) * '3.3'.
      temp2-y = 4.
      temp2-width = 3.
      temp2-height = 12.
      temp2-placed = abap_true.
      INSERT temp2 INTO TABLE lt_box.
    ENDDO.

    " two storage types nobody has measured yet - sorted by group, as flow( )
    " starts a new block where the group changes
    DO 12 TIMES.
      CLEAR temp3.
      temp3-key = |A{ sy-index }|.
      temp3-group = `Storage type 010`.
      temp3-width = 3.
      temp3-height = 8.
      INSERT temp3 INTO TABLE lt_box.
    ENDDO.
    DO 7 TIMES.
      CLEAR temp4.
      temp4-key = |B{ sy-index }|.
      temp4-group = `Storage type 020`.
      temp4-width = 4.
      temp4-height = 6.
      INSERT temp4 INTO TABLE lt_box.
    ENDDO.

    lt_box = /z2ui5/cl_cci_floor_layout=>flow( boxes     = lt_box
                                              per_row   = per_row
                                              gap       = '0.3'
                                              row_gap   = 2
                                              group_gap = 6 ).
    t_area = /z2ui5/cl_cci_floor_layout=>areas( boxes       = lt_box
                                               margin      = 1
                                               title_space = 2 ).

    " empty: no colour; nearly empty: a warning; above full: an error
    CLEAR temp5.
    temp6-upto = 0.
    temp6-state = /z2ui5/cl_cci_floor_plan=>cs_state-none.
    INSERT temp6 INTO TABLE temp5.
    temp6-upto = '0.2'.
    temp6-state = /z2ui5/cl_cci_floor_plan=>cs_state-warning.
    INSERT temp6 INTO TABLE temp5.
    temp6-upto = 1.
    temp6-state = /z2ui5/cl_cci_floor_plan=>cs_state-success.
    INSERT temp6 INTO TABLE temp5.
    lt_band = temp5.

    CLEAR t_item.
    LOOP AT lt_box INTO ls_box.
      " no random numbers: the same picture on every system
      temp7 = ( ( sy-tabix * 37 ) MOD 115 ) / 100.
      lv_fill = temp7.
      CLEAR temp8.
      temp8-key = ls_box-key.
      temp8-x = ls_box-x.
      temp8-y = ls_box-y.
      temp8-width = ls_box-width.
      temp8-height = ls_box-height.
      IF lv_fill > 1.
        temp1 = 1.
      ELSE.
        temp1 = lv_fill.
      ENDIF.
      temp8-fill = temp1.
      temp8-state = /z2ui5/cl_cci_band=>state_by_bands( val = lv_fill bands = lt_band ).
      temp8-title = ls_box-key.
      temp8-text = |{ lv_fill * 100 DECIMALS = 0 } %|.
      INSERT temp8 INTO TABLE t_item.
    ENDLOOP.

    info = |The unmeasured lanes in rows of { per_row }.|.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp9 TYPE string.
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
                  v = `abap2UI5 - FloorPlan layout` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    IF per_row = 10.
      temp9 = `Rows of 5`.
    ELSE.
      temp9 = `Rows of 10`.
    ENDIF.
    bar->tag( `Button`
        )->a( n = `text`
              v = temp9
        )->a( n = `press`
              v = client->_event( `ROWS` ) ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    /z2ui5/cl_cci_floor_plan=>render(
        view   = box
        items  = client->_bind( t_item )
        areas  = client->_bind( t_area )
        height = `70vh` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
