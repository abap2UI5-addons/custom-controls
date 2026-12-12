"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - MindMap demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_49</em>
"!
"! A root-cause analysis in quality management. A customer complains that
"! valves of the series V-300 leak; the team collects the possible causes
"! along the six Ms - man, machine, material, method, measurement, milieu.
"! Add a cause (Tab or Enter), rename one (F2), move it, fold a branch.
"! Select a cause and mark it confirmed or ruled out: ABAP sets its state,
"! and counts the causes the map holds.
"!
"! The complaint, the plant and the causes are made up.
CLASS /z2ui5/cl_cci_sample_49 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_row      TYPE /z2ui5/cl_cci_mind_map=>ty_t_row.
    DATA direction  TYPE string.
    DATA info       TYPE string.

  PROTECTED SECTION.
    DATA client   TYPE REF TO /z2ui5/if_client.
    DATA selected TYPE string.

    METHODS view_display.
    METHODS on_event.
    METHODS map_build.
    METHODS info_build.
    METHODS mark
      IMPORTING
        state TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_49 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      direction = /z2ui5/cl_cci_mind_map=>cs_direction-side.
      map_build( ).
      info_build( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.
      WHEN `CHANGE`.
        IF client->get_event_arg( ) = /z2ui5/cl_cci_mind_map=>cs_change-remove AND client->get_event_arg( 2 ) = selected.
          CLEAR selected.
        ENDIF.
        info_build( ).
      WHEN `SELECT`.
        selected = client->get_event_arg( ).
        info_build( ).
      WHEN `CONFIRM`.
        mark( /z2ui5/cl_cci_mind_map=>cs_state-error ).
      WHEN `RULE_OUT`.
        mark( /z2ui5/cl_cci_mind_map=>cs_state-success ).
      WHEN `OPEN`.
        mark( /z2ui5/cl_cci_mind_map=>cs_state-none ).
      WHEN `DIRECTION`.
        view_display( ).
      WHEN `RESET`.
        map_build( ).
        CLEAR selected.
        info_build( ).
    ENDCASE.

  ENDMETHOD.

  METHOD mark.

    IF selected IS INITIAL OR line_exists( t_row[ key = selected parent = `` ] ).
      client->message_toast_display( `Select a cause first.` ).
      RETURN.
    ENDIF.
    LOOP AT t_row REFERENCE INTO DATA(lr_row) WHERE key = selected.
      lr_row->state = state.
    ENDLOOP.
    info_build( ).

  ENDMETHOD.

  METHOD info_build.

    DATA(lv_confirmed) = REDUCE i( INIT n = 0
                                   FOR ls_row IN t_row WHERE ( state = /z2ui5/cl_cci_mind_map=>cs_state-error )
                                   NEXT n = n + 1 ).
    DATA(lv_out) = REDUCE i( INIT n = 0
                             FOR ls_row IN t_row WHERE ( state = /z2ui5/cl_cci_mind_map=>cs_state-success )
                             NEXT n = n + 1 ).
    info = |{ lines( t_row ) } topics, { lv_confirmed } confirmed, { lv_out } ruled out|.
    DATA(lv_topic) = VALUE #( t_row[ key = selected ]-topic OPTIONAL ).
    IF lv_topic IS NOT INITIAL.
      info = |{ info } - selected: { lv_topic }|.
    ENDIF.

  ENDMETHOD.

  METHOD map_build.

    t_row = VALUE #(
      ( key = `ROOT` topic = `Complaint Q-2024-0815: valve V-300 leaks` )
      ( key = `MAN` parent = `ROOT` topic = `Man` )
      ( key = `MAN1` parent = `MAN` topic = `New shift at assembly line 2` tags = `since March` )
      ( key = `MAN2` parent = `MAN` topic = `Torque not trained` )
      ( key = `MAC` parent = `ROOT` topic = `Machine` )
      ( key = `MAC1` parent = `MAC` topic = `Torque wrench out of calibration` state = /z2ui5/cl_cci_mind_map=>cs_state-error tags = `confirmed` )
      ( key = `MAC2` parent = `MAC` topic = `Press P-12 worn` )
      ( key = `MAT` parent = `ROOT` topic = `Material` )
      ( key = `MAT1` parent = `MAT` topic = `O-ring from a second supplier` tags = `batch 2024-11` )
      ( key = `MAT2` parent = `MAT` topic = `Housing porous` state = /z2ui5/cl_cci_mind_map=>cs_state-success )
      ( key = `MET` parent = `ROOT` topic = `Method` )
      ( key = `MET1` parent = `MET` topic = `Leak test skipped at rush orders` )
      ( key = `MEA` parent = `ROOT` topic = `Measurement` )
      ( key = `MEA1` parent = `MEA` topic = `Test pressure 6 bar instead of 10` )
      ( key = `MIL` parent = `ROOT` topic = `Milieu` collapsed = abap_true )
      ( key = `MIL1` parent = `MIL` topic = `Cold warehouse in January` )
      ( key = `MIL2` parent = `MIL` topic = `Dust at the assembly bench` ) ).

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
                  v = `abap2UI5 - MindMap` ).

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

    DATA(directions) = bar->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( direction )
        )->a( n = `selectionChange`
              v = client->_event( `DIRECTION` )
        )->a( n = `width`
              v = `16rem`
        )->a( n = `class`
              v = `sapUiSmallMarginEnd`
        )->ele( `items` ).
    directions->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = /z2ui5/cl_cci_mind_map=>cs_direction-side
        )->a( n = `text`
              v = `Both sides` ).
    directions->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = /z2ui5/cl_cci_mind_map=>cs_direction-right
        )->a( n = `text`
              v = `Right` ).

    bar->tag( `Button`
        )->a( n = `text`
              v = `Confirmed`
        )->a( n = `type`
              v = `Reject`
        )->a( n = `press`
              v = client->_event( `CONFIRM` )
        )->a( n = `class`
              v = `sapUiTinyMarginEnd`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Ruled out`
            )->a( n = `type`
                  v = `Accept`
            )->a( n = `press`
                  v = client->_event( `RULE_OUT` )
            )->a( n = `class`
                  v = `sapUiTinyMarginEnd`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Open`
            )->a( n = `press`
                  v = client->_event( `OPEN` )
            )->a( n = `class`
                  v = `sapUiSmallMarginEnd`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Reset`
            )->a( n = `press`
                  v = client->_event( `RESET` ) ).

    /z2ui5/cl_cci_mind_map=>render( view      = box
                                   rows      = client->_bind( t_row )
                                   direction = client->_bind( direction )
                                   change    = client->_event( val   = `CHANGE`
                                                               t_arg = VALUE #( ( `${$parameters>/kind}` )
                                                                                ( `${$parameters>/key}` ) ) )
                                   select    = client->_event( val = `SELECT`
                                                               arg = `${$parameters>/key}` )
                                   height    = `30rem` ).

    box->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginTop` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
