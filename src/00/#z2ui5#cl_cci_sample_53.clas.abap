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
    TYPES ty_t_doc TYPE STANDARD TABLE OF ty_s_doc WITH DEFAULT KEY.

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

    IF client->check_on_init( ) IS NOT INITIAL.
      docs_build( ).
      kind = cs_kind-process.
      select( `CREDIT` ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE string.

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
        CASE kind.
          WHEN cs_kind-states.
            temp1 = `The states of a billing document - press one.`.
          WHEN cs_kind-interface.
            temp1 = `The EDI messages between a customer and the ERP.`.
          WHEN cs_kind-plan.
            temp1 = `The rollout plan of the new credit check.`.
        ENDCASE.
        info      = temp1.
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
    DATA temp2 TYPE /z2ui5/cl_cci_sample_53=>ty_t_doc.
    DATA ls_doc LIKE LINE OF t_doc.
    DATA temp4 TYPE string.
    DATA lv_name LIKE temp4.

    step    = key.
    CLEAR temp2.
    LOOP AT t_doc INTO ls_doc WHERE step = key.
      INSERT ls_doc INTO TABLE temp2.
    ENDLOOP.
    t_shown = temp2.
    source_build( ).
    CASE key.
      WHEN `ORDER`.
        temp4 = `Sales order`.
      WHEN `CREDIT`.
        temp4 = `Credit check`.
      WHEN `CALL`.
        temp4 = `Call the customer`.
      WHEN `DELIVERY`.
        temp4 = `Delivery`.
      WHEN `GOODS`.
        temp4 = `Goods issue`.
      WHEN `BILLING`.
        temp4 = `Billing`.
      WHEN `PAYMENT`.
        temp4 = `Payment`.
      WHEN OTHERS.
        temp4 = key.
    ENDCASE.
    lv_name = temp4.
    info = |{ lv_name }: { lines( t_shown ) } document(s) waiting.|.
    info_type = `Information`.

  ENDMETHOD.

  METHOD waiting.

    DATA temp5 TYPE i.
    DATA n TYPE i.
    DATA ls_doc LIKE LINE OF t_doc.
    n = 0.
    LOOP AT t_doc INTO ls_doc WHERE step = key.
      n = n + 1.
    ENDLOOP.
    temp5 = n.
    number = temp5.

  ENDMETHOD.

  METHOD text.

    text = concat_lines_of( table = lines
                            sep   = cl_abap_char_utilities=>newline ).

  ENDMETHOD.

  METHOD source_build.
        DATA temp6 TYPE string_table.
        DATA temp1 LIKE LINE OF temp6.
        DATA temp2 LIKE LINE OF temp6.
        DATA temp3 LIKE LINE OF temp6.
        DATA temp4 LIKE LINE OF temp6.
        DATA temp5 LIKE LINE OF temp6.
        DATA temp7 LIKE LINE OF temp6.
        DATA lt_line LIKE temp6.
          DATA temp8 LIKE LINE OF lt_line.
        DATA temp9 TYPE string_table.
        DATA temp11 TYPE string_table.
        DATA temp13 TYPE string_table.

    CASE kind.
      WHEN cs_kind-process.
        CLEAR temp6.
        INSERT `flowchart LR` INTO TABLE temp6.
        temp1 = |  ORDER["Sales order ({ waiting( `ORDER` ) })"] --> CREDIT\{"Credit check ({ waiting( `CREDIT` ) })"\}|.
        INSERT temp1 INTO TABLE temp6.
        temp2 = |  CREDIT -->\|released\| DELIVERY["Delivery ({ waiting( `DELIVERY` ) })"]|.
        INSERT temp2 INTO TABLE temp6.
        temp3 = |  CREDIT -->\|blocked\| CALL["Call the customer ({ waiting( `CALL` ) })"]|.
        INSERT temp3 INTO TABLE temp6.
        INSERT `  CALL -.-> CREDIT` INTO TABLE temp6.
        temp4 = |  DELIVERY --> GOODS["Goods issue ({ waiting( `GOODS` ) })"]|.
        INSERT temp4 INTO TABLE temp6.
        temp5 = |  GOODS --> BILLING["Billing ({ waiting( `BILLING` ) })"]|.
        INSERT temp5 INTO TABLE temp6.
        temp7 = |  BILLING --> PAYMENT(["Payment ({ waiting( `PAYMENT` ) } open)"])|.
        INSERT temp7 INTO TABLE temp6.
        INSERT `  classDef selected stroke-width:4px` INTO TABLE temp6.
        lt_line = temp6.
        IF step IS NOT INITIAL.
          temp8 = |  class { step } selected|.
          INSERT temp8 INTO TABLE lt_line.
        ENDIF.
        source = text( lt_line ).
      WHEN cs_kind-states.
        CLEAR temp9.
        INSERT `stateDiagram-v2` INTO TABLE temp9.
        INSERT `  [*] --> Created` INTO TABLE temp9.
        INSERT `  Created --> Released: price check ok` INTO TABLE temp9.
        INSERT `  Created --> Blocked: price below floor` INTO TABLE temp9.
        INSERT `  Blocked --> Released: approved` INTO TABLE temp9.
        INSERT `  Released --> Posted: transferred to accounting` INTO TABLE temp9.
        INSERT `  Posted --> Cleared: payment received` INTO TABLE temp9.
        INSERT `  Posted --> Cancelled: credit memo` INTO TABLE temp9.
        INSERT `  Cleared --> [*]` INTO TABLE temp9.
        INSERT `  Cancelled --> [*]` INTO TABLE temp9.
        source = text( temp9 ).
      WHEN cs_kind-interface.
        CLEAR temp11.
        INSERT `sequenceDiagram` INTO TABLE temp11.
        INSERT `  participant C as Customer` INTO TABLE temp11.
        INSERT `  participant E as ERP` INTO TABLE temp11.
        INSERT `  participant W as Warehouse` INTO TABLE temp11.
        INSERT `  C->>E: ORDERS - purchase order 4500017311` INTO TABLE temp11.
        INSERT `  E-->>C: ORDRSP - order confirmation` INTO TABLE temp11.
        INSERT `  E->>W: delivery 80004711` INTO TABLE temp11.
        INSERT `  W-->>E: goods issue posted` INTO TABLE temp11.
        INSERT `  E->>C: DESADV - dispatch advice` INTO TABLE temp11.
        INSERT `  E->>C: INVOIC - invoice 90036022` INTO TABLE temp11.
        INSERT `  Note over C,E: payment term 30 days net` INTO TABLE temp11.
        source = text( temp11 ).
      WHEN cs_kind-plan.
        CLEAR temp13.
        INSERT `gantt` INTO TABLE temp13.
        INSERT `  title Rollout of the new credit check` INTO TABLE temp13.
        INSERT `  dateFormat YYYY-MM-DD` INTO TABLE temp13.
        INSERT `  section Build` INTO TABLE temp13.
        INSERT `  Rules in the credit segment :done, b1, 2025-01-06, 15d` INTO TABLE temp13.
        INSERT `  Interface to the credit agency :active, b2, after b1, 20d` INTO TABLE temp13.
        INSERT `  section Test` INTO TABLE temp13.
        INSERT `  Integration test :t1, after b2, 10d` INTO TABLE temp13.
        INSERT `  User acceptance with sales :t2, after t1, 10d` INTO TABLE temp13.
        INSERT `  section Go-live` INTO TABLE temp13.
        INSERT `  Sales org 1000 :milestone, g1, after t2, 0d` INTO TABLE temp13.
        INSERT `  Sales org 2000 :g2, after g1, 14d` INTO TABLE temp13.
        source = text( temp13 ).
    ENDCASE.

  ENDMETHOD.

  METHOD docs_build.

    DATA temp15 TYPE /z2ui5/cl_cci_sample_53=>ty_t_doc.
    DATA temp16 LIKE LINE OF temp15.
    CLEAR temp15.
    temp16-step = `ORDER`.
    temp16-document = `SO 1000452`.
    temp16-customer = `Kranich Verpackungen GmbH`.
    temp16-amount = `12480.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-02-03`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `ORDER`.
    temp16-document = `SO 1000457`.
    temp16-customer = `Baumann Logistik AG`.
    temp16-amount = `3150.50`.
    temp16-currency = `EUR`.
    temp16-since = `2025-02-04`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `CREDIT`.
    temp16-document = `SO 1000431`.
    temp16-customer = `Nordlicht Handel KG`.
    temp16-amount = `48900.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-01-28`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `CREDIT`.
    temp16-document = `SO 1000440`.
    temp16-customer = `Alpina Foods SA`.
    temp16-amount = `21760.00`.
    temp16-currency = `CHF`.
    temp16-since = `2025-01-30`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `CREDIT`.
    temp16-document = `SO 1000449`.
    temp16-customer = `Nordlicht Handel KG`.
    temp16-amount = `7340.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-02-03`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `CALL`.
    temp16-document = `SO 1000418`.
    temp16-customer = `Weber Maschinenbau OHG`.
    temp16-amount = `15200.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-01-22`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `DELIVERY`.
    temp16-document = `DL 80004711`.
    temp16-customer = `Baumann Logistik AG`.
    temp16-amount = `9870.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-01-31`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `DELIVERY`.
    temp16-document = `DL 80004718`.
    temp16-customer = `Kranich Verpackungen GmbH`.
    temp16-amount = `4410.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-02-03`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `GOODS`.
    temp16-document = `DL 80004702`.
    temp16-customer = `Alpina Foods SA`.
    temp16-amount = `30120.00`.
    temp16-currency = `CHF`.
    temp16-since = `2025-01-29`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `BILLING`.
    temp16-document = `DL 80004695`.
    temp16-customer = `Weber Maschinenbau OHG`.
    temp16-amount = `6280.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-01-27`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `BILLING`.
    temp16-document = `DL 80004699`.
    temp16-customer = `Baumann Logistik AG`.
    temp16-amount = `11900.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-01-28`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `PAYMENT`.
    temp16-document = `INV 90036022`.
    temp16-customer = `Nordlicht Handel KG`.
    temp16-amount = `18350.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-01-15`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `PAYMENT`.
    temp16-document = `INV 90036029`.
    temp16-customer = `Kranich Verpackungen GmbH`.
    temp16-amount = `2240.00`.
    temp16-currency = `EUR`.
    temp16-since = `2025-01-17`.
    INSERT temp16 INTO TABLE temp15.
    temp16-step = `PAYMENT`.
    temp16-document = `INV 90036031`.
    temp16-customer = `Alpina Foods SA`.
    temp16-amount = `40800.00`.
    temp16-currency = `CHF`.
    temp16-since = `2025-01-20`.
    INSERT temp16 INTO TABLE temp15.
    t_doc = temp15.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA kinds TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp17 TYPE string.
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
                  v = `abap2UI5 - Diagram`
            )->ele( `content` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    kinds = box->ele( `SegmentedButton`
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

    IF kind = cs_kind-process.
      temp17 = `true`.
    ELSE.
      temp17 = `false`.
    ENDIF.
    box->ele( `Table`
        )->a( n = `headerText`
              v = `Documents of the step`
        )->a( n = `noDataText`
              v = `Press a step of the process.`
        )->a( n = `items`
              v = client->_bind( t_shown )
        )->a( n = `visible`
              v = temp17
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
