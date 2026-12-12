"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Heatmap demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_22</em>
"!
"! The warehouse tasks of a week by weekday and hour: the darker a cell, the
"! more was moved in that hour. A click on a cell arrives in ABAP with its
"! row, column and value. <em>Another week</em> fills the table anew, and
"! <em>Fixed scale</em> pins the scale to 0 - 100, so that two weeks can be
"! compared instead of each being as dark as its own busiest hour.
"!
"! The numbers are made up.
CLASS /z2ui5/cl_cci_sample_22 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_row    TYPE /z2ui5/cl_cci_heatmap=>ty_t_axis.
    DATA t_column TYPE /z2ui5/cl_cci_heatmap=>ty_t_axis.
    DATA t_cell   TYPE /z2ui5/cl_cci_heatmap=>ty_t_cell.
    DATA scale_min TYPE string.
    DATA scale_max TYPE string.
    DATA info     TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA week   TYPE i.

    METHODS view_display.
    METHODS on_event.
    METHODS cells_fill.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_22 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      t_row = VALUE #( ( key = `1` text = `Monday` )
                       ( key = `2` text = `Tuesday` )
                       ( key = `3` text = `Wednesday` )
                       ( key = `4` text = `Thursday` )
                       ( key = `5` text = `Friday` )
                       ( key = `6` text = `Saturday` ) ).
      DO 14 TIMES.
        INSERT VALUE #( key  = |{ sy-index + 5 }|
                        text = |{ sy-index + 5 }h| ) INTO TABLE t_column.
      ENDDO.
      cells_fill( ).
      info = `Click a cell.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `CELL`.
        DATA(lv_row) = client->get_event_arg( ).
        DATA(ls_row) = VALUE #( t_row[ key = lv_row ] OPTIONAL ).
        info = |{ ls_row-text }, { client->get_event_arg( 2 ) }h: { client->get_event_arg( 3 ) } warehouse tasks|.

      WHEN `WEEK`.
        week = week + 1.
        cells_fill( ).
        info = |Week { week + 1 }.|.

      WHEN `SCALE`.
        IF scale_max IS INITIAL.
          scale_min = `0`.
          scale_max = `100`.
          info = `The scale runs from 0 to 100, whatever the week holds.`.
        ELSE.
          CLEAR scale_min.
          CLEAR scale_max.
          info = `The scale runs from the quietest to the busiest hour of the week.`.
        ENDIF.

    ENDCASE.

  ENDMETHOD.

  METHOD cells_fill.

    " no random numbers: the same picture on every system. A day has a
    " peak in the morning and one after lunch, Saturday ends at noon
    CLEAR t_cell.
    LOOP AT t_row INTO DATA(ls_row).
      DATA(lv_day) = sy-tabix.
      LOOP AT t_column INTO DATA(ls_column).
        DATA(lv_hour) = sy-tabix + 5.
        IF lv_day = 6 AND lv_hour > 12.
          CONTINUE.
        ENDIF.
        DATA(lv_peak) = COND i( WHEN lv_hour BETWEEN 8 AND 10  THEN 55
                                WHEN lv_hour BETWEEN 13 AND 15 THEN 40
                                ELSE 12 ).
        INSERT VALUE #( row    = ls_row-key
                        column = ls_column-key
                        value  = lv_peak + ( lv_day * 17 + lv_hour * 29 + week * 41 ) MOD 37 )
               INTO TABLE t_cell.
      ENDLOOP.
    ENDLOOP.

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
                  v = `abap2UI5 - Heatmap` ).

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
              v = `Another week`
        )->a( n = `press`
              v = client->_event( `WEEK` ) ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Fixed scale`
        )->a( n = `press`
              v = client->_event( `SCALE` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    /z2ui5/cl_cci_heatmap=>render(
        view      = box
        rows      = client->_bind( t_row )
        columns   = client->_bind( t_column )
        cells     = client->_bind( t_cell )
        min       = client->_bind( scale_min )
        max       = client->_bind( scale_max )
        cellpress = client->_event( val   = `CELL`
                                    t_arg = VALUE #( ( `${$parameters>/row}` )
                                                     ( `${$parameters>/column}` )
                                                     ( `${$parameters>/value}` ) ) ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
