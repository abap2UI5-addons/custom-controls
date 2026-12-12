"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - FillLevel demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_31</em>
"!
"! The silos, tanks and racks of a site and how full they are, coloured by
"! the bands of z2ui5_cl_cci_band: nearly empty a warning, above 85 % an
"! error, in between fine - the same bands the ObjectStatus under each
"! shape is coloured by in ABAP. <em>Next hour</em> sends other levels, and
"! the shapes fill and empty smoothly. A click arrives in ABAP.
"!
"! Plain SVG, no library. The numbers are made up.
CLASS /z2ui5/cl_cci_sample_31 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_store,
        name  TYPE string,
        shape TYPE string,
        value TYPE /z2ui5/cl_cci_band=>ty_number,
        state TYPE string,
        text  TYPE string,
      END OF ty_s_store.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_store TYPE STANDARD TABLE OF ty_s_store WITH DEFAULT KEY.
    DATA t_band  TYPE /z2ui5/cl_cci_band=>ty_t_band.
    DATA info    TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA hour   TYPE i.

    METHODS view_display.
    METHODS on_event.
    METHODS data_fill.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_31 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_cci_band=>ty_t_band.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      CLEAR temp1.
      temp2-upto = 10.
      temp2-state = /z2ui5/cl_cci_floor_plan=>cs_state-warning.
      INSERT temp2 INTO TABLE temp1.
      temp2-upto = 85.
      temp2-state = /z2ui5/cl_cci_floor_plan=>cs_state-success.
      INSERT temp2 INTO TABLE temp1.
      t_band = temp1.
      data_fill( ).
      info = `Click a silo, a tank or a rack.`.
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
        info = |{ client->get_event_arg( ) } is { client->get_event_arg( 2 ) } % full.|.
      WHEN `HOUR`.
        hour = hour + 1.
        data_fill( ).
        info = |Hour { hour + 1 }.|.
    ENDCASE.

  ENDMETHOD.

  METHOD data_fill.

    DATA temp3 LIKE t_store.
    DATA temp4 LIKE LINE OF temp3.
    FIELD-SYMBOLS <ls_store> LIKE LINE OF t_store.
      DATA temp5 TYPE /z2ui5/cl_cci_band=>ty_number.
      DATA lv_value LIKE temp5.
      DATA temp6 TYPE /z2ui5/cl_cci_sample_31=>ty_s_store-text.
    CLEAR temp3.
    temp4-name = `Silo 1`.
    temp4-shape = /z2ui5/cl_cci_fill_level=>cs_shape-silo.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Silo 2`.
    temp4-shape = /z2ui5/cl_cci_fill_level=>cs_shape-silo.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Silo 3`.
    temp4-shape = /z2ui5/cl_cci_fill_level=>cs_shape-silo.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Tank A`.
    temp4-shape = /z2ui5/cl_cci_fill_level=>cs_shape-tank.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Tank B`.
    temp4-shape = /z2ui5/cl_cci_fill_level=>cs_shape-tank.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Aisle 01`.
    temp4-shape = /z2ui5/cl_cci_fill_level=>cs_shape-rack.
    INSERT temp4 INTO TABLE temp3.
    temp4-name = `Aisle 02`.
    temp4-shape = /z2ui5/cl_cci_fill_level=>cs_shape-rack.
    INSERT temp4 INTO TABLE temp3.
    t_store = temp3.

    " no random numbers: the same picture on every system
    LOOP AT t_store ASSIGNING <ls_store>.
      temp5 = ( sy-tabix * 37 + hour * 29 ) MOD 100.
      lv_value = temp5.
      <ls_store>-value = lv_value.
      <ls_store>-state = /z2ui5/cl_cci_band=>state_by_bands( val   = lv_value
                                                            bands = t_band ).
      CASE <ls_store>-state.
        WHEN /z2ui5/cl_cci_floor_plan=>cs_state-warning.
          temp6 = `nearly empty`.
        WHEN /z2ui5/cl_cci_floor_plan=>cs_state-error.
          temp6 = `nearly full`.
        WHEN OTHERS.
          temp6 = `fine`.
      ENDCASE.
      <ls_store>-text  = temp6.
    ENDLOOP.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA item TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp7 TYPE string_table.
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
                  v = `abap2UI5 - FillLevel` ).

    page->ele( `headerContent`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Next hour`
            )->a( n = `press`
                  v = client->_event( `HOUR` ) ).

    page->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    item = page->ele( `FlexBox`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `items`
              v = client->_bind( t_store )
        )->ele( `items`
            )->ele( `VBox`
                )->a( n = `alignItems`
                      v = `Center`
                )->a( n = `class`
                      v = `sapUiSmallMargin` ).

    CLEAR temp7.
    INSERT `${NAME}` INTO TABLE temp7.
    INSERT `${VALUE}` INTO TABLE temp7.
    /z2ui5/cl_cci_fill_level=>render(
        view   = item
        value  = `{VALUE}`
        shape  = `{SHAPE}`
        label  = `{NAME}`
        bands  = client->_bind( t_band )
        width  = `7rem`
        height = `10rem`
        press  = client->_event( val   = `PRESS`
                                 t_arg = temp7 ) ).

    item->tag( `ObjectStatus`
        )->a( n = `text`
              v = `{TEXT}`
        )->a( n = `state`
              v = `{STATE}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
