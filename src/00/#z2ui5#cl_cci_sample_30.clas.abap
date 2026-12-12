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
    DATA t_line TYPE STANDARD TABLE OF ty_s_line WITH EMPTY KEY.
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

    IF client->check_on_init( ).
      data_fill( ).
      info = `Click a chart.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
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

    CLEAR t_line.
    DO 6 TIMES.
      DATA(lv_line) = sy-index.
      CLEAR ls_line.
      ls_line-name = |Line { lv_line }|.

      " no random numbers: the same picture on every system
      DO 14 TIMES.
        INSERT VALUE #( value = 60 + ( lv_line * 13 + sy-index * 17 + day * 7 ) MOD 40 ) INTO TABLE ls_line-trend.
      ENDDO.

      DO 3 TIMES.
        DATA(lv_scrap) = ( lv_line * 5 + sy-index * 3 + day ) MOD 9.
        INSERT VALUE #( value = lv_scrap
                        label = |Shift { sy-index }|
                        state = COND #( WHEN lv_scrap > 6 THEN `Error` ) ) INTO TABLE ls_line-scrap.
      ENDDO.

      DATA(lv_actual) = 40 + ( lv_line * 23 + day * 19 ) MOD 70.
      ls_line-actual = |{ lv_actual }|.
      ls_line-target = `100`.
      ls_line-bands  = VALUE #( ( upto = 60 state = `Error` )
                                ( upto = 90 state = `Warning` )
                                ( upto = 120 state = `Success` ) ).
      ls_line-state  = /z2ui5/cl_cci_band=>state_by_bands( val   = CONV #( lv_actual )
                                                          bands = ls_line-bands ).
      INSERT ls_line INTO TABLE t_line.
    ENDDO.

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

    DATA(table) = page->ele( `Table`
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

    DATA(row) = table->ele( `items`
        )->ele( `ColumnListItem` ).

    " abap2ui5lint-disable-next-line column-cell-count-mismatch -- the other three cells are MicroCharts, emitted by z2ui5_cl_cci_micro_chart=>render
    DATA(cells) = row->ele( `cells` ).

    cells->tag( `ObjectStatus`
        )->a( n = `text`
              v = `{NAME}`
        )->a( n = `state`
              v = `{= ${STATE} || 'None' }` ).

    /z2ui5/cl_cci_micro_chart=>render(
        view      = cells
        type      = /z2ui5/cl_cci_micro_chart=>cs_type-line
        values    = `{TREND}`
        state     = `Information`
        showvalue = `true`
        press     = client->_event( val   = `PRESS`
                                    t_arg = VALUE #( ( `${NAME}` ) ( `trend` ) ) ) ).

    /z2ui5/cl_cci_micro_chart=>render(
        view   = cells
        type   = /z2ui5/cl_cci_micro_chart=>cs_type-bar
        values = `{SCRAP}`
        min    = `0`
        max    = `10`
        press  = client->_event( val   = `PRESS`
                                 t_arg = VALUE #( ( `${NAME}` ) ( `scrap` ) ) ) ).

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
                                    t_arg = VALUE #( ( `${NAME}` ) ( `${ACTUAL}` ) ) ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
