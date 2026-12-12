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
    TYPES ty_t_amount TYPE STANDARD TABLE OF ty_s_amount WITH EMPTY KEY.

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

    IF client->check_on_init( ).
      pipeline_build( ).
      info = `Drag an opportunity to the next step.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `MOVE`.
        " t_card holds the new order already - the arguments say what happened
        DATA(ls_card) = VALUE #( t_card[ key = client->get_event_arg( ) ] OPTIONAL ).
        DATA(ls_from) = VALUE #( t_column[ key = client->get_event_arg( 2 ) ] OPTIONAL ).
        DATA(ls_to) = VALUE #( t_column[ key = client->get_event_arg( 3 ) ] OPTIONAL ).
        DATA(lv_position) = CONV i( client->get_event_arg( 4 ) ) + 1.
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
        ls_card = VALUE #( t_card[ key = client->get_event_arg( ) ] OPTIONAL ).
        info = |{ ls_card-title }, { ls_card-subtitle }: { ls_card-info }|.

      WHEN `RESET`.
        pipeline_build( ).
        info = `The pipeline is back at the start.`.

    ENDCASE.

  ENDMETHOD.

  METHOD pipeline_build.

    t_column = VALUE #(
      ( key = `LEAD`  title = `Lead` )
      ( key = `QUAL`  title = `Qualified` )
      ( key = `OFFER` title = `Offer`       limit = 3 state = /z2ui5/cl_cci_kanban=>cs_state-information )
      ( key = `NEGO`  title = `Negotiation` limit = 2 state = /z2ui5/cl_cci_kanban=>cs_state-warning )
      ( key = `WON`   title = `Won`         state = /z2ui5/cl_cci_kanban=>cs_state-success )
      ( key = `LOST`  title = `Lost`        state = /z2ui5/cl_cci_kanban=>cs_state-error collapsed = abap_true ) ).

    t_card = VALUE #(
      ( key = `OP1`  column = `LEAD`  title = `Forklift fleet`     subtitle = `Nordhafen Logistik` tags = `Fleet, North` )
      ( key = `OP2`  column = `LEAD`  title = `Cold store racking` subtitle = `Frisch & Co.`       tags = `Racking` )
      ( key = `OP3`  column = `QUAL`  title = `Scanner roll-out`   subtitle = `Isar Bau GmbH`      tags = `Devices, South` )
      ( key = `OP4`  column = `QUAL`  title = `Yard management`    subtitle = `Rheinport AG` )
      ( key = `OP5`  column = `OFFER` title = `Pick-by-voice`      subtitle = `Alpen Pharma`       tags = `Pilot` )
      ( key = `OP6`  column = `OFFER` title = `Dock door sensors`  subtitle = `Westfalen Food` )
      ( key = `OP7`  column = `OFFER` title = `Pallet shuttle`     subtitle = `Elbe Chemie`        tags = `Automation` )
      ( key = `OP8`  column = `NEGO`  title = `Service contract`   subtitle = `Nordhafen Logistik` state = /z2ui5/cl_cci_kanban=>cs_state-warning
        text = `Price review requested by purchasing.` )
      ( key = `OP9`  column = `NEGO`  title = `Conveyor upgrade`   subtitle = `Saale Papier` )
      ( key = `OP10` column = `NEGO`  title = `WMS licences`       subtitle = `Bodensee Textil`    tags = `Software` )
      ( key = `OP11` column = `WON`   title = `Label printers`     subtitle = `Frisch & Co.`       disabled = abap_true )
      ( key = `OP12` column = `LOST`  title = `Tank monitoring`    subtitle = `Elbe Chemie` ) ).

    t_amount = VALUE #( ( key = `OP1`  amount = 180 )
                        ( key = `OP2`  amount = 95 )
                        ( key = `OP3`  amount = 42 )
                        ( key = `OP4`  amount = 120 )
                        ( key = `OP5`  amount = 64 )
                        ( key = `OP6`  amount = 28 )
                        ( key = `OP7`  amount = 310 )
                        ( key = `OP8`  amount = 75 )
                        ( key = `OP9`  amount = 230 )
                        ( key = `OP10` amount = 55 )
                        ( key = `OP11` amount = 18 )
                        ( key = `OP12` amount = 40 ) ).

    totals_update( ).

  ENDMETHOD.

  METHOD totals_update.

    LOOP AT t_card REFERENCE INTO DATA(lr_card).
      DATA(lv_amount) = VALUE #( t_amount[ key = lr_card->key ]-amount OPTIONAL ).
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

    LOOP AT t_column REFERENCE INTO DATA(lr_column).
      DATA(lv_sum) = 0.
      LOOP AT t_card INTO DATA(ls_card) WHERE column = lr_column->key.
        lv_sum = lv_sum + VALUE #( t_amount[ key = ls_card-key ]-amount OPTIONAL ).
      ENDLOOP.
      lr_column->info = |EUR { lv_sum }k|.
    ENDLOOP.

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
                  v = `abap2UI5 - Kanban` ).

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

    /z2ui5/cl_cci_kanban=>render(
        view      = box
        columns   = client->_bind( t_column )
        cards     = client->_bind( t_card )
        height    = `560px`
        cardmove  = client->_event( val   = `MOVE`
                                    t_arg = VALUE #( ( `${$parameters>/key}` )
                                                     ( `${$parameters>/from}` )
                                                     ( `${$parameters>/to}` )
                                                     ( `${$parameters>/index}` ) ) )
        cardpress = client->_event( val = `CARD`
                                    arg = `${$parameters>/key}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
