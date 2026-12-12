"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - OrgChart demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_39</em>
"!
"! The organisation of a made-up logistics company: the CEO and an
"! assistant, Finance, Sales, Operations and HR with their teams, one open
"! position in Controlling. The stripe of a box is the state of the unit -
"! Operations is short of staff.
"!
"! Click a box: its key arrives in ABAP, which shows the person, the manager
"! and the number of direct reports beside the chart. The badge under a
"! manager folds the team away and opens it again; the folded keys come back
"! in a bound text. <em>Find</em> looks a name up in ABAP and writes its key
"! into selectedkey - the chart opens the way to it and centres it.
"!
"! With the keyboard: Tab into the chart, the arrow keys go from box to box,
"! Enter selects like a click, Space folds a team like the badge.
"!
"! The people are made up.
CLASS /z2ui5/cl_cci_sample_39 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_node     TYPE /z2ui5/cl_cci_org_chart=>ty_t_node.
    DATA selected   TYPE string.
    DATA collapsed  TYPE string.
    DATA search     TYPE string.
    DATA info       TYPE string.
    DATA details    TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    "! the positions of the company
    METHODS company_build.
    "! the lines beside the chart for the selected key
    METHODS details_show.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_39 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      company_build( ).
      collapsed = `HR`.
      info = `Click a person, or the badge under a manager.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE string.
        DATA ls_node LIKE LINE OF t_node.

    CASE client->get( )-event.

      WHEN `NODE`.
        selected = client->get_event_arg( ).
        details_show( ).

      WHEN `TOGGLE`.
        " a boolean event parameter arrives as an ABAP flag, not as the text true
        IF client->get_event_arg( 2 ) = abap_true.
          temp1 = `Folded`.
        ELSE.
          temp1 = `Opened`.
        ENDIF.
        info = |{ temp1 } { client->get_event_arg( ) } - folded now: { collapsed }|.

      WHEN `FIND`.
        CLEAR info.
        LOOP AT t_node INTO ls_node.
          IF search IS NOT INITIAL AND ( to_upper( ls_node-name ) CS to_upper( search ) OR to_upper( ls_node-title ) CS to_upper( search ) ).
            selected = ls_node-key.
            details_show( ).
            RETURN.
          ENDIF.
        ENDLOOP.
        info = |Nobody found for "{ search }".|.

      WHEN `FOLD`.
        collapsed = `FIN,SAL,OPS,HR`.
        info = `Every division folded.`.

      WHEN `OPEN`.
        CLEAR collapsed.
        info = `Every team open.`.

    ENDCASE.

  ENDMETHOD.

  METHOD details_show.

    DATA temp2 TYPE /z2ui5/cl_cci_org_chart=>ty_s_node.
    DATA temp3 TYPE /z2ui5/cl_cci_org_chart=>ty_s_node.
    DATA ls_node LIKE temp2.
    DATA temp4 TYPE /z2ui5/cl_cci_org_chart=>ty_s_node.
    DATA temp5 TYPE /z2ui5/cl_cci_org_chart=>ty_s_node.
    DATA ls_manager LIKE temp4.
    DATA lv_reports TYPE i.
    CLEAR temp2.
    READ TABLE t_node INTO temp3 WITH KEY key = selected.
    IF sy-subrc = 0.
      temp2 = temp3.
    ENDIF.
    ls_node = temp2.
    CLEAR temp4.
    READ TABLE t_node INTO temp5 WITH KEY key = ls_node-parent.
    IF sy-subrc = 0.
      temp4 = temp5.
    ENDIF.
    ls_manager = temp4.
    lv_reports = 0.
    LOOP AT t_node TRANSPORTING NO FIELDS WHERE parent = selected.
      lv_reports = lv_reports + 1.
    ENDLOOP.

    IF ls_node-vacant = abap_true.
      details = |Open position: { ls_node-title }, { ls_node-unit }|.
    ELSE.
      details = |{ ls_node-name } - { ls_node-title }, { ls_node-unit }|.
    ENDIF.
    IF ls_manager-key IS NOT INITIAL.
      details = |{ details }. Reports to { ls_manager-name } ({ ls_manager-title })|.
    ENDIF.
    details = |{ details }. Direct reports: { lv_reports }.|.
    info = |Selected: { selected }|.

  ENDMETHOD.

  METHOD company_build.

    " a picture as a data URL - an address of another host would be left out;
    " an SVG needs a width and a height, or the canvas draws it squeezed
    DATA lv_photo TYPE string.
    DATA temp6 TYPE /z2ui5/cl_cci_org_chart=>ty_t_node.
    DATA temp7 LIKE LINE OF temp6.
    lv_photo = `data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='64' height='64' viewBox='0 0 64 64'%3E`
                  && `%3Crect width='64' height='64' fill='%2390b4d8'/%3E%3Ccircle cx='32' cy='25' r='12' fill='%23fff'/%3E`
                  && `%3Cpath d='M10 64c2-15 12-22 22-22s20 7 22 22z' fill='%23fff'/%3E%3C/svg%3E`.

    CLEAR temp6.
    CLEAR temp7.
    temp7-key = `CEO`.
    temp7-name = `Anna Berg`.
    temp7-title = `Chief Executive Officer`.
    temp7-unit = `Board`.
    temp7-photo = lv_photo.
    temp7-state = /z2ui5/cl_cci_org_chart=>cs_state-information.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `ASS`.
    temp7-parent = `CEO`.
    temp7-name = `Jonas Weber`.
    temp7-title = `Executive Assistant`.
    temp7-unit = `Board`.
    temp7-assistant = abap_true.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `FIN`.
    temp7-parent = `CEO`.
    temp7-name = `Carl Dahl`.
    temp7-title = `Chief Financial Officer`.
    temp7-unit = `Finance`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `ACC`.
    temp7-parent = `FIN`.
    temp7-name = `Mia Hoffmann`.
    temp7-title = `Head of Accounting`.
    temp7-unit = `Finance`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `AP`.
    temp7-parent = `ACC`.
    temp7-name = `Lena Koch`.
    temp7-title = `Accounts Payable`.
    temp7-unit = `Accounting`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `AR`.
    temp7-parent = `ACC`.
    temp7-name = `Tom Becker`.
    temp7-title = `Accounts Receivable`.
    temp7-unit = `Accounting`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `CTL`.
    temp7-parent = `FIN`.
    temp7-title = `Head of Controlling`.
    temp7-unit = `Finance`.
    temp7-vacant = abap_true.
    temp7-state = /z2ui5/cl_cci_org_chart=>cs_state-warning.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `SAL`.
    temp7-parent = `CEO`.
    temp7-name = `Eva Falk`.
    temp7-title = `Head of Sales`.
    temp7-unit = `Sales`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `EMEA`.
    temp7-parent = `SAL`.
    temp7-name = `Paul Richter`.
    temp7-title = `Sales Manager EMEA`.
    temp7-unit = `Sales`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `AMER`.
    temp7-parent = `SAL`.
    temp7-name = `Sara Lopez`.
    temp7-title = `Sales Manager Americas`.
    temp7-unit = `Sales`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `KAM`.
    temp7-parent = `EMEA`.
    temp7-name = `Nils Brandt`.
    temp7-title = `Key Account Manager`.
    temp7-unit = `Sales EMEA`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `OPS`.
    temp7-parent = `CEO`.
    temp7-name = `Felix Wolf`.
    temp7-title = `Chief Operating Officer`.
    temp7-unit = `Operations`.
    temp7-state = /z2ui5/cl_cci_org_chart=>cs_state-error.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `WHN`.
    temp7-parent = `OPS`.
    temp7-name = `Ida Schulz`.
    temp7-title = `Warehouse Manager North`.
    temp7-unit = `Operations`.
    temp7-state = /z2ui5/cl_cci_org_chart=>cs_state-error.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `WHS`.
    temp7-parent = `OPS`.
    temp7-name = `Max Krause`.
    temp7-title = `Warehouse Manager South`.
    temp7-unit = `Operations`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `TRP`.
    temp7-parent = `OPS`.
    temp7-name = `Ole Hansen`.
    temp7-title = `Head of Transport`.
    temp7-unit = `Operations`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `HR`.
    temp7-parent = `CEO`.
    temp7-name = `Rita Vogel`.
    temp7-title = `Head of HR`.
    temp7-unit = `Human Resources`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `REC`.
    temp7-parent = `HR`.
    temp7-name = `Ben Lange`.
    temp7-title = `Recruiting`.
    temp7-unit = `Human Resources`.
    INSERT temp7 INTO TABLE temp6.
    CLEAR temp7.
    temp7-key = `PAY`.
    temp7-parent = `HR`.
    temp7-name = `Julia Roth`.
    temp7-title = `Payroll`.
    temp7-unit = `Human Resources`.
    INSERT temp7 INTO TABLE temp6.
    t_node = temp6.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp8 TYPE string_table.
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
                  v = `abap2UI5 - OrgChart` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->tag( `SearchField`
        )->a( n = `value`
              v = client->_bind( search )
        )->a( n = `placeholder`
              v = `Name or position`
        )->a( n = `width`
              v = `16rem`
        )->a( n = `search`
              v = client->_event( `FIND` ) ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Find`
        )->a( n = `icon`
              v = `sap-icon://search`
        )->a( n = `press`
              v = client->_event( `FIND` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Fold all`
        )->a( n = `press`
              v = client->_event( `FOLD` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Open all`
        )->a( n = `press`
              v = client->_event( `OPEN` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( details )
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    CLEAR temp8.
    INSERT `${$parameters>/key}` INTO TABLE temp8.
    INSERT `${$parameters>/collapsed}` INTO TABLE temp8.
    /z2ui5/cl_cci_org_chart=>render(
        view        = box
        nodes       = client->_bind( t_node )
        selectedkey = client->_bind( selected )
        collapsed   = client->_bind( collapsed )
        height      = `560px`
        nodepress   = client->_event( val = `NODE`
                                      arg = `${$parameters>/key}` )
        toggle      = client->_event( val   = `TOGGLE`
                                      t_arg = temp8 ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
