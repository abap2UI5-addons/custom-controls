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

    IF client->check_on_init( ).
      per_row = 10.
      plan_build( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    IF client->get( )-event = `ROWS`.
      per_row = COND #( WHEN per_row = 10 THEN 5 ELSE 10 ).
      plan_build( ).
      view_display( ).
    ENDIF.

  ENDMETHOD.

  METHOD plan_build.

    DATA lt_box TYPE /z2ui5/cl_cci_floor_layout=>ty_t_box.

    " the hall: measured, six lanes side by side
    DO 6 TIMES.
      INSERT VALUE #( key    = |H{ sy-index }|
                      group  = `Hall`
                      x      = 2 + ( sy-index - 1 ) * '3.3'
                      y      = 4
                      width  = 3
                      height = 12
                      placed = abap_true ) INTO TABLE lt_box.
    ENDDO.

    " two storage types nobody has measured yet - sorted by group, as flow( )
    " starts a new block where the group changes
    DO 12 TIMES.
      INSERT VALUE #( key    = |A{ sy-index }|
                      group  = `Storage type 010`
                      width  = 3
                      height = 8 ) INTO TABLE lt_box.
    ENDDO.
    DO 7 TIMES.
      INSERT VALUE #( key    = |B{ sy-index }|
                      group  = `Storage type 020`
                      width  = 4
                      height = 6 ) INTO TABLE lt_box.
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
    DATA(lt_band) = VALUE /z2ui5/cl_cci_band=>ty_t_band(
        ( upto = 0      state = /z2ui5/cl_cci_floor_plan=>cs_state-none )
        ( upto = '0.2'  state = /z2ui5/cl_cci_floor_plan=>cs_state-warning )
        ( upto = 1      state = /z2ui5/cl_cci_floor_plan=>cs_state-success ) ).

    CLEAR t_item.
    LOOP AT lt_box INTO DATA(ls_box).
      " no random numbers: the same picture on every system
      DATA(lv_fill) = CONV /z2ui5/cl_cci_floor_plan=>ty_number( ( ( sy-tabix * 37 ) MOD 115 ) / 100 ).
      INSERT VALUE #( key    = ls_box-key
                      x      = ls_box-x
                      y      = ls_box-y
                      width  = ls_box-width
                      height = ls_box-height
                      fill   = COND #( WHEN lv_fill > 1 THEN 1 ELSE lv_fill )
                      state  = /z2ui5/cl_cci_band=>state_by_bands( val   = lv_fill
                                                                  bands = lt_band )
                      title  = ls_box-key
                      text   = |{ lv_fill * 100 DECIMALS = 0 } %| ) INTO TABLE t_item.
    ENDLOOP.

    info = |The unmeasured lanes in rows of { per_row }.|.

  ENDMETHOD.

  METHOD view_display.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory( ).

    DATA(root) = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc` ).

    /z2ui5/cl_cci=>xmlns( root ).

    DATA(page) = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - FloorPlan layout` ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    DATA(bar) = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->tag( `Button`
        )->a( n = `text`
              v = COND string( WHEN per_row = 10 THEN `Rows of 5` ELSE `Rows of 10` )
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
