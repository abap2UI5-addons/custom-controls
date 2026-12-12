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

    IF client->check_on_init( ).
      editable = abap_true.
      flow_build( ).
      route_build( ).
      last = `Move a step, draw a link from an output to an input, or add a step.`.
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
        DATA(lv_key) = client->get_event_arg( 2 ).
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
        DATA(ls_node) = VALUE #( t_node[ key = selected ] OPTIONAL ).
        DATA(lv_out) = REDUCE i( INIT n = 0
                                 FOR ls_link IN t_link WHERE ( from = selected )
                                 NEXT n = n + 1 ).
        last = |{ ls_node-title }: { ls_node-text } - { lv_out } link(s) out.|.

      WHEN `ADD`.
        IF new_title IS INITIAL.
          client->message_toast_display( `Give the step a title.` ).
          RETURN.
        ENDIF.
        counter = counter + 1.
        INSERT VALUE #( key   = |NEW{ counter }|
                        title = new_title
                        text  = new_text
                        x     = 40
                        y     = 300 + counter * 20 ) INTO TABLE t_node.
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

    result = VALUE #( t_node[ key = key ]-title DEFAULT key ).

  ENDMETHOD.

  METHOD flow_build.

    t_node = VALUE #( ( key = `REQ` title = `Purchase requisition` text = `Requester` start = abap_true x = 20 y = 140 )
                      ( key = `BUD` title = `Check budget` text = `Controlling - cost centre 4711` state = /z2ui5/cl_cci_flow_editor=>cs_state-information
                        outputs = 2 x = 270 y = 140 )
                      ( key = `HOD` title = `Approve up to 5,000 EUR` text = `Head of department` state = /z2ui5/cl_cci_flow_editor=>cs_state-warning
                        x = 540 y = 40 )
                      ( key = `CFO` title = `Approve above 5,000 EUR` text = `CFO` state = /z2ui5/cl_cci_flow_editor=>cs_state-warning
                        outputs = 2 x = 540 y = 240 )
                      ( key = `ORD` title = `Purchase order` text = `Purchasing - sent to the supplier` state = /z2ui5/cl_cci_flow_editor=>cs_state-success
                        finish = abap_true x = 820 y = 100 )
                      ( key = `REJ` title = `Rejected` text = `The requester is told why` state = /z2ui5/cl_cci_flow_editor=>cs_state-error
                        finish = abap_true x = 820 y = 300 ) ).

    t_link = VALUE #( ( from = `REQ` output = 1 to = `BUD` input = 1 )
                      ( from = `BUD` output = 1 to = `HOD` input = 1 )
                      ( from = `BUD` output = 2 to = `CFO` input = 1 )
                      ( from = `HOD` output = 1 to = `ORD` input = 1 )
                      ( from = `CFO` output = 1 to = `ORD` input = 1 )
                      ( from = `CFO` output = 2 to = `REJ` input = 1 ) ).

    counter = 0.
    CLEAR selected.

  ENDMETHOD.

  METHOD route_build.

    t_route = VALUE #( FOR ls_link IN t_link
                       ( |{ title_of( ls_link-from ) } ({ ls_link-output }) -> { title_of( ls_link-to ) }| ) ).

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
                  v = `abap2UI5 - FlowEditor` ).

    DATA(box) = page->ele( `VBox`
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

    /z2ui5/cl_cci_flow_editor=>render( view      = box
                                      nodes     = client->_bind( t_node )
                                      links     = client->_bind( t_link )
                                      editable  = client->_bind( editable )
                                      change    = client->_event( val   = `CHANGE`
                                                                  t_arg = VALUE #( ( `${$parameters>/kind}` )
                                                                                   ( `${$parameters>/key}` ) ) )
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
