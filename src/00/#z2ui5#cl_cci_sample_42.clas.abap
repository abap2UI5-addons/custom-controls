"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - DataGrid demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_42</em>
"!
"! Cost centre planning: the twelve months of next year as editable number
"! columns per cost centre, a total per row and sums under every month,
"! grouped by department.
"!
"! <ul><li>Click a cell and type, or press Enter; Enter and Tab move on, the
"! arrow keys move between the cells, Shift and the arrows select a range,
"! Delete empties it.</li>
"! <li>Copy a block of numbers in Excel and paste it with Ctrl+V into the
"! selected cell - a decimal comma or a decimal point, groups of thousands
"! and a minus at the end are read. A cell that is no number keeps its
"! value. A block longer than the rows below adds cost centres at the end -
"! paste a cost centre, its name and its months from the first column on.</li>
"! <li>Ctrl+Z undoes the last edit, paste or deletion at once, the rows a
"! paste added too; Ctrl+Y does it again.</li>
"! <li>Every edit and every paste is written into the bound table and
"! raises one event; ABAP lists the cells it changed below the grid and adds
"! up the plan.</li>
"! <li>The check boxes on the left select cost centres; <em>Copy January</em>
"! writes the January value of the selected ones into every month, in ABAP.
"! A click on the number of a row names the cost centre.</li></ul>
"!
"! The cost centres and the values are made up.
CLASS /z2ui5/cl_cci_sample_42 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      "! a cost centre and its plan for the twelve months
      BEGIN OF ty_s_plan,
        kostl    TYPE string,
        ktext    TYPE string,
        dept     TYPE string,
        m01      TYPE p LENGTH 13 DECIMALS 2,
        m02      TYPE p LENGTH 13 DECIMALS 2,
        m03      TYPE p LENGTH 13 DECIMALS 2,
        m04      TYPE p LENGTH 13 DECIMALS 2,
        m05      TYPE p LENGTH 13 DECIMALS 2,
        m06      TYPE p LENGTH 13 DECIMALS 2,
        m07      TYPE p LENGTH 13 DECIMALS 2,
        m08      TYPE p LENGTH 13 DECIMALS 2,
        m09      TYPE p LENGTH 13 DECIMALS 2,
        m10      TYPE p LENGTH 13 DECIMALS 2,
        m11      TYPE p LENGTH 13 DECIMALS 2,
        m12      TYPE p LENGTH 13 DECIMALS 2,
        total    TYPE p LENGTH 15 DECIMALS 2,
        selected TYPE abap_bool,
      END OF ty_s_plan.
    TYPES ty_t_plan TYPE STANDARD TABLE OF ty_s_plan WITH EMPTY KEY.

    TYPES:
      "! a line of the list of changes under the grid
      BEGIN OF ty_s_log,
        kostl TYPE string,
        month TYPE string,
        old   TYPE string,
        new   TYPE string,
      END OF ty_s_log.
    TYPES ty_t_log TYPE STANDARD TABLE OF ty_s_log WITH EMPTY KEY.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_plan   TYPE ty_t_plan.
    DATA t_column TYPE /z2ui5/cl_cci_data_grid=>ty_t_column.
    DATA t_change TYPE /z2ui5/cl_cci_data_grid=>ty_t_change.
    DATA t_log    TYPE ty_t_log.
    DATA info     TYPE string.
    DATA total    TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS plan_init.
    METHODS columns_init.
    "! the plan of a cost centre for a month: its base in the season
    METHODS month
      IMPORTING
        base          TYPE i
        month         TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_plan-m01.
    "! the plan of all cost centres, added up, as text
    METHODS total_text
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_42 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      columns_init( ).
      plan_init( ).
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
        " t_plan holds the new values already, the row totals too - t_change
        " says which cells the user changed with this edit or paste
        LOOP AT t_change INTO DATA(ls_change).
          INSERT VALUE #( kostl = VALUE #( t_plan[ ls_change-row ]-kostl OPTIONAL )
                          month = VALUE #( t_column[ field = ls_change-field ]-title OPTIONAL )
                          old   = ls_change-old
                          new   = ls_change-new ) INTO t_log INDEX 1.
        ENDLOOP.
        WHILE lines( t_log ) > 20.
          DELETE t_log INDEX lines( t_log ).
        ENDWHILE.
        info = |{ client->get_event_arg( ) } cell(s) changed ({ client->get_event_arg( 4 ) }): { client->get_event_arg( 2 ) }.|.
        DATA(lv_added) = CONV i( client->get_event_arg( 3 ) ).
        IF lv_added > 0.
          info = |{ info } { lv_added } cost centre(s) added below - Ctrl+Z takes them out again.|.
        ELSEIF lv_added < 0.
          info = |{ info } { abs( lv_added ) } cost centre(s) taken out again.|.
        ENDIF.
        total = total_text( ).

      WHEN `SELECT`.
        info = |Selected rows: { client->get_event_arg( ) }.|.
        IF client->get_event_arg( ) IS INITIAL.
          info = `No cost centre selected.`.
        ENDIF.

      WHEN `ROW`.
        DATA(lv_row) = CONV i( client->get_event_arg( ) ).
        DATA(ls_plan) = VALUE #( t_plan[ lv_row ] OPTIONAL ).
        info = |{ ls_plan-kostl } { ls_plan-ktext } ({ ls_plan-dept }): { ls_plan-total NUMBER = USER } planned.|.

      WHEN `COPY`.
        DATA(lv_count) = 0.
        LOOP AT t_plan REFERENCE INTO DATA(lr_plan) WHERE selected = abap_true.
          lr_plan->m02 = lr_plan->m01.
          lr_plan->m03 = lr_plan->m01.
          lr_plan->m04 = lr_plan->m01.
          lr_plan->m05 = lr_plan->m01.
          lr_plan->m06 = lr_plan->m01.
          lr_plan->m07 = lr_plan->m01.
          lr_plan->m08 = lr_plan->m01.
          lr_plan->m09 = lr_plan->m01.
          lr_plan->m10 = lr_plan->m01.
          lr_plan->m11 = lr_plan->m01.
          lr_plan->m12 = lr_plan->m01.
          lr_plan->total = lr_plan->m01 * 12.
          lv_count = lv_count + 1.
        ENDLOOP.
        info = COND #( WHEN lv_count = 0 THEN `Select cost centres with the check boxes first.`
                       ELSE |January copied into every month of { lv_count } cost centre(s).| ).
        total = total_text( ).

      WHEN `RESET`.
        plan_init( ).
        CLEAR t_log.

      WHEN `SAVE`.
        info = |Plan of { lines( t_plan ) } cost centres saved (not really - this is a demo). { total_text( ) }|.

    ENDCASE.

  ENDMETHOD.

  METHOD total_text.

    DATA lv_sum TYPE p LENGTH 15 DECIMALS 2.
    LOOP AT t_plan INTO DATA(ls_plan).
      lv_sum = lv_sum + ls_plan-m01 + ls_plan-m02 + ls_plan-m03 + ls_plan-m04 + ls_plan-m05 + ls_plan-m06
                      + ls_plan-m07 + ls_plan-m08 + ls_plan-m09 + ls_plan-m10 + ls_plan-m11 + ls_plan-m12.
    ENDLOOP.
    result = |{ lines( t_plan ) } cost centres, plan total added up in ABAP: { lv_sum NUMBER = USER }|.

  ENDMETHOD.

  METHOD columns_init.

    t_column = VALUE #( ( field         = `KOSTL`
                          title         = `Cost centre`
                          width         = `110`
                          frozen        = abap_true
                          header_filter = abap_true
                          editable      = abap_true )
                        ( field         = `KTEXT`
                          title         = `Name`
                          width         = `170`
                          frozen        = abap_true
                          header_filter = abap_true
                          editable      = abap_true ) ).

    DATA(lv_months) = ``.
    DO 12 TIMES.
      DATA(lv_field) = |M{ sy-index WIDTH = 2 ALIGN = RIGHT PAD = `0` }|.
      INSERT VALUE #( field    = lv_field
                      title    = SWITCH #( sy-index WHEN 1 THEN `Jan` WHEN 2 THEN `Feb` WHEN 3 THEN `Mar`
                                                    WHEN 4 THEN `Apr` WHEN 5 THEN `May` WHEN 6 THEN `Jun`
                                                    WHEN 7 THEN `Jul` WHEN 8 THEN `Aug` WHEN 9 THEN `Sep`
                                                    WHEN 10 THEN `Oct` WHEN 11 THEN `Nov` ELSE `Dec` )
                      type     = /z2ui5/cl_cci_data_grid=>cs_type-number
                      editable = abap_true
                      decimals = 0
                      width    = `90`
                      calc     = /z2ui5/cl_cci_data_grid=>cs_calc-sum ) INTO TABLE t_column.
      lv_months = COND #( WHEN lv_months IS INITIAL THEN lv_field ELSE |{ lv_months },{ lv_field }| ).
    ENDDO.

    INSERT VALUE #( field    = `TOTAL`
                    title    = `Year`
                    decimals = 0
                    width    = `110`
                    calc     = /z2ui5/cl_cci_data_grid=>cs_calc-sum
                    sum_of   = lv_months ) INTO TABLE t_column.

  ENDMETHOD.

  METHOD plan_init.

    TYPES:
      BEGIN OF ty_s_centre,
        kostl TYPE string,
        ktext TYPE string,
        dept  TYPE string,
        base  TYPE i,
      END OF ty_s_centre.
    DATA lt_centre TYPE STANDARD TABLE OF ty_s_centre WITH EMPTY KEY.

    lt_centre = VALUE #( ( kostl = `1000` ktext = `Sales North`       dept = `Sales`          base = 42000 )
                         ( kostl = `1010` ktext = `Sales South`       dept = `Sales`          base = 38500 )
                         ( kostl = `1020` ktext = `Key accounts`      dept = `Sales`          base = 21000 )
                         ( kostl = `2000` ktext = `Assembly`          dept = `Production`     base = 96000 )
                         ( kostl = `2010` ktext = `Paint shop`        dept = `Production`     base = 54000 )
                         ( kostl = `2020` ktext = `Maintenance`       dept = `Production`     base = 31000 )
                         ( kostl = `3000` ktext = `Finance`           dept = `Administration` base = 27500 )
                         ( kostl = `3010` ktext = `IT services`       dept = `Administration` base = 44000 ) ).

    CLEAR t_plan.
    LOOP AT lt_centre INTO DATA(ls_centre).
      DATA(ls_plan) = VALUE ty_s_plan( kostl = ls_centre-kostl
                                       ktext = ls_centre-ktext
                                       dept  = ls_centre-dept
                                       m01   = month( base  = ls_centre-base
                                                      month = 1 )
                                       m02   = month( base  = ls_centre-base
                                                      month = 2 )
                                       m03   = month( base  = ls_centre-base
                                                      month = 3 )
                                       m04   = month( base  = ls_centre-base
                                                      month = 4 )
                                       m05   = month( base  = ls_centre-base
                                                      month = 5 )
                                       m06   = month( base  = ls_centre-base
                                                      month = 6 )
                                       m07   = month( base  = ls_centre-base
                                                      month = 7 )
                                       m08   = month( base  = ls_centre-base
                                                      month = 8 )
                                       m09   = month( base  = ls_centre-base
                                                      month = 9 )
                                       m10   = month( base  = ls_centre-base
                                                      month = 10 )
                                       m11   = month( base  = ls_centre-base
                                                      month = 11 )
                                       m12   = month( base  = ls_centre-base
                                                      month = 12 ) ).
      ls_plan-total = ls_plan-m01 + ls_plan-m02 + ls_plan-m03 + ls_plan-m04 + ls_plan-m05 + ls_plan-m06
                    + ls_plan-m07 + ls_plan-m08 + ls_plan-m09 + ls_plan-m10 + ls_plan-m11 + ls_plan-m12.
      INSERT ls_plan INTO TABLE t_plan.
    ENDLOOP.

    info = `Click a cell and type, or paste a block copied from Excel with Ctrl+V - longer than the rows below, it adds cost centres. Ctrl+Z undoes.`.
    total = total_text( ).

  ENDMETHOD.

  METHOD month.

    " a season: more in spring and autumn, less in summer and December
    DATA(lv_factor) = SWITCH i( month WHEN 7 OR 8 THEN 85
                                      WHEN 12 THEN 80
                                      WHEN 3 OR 4 OR 9 OR 10 THEN 110
                                      ELSE 100 ).
    " in whole hundreds
    result = base * lv_factor DIV 10000 * 100.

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
                  v = `abap2UI5 - DataGrid` ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    DATA(bar) = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->tag( `Button`
        )->a( n = `text`
              v = `Save`
        )->a( n = `type`
              v = `Emphasized`
        )->a( n = `press`
              v = client->_event( `SAVE` ) ).

    bar->tag( `Button`
        )->a( n = `text`
              v = `Copy January`
        )->a( n = `tooltip`
              v = `Copy the January value of the selected cost centres into every month`
        )->a( n = `press`
              v = client->_event( `COPY` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).

    bar->tag( `Button`
        )->a( n = `text`
              v = `Reset`
        )->a( n = `press`
              v = client->_event( `RESET` )
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).

    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( total )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    /z2ui5/cl_cci_data_grid=>render(
        view            = box
        columns         = client->_bind( t_column )
        rows            = client->_bind( t_plan )
        changes         = client->_bind( t_change )
        groupby         = `DEPT`
        selectionmode   = /z2ui5/cl_cci_data_grid=>cs_selection_mode-multi
        addrows         = `true`
        height          = `460px`
        change          = client->_event( val   = `CHANGE`
                                          t_arg = VALUE #( ( `${$parameters>/count}` )
                                                           ( `${$parameters>/fields}` )
                                                           ( `${$parameters>/added}` )
                                                           ( `${$parameters>/action}` ) ) )
        selectionchange = client->_event( val = `SELECT`
                                          arg = `${$parameters>/rows}` )
        rowpress        = client->_event( val = `ROW`
                                          arg = `${$parameters>/row}` ) ).

    DATA(table) = box->ele( `Table`
                      )->a( n = `items`
                            v = client->_bind( t_log )
                      )->a( n = `headerText`
                            v = `Changed cells, newest first`
                      )->a( n = `noDataText`
                            v = `Nothing changed yet`
                      )->a( n = `class`
                            v = `sapUiSmallMarginTop` ).

    DATA(columns) = table->ele( `columns` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Cost centre` ).
    columns->ele( `Column`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Month` ).
    columns->ele( `Column`
        )->a( n = `hAlign`
              v = `End`
        )->tag( `Text`
            )->a( n = `text`
                  v = `Old` ).
    columns->ele( `Column`
        )->a( n = `hAlign`
              v = `End`
        )->tag( `Text`
            )->a( n = `text`
                  v = `New` ).

    table->ele( `items`
        )->ele( `ColumnListItem`
            )->ele( `cells`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `{KOSTL}`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `{MONTH}`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `{OLD}`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `{NEW}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
