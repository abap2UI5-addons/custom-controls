"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - bands and levels demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_26</em>
"!
"! Numbers turned into the colours of the theme with z2ui5_cl_cci_band, one
"! lane a row: its fill level by two thresholds (state( ) - above 80 % a
"! warning, above 100 % an error), the share of old stock with low_is_bad
"! switched the other way round, and the moves of the day ranked into
"! three equal parts (levels( ) - terciles, relative to the other lanes,
"! without a threshold). A lane without moves has no level.
"! <em>Another day</em> takes other numbers.
"!
"! The numbers are made up.
CLASS /z2ui5/cl_cci_sample_26 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_lane,
        lane        TYPE string,
        fill        TYPE string,
        fill_state  TYPE string,
        free        TYPE string,
        free_state  TYPE string,
        moves       TYPE string,
        level       TYPE string,
        level_state TYPE string,
      END OF ty_s_lane.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_lane TYPE STANDARD TABLE OF ty_s_lane WITH DEFAULT KEY.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA day    TYPE i.

    METHODS view_display.
    METHODS on_event.
    METHODS lanes_fill.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_26 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      lanes_fill( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    IF client->get( )-event = `DAY`.
      day = day + 1.
      lanes_fill( ).
    ENDIF.

  ENDMETHOD.

  METHOD lanes_fill.

    DATA lt_moves TYPE /z2ui5/cl_cci_band=>ty_t_value.
      DATA temp1 TYPE /z2ui5/cl_cci_band=>ty_number.
      DATA lv_fill LIKE temp1.
      DATA temp2 TYPE /z2ui5/cl_cci_band=>ty_number.
      DATA lv_free LIKE temp2.
      DATA lv_moves TYPE i.
      DATA lv_lane TYPE string.
      DATA temp3 TYPE /z2ui5/cl_cci_sample_26=>ty_s_lane.
      DATA temp4 TYPE /z2ui5/cl_cci_band=>ty_s_value.
    DATA lt_level TYPE /z2ui5/cl_cci_band=>ty_t_level.
    FIELD-SYMBOLS <ls_lane> LIKE LINE OF t_lane.
      DATA temp5 TYPE /z2ui5/cl_cci_band=>ty_s_level.
      DATA temp6 TYPE /z2ui5/cl_cci_band=>ty_s_level.
      DATA ls_level LIKE temp5.
      DATA temp7 TYPE /z2ui5/cl_cci_sample_26=>ty_s_lane-level_state.

    CLEAR t_lane.
    DO 9 TIMES.
      " no random numbers: the same picture on every system
      temp1 = ( ( sy-index * 29 + day * 17 ) MOD 120 ) / 100.
      lv_fill = temp1.
      temp2 = ( ( sy-index * 13 + day * 7 ) MOD 40 ) / 100.
      lv_free = temp2.
      lv_moves = ( sy-index * 11 + day * 5 ) MOD 23 - 3.
      IF lv_moves < 0.
        lv_moves = 0.
      ENDIF.
      lv_lane = |L{ sy-index }|.

      CLEAR temp3.
      temp3-lane = lv_lane.
      temp3-fill = |{ lv_fill * 100 DECIMALS = 0 } %|.
      temp3-fill_state = /z2ui5/cl_cci_band=>state( val = lv_fill warning = '0.8' error = 1 ).
      temp3-free = |{ lv_free * 100 DECIMALS = 0 } %|.
      temp3-free_state = /z2ui5/cl_cci_band=>state( val = lv_free warning = '0.2' error = '0.1' low_is_bad = abap_true ).
      temp3-moves = |{ lv_moves }|.
      INSERT temp3 INTO TABLE t_lane.
      CLEAR temp4.
      temp4-key = lv_lane.
      temp4-value = lv_moves.
      INSERT temp4 INTO TABLE lt_moves.
    ENDDO.

    lt_level = /z2ui5/cl_cci_band=>levels( lt_moves ).
    LOOP AT t_lane ASSIGNING <ls_lane>.
      CLEAR temp5.
      READ TABLE lt_level INTO temp6 WITH KEY key = <ls_lane>-lane.
      IF sy-subrc = 0.
        temp5 = temp6.
      ENDIF.
      ls_level = temp5.
      IF ls_level IS INITIAL.
        CONTINUE.
      ENDIF.
      <ls_lane>-level       = |{ ls_level-level } of 3|.
      CASE ls_level-level.
        WHEN 3.
          temp7 = /z2ui5/cl_cci_floor_plan=>cs_state-error.
        WHEN 2.
          temp7 = /z2ui5/cl_cci_floor_plan=>cs_state-warning.
        WHEN OTHERS.
          temp7 = /z2ui5/cl_cci_floor_plan=>cs_state-information.
      ENDCASE.
      <ls_lane>-level_state = temp7.
    ENDLOOP.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    page = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = `displayBlock`
              v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - bands and levels` ).

    table = page->ele( `Table`
        )->a( n = `items`
              v = client->_bind( t_lane )
        )->a( n = `width`
              v = `auto`
        )->a( n = `class`
              v = `sapUiResponsiveMargin` ).

    table->ele( `headerToolbar`
        )->ele( `OverflowToolbar`
            )->tag( `Title`
                )->a( n = `text`
                      v = `Lanes`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`
                      v = `Another day`
                )->a( n = `press`
                      v = client->_event( `DAY` ) ).

    columns = table->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Lane` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Fill level` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Free room` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Moves` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Tercile` ).

    table->ele( `items`
        )->ele( `ColumnListItem`
            )->tag( `Text`
                )->a( n = `text`
                      v = `{LANE}`
            )->tag( `ObjectStatus`
                )->a( n = `text`
                      v = `{FILL}`
                )->a( n = `state`
                      v = `{= ${FILL_STATE} || 'None' }`
            )->tag( `ObjectStatus`
                )->a( n = `text`
                      v = `{FREE}`
                )->a( n = `state`
                      v = `{= ${FREE_STATE} || 'None' }`
            )->tag( `Text`
                )->a( n = `text`
                      v = `{MOVES}`
            )->tag( `ObjectStatus`
                )->a( n = `text`
                      v = `{LEVEL}`
                )->a( n = `state`
                      v = `{= ${LEVEL_STATE} || 'None' }` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
