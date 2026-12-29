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

    IF client->check_on_init( ).
      items_build( ).
      totals_build( ).
      info = `Drag a pallet onto the trailer - or let ABAP plan the load.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get_event( ).

      WHEN `CHANGE`.
        on_change( key    = client->get_event_arg( )
                   action = client->get_event_arg( 2 ) ).

      WHEN `REJECT`.
        info = |Pallet { client->get_event_arg( ) }: { reason_text( client->get_event_arg( 2 ) ) }|.

      WHEN `SELECT`.
        DATA(ls_item) = VALUE #( t_item[ key = client->get_event_arg( ) ] OPTIONAL ).
        info = |{ ls_item-title }: { ls_item-text }|.

      WHEN `FRONT` OR `BALANCED`.
        DATA(lt_plan) = t_item.
        LOOP AT lt_plan ASSIGNING FIELD-SYMBOL(<ls_plan>).
          <ls_plan>-loaded = abap_false.
          <ls_plan>-on = ``.
        ENDLOOP.
        t_item = /z2ui5/cl_cci_cargo_load=>plan(
            items      = lt_plan
            floorwidth = c_width
            floordepth = c_depth
            payload    = c_payload
            strategy   = COND #( WHEN client->get_event( ) = `BALANCED`
                                 THEN /z2ui5/cl_cci_cargo_load=>cs_strategy-balanced
                                 ELSE /z2ui5/cl_cci_cargo_load=>cs_strategy-front ) ).
        DATA(lv_left) = REDUCE i( INIT n = 0
                                  FOR ls_left IN t_item WHERE ( loaded = abap_false )
                                  NEXT n = n + 1 ).
        info = COND #( WHEN lv_left = 0 THEN `Everything is loaded.`
                       ELSE |{ lv_left } pallets stay on the dock - the payload is reached.| ).

      WHEN `UNLOAD`.
        LOOP AT t_item ASSIGNING FIELD-SYMBOL(<ls_item>).
          <ls_item>-loaded = abap_false.
          <ls_item>-on = ``.
        ENDLOOP.
        info = `The trailer is empty.`.

    ENDCASE.

    totals_build( ).

  ENDMETHOD.

  METHOD on_change.

    IF NOT line_exists( t_item[ key = key ] ).
      RETURN.
    ENDIF.
    ASSIGN t_item[ key = key ] TO FIELD-SYMBOL(<ls_item>).

    " what comes back from the browser is input - the rules decide again
    IF <ls_item>-loaded = abap_true.
      DATA(lv_reason) = /z2ui5/cl_cci_cargo_load=>refusal( items      = t_item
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

    info = SWITCH #( action
                     WHEN /z2ui5/cl_cci_cargo_load=>cs_action-load THEN |Pallet { key } loaded.|
                     WHEN /z2ui5/cl_cci_cargo_load=>cs_action-stack THEN |Pallet { key } stands on { <ls_item>-on }.|
                     WHEN /z2ui5/cl_cci_cargo_load=>cs_action-turn THEN |Pallet { key } turned.|
                     WHEN /z2ui5/cl_cci_cargo_load=>cs_action-unload THEN |Pallet { key } is back on the dock.|
                     ELSE |Pallet { key } moved to { <ls_item>-x } / { <ls_item>-y }.| ).

  ENDMETHOD.

  METHOD reason_text.

    result = SWITCH #( reason
                       WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-covered THEN `another pallet stands on it.`
                       WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-payload THEN `the payload of 6 t would be exceeded.`
                       WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-support THEN `the pallet below cannot carry it.`
                       WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-outside THEN `that is outside the load floor.`
                       WHEN /z2ui5/cl_cci_cargo_load=>cs_reason-occupied THEN `the place is taken.`
                       ELSE reason ).

  ENDMETHOD.

  METHOD items_build.

    CLEAR t_item.

    DO 12 TIMES.
      " every third pallet is a half one, the weights differ
      DATA(lv_half) = xsdbool( sy-index MOD 3 = 0 ).
      DATA(lv_weight) = 320 + ( sy-index * 137 ) MOD 480.
      INSERT VALUE #( key    = |P{ sy-index }|
                      width  = COND #( WHEN lv_half = abap_true THEN 2 ELSE 3 )
                      depth  = 2
                      height = COND #( WHEN sy-index MOD 4 = 0 THEN '1.5' ELSE 2 )
                      weight = lv_weight
                      state  = COND #( WHEN lv_weight > 650 THEN /z2ui5/cl_cci_cargo_load=>cs_state-warning
                                       ELSE /z2ui5/cl_cci_cargo_load=>cs_state-information )
                      title  = |Pallet P{ sy-index }|
                      text   = |{ lv_weight } kg, { COND string( WHEN lv_half = abap_true THEN `half pallet`
                                                                ELSE `full pallet` ) }| )
             INTO TABLE t_item.
    ENDDO.

  ENDMETHOD.

  METHOD totals_build.

    DATA(ls_balance) = /z2ui5/cl_cci_cargo_load=>balance( items      = t_item
                                                         floorwidth = c_width
                                                         floordepth = c_depth ).

    weight_text = |{ ls_balance-weight DECIMALS = 0 } of { c_payload DECIMALS = 0 } kg, { ls_balance-count } pallets|.
    " nine tenths of the payload
    DATA(lv_nearly) = CONV /z2ui5/cl_cci_cargo_load=>ty_number( c_payload * 9 / 10 ).
    weight_state = COND #( WHEN ls_balance-weight > lv_nearly THEN /z2ui5/cl_cci_cargo_load=>cs_state-warning
                           ELSE /z2ui5/cl_cci_cargo_load=>cs_state-success ).
    ends_text = |{ ls_balance-front DECIMALS = 0 } kg / { ls_balance-rear DECIMALS = 0 } kg|.
    fill_text = |{ ls_balance-fill } %|.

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
                  v = `abap2UI5 - CargoLoad` ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    DATA(bar) = box->ele( `HBox`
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
                                      t_arg = VALUE #( ( `${$parameters>/key}` )
                                                       ( `${$parameters>/action}` ) ) )
        reject      = client->_event( val   = `REJECT`
                                      t_arg = VALUE #( ( `${$parameters>/key}` )
                                                       ( `${$parameters>/reason}` ) ) )
        select      = client->_event( val = `SELECT`
                                      arg = `${$parameters>/key}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
