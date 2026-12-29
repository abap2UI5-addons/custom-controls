"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - CargoLoad demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_57</em>
"!
"! A trailer of 14 x 5 pallet places that carries 6 t, and twelve pallets on
"! the dock. Drag a pallet onto the floor, to another place, onto another
"! pallet or back to the dock - or click one on the dock and it takes the
"! first free place. With the picture focused the keyboard does the same: Tab
"! walks the pallets, the arrow keys move one, T turns it, Delete unloads it.
"!
"! Every move arrives in ABAP: the table is bound two-way, the class checks
"! the place again with the rules the control applied, and works out the
"! weight, the two ends and the share of the floor that is covered. The two
"! buttons let ABAP plan the load instead. The pallets are made up.
CLASS /z2ui5/cl_cci_sample_57 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_item      TYPE /z2ui5/cl_cci_cargo_load=>ty_t_item.
    DATA selected    TYPE string.
    DATA info        TYPE string.
    DATA weight_text TYPE string.
    DATA weight_state TYPE string.
    DATA ends_text   TYPE string.
    DATA fill_text   TYPE string.

  PROTECTED SECTION.
    CONSTANTS c_width   TYPE i VALUE 14.
    CONSTANTS c_depth   TYPE i VALUE 5.
    CONSTANTS c_payload TYPE /z2ui5/cl_cci_cargo_load=>ty_number VALUE 6000.

    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    "! twelve pallets on the dock
    METHODS items_build.
    "! the figures of the load as it stands
    METHODS totals_build.
    "! a move of the user: checked again, then told
    METHODS on_change
      IMPORTING
        key    TYPE string
        action TYPE string.
    "! what a reason of the control says in words
    METHODS reason_text
      IMPORTING
        reason        TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_57 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      items_build( ).
      totals_build( ).
      info = `Drag a pallet onto the trailer - or let ABAP plan the load.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
        DATA temp2 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
        DATA ls_item LIKE temp1.
        DATA lt_plan LIKE t_item.
        FIELD-SYMBOLS <ls_plan> LIKE LINE OF lt_plan.
        DATA temp3 TYPE string.
        DATA temp4 TYPE i.
        DATA n TYPE i.
        DATA ls_left LIKE LINE OF t_item.
        DATA lv_left LIKE temp4.
        DATA temp5 TYPE string.
        FIELD-SYMBOLS <ls_item> LIKE LINE OF t_item.

    CASE client->get_event( ).

      WHEN `CHANGE`.
        on_change( key    = client->get_event_arg( )
                   action = client->get_event_arg( 2 ) ).

      WHEN `REJECT`.
        info = |Pallet { client->get_event_arg( ) }: { reason_text( client->get_event_arg( 2 ) ) }|.

      WHEN `SELECT`.
        CLEAR temp1.
        READ TABLE t_item INTO temp2 WITH KEY key = client->get_event_arg( ).
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_item = temp1.
        info = |{ ls_item-title }: { ls_item-text }|.

      WHEN `FRONT` OR `BALANCED`.
        lt_plan = t_item.
        LOOP AT lt_plan ASSIGNING <ls_plan>.
          <ls_plan>-loaded = abap_false.
          <ls_plan>-on = ``.
        ENDLOOP.
        IF client->get_event( ) = `BALANCED`.
          temp3 = /z2ui5/cl_cci_cargo_load=>cs_strategy-balanced.
        ELSE.
          temp3 = /z2ui5/cl_cci_cargo_load=>cs_strategy-front.
        ENDIF.
        t_item = /z2ui5/cl_cci_cargo_load=>plan(
            items      = lt_plan
            floorwidth = c_width
            floordepth = c_depth
            payload    = c_payload
            strategy   = temp3 ).
        n = 0.
        LOOP AT t_item INTO ls_left WHERE loaded = abap_false.
          n = n + 1.
        ENDLOOP.
        temp4 = n.
        lv_left = temp4.
        IF lv_left = 0.
          temp5 = `Everything is loaded.`.
        ELSE.
          temp5 = |{ lv_left } pallets stay on the dock - the payload is reached.|.
        ENDIF.
        info = temp5.

      WHEN `UNLOAD`.
        LOOP AT t_item ASSIGNING <ls_item>.
          <ls_item>-loaded = abap_false.
          <ls_item>-on = ``.
        ENDLOOP.
        info = `The trailer is empty.`.

    ENDCASE.

    totals_build( ).

  ENDMETHOD.

  METHOD on_change.

    DATA temp6 LIKE sy-subrc.
    FIELD-SYMBOLS <ls_item> TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
      DATA lv_reason TYPE string.
    DATA temp7 TYPE string.
    READ TABLE t_item WITH KEY key = key TRANSPORTING NO FIELDS.
    temp6 = sy-subrc.
    IF NOT temp6 = 0.
      RETURN.
    ENDIF.
    READ TABLE t_item WITH KEY key = key ASSIGNING <ls_item>.

    " what comes back from the browser is input - the rules decide again
    IF <ls_item>-loaded = abap_true.
      lv_reason = /z2ui5/cl_cci_cargo_load=>refusal( items      = t_item
                                                          item       = <ls_item>
                                                          floorwidth = c_width
                                                          floordepth = c_depth
                                                          payload    = c_payload ).
      IF lv_reason IS NOT INITIAL.
        <ls_item>-loaded = abap_false.
        <ls_item>-on = ``.
        info = |Pallet { key } goes back to the dock: { reason_text( lv_reason ) }|.
        RETURN.
      ENDIF.
    ENDIF.

    CASE action.
      WHEN /z2ui5/cl_cci_cargo_load=>cs_action-load.
        temp7 = |Pallet { key } loaded.|.
      WHEN /z2ui5/cl_cci_cargo_load=>cs_action-stack.
        temp7 = |Pallet { key } stands on { <ls_item>-on }.|.
      WHEN /z2ui5/cl_cci_cargo_load=>cs_action-turn.
        temp7 = |Pallet { key } turned.|.
      WHEN /z2ui5/cl_cci_cargo_load=>cs_action-unload.
        temp7 = |Pallet { key } is back on the dock.|.
      WHEN OTHERS.
        temp7 = |Pallet { key } moved to { <ls_item>-x } / { <ls_item>-y }.|.
    ENDCASE.
    info = temp7.

  ENDMETHOD.

  METHOD reason_text.

    DATA temp8 TYPE string.
    CASE reason.
      WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-covered.
        temp8 = `another pallet stands on it.`.
      WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-payload.
        temp8 = `the payload of 6 t would be exceeded.`.
      WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-support.
        temp8 = `the pallet below cannot carry it.`.
      WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-outside.
        temp8 = `that is outside the load floor.`.
      WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-occupied.
        temp8 = `the place is taken.`.
      WHEN OTHERS.
        temp8 = reason.
    ENDCASE.
    result = temp8.

  ENDMETHOD.

  METHOD items_build.
      DATA lv_half TYPE abap_bool.
      DATA temp5 TYPE xsdboolean.
      DATA lv_weight TYPE i.
      DATA temp9 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item.
      DATA temp1 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item-width.
      DATA temp2 TYPE /z2ui5/cl_cci_cargo_load=>ty_number.
      DATA temp3 TYPE /z2ui5/cl_cci_cargo_load=>ty_s_item-state.
      DATA temp4 TYPE string.

    CLEAR t_item.

    DO 12 TIMES.
      " every third pallet is a half one, the weights differ
      temp5 = boolc( sy-index MOD 3 = 0 ).
      lv_half = temp5.
      lv_weight = 320 + ( sy-index * 137 ) MOD 480.
      CLEAR temp9.
      temp9-key = |P{ sy-index }|.
      IF lv_half = abap_true.
        temp1 = 2.
      ELSE.
        temp1 = 3.
      ENDIF.
      temp9-width = temp1.
      temp9-depth = 2.
      IF sy-index MOD 4 = 0.
        temp2 = '1.5'.
      ELSE.
        temp2 = 2.
      ENDIF.
      temp9-height = temp2.
      temp9-weight = lv_weight.
      IF lv_weight > 650.
        temp3 = /z2ui5/cl_cci_cargo_load=>cs_state-warning.
      ELSE.
        temp3 = /z2ui5/cl_cci_cargo_load=>cs_state-information.
      ENDIF.
      temp9-state = temp3.
      temp9-title = |Pallet P{ sy-index }|.
      IF lv_half = abap_true.
        temp4 = `half pallet`.
      ELSE.
        temp4 = `full pallet`.
      ENDIF.
      temp9-text = |{ lv_weight } kg, { temp4 }|.
      INSERT temp9
             INTO TABLE t_item.
    ENDDO.

  ENDMETHOD.

  METHOD totals_build.

    DATA ls_balance TYPE /z2ui5/cl_cci_cargo_load=>ty_s_balance.
    DATA temp10 TYPE /z2ui5/cl_cci_cargo_load=>ty_number.
    DATA lv_nearly LIKE temp10.
    DATA temp11 TYPE string.
    ls_balance = /z2ui5/cl_cci_cargo_load=>balance( items      = t_item
                                                         floorwidth = c_width
                                                         floordepth = c_depth ).

    weight_text = |{ ls_balance-weight DECIMALS = 0 } of { c_payload DECIMALS = 0 } kg, { ls_balance-count } pallets|.
    " nine tenths of the payload
    temp10 = c_payload * 9 / 10.
    lv_nearly = temp10.
    IF ls_balance-weight > lv_nearly.
      temp11 = /z2ui5/cl_cci_cargo_load=>cs_state-warning.
    ELSE.
      temp11 = /z2ui5/cl_cci_cargo_load=>cs_state-success.
    ENDIF.
    weight_state = temp11.
    ends_text = |{ ls_balance-front DECIMALS = 0 } kg / { ls_balance-rear DECIMALS = 0 } kg|.
    fill_text = |{ ls_balance-fill } %|.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp12 TYPE string_table.
    DATA temp5 TYPE string_table.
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
                  v = `abap2UI5 - CargoLoad` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->tag( `Button`
        )->a( n = `text`
              v = `Plan from the front`
        )->a( n = `icon`
              v = `sap-icon://shipping-status`
        )->a( n = `press`
              v = client->_event( `FRONT` ) ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Plan balanced`
        )->a( n = `icon`
              v = `sap-icon://compare`
        )->a( n = `class`
              v = `sapUiTinyMarginBegin`
        )->a( n = `press`
              v = client->_event( `BALANCED` ) ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Unload all`
        )->a( n = `icon`
              v = `sap-icon://undo`
        )->a( n = `class`
              v = `sapUiTinyMarginBegin`
        )->a( n = `press`
              v = client->_event( `UNLOAD` ) ).
    bar->tag( `ObjectStatus`
        )->a( n = `title`
              v = `Load`
        )->a( n = `text`
              v = client->_bind( weight_text )
        )->a( n = `state`
              v = client->_bind( weight_state )
        )->a( n = `class`
              v = `sapUiMediumMarginBegin` ).
    bar->tag( `ObjectStatus`
        )->a( n = `title`
              v = `Front / rear`
        )->a( n = `text`
              v = client->_bind( ends_text )
        )->a( n = `class`
              v = `sapUiMediumMarginBegin` ).
    bar->tag( `ObjectStatus`
        )->a( n = `title`
              v = `Floor covered`
        )->a( n = `text`
              v = client->_bind( fill_text )
        )->a( n = `class`
              v = `sapUiMediumMarginBegin` ).

    box->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `showIcon`
              v = `true`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    CLEAR temp12.
    INSERT `${$parameters>/key}` INTO TABLE temp12.
    INSERT `${$parameters>/action}` INTO TABLE temp12.
    CLEAR temp5.
    INSERT `${$parameters>/key}` INTO TABLE temp5.
    INSERT `${$parameters>/reason}` INTO TABLE temp5.
    /z2ui5/cl_cci_cargo_load=>render(
        view        = box
        items       = client->_bind( t_item )
        floorwidth  = |{ c_width }|
        floordepth  = |{ c_depth }|
        payload     = |{ c_payload }|
        selectedkey = client->_bind( selected )
        title       = `Trailer with pallets`
        height      = `520px`
        change      = client->_event( val   = `CHANGE`
                                      t_arg = temp12 )
        reject      = client->_event( val   = `REJECT`
                                      t_arg = temp5 )
        select      = client->_event( val = `SELECT`
                                      arg = `${$parameters>/key}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
