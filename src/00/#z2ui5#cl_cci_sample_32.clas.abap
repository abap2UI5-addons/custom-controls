"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - DocFlow demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_32</em>
"!
"! The document flow of one sales order through the warehouse: the order,
"! its delivery, the warehouse tasks that pick it, the handling unit it is
"! packed in, the goods issue and the invoice - laid out from left to right
"! by the control. The stripe of a box is the state of the document.
"!
"! Click a box: its key arrives in ABAP and the line under the flow names the
"! document. <em>Next step</em> moves the order on - a task is confirmed, the
"! goods issue is posted, the invoice is created - and the flow is laid out
"! again. <em>Top down</em> turns the direction.
"!
"! The documents are made up.
CLASS /z2ui5/cl_cci_sample_32 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_node     TYPE /z2ui5/cl_cci_doc_flow=>ty_t_node.
    DATA t_edge     TYPE /z2ui5/cl_cci_doc_flow=>ty_t_edge.
    DATA selected   TYPE string.
    DATA direction  TYPE string.
    DATA info       TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    " how far the order has come, 0 to 3 - not bound, so not PUBLIC
    DATA step   TYPE i.

    METHODS view_display.
    METHODS on_event.
    "! the documents and links as they are at the current step
    METHODS flow_build.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_32 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      direction = /z2ui5/cl_cci_doc_flow=>cs_direction-left_to_right.
      flow_build( ).
      info = `Click a document.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node.
        DATA temp2 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node.
        DATA ls_node LIKE temp1.
        DATA temp3 TYPE string.

    CASE client->get( )-event.

      WHEN `NODE`.
        CLEAR temp1.
        READ TABLE t_node INTO temp2 WITH KEY key = client->get_event_arg( ).
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_node = temp1.
        info = |{ ls_node-type } { ls_node-title }: { ls_node-subtitle }|.

      WHEN `NEXT`.
        step = ( step + 1 ) MOD 4.
        flow_build( ).
        CASE step.
          WHEN 0.
            temp3 = `Back to the start: the order is being picked.`.
          WHEN 1.
            temp3 = `Warehouse task 1002 confirmed, the handling unit is packed.`.
          WHEN 2.
            temp3 = `Goods issue posted.`.
          WHEN OTHERS.
            temp3 = `Invoice created - the flow is complete.`.
        ENDCASE.
        info = temp3.

      WHEN `DIRECTION`.
        IF direction = /z2ui5/cl_cci_doc_flow=>cs_direction-left_to_right.
          direction = /z2ui5/cl_cci_doc_flow=>cs_direction-top_down.
        ELSE.
          direction = /z2ui5/cl_cci_doc_flow=>cs_direction-left_to_right.
        ENDIF.
        " the button says the other direction now
        view_display( ).

    ENDCASE.

  ENDMETHOD.

  METHOD flow_build.

    DATA temp4 TYPE /z2ui5/cl_cci_doc_flow=>ty_t_node.
    DATA temp5 LIKE LINE OF temp4.
    DATA temp1 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-subtitle.
    DATA temp2 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-state.
    DATA temp3 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-subtitle.
    DATA temp8 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-state.
    DATA temp9 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-subtitle.
    DATA temp10 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-state.
    DATA temp11 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-title.
    DATA temp12 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-subtitle.
    DATA temp13 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-state.
    DATA temp17 TYPE xsdboolean.
    DATA temp14 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-title.
    DATA temp15 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-subtitle.
    DATA temp16 TYPE /z2ui5/cl_cci_doc_flow=>ty_s_node-state.
    DATA temp18 TYPE xsdboolean.
    DATA temp6 TYPE /z2ui5/cl_cci_doc_flow=>ty_t_edge.
    DATA temp7 LIKE LINE OF temp6.
    DATA temp19 TYPE xsdboolean.
    DATA temp20 TYPE xsdboolean.
    DATA temp21 TYPE xsdboolean.
    CLEAR temp4.
    CLEAR temp5.
    temp5-key = `SO`.
    temp5-type = `Sales order`.
    temp5-icon = `SO`.
    temp5-title = `4711`.
    temp5-subtitle = `Customer 10001 - 40 cartons`.
    temp5-state = /z2ui5/cl_cci_doc_flow=>cs_state-success.
    INSERT temp5 INTO TABLE temp4.
    CLEAR temp5.
    temp5-key = `DL`.
    temp5-type = `Outbound delivery`.
    temp5-icon = `DL`.
    temp5-title = `80004711`.
    IF step = 0.
      temp1 = `Picking 50 %`.
    ELSE.
      temp1 = `Picked`.
    ENDIF.
    temp5-subtitle = temp1.
    IF step = 0.
      temp2 = /z2ui5/cl_cci_doc_flow=>cs_state-warning.
    ELSE.
      temp2 = /z2ui5/cl_cci_doc_flow=>cs_state-success.
    ENDIF.
    temp5-state = temp2.
    INSERT temp5 INTO TABLE temp4.
    CLEAR temp5.
    temp5-key = `WT1`.
    temp5-type = `Warehouse task`.
    temp5-icon = `WT`.
    temp5-title = `1001`.
    temp5-subtitle = `Confirmed - 20 CT`.
    temp5-state = /z2ui5/cl_cci_doc_flow=>cs_state-success.
    INSERT temp5 INTO TABLE temp4.
    CLEAR temp5.
    temp5-key = `WT2`.
    temp5-type = `Warehouse task`.
    temp5-icon = `WT`.
    temp5-title = `1002`.
    IF step = 0.
      temp3 = `Open - bin 01-03-02`.
    ELSE.
      temp3 = `Confirmed - 20 CT`.
    ENDIF.
    temp5-subtitle = temp3.
    IF step = 0.
      temp8 = /z2ui5/cl_cci_doc_flow=>cs_state-error.
    ELSE.
      temp8 = /z2ui5/cl_cci_doc_flow=>cs_state-success.
    ENDIF.
    temp5-state = temp8.
    INSERT temp5 INTO TABLE temp4.
    CLEAR temp5.
    temp5-key = `HU`.
    temp5-type = `Handling unit`.
    temp5-icon = `HU`.
    temp5-title = `00340012345000000017`.
    IF step = 0.
      temp9 = `Packing`.
    ELSE.
      temp9 = `Packed - 412 kg`.
    ENDIF.
    temp5-subtitle = temp9.
    IF step = 0.
      temp10 = /z2ui5/cl_cci_doc_flow=>cs_state-warning.
    ELSE.
      temp10 = /z2ui5/cl_cci_doc_flow=>cs_state-success.
    ENDIF.
    temp5-state = temp10.
    INSERT temp5 INTO TABLE temp4.
    CLEAR temp5.
    temp5-key = `GI`.
    temp5-type = `Goods issue`.
    temp5-icon = `GI`.
    IF step >= 2.
      temp11 = `4900012345`.
    ELSE.
      temp11 = `-`.
    ENDIF.
    temp5-title = temp11.
    IF step >= 2.
      temp12 = `Posted`.
    ELSE.
      temp12 = `Not yet posted`.
    ENDIF.
    temp5-subtitle = temp12.
    IF step >= 2.
      temp13 = /z2ui5/cl_cci_doc_flow=>cs_state-success.
    ELSE.
      temp13 = /z2ui5/cl_cci_doc_flow=>cs_state-none.
    ENDIF.
    temp5-state = temp13.
    temp17 = boolc( step < 2 ).
    temp5-disabled = temp17.
    INSERT temp5 INTO TABLE temp4.
    CLEAR temp5.
    temp5-key = `IV`.
    temp5-type = `Invoice`.
    temp5-icon = `IV`.
    IF step = 3.
      temp14 = `90004711`.
    ELSE.
      temp14 = `-`.
    ENDIF.
    temp5-title = temp14.
    IF step = 3.
      temp15 = `EUR 3,480.00`.
    ELSE.
      temp15 = `Not yet created`.
    ENDIF.
    temp5-subtitle = temp15.
    IF step = 3.
      temp16 = /z2ui5/cl_cci_doc_flow=>cs_state-information.
    ELSE.
      temp16 = /z2ui5/cl_cci_doc_flow=>cs_state-none.
    ENDIF.
    temp5-state = temp16.
    temp18 = boolc( step < 3 ).
    temp5-disabled = temp18.
    INSERT temp5 INTO TABLE temp4.
    t_node = temp4.

    CLEAR temp6.
    CLEAR temp7.
    temp7-from = `SO`.
    temp7-to = `DL`.
    temp7-label = `40 CT`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-from = `DL`.
    temp7-to = `WT1`.
    temp7-label = `20 CT`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-from = `DL`.
    temp7-to = `WT2`.
    temp7-label = `20 CT`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-from = `WT1`.
    temp7-to = `HU`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-from = `WT2`.
    temp7-to = `HU`.
    temp19 = boolc( step = 0 ).
    temp7-dashed = temp19.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-from = `HU`.
    temp7-to = `GI`.
    temp20 = boolc( step < 2 ).
    temp7-dashed = temp20.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-from = `GI`.
    temp7-to = `IV`.
    temp21 = boolc( step < 3 ).
    temp7-dashed = temp21.
    INSERT temp7 INTO TABLE temp6.
    t_edge = temp6.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp8 TYPE string.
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
                  v = `abap2UI5 - DocFlow` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->tag( `Button`
        )->a( n = `text`
              v = `Next step`
        )->a( n = `icon`
              v = `sap-icon://process`
        )->a( n = `type`
              v = `Emphasized`
        )->a( n = `press`
              v = client->_event( `NEXT` ) ).
    IF direction = /z2ui5/cl_cci_doc_flow=>cs_direction-left_to_right.
      temp8 = `Top down`.
    ELSE.
      temp8 = `Left to right`.
    ENDIF.
    bar->tag( `Button`
        )->a( n = `text`
              v = temp8
        )->a( n = `press`
              v = client->_event( `DIRECTION` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    /z2ui5/cl_cci_doc_flow=>render(
        view        = box
        nodes       = client->_bind( t_node )
        edges       = client->_bind( t_edge )
        selectedkey = client->_bind( selected )
        direction   = client->_bind( direction )
        height      = `420px`
        nodepress   = client->_event( val = `NODE`
                                      arg = `${$parameters>/key}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
