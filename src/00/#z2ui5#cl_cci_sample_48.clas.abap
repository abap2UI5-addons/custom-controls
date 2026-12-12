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
    CLEAR temp5.
    result = temp5.

  ENDMETHOD.

  METHOD flow_build.

    DATA temp6 TYPE /z2ui5/cl_cci_flow_editor=>ty_t_node.
    DATA temp7 LIKE LINE OF temp6.
    DATA temp8 TYPE /z2ui5/cl_cci_flow_editor=>ty_t_link.
    DATA temp9 LIKE LINE OF temp8.
    CLEAR temp6.
    CLEAR temp7.
    temp7-key = `REQ`.
    temp7-title = `Purchase requisition`.
    temp7-text = `Requester`.
    temp7-start = abap_true.
    temp7-x = 20.
    temp7-y = 140.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `BUD`.
    temp7-title = `Check budget`.
    temp7-text = `Controlling - cost centre 4711`.
    temp7-state = /z2ui5/cl_cci_flow_editor=>cs_state-information.
    temp7-outputs = 2.
    temp7-x = 270.
    temp7-y = 140.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `HOD`.
    temp7-title = `Approve up to 5,000 EUR`.
    temp7-text = `Head of department`.
    temp7-state = /z2ui5/cl_cci_flow_editor=>cs_state-warning.
    temp7-x = 540.
    temp7-y = 40.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `CFO`.
    temp7-title = `Approve above 5,000 EUR`.
    temp7-text = `CFO`.
    temp7-state = /z2ui5/cl_cci_flow_editor=>cs_state-warning.
    temp7-outputs = 2.
    temp7-x = 540.
    temp7-y = 240.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `ORD`.
    temp7-title = `Purchase order`.
    temp7-text = `Purchasing - sent to the supplier`.
    temp7-state = /z2ui5/cl_cci_flow_editor=>cs_state-success.
    temp7-finish = abap_true.
    temp7-x = 820.
    temp7-y = 100.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `REJ`.
    temp7-title = `Rejected`.
    temp7-text = `The requester is told why`.
    temp7-state = /z2ui5/cl_cci_flow_editor=>cs_state-error.
    temp7-finish = abap_true.
    temp7-x = 820.
    temp7-y = 300.
    INSERT temp7 INTO TABLE temp6.
    t_node = temp6.

    CLEAR temp8.
    temp9-from = `REQ`.
    temp9-output = 1.
    temp9-to = `BUD`.
    temp9-input = 1.
    INSERT temp9 INTO TABLE temp8.
    temp9-from = `BUD`.
    temp9-output = 1.
    temp9-to = `HOD`.
    temp9-input = 1.
    INSERT temp9 INTO TABLE temp8.
    temp9-from = `BUD`.
    temp9-output = 2.
    temp9-to = `CFO`.
    temp9-input = 1.
    INSERT temp9 INTO TABLE temp8.
    temp9-from = `HOD`.
    temp9-output = 1.
    temp9-to = `ORD`.
    temp9-input = 1.
    INSERT temp9 INTO TABLE temp8.
    temp9-from = `CFO`.
    temp9-output = 1.
    temp9-to = `ORD`.
    temp9-input = 1.
    INSERT temp9 INTO TABLE temp8.
    temp9-from = `CFO`.
    temp9-output = 2.
    temp9-to = `REJ`.
    temp9-input = 1.
    INSERT temp9 INTO TABLE temp8.
    t_link = temp8.

    counter = 0.
    CLEAR selected.

  ENDMETHOD.

  METHOD route_build.

    DATA temp10 TYPE string_table.
    DATA ls_link LIKE LINE OF t_link.
      DATA temp1 LIKE LINE OF temp10.
    CLEAR temp10.
    LOOP AT t_link INTO ls_link.
      temp1 = |{ title_of( ls_link-from ) } ({ ls_link-output }) -> { title_of( ls_link-to ) }|.
      INSERT temp1 INTO TABLE temp10.
    ENDLOOP.
    t_route = temp10.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp12 TYPE string_table.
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

    CLEAR temp12.
    INSERT `${$parameters>/kind}` INTO TABLE temp12.
    INSERT `${$parameters>/key}` INTO TABLE temp12.
    /z2ui5/cl_cci_flow_editor=>render( view      = box
                                      nodes     = client->_bind( t_node )
                                      links     = client->_bind( t_link )
                                      editable  = client->_bind( editable )
                                      change    = client->_event( val   = `CHANGE`
                                                                  t_arg = temp12 )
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
