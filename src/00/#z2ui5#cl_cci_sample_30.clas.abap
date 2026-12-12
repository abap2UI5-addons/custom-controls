"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - MicroChart demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_30</em>
"!
"! The production lines of a plant as a table, each row with three micro
"! charts in its cells: the output of the last two weeks as a line, the
"! scrap per shift as columns (a bad shift red), and the output of today
"! against the target as a bullet chart whose colour follows the bands of
"! z2ui5_cl_cci_band - red below 60 %, orange below 90 %, green above. A click
"! on a chart arrives in ABAP. <em>Next day</em> sends other numbers.
"!
"! Plain SVG, no library. The numbers are made up.
CLASS /z2ui5/cl_cci_sample_30 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_line,
        name   TYPE string,
        trend  TYPE /z2ui5/cl_cci_micro_chart=>ty_t_value,
        scrap  TYPE /z2ui5/cl_cci_micro_chart=>ty_t_value,
        actual TYPE string,
        target TYPE string,
        bands  TYPE /z2ui5/cl_cci_band=>ty_t_band,
        state  TYPE string,
      END OF ty_s_line.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_line TYPE STANDARD TABLE OF ty_s_line WITH DEFAULT KEY.
    DATA info   TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA day    TYPE i.

    METHODS view_display.
    METHODS on_event.
    METHODS data_fill.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_30 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      data_fill( ).
      info = `Click a chart.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.
      WHEN `PRESS`.
        info = |{ client->get_event_arg( ) }: { client->get_event_arg( 2 ) }|.
      WHEN `DAY`.
        day = day + 1.
        data_fill( ).
        info = |Day { day + 1 }.|.
    ENDCASE.

  ENDMETHOD.

  METHOD data_fill.

    DATA ls_line TYPE ty_s_line.
      DATA lv_line LIKE sy-index.
        DATA temp1 TYPE /z2ui5/cl_cci_micro_chart=>ty_s_value.
        DATA lv_scrap TYPE i.
        DATA temp2 TYPE /z2ui5/cl_cci_micro_chart=>ty_s_value.
        DATA temp6 TYPE /z2ui5/cl_cci_micro_chart=>ty_s_value-state.
      DATA lv_actual TYPE i.
      DATA temp3 TYPE /z2ui5/cl_cci_band=>ty_t_band.
      DATA temp4 LIKE LINE OF temp3.
      DATA temp5 TYPE /z2ui5/cl_cci_band=>ty_number.

    CLEAR t_line.
    DO 6 TIMES.
      lv_line = sy-index.
      CLEAR ls_line.
      ls_line-name = |Line { lv_line }|.

      " no random numbers: the same picture on every system
      DO 14 TIMES.
        CLEAR temp1.
        temp1-value = 60 + ( lv_line * 13 + sy-index * 17 + day * 7 ) MOD 40.
        INSERT temp1 INTO TABLE ls_line-trend.
      ENDDO.

      DO 3 TIMES.
        lv_scrap = ( lv_line * 5 + sy-index * 3 + day ) MOD 9.
        CLEAR temp2.
        temp2-value = lv_scrap.
        temp2-label = |Shift { sy-index }|.
        IF lv_scrap > 6.
          temp6 = `Error`.
        ELSE.
          CLEAR temp6.
        ENDIF.
        temp2-state = temp6.
        INSERT temp2 INTO TABLE ls_line-scrap.
      ENDDO.

      lv_actual = 40 + ( lv_line * 23 + day * 19 ) MOD 70.
      ls_line-actual = |{ lv_actual }|.
      ls_line-target = `100`.
      CLEAR temp3.
      temp4-upto = 60.
      temp4-state = `Error`.
      INSERT temp4 INTO TABLE temp3.
      temp4-upto = 90.
      temp4-state = `Warning`.
      INSERT temp4 INTO TABLE temp3.
      temp4-upto = 120.
      temp4-state = `Success`.
      INSERT temp4 INTO TABLE temp3.
      ls_line-bands  = temp3.
      temp5 = lv_actual.
      ls_line-state  = /z2ui5/cl_cci_band=>state_by_bands( val   = temp5
                                                          bands = ls_line-bands ).
      INSERT ls_line INTO TABLE t_line.
    ENDDO.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA row TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cells TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp6 TYPE string_table.
    DATA temp8 TYPE string_table.
    DATA temp10 TYPE string_table.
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
                  v = `abap2UI5 - MicroChart` ).

    page->ele( `headerContent`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Next day`
            )->a( n = `press`
                  v = client->_event( `DAY` ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    table = page->ele( `Table`
        )->a( n = `items`
              v = client->_bind( t_line )
        )->a( n = `width`
              v = `auto`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    table->ele( `columns`
        )->ele( `Column`
            )->a( n = `width`
                  v = `8rem`
            )->tag( `Text`
                )->a( n = `text`
                      v = `Line`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text`
                      v = `Output, 14 days`
        )->end(
        )->ele( `Column`
            )->a( n = `width`
                  v = `10rem`
            )->tag( `Text`
                )->a( n = `text`
                      v = `Scrap per shift`
        )->end(
        )->ele( `Column`
            )->tag( `Text`
                )->a( n = `text`
                      v = `Today against the target` ).

    row = table->ele( `items`
        )->ele( `ColumnListItem` ).

    " abap2ui5lint-disable-next-line column-cell-count-mismatch -- the other three cells are MicroCharts, emitted by z2ui5_cl_cci_micro_chart=>render
    cells = row->ele( `cells` ).

    cells->tag( `ObjectStatus`
        )->a( n = `text`
              v = `{NAME}`
        )->a( n = `state`
              v = `{= ${STATE} || 'None' }` ).

    CLEAR temp6.
    INSERT `${NAME}` INTO TABLE temp6.
    INSERT `trend` INTO TABLE temp6.
    /z2ui5/cl_cci_micro_chart=>render(
        view      = cells
        type      = /z2ui5/cl_cci_micro_chart=>cs_type-line
        values    = `{TREND}`
        state     = `Information`
        showvalue = `true`
        press     = client->_event( val   = `PRESS`
                                    t_arg = temp6 ) ).

    CLEAR temp8.
    INSERT `${NAME}` INTO TABLE temp8.
    INSERT `scrap` INTO TABLE temp8.
    /z2ui5/cl_cci_micro_chart=>render(
        view   = cells
        type   = /z2ui5/cl_cci_micro_chart=>cs_type-bar
        values = `{SCRAP}`
        min    = `0`
        max    = `10`
        press  = client->_event( val   = `PRESS`
                                 t_arg = temp8 ) ).

    CLEAR temp10.
    INSERT `${NAME}` INTO TABLE temp10.
    INSERT `${ACTUAL}` INTO TABLE temp10.
    /z2ui5/cl_cci_micro_chart=>render(
        view      = cells
        type      = /z2ui5/cl_cci_micro_chart=>cs_type-bullet
        actual    = `{ACTUAL}`
        target    = `{TARGET}`
        bands     = `{BANDS}`
        max       = `120`
        showvalue = `true`
        unit      = `%`
        press     = client->_event( val   = `PRESS`
                                    t_arg = temp10 ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
