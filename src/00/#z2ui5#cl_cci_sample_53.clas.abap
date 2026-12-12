"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Diagram demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_53</em>
"!
"! The order-to-cash process of a sales organisation as a diagram ABAP
"! writes from its figures: each step shows how many documents wait in it.
"! Press a step and the documents behind it are listed below; the step is
"! marked in the diagram. Switch to the states of a billing document, the
"! EDI messages with a customer or the rollout plan - or change the text
"! and see it drawn again; a text that is no diagram is said so.
"!
"! The documents, customers and amounts are made up.
CLASS /z2ui5/cl_cci_sample_53 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_doc,
        step     TYPE string,
        document TYPE string,
        customer TYPE string,
        amount   TYPE p LENGTH 15 DECIMALS 2,
        currency TYPE string,
        since    TYPE string,
      END OF ty_s_doc.
    TYPES ty_t_doc TYPE STANDARD TABLE OF ty_s_doc WITH EMPTY KEY.

    CONSTANTS:
      BEGIN OF cs_kind,
        process   TYPE string VALUE `PROCESS`,
        states    TYPE string VALUE `STATES`,
        interface TYPE string VALUE `INTERFACE`,
        plan      TYPE string VALUE `PLAN`,
      END OF cs_kind.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA kind      TYPE string.
    DATA source    TYPE string.
    DATA t_shown   TYPE ty_t_doc.
    DATA info      TYPE string.
    DATA info_type TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA t_doc  TYPE ty_t_doc.
    DATA step   TYPE string.

    METHODS view_display.
    METHODS on_event.
    METHODS docs_build.
    METHODS source_build.
    METHODS select
      IMPORTING
        key TYPE string.
    "! the documents waiting in a step
    METHODS waiting
      IMPORTING
        key           TYPE string
      RETURNING
        VALUE(number) TYPE i.
    "! one diagram text from its lines
    CLASS-METHODS text
      IMPORTING
        lines       TYPE string_table
      RETURNING
        VALUE(text) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_53 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      docs_build( ).
      kind = cs_kind-process.
      select( `CREDIT` ).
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
        IF kind = cs_kind-process.
          select( client->get_event_arg( ) ).
        ELSE.
          info      = |State { client->get_event_arg( ) } pressed.|.
          info_type = `Information`.
        ENDIF.
      WHEN `KIND`.
        CLEAR: step, t_shown.
        source_build( ).
        info      = SWITCH #( kind
                              WHEN cs_kind-states    THEN `The states of a billing document - press one.`
                              WHEN cs_kind-interface THEN `The EDI messages between a customer and the ERP.`
                              WHEN cs_kind-plan      THEN `The rollout plan of the new credit check.` ).
        info_type = `Information`.
        IF kind = cs_kind-process.
          select( `CREDIT` ).
        ENDIF.
        view_display( ).
      WHEN `ERROR`.
        info      = |The text is no diagram: { client->get_event_arg( ) }|.
        info_type = `Error`.
      WHEN `RESET`.
        source_build( ).
        info      = `Text reset.`.
        info_type = `Information`.
    ENDCASE.

  ENDMETHOD.

  METHOD select.

    step    = key.
    t_shown = VALUE #( FOR ls_doc IN t_doc WHERE ( step = key ) ( ls_doc ) ).
    source_build( ).
    DATA(lv_name) = SWITCH string( key
                                   WHEN `ORDER`    THEN `Sales order`
                                   WHEN `CREDIT`   THEN `Credit check`
                                   WHEN `CALL`     THEN `Call the customer`
                                   WHEN `DELIVERY` THEN `Delivery`
                                   WHEN `GOODS`    THEN `Goods issue`
                                   WHEN `BILLING`  THEN `Billing`
                                   WHEN `PAYMENT`  THEN `Payment`
                                   ELSE key ).
    info = |{ lv_name }: { lines( t_shown ) } document(s) waiting.|.
    info_type = `Information`.

  ENDMETHOD.

  METHOD waiting.

    number = REDUCE i( INIT n = 0
                       FOR ls_doc IN t_doc WHERE ( step = key )
                       NEXT n = n + 1 ).

  ENDMETHOD.

  METHOD text.

    text = concat_lines_of( table = lines
                            sep   = cl_abap_char_utilities=>newline ).

  ENDMETHOD.

  METHOD source_build.

    CASE kind.
      WHEN cs_kind-process.
        DATA(lt_line) = VALUE string_table(
          ( `flowchart LR` )
          ( |  ORDER["Sales order ({ waiting( `ORDER` ) })"] --> CREDIT\{"Credit check ({ waiting( `CREDIT` ) })"\}| )
          ( |  CREDIT -->\|released\| DELIVERY["Delivery ({ waiting( `DELIVERY` ) })"]| )
          ( |  CREDIT -->\|blocked\| CALL["Call the customer ({ waiting( `CALL` ) })"]| )
          ( `  CALL -.-> CREDIT` )
          ( |  DELIVERY --> GOODS["Goods issue ({ waiting( `GOODS` ) })"]| )
          ( |  GOODS --> BILLING["Billing ({ waiting( `BILLING` ) })"]| )
          ( |  BILLING --> PAYMENT(["Payment ({ waiting( `PAYMENT` ) } open)"])| )
          ( `  classDef selected stroke-width:4px` ) ).
        IF step IS NOT INITIAL.
          INSERT |  class { step } selected| INTO TABLE lt_line.
        ENDIF.
        source = text( lt_line ).
      WHEN cs_kind-states.
        source = text( VALUE #(
          ( `stateDiagram-v2` )
          ( `  [*] --> Created` )
          ( `  Created --> Released: price check ok` )
          ( `  Created --> Blocked: price below floor` )
          ( `  Blocked --> Released: approved` )
          ( `  Released --> Posted: transferred to accounting` )
          ( `  Posted --> Cleared: payment received` )
          ( `  Posted --> Cancelled: credit memo` )
          ( `  Cleared --> [*]` )
          ( `  Cancelled --> [*]` ) ) ).
      WHEN cs_kind-interface.
        source = text( VALUE #(
          ( `sequenceDiagram` )
          ( `  participant C as Customer` )
          ( `  participant E as ERP` )
          ( `  participant W as Warehouse` )
          ( `  C->>E: ORDERS - purchase order 4500017311` )
          ( `  E-->>C: ORDRSP - order confirmation` )
          ( `  E->>W: delivery 80004711` )
          ( `  W-->>E: goods issue posted` )
          ( `  E->>C: DESADV - dispatch advice` )
          ( `  E->>C: INVOIC - invoice 90036022` )
          ( `  Note over C,E: payment term 30 days net` ) ) ).
      WHEN cs_kind-plan.
        source = text( VALUE #(
          ( `gantt` )
          ( `  title Rollout of the new credit check` )
          ( `  dateFormat YYYY-MM-DD` )
          ( `  section Build` )
          ( `  Rules in the credit segment :done, b1, 2025-01-06, 15d` )
          ( `  Interface to the credit agency :active, b2, after b1, 20d` )
          ( `  section Test` )
          ( `  Integration test :t1, after b2, 10d` )
          ( `  User acceptance with sales :t2, after t1, 10d` )
          ( `  section Go-live` )
          ( `  Sales org 1000 :milestone, g1, after t2, 0d` )
          ( `  Sales org 2000 :g2, after g1, 14d` ) ) ).
    ENDCASE.

  ENDMETHOD.

  METHOD docs_build.

    t_doc = VALUE #(
      ( step = `ORDER` document = `SO 1000452` customer = `Kranich Verpackungen GmbH` amount = `12480.00` currency = `EUR` since = `2025-02-03` )
      ( step = `ORDER` document = `SO 1000457` customer = `Baumann Logistik AG` amount = `3150.50` currency = `EUR` since = `2025-02-04` )
      ( step = `CREDIT` document = `SO 1000431` customer = `Nordlicht Handel KG` amount = `48900.00` currency = `EUR` since = `2025-01-28` )
      ( step = `CREDIT` document = `SO 1000440` customer = `Alpina Foods SA` amount = `21760.00` currency = `CHF` since = `2025-01-30` )
      ( step = `CREDIT` document = `SO 1000449` customer = `Nordlicht Handel KG` amount = `7340.00` currency = `EUR` since = `2025-02-03` )
      ( step = `CALL` document = `SO 1000418` customer = `Weber Maschinenbau OHG` amount = `15200.00` currency = `EUR` since = `2025-01-22` )
      ( step = `DELIVERY` document = `DL 80004711` customer = `Baumann Logistik AG` amount = `9870.00` currency = `EUR` since = `2025-01-31` )
      ( step = `DELIVERY` document = `DL 80004718` customer = `Kranich Verpackungen GmbH` amount = `4410.00` currency = `EUR` since = `2025-02-03` )
      ( step = `GOODS` document = `DL 80004702` customer = `Alpina Foods SA` amount = `30120.00` currency = `CHF` since = `2025-01-29` )
      ( step = `BILLING` document = `DL 80004695` customer = `Weber Maschinenbau OHG` amount = `6280.00` currency = `EUR` since = `2025-01-27` )
      ( step = `BILLING` document = `DL 80004699` customer = `Baumann Logistik AG` amount = `11900.00` currency = `EUR` since = `2025-01-28` )
      ( step = `PAYMENT` document = `INV 90036022` customer = `Nordlicht Handel KG` amount = `18350.00` currency = `EUR` since = `2025-01-15` )
      ( step = `PAYMENT` document = `INV 90036029` customer = `Kranich Verpackungen GmbH` amount = `2240.00` currency = `EUR` since = `2025-01-17` )
      ( step = `PAYMENT` document = `INV 90036031` customer = `Alpina Foods SA` amount = `40800.00` currency = `CHF` since = `2025-01-20` ) ).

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
                  v = `abap2UI5 - Diagram`
            )->ele( `content` ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    DATA(kinds) = box->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( kind )
        )->a( n = `selectionChange`
              v = client->_event( `KIND` )
        )->a( n = `class`
              v = `sapUiSmallMarginBottom`
        )->ele( `items` ).
    kinds->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = cs_kind-process
        )->a( n = `text`
              v = `Order to cash` ).
    kinds->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = cs_kind-states
        )->a( n = `text`
              v = `Billing document` ).
    kinds->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = cs_kind-interface
        )->a( n = `text`
              v = `EDI messages` ).
    kinds->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = cs_kind-plan
        )->a( n = `text`
              v = `Rollout plan` ).

    box->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `type`
              v = client->_bind( info_type )
        )->a( n = `showIcon`
              v = `true`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    /z2ui5/cl_cci_diagram=>render( view       = box
                                  source     = client->_bind( source )
                                  node_press = client->_event( val = `NODE`
                                                               arg = `${$parameters>/key}` )
                                  error      = client->_event( val = `ERROR`
                                                               arg = `${$parameters>/message}` ) ).

    box->ele( `Table`
        )->a( n = `headerText`
              v = `Documents of the step`
        )->a( n = `noDataText`
              v = `Press a step of the process.`
        )->a( n = `items`
              v = client->_bind( t_shown )
        )->a( n = `visible`
              v = COND string( WHEN kind = cs_kind-process THEN `true` ELSE `false` )
        )->a( n = `class`
              v = `sapUiSmallMarginTop`
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `Document`
                )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `Customer`
                )->end(
            )->ele( `Column`
                )->a( n = `hAlign`
                      v = `End`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `Amount`
                )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `Waiting since`
                )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->ele( `cells`
                    )->tag( `Text`
                        )->a( n = `text`
                              v = `{DOCUMENT}`
                    )->tag( `Text`
                        )->a( n = `text`
                              v = `{CUSTOMER}`
                    )->tag( `ObjectNumber`
                        )->a( n = `number`
                              v = `{AMOUNT}`
                        )->a( n = `unit`
                              v = `{CURRENCY}`
                    )->tag( `Text`
                        )->a( n = `text`
                              v = `{SINCE}` ).

    box->tag( `Label`
        )->a( n = `text`
              v = `The diagram as text - change it, it is drawn again`
        )->a( n = `class`
              v = `sapUiSmallMarginTop` ).
    box->tag( `TextArea`
        )->a( n = `value`
              v = client->_bind( source )
        )->a( n = `rows`
              v = `12`
        )->a( n = `width`
              v = `100%`
        )->a( n = `class`
              v = `sapUiTinyMarginTop` ).

    page->end( )->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`
                      v = `Reset text`
                )->a( n = `press`
                      v = client->_event( `RESET` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
