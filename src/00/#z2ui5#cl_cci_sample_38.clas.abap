"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Kanban demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_38</em>
"!
"! A sales pipeline: opportunities from lead to won or lost, one card each,
"! with the customer, the amount and the date of the next step. Every column
"! shows the total of its opportunities. Negotiation has a WIP limit of two
"! and holds three - its header is red; Offer is exactly at its limit.
"!
"! Drag a card into another column, or up and down inside one (with the
"! keyboard: Ctrl and an arrow key). The move arrives in ABAP as one event
"! with the key, the old and the new column and the position; the bound
"! table already holds the new order. The handler works out the totals again
"! and marks a won deal green, a lost one red. A click on a card names it.
"! The collapsed column Lost opens with the arrow in its header.
"!
"! The customers and amounts are made up.
CLASS /z2ui5/cl_cci_sample_38 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_column TYPE /z2ui5/cl_cci_kanban=>ty_t_column.
    DATA t_card   TYPE /z2ui5/cl_cci_kanban=>ty_t_card.
    DATA info     TYPE string.

  PROTECTED SECTION.
    TYPES:
      BEGIN OF ty_s_amount,
        key    TYPE string,
        "! in thousands of euros
        amount TYPE i,
      END OF ty_s_amount.
    TYPES ty_t_amount TYPE STANDARD TABLE OF ty_s_amount WITH DEFAULT KEY.

    DATA client   TYPE REF TO /z2ui5/if_client.
    " the amount of every opportunity - not bound, so not PUBLIC
    DATA t_amount TYPE ty_t_amount.

    METHODS view_display.
    METHODS on_event.
    "! the columns and opportunities of the start
    METHODS pipeline_build.
    "! the total of every column into its info line, the state of won and
    "! lost deals
    METHODS totals_update.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_38 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      pipeline_build( ).
      info = `Drag an opportunity to the next step.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE /z2ui5/cl_cci_kanban=>ty_s_card.
        DATA temp2 TYPE /z2ui5/cl_cci_kanban=>ty_s_card.
        DATA ls_card LIKE temp1.
        DATA temp3 TYPE /z2ui5/cl_cci_kanban=>ty_s_column.
        DATA temp4 TYPE /z2ui5/cl_cci_kanban=>ty_s_column.
        DATA ls_from LIKE temp3.
        DATA temp5 TYPE /z2ui5/cl_cci_kanban=>ty_s_column.
        DATA temp6 TYPE /z2ui5/cl_cci_kanban=>ty_s_column.
        DATA ls_to LIKE temp5.
        DATA temp7 TYPE i.
        DATA lv_position TYPE i.
        DATA temp8 TYPE /z2ui5/cl_cci_kanban=>ty_s_card.
        DATA temp9 TYPE /z2ui5/cl_cci_kanban=>ty_s_card.

    CASE client->get( )-event.

      WHEN `MOVE`.
        " t_card holds the new order already - the arguments say what happened
        CLEAR temp1.
        READ TABLE t_card INTO temp2 WITH KEY key = client->get_event_arg( ).
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_card = temp1.
        CLEAR temp3.
        READ TABLE t_column INTO temp4 WITH KEY key = client->get_event_arg( 2 ).
        IF sy-subrc = 0.
          temp3 = temp4.
        ENDIF.
        ls_from = temp3.
        CLEAR temp5.
        READ TABLE t_column INTO temp6 WITH KEY key = client->get_event_arg( 3 ).
        IF sy-subrc = 0.
          temp5 = temp6.
        ENDIF.
        ls_to = temp5.
        temp7 = client->get_event_arg( 4 ).
        lv_position = temp7 + 1.
        IF ls_from-key = ls_to-key.
          info = |{ ls_card-title }: now number { lv_position } in { ls_to-title }.|.
        ELSE.
          info = |{ ls_card-title } moved from { ls_from-title } to { ls_to-title }, position { lv_position }.|.
        ENDIF.
        totals_update( ).
        IF ls_to-key = `WON` AND ls_from-key <> `WON`.
          client->message_toast_display( |Won: { ls_card-title } - { ls_card-info }| ).
        ENDIF.

      WHEN `CARD`.
        CLEAR temp8.
        READ TABLE t_card INTO temp9 WITH KEY key = client->get_event_arg( ).
        IF sy-subrc = 0.
          temp8 = temp9.
        ENDIF.
        ls_card = temp8.
        info = |{ ls_card-title }, { ls_card-subtitle }: { ls_card-info }|.

      WHEN `RESET`.
        pipeline_build( ).
        info = `The pipeline is back at the start.`.

    ENDCASE.

  ENDMETHOD.

  METHOD pipeline_build.

    DATA temp10 TYPE /z2ui5/cl_cci_kanban=>ty_t_column.
    DATA temp11 LIKE LINE OF temp10.
    DATA temp12 TYPE /z2ui5/cl_cci_kanban=>ty_t_card.
    DATA temp13 LIKE LINE OF temp12.
    DATA temp14 TYPE /z2ui5/cl_cci_sample_38=>ty_t_amount.
    DATA temp15 LIKE LINE OF temp14.
    CLEAR temp10.
    CLEAR temp11.
    temp11-key = `LEAD`.
    temp11-title = `Lead`.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-key = `QUAL`.
    temp11-title = `Qualified`.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-key = `OFFER`.
    temp11-title = `Offer`.
    temp11-limit = 3.
    temp11-state = /z2ui5/cl_cci_kanban=>cs_state-information.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-key = `NEGO`.
    temp11-title = `Negotiation`.
    temp11-limit = 2.
    temp11-state = /z2ui5/cl_cci_kanban=>cs_state-warning.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-key = `WON`.
    temp11-title = `Won`.
    temp11-state = /z2ui5/cl_cci_kanban=>cs_state-success.
    INSERT temp11 INTO TABLE temp10.
    CLEAR temp11.
    temp11-key = `LOST`.
    temp11-title = `Lost`.
    temp11-state = /z2ui5/cl_cci_kanban=>cs_state-error.
    temp11-collapsed = abap_true.
    INSERT temp11 INTO TABLE temp10.
    t_column = temp10.

    CLEAR temp12.
    CLEAR temp13.
    temp13-key = `OP1`.
    temp13-column = `LEAD`.
    temp13-title = `Forklift fleet`.
    temp13-subtitle = `Nordhafen Logistik`.
    temp13-tags = `Fleet, North`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP2`.
    temp13-column = `LEAD`.
    temp13-title = `Cold store racking`.
    temp13-subtitle = `Frisch & Co.`.
    temp13-tags = `Racking`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP3`.
    temp13-column = `QUAL`.
    temp13-title = `Scanner roll-out`.
    temp13-subtitle = `Isar Bau GmbH`.
    temp13-tags = `Devices, South`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP4`.
    temp13-column = `QUAL`.
    temp13-title = `Yard management`.
    temp13-subtitle = `Rheinport AG`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP5`.
    temp13-column = `OFFER`.
    temp13-title = `Pick-by-voice`.
    temp13-subtitle = `Alpen Pharma`.
    temp13-tags = `Pilot`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP6`.
    temp13-column = `OFFER`.
    temp13-title = `Dock door sensors`.
    temp13-subtitle = `Westfalen Food`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP7`.
    temp13-column = `OFFER`.
    temp13-title = `Pallet shuttle`.
    temp13-subtitle = `Elbe Chemie`.
    temp13-tags = `Automation`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP8`.
    temp13-column = `NEGO`.
    temp13-title = `Service contract`.
    temp13-subtitle = `Nordhafen Logistik`.
    temp13-state = /z2ui5/cl_cci_kanban=>cs_state-warning.
    temp13-text = `Price review requested by purchasing.`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP9`.
    temp13-column = `NEGO`.
    temp13-title = `Conveyor upgrade`.
    temp13-subtitle = `Saale Papier`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP10`.
    temp13-column = `NEGO`.
    temp13-title = `WMS licences`.
    temp13-subtitle = `Bodensee Textil`.
    temp13-tags = `Software`.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP11`.
    temp13-column = `WON`.
    temp13-title = `Label printers`.
    temp13-subtitle = `Frisch & Co.`.
    temp13-disabled = abap_true.
    INSERT temp13 INTO TABLE temp12.
    CLEAR temp13.
    temp13-key = `OP12`.
    temp13-column = `LOST`.
    temp13-title = `Tank monitoring`.
    temp13-subtitle = `Elbe Chemie`.
    INSERT temp13 INTO TABLE temp12.
    t_card = temp12.

    CLEAR temp14.
    temp15-key = `OP1`.
    temp15-amount = 180.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP2`.
    temp15-amount = 95.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP3`.
    temp15-amount = 42.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP4`.
    temp15-amount = 120.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP5`.
    temp15-amount = 64.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP6`.
    temp15-amount = 28.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP7`.
    temp15-amount = 310.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP8`.
    temp15-amount = 75.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP9`.
    temp15-amount = 230.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP10`.
    temp15-amount = 55.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP11`.
    temp15-amount = 18.
    INSERT temp15 INTO TABLE temp14.
    temp15-key = `OP12`.
    temp15-amount = 40.
    INSERT temp15 INTO TABLE temp14.
    t_amount = temp14.

    totals_update( ).

  ENDMETHOD.

  METHOD totals_update.

    DATA temp16 LIKE LINE OF t_card.
    DATA lr_card LIKE REF TO temp16.
      DATA temp17 TYPE /z2ui5/cl_cci_sample_38=>ty_s_amount-amount.
      DATA temp18 TYPE /z2ui5/cl_cci_sample_38=>ty_s_amount.
      DATA lv_amount LIKE temp17.
    DATA temp19 LIKE LINE OF t_column.
    DATA lr_column LIKE REF TO temp19.
      DATA lv_sum TYPE i.
      DATA ls_card LIKE LINE OF t_card.
        DATA temp20 TYPE /z2ui5/cl_cci_sample_38=>ty_s_amount-amount.
        DATA temp21 TYPE /z2ui5/cl_cci_sample_38=>ty_s_amount.
    LOOP AT t_card REFERENCE INTO lr_card.
      CLEAR temp17.
      READ TABLE t_amount INTO temp18 WITH KEY key = lr_card->key.
      IF sy-subrc = 0.
        temp17 = temp18-amount.
      ENDIF.
      lv_amount = temp17.
      lr_card->info = |EUR { lv_amount }k|.
      CASE lr_card->column.
        WHEN `WON`.
          lr_card->state = /z2ui5/cl_cci_kanban=>cs_state-success.
        WHEN `LOST`.
          lr_card->state = /z2ui5/cl_cci_kanban=>cs_state-error.
        WHEN OTHERS.
          IF lr_card->state <> /z2ui5/cl_cci_kanban=>cs_state-warning.
            lr_card->state = /z2ui5/cl_cci_kanban=>cs_state-none.
          ENDIF.
      ENDCASE.
    ENDLOOP.

    LOOP AT t_column REFERENCE INTO lr_column.
      lv_sum = 0.
      LOOP AT t_card INTO ls_card WHERE column = lr_column->key.
        CLEAR temp20.
        READ TABLE t_amount INTO temp21 WITH KEY key = ls_card-key.
        IF sy-subrc = 0.
          temp20 = temp21-amount.
        ENDIF.
        lv_sum = lv_sum + temp20.
      ENDLOOP.
      lr_column->info = |EUR { lv_sum }k|.
    ENDLOOP.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp22 TYPE string_table.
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
                  v = `abap2UI5 - Kanban` ).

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
              v = `Reset`
        )->a( n = `icon`
              v = `sap-icon://reset`
        )->a( n = `press`
              v = client->_event( `RESET` ) ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    CLEAR temp22.
    INSERT `${$parameters>/key}` INTO TABLE temp22.
    INSERT `${$parameters>/from}` INTO TABLE temp22.
    INSERT `${$parameters>/to}` INTO TABLE temp22.
    INSERT `${$parameters>/index}` INTO TABLE temp22.
    /z2ui5/cl_cci_kanban=>render(
        view      = box
        columns   = client->_bind( t_column )
        cards     = client->_bind( t_card )
        height    = `560px`
        cardmove  = client->_event( val   = `MOVE`
                                    t_arg = temp22 )
        cardpress = client->_event( val = `CARD`
                                    arg = `${$parameters>/key}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
