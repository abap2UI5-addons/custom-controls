"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Nlp demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_55</em>
"!
"! An order that comes in as an e-mail: compromise finds the people, the
"! company, the place, the date, the amount, the discount, the phone number
"! and the e-mail address in the text and marks them; the rows come back to
"! ABAP, which fills an order draft from them - the customer, the contact,
"! where and by when to deliver, and the items of the pattern Item
"! (`20 pallets of concrete`, with its groups qty, unit and material).
"!
"! Change the text, take one of the other two, or change the pattern - the
"! draft follows. Press a mark to see its row. Below, every word with its
"! root and its tags.
"!
"! The texts, the companies and the people are made up. compromise reads
"! English.
CLASS /z2ui5/cl_cci_sample_55 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      "! an item of the draft, from the groups of the pattern Item
      BEGIN OF ty_s_item,
        quantity TYPE string,
        unit     TYPE string,
        material TYPE string,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA text       TYPE string.
    "! the day "next Friday" is counted from
    DATA today      TYPE string.
    DATA item_match TYPE string.
    DATA t_pattern  TYPE /z2ui5/cl_cci_nlp=>ty_t_pattern.
    DATA t_entity   TYPE /z2ui5/cl_cci_nlp=>ty_t_entity.
    DATA t_term     TYPE /z2ui5/cl_cci_nlp=>ty_t_term.
    DATA info       TYPE string.
    "! the order draft, filled from t_entity
    DATA customer   TYPE string.
    DATA contact    TYPE string.
    DATA email      TYPE string.
    DATA phone      TYPE string.
    DATA ship_to    TYPE string.
    DATA deliver_by TYPE string.
    DATA amount     TYPE string.
    DATA discount   TYPE string.
    DATA t_item     TYPE ty_t_item.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    "! one of the three texts into the field
    METHODS preset_set
      IMPORTING
        event TYPE string.
    "! the order draft from the rows the control wrote back
    METHODS draft_build.
    "! the text of the first or the last entity of a kind, initial if none
    METHODS first_of
      IMPORTING
        kind          TYPE string
        last          TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE /z2ui5/cl_cci_nlp=>ty_s_entity.
    "! a table with one column per field
    METHODS table_display
      IMPORTING
        box    TYPE REF TO /z2ui5/cl_ui5_view_builder
        header TYPE string
        items  TYPE string
        fields TYPE string_table.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_55 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_cci_nlp=>ty_t_pattern.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      today      = |{ sy-datum(4) }-{ sy-datum+4(2) }-{ sy-datum+6(2) }|.
      item_match = `[<qty>#Value] [<unit>(#Plural|#Unit)] of [<material>#Noun+]`.
      CLEAR temp1.
      temp2-name = `Item`.
      temp2-match = item_match.
      INSERT temp2 INTO TABLE temp1.
      t_pattern  = temp1.
      preset_set( `PRESET_ORDER` ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp3 TYPE /z2ui5/cl_cci_nlp=>ty_t_pattern.
        DATA temp4 LIKE LINE OF temp3.

    CASE client->get_event( ).

      WHEN `ANALYZED`.
        draft_build( ).

      WHEN `ENTITY`.
        info = |{ client->get_event_arg( 1 ) }: "{ client->get_event_arg( 2 ) }" at offset { client->get_event_arg( 3 ) }|.

      WHEN `PATTERN`.
        CLEAR temp3.
        temp4-name = `Item`.
        temp4-match = item_match.
        INSERT temp4 INTO TABLE temp3.
        t_pattern = temp3.

      WHEN `NLP_ERROR`.
        info = |compromise: { client->get_event_arg( ) }|.

      WHEN `PRESET_ORDER` OR `PRESET_SERVICE` OR `PRESET_MEETING`.
        preset_set( client->get_event( ) ).

    ENDCASE.

  ENDMETHOD.

  METHOD preset_set.

    " CASE, not SWITCH: the 7.02 downport writes each branch of a SWITCH on one
    " line, and these texts are longer than the 255 characters a line may have
    CASE event.
      WHEN `PRESET_SERVICE`.
        text = |Our forklift in the Chicago warehouse broke down on Monday morning. Please send a technician |
            && |tomorrow - Tom Miller from Great Lakes Logistics will meet him at gate 3. Our contract covers |
            && |2 visits a year at $180 per hour. Reach Tom at (312) 555-0199 or tom.miller@example.com.|.
      WHEN `PRESET_MEETING`.
        text = |Call with Acme Corp on December 18: Sarah Lee confirmed 500 boxes of screws and 40 rolls of |
            && |tape for the plant in Houston, delivery on January 8. The price stays at $2.40 per box, with a |
            && |3% discount for payment within 10 days. Next call in two weeks.|.
      WHEN OTHERS.
        text = |Hello Mr. Brooks,\n\nplease deliver 20 pallets of concrete and 4 tons of sand to |
            && |our site in Denver next Friday. We agreed on a total of $4,500 with a 12% discount.|
            && |\n\nIf anything is unclear, call me at (303) 555-0147 or write to |
            && |jane.doe@example.com.\n\nBest regards,\nJane Doe\nSummit Builders Inc.|.
    ENDCASE.
    CLEAR info.

  ENDMETHOD.

  METHOD first_of.

    DATA ls_entity LIKE LINE OF t_entity.
    LOOP AT t_entity INTO ls_entity WHERE kind = kind.
      result = ls_entity.
      IF last = abap_false.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD draft_build.
    DATA ls_money TYPE /z2ui5/cl_cci_nlp=>ty_s_entity.
    DATA temp5 TYPE string.
    DATA ls_percent TYPE /z2ui5/cl_cci_nlp=>ty_s_entity.
    DATA temp6 TYPE string.
    DATA ls_first_item TYPE /z2ui5/cl_cci_nlp=>ty_s_entity.
    DATA ls_date LIKE LINE OF t_entity.
    DATA ls_hit LIKE LINE OF t_entity.
      DATA temp7 TYPE ty_s_item.
      DATA ls_item LIKE temp7.
      DATA ls_group LIKE LINE OF t_entity.
            DATA temp8 TYPE /z2ui5/cl_cci_sample_55=>ty_s_item-quantity.

    " the company that writes, else the first person; the one who signs
    " last is the contact
    customer = first_of( /z2ui5/cl_cci_nlp=>cs_kind-organization )-text.
    contact  = first_of( kind = /z2ui5/cl_cci_nlp=>cs_kind-person
                         last = abap_true )-text.
    IF customer IS INITIAL.
      customer = first_of( /z2ui5/cl_cci_nlp=>cs_kind-person )-text.
    ENDIF.
    email   = first_of( /z2ui5/cl_cci_nlp=>cs_kind-email )-text.
    phone   = first_of( /z2ui5/cl_cci_nlp=>cs_kind-phone )-text.
    ship_to = first_of( /z2ui5/cl_cci_nlp=>cs_kind-place )-text.

    ls_money = first_of( /z2ui5/cl_cci_nlp=>cs_kind-money ).
    IF ls_money IS NOT INITIAL.
      temp5 = |{ ls_money-number } ({ ls_money-text })|.
    ELSE.
      CLEAR temp5.
    ENDIF.
    amount = temp5.
    ls_percent = first_of( /z2ui5/cl_cci_nlp=>cs_kind-percent ).
    IF ls_percent IS NOT INITIAL.
      temp6 = |{ ls_percent-number } %|.
    ELSE.
      CLEAR temp6.
    ENDIF.
    discount = temp6.

    " the delivery date: the first date after the first item - the date of
    " the call in a note comes before what was ordered - else the first
    ls_first_item = first_of( `Item` ).
    CLEAR deliver_by.
    LOOP AT t_entity INTO ls_date WHERE kind = /z2ui5/cl_cci_nlp=>cs_kind-date.
      IF deliver_by IS INITIAL OR ls_date-offset > ls_first_item-offset.
        " a date can be a range - "next week", "within 10 days" - and the
        " goods must be there by its end; "by Friday" ends on the Thursday
        deliver_by = |{ substring( val = ls_date-end
                                   len = 10 ) } ("{ ls_date-text }")|.
        IF ls_date-offset > ls_first_item-offset.
          EXIT.
        ENDIF.
      ENDIF.
    ENDLOOP.

    " an item per hit of the pattern, from its groups
    CLEAR t_item.
    LOOP AT t_entity INTO ls_hit WHERE kind = `Item`.
      CLEAR temp7.
      ls_item = temp7.
      LOOP AT t_entity INTO ls_group WHERE index = ls_hit-index.
        CASE ls_group-kind.
          WHEN `Item.qty`.
            IF ls_group-number IS NOT INITIAL.
              temp8 = ls_group-number.
            ELSE.
              temp8 = ls_group-text.
            ENDIF.
            ls_item-quantity = temp8.
          WHEN `Item.unit`.
            ls_item-unit = ls_group-normal.
          WHEN `Item.material`.
            ls_item-material = ls_group-normal.
        ENDCASE.
      ENDLOOP.
      INSERT ls_item INTO TABLE t_item.
    ENDLOOP.

    info = |{ lines( t_entity ) } entities found, { lines( t_item ) } items in the draft.|.

  ENDMETHOD.

  METHOD table_display.

    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA lv_field LIKE LINE OF fields.
    DATA cells TYPE REF TO /z2ui5/cl_ui5_view_builder.
    table = box->ele( `Table`
        )->a( n = `headerText`
              v = header
        )->a( n = `items`
              v = items
        )->a( n = `class`
              v = `sapUiSmallMarginTop` ).

    columns = table->ele( `columns` ).
    LOOP AT fields INTO lv_field.
      columns->ele( `Column`
          )->tag( `Text`
              )->a( n = `text`
                    t = lv_field ).
    ENDLOOP.

    cells = table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells` ).
    LOOP AT fields INTO lv_field.
      cells->tag( `Text`
          )->a( n = `text`
                v = |\{{ to_upper( lv_field ) }\}| ).
    ENDLOOP.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA row TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp9 TYPE string_table.
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp11 TYPE string_table.
    DATA temp13 TYPE string_table.
    DATA panel TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp15 TYPE string_table.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = `xmlns:form`
              v = `sap.ui.layout.form` ).

    /z2ui5/cl_cci=>xmlns( root ).

    page = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - Nlp` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    row = box->ele( `HBox`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `class`
              v = `sapUiTinyMarginBottom` ).
    row->tag( `Title`
        )->a( n = `text`
              v = `An English text`
        )->a( n = `class`
              v = `sapUiSmallMarginEnd` ).
    row->tag( `Button`
        )->a( n = `text`
              v = `Order e-mail`
        )->a( n = `press`
              v = client->_event( `PRESET_ORDER` )
        )->a( n = `class`
              v = `sapUiTinyMarginEnd` ).
    row->tag( `Button`
        )->a( n = `text`
              v = `Service request`
        )->a( n = `press`
              v = client->_event( `PRESET_SERVICE` )
        )->a( n = `class`
              v = `sapUiTinyMarginEnd` ).
    row->tag( `Button`
        )->a( n = `text`
              v = `Meeting note`
        )->a( n = `press`
              v = client->_event( `PRESET_MEETING` ) ).

    box->tag( `TextArea`
        )->a( n = `value`
              v = client->_bind( text )
        )->a( n = `rows`
              v = `6`
        )->a( n = `width`
              v = `100%`
        )->a( n = `growing`
              v = `true` ).

    box->tag( `Label`
        )->a( n = `text`
              v = `The pattern Item, in the match syntax of compromise`
        )->a( n = `class`
              v = `sapUiTinyMarginTop` ).
    box->tag( `Input`
        )->a( n = `value`
              v = client->_bind( item_match )
        )->a( n = `change`
              v = client->_event( `PATTERN` ) ).

    box->tag( `Title`
        )->a( n = `text`
              v = `What compromise found - press a mark`
        )->a( n = `class`
              v = `sapUiMediumMarginTop sapUiSmallMarginBottom` ).
    CLEAR temp9.
    INSERT `${$parameters>/kind}` INTO TABLE temp9.
    INSERT `${$parameters>/text}` INTO TABLE temp9.
    INSERT `${$parameters>/offset}` INTO TABLE temp9.
    /z2ui5/cl_cci_nlp=>render( view        = box
                              value       = client->_bind( text )
                              entities    = client->_bind( t_entity )
                              terms       = client->_bind( t_term )
                              patterns    = client->_bind( t_pattern )
                              today       = client->_bind( today )
                              analyzed    = client->_event( `ANALYZED` )
                              entitypress = client->_event( val   = `ENTITY`
                                                            t_arg = temp9 )
                              error       = client->_event( val = `NLP_ERROR`
                                                            arg = `${$parameters>/message}` ) ).
    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiTinyMarginTop` ).

    form = box->ele( n  = `SimpleForm`
                           ns = `form`
        )->a( n = `title`
              v = `The order draft - filled in ABAP from the rows`
        )->a( n = `editable`
              v = `false`
        )->a( n = `layout`
              v = `ResponsiveGridLayout`
        )->a( n = `class`
              v = `sapUiMediumMarginTop`
        )->ele( n  = `content`
                ns = `form` ).

    form->tag( `Label`
        )->a( n = `text`
              v = `Customer`
        )->tag( `Text`
            )->a( n = `text`
                  v = client->_bind( customer )
        )->tag( `Label`
            )->a( n = `text`
                  v = `Contact`
        )->tag( `Text`
            )->a( n = `text`
                  v = client->_bind( contact )
        )->tag( `Label`
            )->a( n = `text`
                  v = `E-mail`
        )->tag( `Text`
            )->a( n = `text`
                  v = client->_bind( email )
        )->tag( `Label`
            )->a( n = `text`
                  v = `Phone`
        )->tag( `Text`
            )->a( n = `text`
                  v = client->_bind( phone )
        )->tag( `Label`
            )->a( n = `text`
                  v = `Ship to`
        )->tag( `Text`
            )->a( n = `text`
                  v = client->_bind( ship_to )
        )->tag( `Label`
            )->a( n = `text`
                  v = `Deliver by`
        )->tag( `Text`
            )->a( n = `text`
                  v = client->_bind( deliver_by )
        )->tag( `Label`
            )->a( n = `text`
                  v = `Amount`
        )->tag( `Text`
            )->a( n = `text`
                  v = client->_bind( amount )
        )->tag( `Label`
            )->a( n = `text`
                  v = `Discount`
        )->tag( `Text`
            )->a( n = `text`
                  v = client->_bind( discount ) ).

    CLEAR temp11.
    INSERT `quantity` INTO TABLE temp11.
    INSERT `unit` INTO TABLE temp11.
    INSERT `material` INTO TABLE temp11.
    table_display( box    = box
                   header = `Items - the groups qty, unit and material of the pattern`
                   items  = client->_bind( t_item )
                   fields = temp11 ).

    CLEAR temp13.
    INSERT `kind` INTO TABLE temp13.
    INSERT `text` INTO TABLE temp13.
    INSERT `normal` INTO TABLE temp13.
    INSERT `number` INTO TABLE temp13.
    INSERT `start` INTO TABLE temp13.
    INSERT `end` INTO TABLE temp13.
    INSERT `index` INTO TABLE temp13.
    table_display( box    = box
                   header = `The rows as ABAP reads them`
                   items  = client->_bind( t_entity )
                   fields = temp13 ).

    panel = box->ele( `Panel`
        )->a( n = `headerText`
              v = `Every word - its root and its tags`
        )->a( n = `expandable`
              v = `true`
        )->a( n = `class`
              v = `sapUiSmallMarginTop`
        )->ele( `content` ).
    CLEAR temp15.
    INSERT `sentence` INTO TABLE temp15.
    INSERT `text` INTO TABLE temp15.
    INSERT `root` INTO TABLE temp15.
    INSERT `tags` INTO TABLE temp15.
    table_display( box    = panel
                   header = ``
                   items  = client->_bind( t_term )
                   fields = temp15 ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
