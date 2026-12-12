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

    IF client->check_on_init( ).
      direction = /z2ui5/cl_cci_doc_flow=>cs_direction-left_to_right.
      flow_build( ).
      info = `Click a document.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `NODE`.
        DATA(ls_node) = VALUE #( t_node[ key = client->get_event_arg( ) ] OPTIONAL ).
        info = |{ ls_node-type } { ls_node-title }: { ls_node-subtitle }|.

      WHEN `NEXT`.
        step = ( step + 1 ) MOD 4.
        flow_build( ).
        info = SWITCH #( step WHEN 0 THEN `Back to the start: the order is being picked.`
                              WHEN 1 THEN `Warehouse task 1002 confirmed, the handling unit is packed.`
                              WHEN 2 THEN `Goods issue posted.`
                              ELSE `Invoice created - the flow is complete.` ).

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

    t_node = VALUE #(
      ( key      = `SO`
        type     = `Sales order`
        icon     = `SO`
        title    = `4711`
        subtitle = `Customer 10001 - 40 cartons`
        state    = /z2ui5/cl_cci_doc_flow=>cs_state-success )
      ( key      = `DL`
        type     = `Outbound delivery`
        icon     = `DL`
        title    = `80004711`
        subtitle = COND #( WHEN step = 0 THEN `Picking 50 %` ELSE `Picked` )
        state    = COND #( WHEN step = 0 THEN /z2ui5/cl_cci_doc_flow=>cs_state-warning
                           ELSE /z2ui5/cl_cci_doc_flow=>cs_state-success ) )
      ( key      = `WT1`
        type     = `Warehouse task`
        icon     = `WT`
        title    = `1001`
        subtitle = `Confirmed - 20 CT`
        state    = /z2ui5/cl_cci_doc_flow=>cs_state-success )
      ( key      = `WT2`
        type     = `Warehouse task`
        icon     = `WT`
        title    = `1002`
        subtitle = COND #( WHEN step = 0 THEN `Open - bin 01-03-02` ELSE `Confirmed - 20 CT` )
        state    = COND #( WHEN step = 0 THEN /z2ui5/cl_cci_doc_flow=>cs_state-error
                           ELSE /z2ui5/cl_cci_doc_flow=>cs_state-success ) )
      ( key      = `HU`
        type     = `Handling unit`
        icon     = `HU`
        title    = `00340012345000000017`
        subtitle = COND #( WHEN step = 0 THEN `Packing` ELSE `Packed - 412 kg` )
        state    = COND #( WHEN step = 0 THEN /z2ui5/cl_cci_doc_flow=>cs_state-warning
                           ELSE /z2ui5/cl_cci_doc_flow=>cs_state-success ) )
      ( key      = `GI`
        type     = `Goods issue`
        icon     = `GI`
        title    = COND #( WHEN step >= 2 THEN `4900012345` ELSE `-` )
        subtitle = COND #( WHEN step >= 2 THEN `Posted` ELSE `Not yet posted` )
        state    = COND #( WHEN step >= 2 THEN /z2ui5/cl_cci_doc_flow=>cs_state-success
                           ELSE /z2ui5/cl_cci_doc_flow=>cs_state-none )
        disabled = xsdbool( step < 2 ) )
      ( key      = `IV`
        type     = `Invoice`
        icon     = `IV`
        title    = COND #( WHEN step = 3 THEN `90004711` ELSE `-` )
        subtitle = COND #( WHEN step = 3 THEN `EUR 3,480.00` ELSE `Not yet created` )
        state    = COND #( WHEN step = 3 THEN /z2ui5/cl_cci_doc_flow=>cs_state-information
                           ELSE /z2ui5/cl_cci_doc_flow=>cs_state-none )
        disabled = xsdbool( step < 3 ) ) ).

    t_edge = VALUE #( ( from = `SO`  to = `DL`  label = `40 CT` )
                      ( from = `DL`  to = `WT1` label = `20 CT` )
                      ( from = `DL`  to = `WT2` label = `20 CT` )
                      ( from = `WT1` to = `HU` )
                      ( from = `WT2` to = `HU` dashed = xsdbool( step = 0 ) )
                      ( from = `HU`  to = `GI` dashed = xsdbool( step < 2 ) )
                      ( from = `GI`  to = `IV` dashed = xsdbool( step < 3 ) ) ).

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
                  v = `abap2UI5 - DocFlow` ).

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
              v = `Next step`
        )->a( n = `icon`
              v = `sap-icon://process`
        )->a( n = `type`
              v = `Emphasized`
        )->a( n = `press`
              v = client->_event( `NEXT` ) ).
    bar->tag( `Button`
        )->a( n = `text`
              v = COND #( WHEN direction = /z2ui5/cl_cci_doc_flow=>cs_direction-left_to_right
                          THEN `Top down`
                          ELSE `Left to right` )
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
