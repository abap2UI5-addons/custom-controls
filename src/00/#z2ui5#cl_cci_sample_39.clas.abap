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

    IF client->check_on_init( ).
      company_build( ).
      collapsed = `HR`.
      info = `Click a person, or the badge under a manager.`.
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
        selected = client->get_event_arg( ).
        details_show( ).

      WHEN `TOGGLE`.
        " a boolean event parameter arrives as an ABAP flag, not as the text true
        info = |{ COND #( WHEN client->get_event_arg( 2 ) = abap_true THEN `Folded` ELSE `Opened` ) } { client->get_event_arg( ) } - folded now: { collapsed }|.

      WHEN `FIND`.
        CLEAR info.
        LOOP AT t_node INTO DATA(ls_node).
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

    DATA(ls_node) = VALUE #( t_node[ key = selected ] OPTIONAL ).
    DATA(ls_manager) = VALUE #( t_node[ key = ls_node-parent ] OPTIONAL ).
    DATA(lv_reports) = 0.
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
    DATA(lv_photo) = `data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='64' height='64' viewBox='0 0 64 64'%3E`
                  && `%3Crect width='64' height='64' fill='%2390b4d8'/%3E%3Ccircle cx='32' cy='25' r='12' fill='%23fff'/%3E`
                  && `%3Cpath d='M10 64c2-15 12-22 22-22s20 7 22 22z' fill='%23fff'/%3E%3C/svg%3E`.

    t_node = VALUE #(
      ( key = `CEO`  name = `Anna Berg`      title = `Chief Executive Officer`  unit = `Board`
        photo = lv_photo state = /z2ui5/cl_cci_org_chart=>cs_state-information )
      ( key = `ASS`  parent = `CEO`  name = `Jonas Weber`  title = `Executive Assistant` unit = `Board` assistant = abap_true )
      ( key = `FIN`  parent = `CEO`  name = `Carl Dahl`    title = `Chief Financial Officer` unit = `Finance` )
      ( key = `ACC`  parent = `FIN`  name = `Mia Hoffmann` title = `Head of Accounting`  unit = `Finance` )
      ( key = `AP`   parent = `ACC`  name = `Lena Koch`    title = `Accounts Payable`    unit = `Accounting` )
      ( key = `AR`   parent = `ACC`  name = `Tom Becker`   title = `Accounts Receivable` unit = `Accounting` )
      ( key = `CTL`  parent = `FIN`  title = `Head of Controlling` unit = `Finance` vacant = abap_true
        state = /z2ui5/cl_cci_org_chart=>cs_state-warning )
      ( key = `SAL`  parent = `CEO`  name = `Eva Falk`     title = `Head of Sales`       unit = `Sales` )
      ( key = `EMEA` parent = `SAL`  name = `Paul Richter` title = `Sales Manager EMEA`  unit = `Sales` )
      ( key = `AMER` parent = `SAL`  name = `Sara Lopez`   title = `Sales Manager Americas` unit = `Sales` )
      ( key = `KAM`  parent = `EMEA` name = `Nils Brandt`  title = `Key Account Manager` unit = `Sales EMEA` )
      ( key = `OPS`  parent = `CEO`  name = `Felix Wolf`   title = `Chief Operating Officer` unit = `Operations`
        state = /z2ui5/cl_cci_org_chart=>cs_state-error )
      ( key = `WHN`  parent = `OPS`  name = `Ida Schulz`   title = `Warehouse Manager North` unit = `Operations`
        state = /z2ui5/cl_cci_org_chart=>cs_state-error )
      ( key = `WHS`  parent = `OPS`  name = `Max Krause`   title = `Warehouse Manager South` unit = `Operations` )
      ( key = `TRP`  parent = `OPS`  name = `Ole Hansen`   title = `Head of Transport`   unit = `Operations` )
      ( key = `HR`   parent = `CEO`  name = `Rita Vogel`   title = `Head of HR`          unit = `Human Resources` )
      ( key = `REC`  parent = `HR`   name = `Ben Lange`    title = `Recruiting`          unit = `Human Resources` )
      ( key = `PAY`  parent = `HR`   name = `Julia Roth`   title = `Payroll`             unit = `Human Resources` ) ).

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
                  v = `abap2UI5 - OrgChart` ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    DATA(bar) = box->ele( `HBox`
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

    /z2ui5/cl_cci_org_chart=>render(
        view        = box
        nodes       = client->_bind( t_node )
        selectedkey = client->_bind( selected )
        collapsed   = client->_bind( collapsed )
        height      = `560px`
        nodepress   = client->_event( val = `NODE`
                                      arg = `${$parameters>/key}` )
        toggle      = client->_event( val   = `TOGGLE`
                                      t_arg = VALUE #( ( `${$parameters>/key}` )
                                                       ( `${$parameters>/collapsed}` ) ) ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
