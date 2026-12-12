"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - FlowEditor demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_48</em>
"!
"! The approval workflow of a purchase requisition, as a purchasing
"! department draws it: the budget is checked, small amounts are approved
"! by the head of department, large ones by the CFO as well, then the order
"! goes out - or the requisition is rejected. Move the steps, draw a link
"! from an output (right) to an input (left), click a link and press Delete
"! to remove it, add a step. ABAP gets the steps and links back after every
"! change and lists who comes after whom.
"!
"! The company and the limits are made up.
CLASS /z2ui5/cl_cci_sample_48 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_node     TYPE /z2ui5/cl_cci_flow_editor=>ty_t_node.
    DATA t_link     TYPE /z2ui5/cl_cci_flow_editor=>ty_t_link.
    DATA t_route    TYPE string_table.
    DATA editable   TYPE abap_bool.
    DATA new_title  TYPE string.
    DATA new_text   TYPE string.
    DATA last       TYPE string.

  PROTECTED SECTION.
    DATA client   TYPE REF TO /z2ui5/if_client.
    DATA counter  TYPE i.
    DATA selected TYPE string.

    METHODS view_display.
    METHODS on_event.
    METHODS flow_build.
    "! the links as sentences, into t_route
    METHODS route_build.
    METHODS title_of
      IMPORTING
        key           TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_48 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      editable = abap_true.
      flow_build( ).
      route_build( ).
      last = `Move a step, draw a link from an output to an input, or add a step.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA lv_key TYPE string.
        DATA temp1 TYPE /z2ui5/cl_cci_flow_editor=>ty_s_node.
        DATA temp2 TYPE /z2ui5/cl_cci_flow_editor=>ty_s_node.
        DATA ls_node LIKE temp1.
        DATA temp3 TYPE i.
        DATA n TYPE i.
        DATA ls_link LIKE LINE OF t_link.
        DATA lv_out LIKE temp3.
        DATA temp4 TYPE /z2ui5/cl_cci_flow_editor=>ty_s_node.

    CASE client->get( )-event.

      WHEN `CHANGE`.
        lv_key = client->get_event_arg( 2 ).
        CASE client->get_event_arg( ).
          WHEN /z2ui5/cl_cci_flow_editor=>cs_change-move.
            last = |{ title_of( lv_key ) } moved.|.
          WHEN /z2ui5/cl_cci_flow_editor=>cs_change-link.
            last = |A link from { title_of( lv_key ) } was drawn.|.
          WHEN /z2ui5/cl_cci_flow_editor=>cs_change-unlink.
            last = |A link from { title_of( lv_key ) } was removed.|.
          WHEN /z2ui5/cl_cci_flow_editor=>cs_change-remove.
            last = |Step { lv_key } was removed.|.
        ENDCASE.
        route_build( ).

      WHEN `STEP`.
        selected = client->get_event_arg( ).
        CLEAR temp1.
        READ TABLE t_node INTO temp2 WITH KEY key = selected.
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_node = temp1.
        n = 0.
        LOOP AT t_link INTO ls_link WHERE from = selected.
          n = n + 1.
        ENDLOOP.
        temp3 = n.
        lv_out = temp3.
        last = |{ ls_node-title }: { ls_node-text } - { lv_out } link(s) out.|.

      WHEN `ADD`.
        IF new_title IS INITIAL.
          client->message_toast_display( `Give the step a title.` ).
          RETURN.
        ENDIF.
        counter = counter + 1.
        CLEAR temp4.
        temp4-key = |NEW{ counter }|.
        temp4-title = new_title.
        temp4-text = new_text.
        temp4-x = 40.
        temp4-y = 300 + counter * 20.
        INSERT temp4 INTO TABLE t_node.
        last = |{ new_title } added at the bottom left - link it.|.
        CLEAR: new_title, new_text.
        route_build( ).

      WHEN `RESET`.
        flow_build( ).
        route_build( ).
        last = `The workflow as it was.`.

    ENDCASE.

  ENDMETHOD.

  METHOD title_of.

    DATA temp5 TYPE string.
    DATA temp6 TYPE /z2ui5/cl_cci_flow_editor=>ty_s_node.
    CLEAR temp5.
    READ TABLE t_node INTO temp6 WITH KEY key = key.
    IF sy-subrc = 0.
      temp5 = temp6-title.
    ELSE.
      temp5 = key.
    ENDIF.
    result = temp5.

  ENDMETHOD.

  METHOD flow_build.

    DATA temp7 TYPE /z2ui5/cl_cci_flow_editor=>ty_t_node.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp9 TYPE /z2ui5/cl_cci_flow_editor=>ty_t_link.
    DATA temp10 LIKE LINE OF temp9.
    CLEAR temp7.
    CLEAR temp8.
    temp8-key = `REQ`.
    temp8-title = `Purchase requisition`.
    temp8-text = `Requester`.
    temp8-start = abap_true.
    temp8-x = 20.
    temp8-y = 140.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `BUD`.
    temp8-title = `Check budget`.
    temp8-text = `Controlling - cost centre 4711`.
    temp8-state = /z2ui5/cl_cci_flow_editor=>cs_state-information.
    temp8-outputs = 2.
    temp8-x = 270.
    temp8-y = 140.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `HOD`.
    temp8-title = `Approve up to 5,000 EUR`.
    temp8-text = `Head of department`.
    temp8-state = /z2ui5/cl_cci_flow_editor=>cs_state-warning.
    temp8-x = 540.
    temp8-y = 40.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `CFO`.
    temp8-title = `Approve above 5,000 EUR`.
    temp8-text = `CFO`.
    temp8-state = /z2ui5/cl_cci_flow_editor=>cs_state-warning.
    temp8-outputs = 2.
    temp8-x = 540.
    temp8-y = 240.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `ORD`.
    temp8-title = `Purchase order`.
    temp8-text = `Purchasing - sent to the supplier`.
    temp8-state = /z2ui5/cl_cci_flow_editor=>cs_state-success.
    temp8-finish = abap_true.
    temp8-x = 820.
    temp8-y = 100.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `REJ`.
    temp8-title = `Rejected`.
    temp8-text = `The requester is told why`.
    temp8-state = /z2ui5/cl_cci_flow_editor=>cs_state-error.
    temp8-finish = abap_true.
    temp8-x = 820.
    temp8-y = 300.
    INSERT temp8 INTO TABLE temp7.
    t_node = temp7.

    CLEAR temp9.
    temp10-from = `REQ`.
    temp10-output = 1.
    temp10-to = `BUD`.
    temp10-input = 1.
    INSERT temp10 INTO TABLE temp9.
    temp10-from = `BUD`.
    temp10-output = 1.
    temp10-to = `HOD`.
    temp10-input = 1.
    INSERT temp10 INTO TABLE temp9.
    temp10-from = `BUD`.
    temp10-output = 2.
    temp10-to = `CFO`.
    temp10-input = 1.
    INSERT temp10 INTO TABLE temp9.
    temp10-from = `HOD`.
    temp10-output = 1.
    temp10-to = `ORD`.
    temp10-input = 1.
    INSERT temp10 INTO TABLE temp9.
    temp10-from = `CFO`.
    temp10-output = 1.
    temp10-to = `ORD`.
    temp10-input = 1.
    INSERT temp10 INTO TABLE temp9.
    temp10-from = `CFO`.
    temp10-output = 2.
    temp10-to = `REJ`.
    temp10-input = 1.
    INSERT temp10 INTO TABLE temp9.
    t_link = temp9.

    counter = 0.
    CLEAR selected.

  ENDMETHOD.

  METHOD route_build.

    DATA temp11 TYPE string_table.
    DATA ls_link LIKE LINE OF t_link.
      DATA temp1 LIKE LINE OF temp11.
    CLEAR temp11.
    LOOP AT t_link INTO ls_link.
      temp1 = |{ title_of( ls_link-from ) } ({ ls_link-output }) -> { title_of( ls_link-to ) }|.
      INSERT temp1 INTO TABLE temp11.
    ENDLOOP.
    t_route = temp11.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp13 TYPE string_table.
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
                  v = `abap2UI5 - FlowEditor` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom`
        )->tag( `Input`
            )->a( n = `value`
                  v = client->_bind( new_title )
            )->a( n = `placeholder`
                  v = `New step, e.g. Check supplier`
            )->a( n = `width`
                  v = `16rem`
            )->a( n = `class`
                  v = `sapUiTinyMarginEnd`
        )->tag( `Input`
            )->a( n = `value`
                  v = client->_bind( new_text )
            )->a( n = `placeholder`
                  v = `Who does it`
            )->a( n = `width`
                  v = `12rem`
            )->a( n = `class`
                  v = `sapUiTinyMarginEnd`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Add step`
            )->a( n = `icon`
                  v = `sap-icon://add`
            )->a( n = `press`
                  v = client->_event( `ADD` )
            )->a( n = `class`
                  v = `sapUiTinyMarginEnd`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Reset`
            )->a( n = `press`
                  v = client->_event( `RESET` )
            )->a( n = `class`
                  v = `sapUiSmallMarginEnd`
        )->tag( `CheckBox`
            )->a( n = `text`
                  v = `Editable`
            )->a( n = `selected`
                  v = client->_bind( editable ) ).

    CLEAR temp13.
    INSERT `${$parameters>/kind}` INTO TABLE temp13.
    INSERT `${$parameters>/key}` INTO TABLE temp13.
    /z2ui5/cl_cci_flow_editor=>render( view      = box
                                      nodes     = client->_bind( t_node )
                                      links     = client->_bind( t_link )
                                      editable  = client->_bind( editable )
                                      change    = client->_event( val   = `CHANGE`
                                                                  t_arg = temp13 )
                                      steppress = client->_event( val = `STEP`
                                                                  arg = `${$parameters>/key}` )
                                      height    = `26rem` ).

    box->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( last )
        )->a( n = `class`
              v = `sapUiSmallMarginTop sapUiSmallMarginBottom` ).

    box->ele( `List`
        )->a( n = `headerText`
              v = `Who comes after whom - as ABAP has it`
        )->a( n = `items`
              v = client->_bind( t_route )
        )->ele( `items`
            )->tag( `StandardListItem`
                )->a( n = `title`
                      v = `{}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
