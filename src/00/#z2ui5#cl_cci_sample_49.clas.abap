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

    IF client->check_on_init( ) IS NOT INITIAL.
      direction = /z2ui5/cl_cci_mind_map=>cs_direction-side.
      map_build( ).
      info_build( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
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

    DATA temp1 LIKE sy-subrc.
    DATA temp2 LIKE LINE OF t_row.
    DATA lr_row LIKE REF TO temp2.
    IF NOT ( selected IS INITIAL ).
      READ TABLE t_row WITH KEY key = selected parent = `` TRANSPORTING NO FIELDS.
      temp1 = sy-subrc.
    ENDIF.
    IF selected IS INITIAL OR temp1 = 0.
      client->message_toast_display( `Select a cause first.` ).
      RETURN.
    ENDIF.
    LOOP AT t_row REFERENCE INTO lr_row WHERE key = selected.
      lr_row->state = state.
    ENDLOOP.
    info_build( ).

  ENDMETHOD.

  METHOD info_build.

    DATA temp1 TYPE i.
    DATA temp4 TYPE i.
    DATA temp2 LIKE LINE OF t_row.
    DATA lv_confirmed LIKE temp1.
    DATA temp3 TYPE i.
    DATA n TYPE i.
    DATA ls_row LIKE LINE OF t_row.
    DATA lv_out LIKE temp3.
    DATA temp5 TYPE /z2ui5/cl_cci_mind_map=>ty_s_row-topic.
    DATA temp6 TYPE /z2ui5/cl_cci_mind_map=>ty_s_row.
    DATA lv_topic LIKE temp5.
    temp4 = 0.
    LOOP AT t_row INTO temp2 WHERE state = /z2ui5/cl_cci_mind_map=>cs_state-error.
      temp4 = temp4 + 1.
    ENDLOOP.
    temp1 = temp4.
    lv_confirmed = temp1.
    n = 0.
    LOOP AT t_row INTO ls_row WHERE state = /z2ui5/cl_cci_mind_map=>cs_state-success.
      n = n + 1.
    ENDLOOP.
    temp3 = n.
    lv_out = temp3.
    info = |{ lines( t_row ) } topics, { lv_confirmed } confirmed, { lv_out } ruled out|.
    CLEAR temp5.
    READ TABLE t_row INTO temp6 WITH KEY key = selected.
    IF sy-subrc = 0.
      temp5 = temp6-topic.
    ENDIF.
    lv_topic = temp5.
    IF lv_topic IS NOT INITIAL.
      info = |{ info } - selected: { lv_topic }|.
    ENDIF.

  ENDMETHOD.

  METHOD map_build.

    DATA temp7 TYPE /z2ui5/cl_cci_mind_map=>ty_t_row.
    DATA temp8 LIKE LINE OF temp7.
    CLEAR temp7.
    CLEAR temp8.
    temp8-key = `ROOT`.
    temp8-topic = `Complaint Q-2024-0815: valve V-300 leaks`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MAN`.
    temp8-parent = `ROOT`.
    temp8-topic = `Man`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MAN1`.
    temp8-parent = `MAN`.
    temp8-topic = `New shift at assembly line 2`.
    temp8-tags = `since March`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MAN2`.
    temp8-parent = `MAN`.
    temp8-topic = `Torque not trained`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MAC`.
    temp8-parent = `ROOT`.
    temp8-topic = `Machine`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MAC1`.
    temp8-parent = `MAC`.
    temp8-topic = `Torque wrench out of calibration`.
    temp8-state = /z2ui5/cl_cci_mind_map=>cs_state-error.
    temp8-tags = `confirmed`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MAC2`.
    temp8-parent = `MAC`.
    temp8-topic = `Press P-12 worn`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MAT`.
    temp8-parent = `ROOT`.
    temp8-topic = `Material`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MAT1`.
    temp8-parent = `MAT`.
    temp8-topic = `O-ring from a second supplier`.
    temp8-tags = `batch 2024-11`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MAT2`.
    temp8-parent = `MAT`.
    temp8-topic = `Housing porous`.
    temp8-state = /z2ui5/cl_cci_mind_map=>cs_state-success.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MET`.
    temp8-parent = `ROOT`.
    temp8-topic = `Method`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MET1`.
    temp8-parent = `MET`.
    temp8-topic = `Leak test skipped at rush orders`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MEA`.
    temp8-parent = `ROOT`.
    temp8-topic = `Measurement`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MEA1`.
    temp8-parent = `MEA`.
    temp8-topic = `Test pressure 6 bar instead of 10`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MIL`.
    temp8-parent = `ROOT`.
    temp8-topic = `Milieu`.
    temp8-collapsed = abap_true.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MIL1`.
    temp8-parent = `MIL`.
    temp8-topic = `Cold warehouse in January`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MIL2`.
    temp8-parent = `MIL`.
    temp8-topic = `Dust at the assembly bench`.
    INSERT temp8 INTO TABLE temp7.
    t_row = temp7.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA directions TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp9 TYPE string_table.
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
                  v = `abap2UI5 - MindMap` ).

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

    directions = bar->ele( `SegmentedButton`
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

    CLEAR temp9.
    INSERT `${$parameters>/kind}` INTO TABLE temp9.
    INSERT `${$parameters>/key}` INTO TABLE temp9.
    /z2ui5/cl_cci_mind_map=>render( view      = box
                                   rows      = client->_bind( t_row )
                                   direction = client->_bind( direction )
                                   change    = client->_event( val   = `CHANGE`
                                                               t_arg = temp9 )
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
