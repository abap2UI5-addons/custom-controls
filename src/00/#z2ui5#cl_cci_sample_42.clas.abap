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
    TYPES ty_t_plan TYPE STANDARD TABLE OF ty_s_plan WITH DEFAULT KEY.

    TYPES:
      "! a line of the list of changes under the grid
      BEGIN OF ty_s_log,
        kostl TYPE string,
        month TYPE string,
        old   TYPE string,
        new   TYPE string,
      END OF ty_s_log.
    TYPES ty_t_log TYPE STANDARD TABLE OF ty_s_log WITH DEFAULT KEY.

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

    IF client->check_on_init( ) IS NOT INITIAL.
      columns_init( ).
      plan_init( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA ls_change LIKE LINE OF t_change.
          DATA temp1 TYPE /z2ui5/cl_cci_sample_42=>ty_s_log.
          DATA temp8 TYPE /z2ui5/cl_cci_sample_42=>ty_s_log-kostl.
          DATA temp9 TYPE /z2ui5/cl_cci_sample_42=>ty_s_plan.
          DATA temp10 TYPE /z2ui5/cl_cci_sample_42=>ty_s_log-month.
          DATA temp11 TYPE /z2ui5/cl_cci_data_grid=>ty_s_column.
        DATA temp2 TYPE i.
        DATA lv_added LIKE temp2.
        DATA temp3 TYPE i.
        DATA lv_row LIKE temp3.
        DATA temp4 TYPE /z2ui5/cl_cci_sample_42=>ty_s_plan.
        DATA temp5 TYPE /z2ui5/cl_cci_sample_42=>ty_s_plan.
        DATA ls_plan LIKE temp4.
        DATA lv_count TYPE i.
        DATA temp6 LIKE LINE OF t_plan.
        DATA lr_plan LIKE REF TO temp6.
        DATA temp7 TYPE string.

    CASE client->get( )-event.

      WHEN `CHANGE`.
        " t_plan holds the new values already, the row totals too - t_change
        " says which cells the user changed with this edit or paste
        LOOP AT t_change INTO ls_change.
          CLEAR temp1.
          CLEAR temp8.
          READ TABLE t_plan INTO temp9 INDEX ls_change-row.
          IF sy-subrc = 0.
            temp8 = temp9-kostl.
          ENDIF.
          temp1-kostl = temp8.
          CLEAR temp10.
          READ TABLE t_column INTO temp11 WITH KEY field = ls_change-field.
          IF sy-subrc = 0.
            temp10 = temp11-title.
          ENDIF.
          temp1-month = temp10.
          temp1-old = ls_change-old.
          temp1-new = ls_change-new.
          INSERT temp1 INTO t_log INDEX 1.
        ENDLOOP.
        WHILE lines( t_log ) > 20.
          DELETE t_log INDEX lines( t_log ).
        ENDWHILE.
        info = |{ client->get_event_arg( ) } cell(s) changed ({ client->get_event_arg( 4 ) }): { client->get_event_arg( 2 ) }.|.
        temp2 = client->get_event_arg( 3 ).
        lv_added = temp2.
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
        temp3 = client->get_event_arg( ).
        lv_row = temp3.
        CLEAR temp4.
        READ TABLE t_plan INTO temp5 INDEX lv_row.
        IF sy-subrc = 0.
          temp4 = temp5.
        ENDIF.
        ls_plan = temp4.
        info = |{ ls_plan-kostl } { ls_plan-ktext } ({ ls_plan-dept }): { ls_plan-total NUMBER = USER } planned.|.

      WHEN `COPY`.
        lv_count = 0.
        LOOP AT t_plan REFERENCE INTO lr_plan WHERE selected = abap_true.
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
        IF lv_count = 0.
          temp7 = `Select cost centres with the check boxes first.`.
        ELSE.
          temp7 = |January copied into every month of { lv_count } cost centre(s).|.
        ENDIF.
        info = temp7.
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
    DATA ls_plan LIKE LINE OF t_plan.
    LOOP AT t_plan INTO ls_plan.
      lv_sum = lv_sum + ls_plan-m01 + ls_plan-m02 + ls_plan-m03 + ls_plan-m04 + ls_plan-m05 + ls_plan-m06
                      + ls_plan-m07 + ls_plan-m08 + ls_plan-m09 + ls_plan-m10 + ls_plan-m11 + ls_plan-m12.
    ENDLOOP.
    result = |{ lines( t_plan ) } cost centres, plan total added up in ABAP: { lv_sum NUMBER = USER }|.

  ENDMETHOD.

  METHOD columns_init.

    DATA temp8 TYPE /z2ui5/cl_cci_data_grid=>ty_t_column.
    DATA temp9 LIKE LINE OF temp8.
    DATA lv_months TYPE string.
      DATA lv_field TYPE string.
      DATA temp10 TYPE /z2ui5/cl_cci_data_grid=>ty_s_column.
      DATA temp13 TYPE /z2ui5/cl_cci_data_grid=>ty_s_column-title.
      DATA temp11 TYPE string.
    DATA temp12 TYPE /z2ui5/cl_cci_data_grid=>ty_s_column.
    CLEAR temp8.
    temp9-field = `KOSTL`.
    temp9-title = `Cost centre`.
    temp9-width = `110`.
    temp9-frozen = abap_true.
    temp9-header_filter = abap_true.
    temp9-editable = abap_true.
    INSERT temp9 INTO TABLE temp8.
    temp9-field = `KTEXT`.
    temp9-title = `Name`.
    temp9-width = `170`.
    temp9-frozen = abap_true.
    temp9-header_filter = abap_true.
    temp9-editable = abap_true.
    INSERT temp9 INTO TABLE temp8.
    t_column = temp8.

    lv_months = ``.
    DO 12 TIMES.
      lv_field = |M{ sy-index WIDTH = 2 ALIGN = RIGHT PAD = `0` }|.
      CLEAR temp10.
      temp10-field = lv_field.
      CASE sy-index.
        WHEN 1.
          temp13 = `Jan`.
        WHEN 2.
          temp13 = `Feb`.
        WHEN 3.
          temp13 = `Mar`.
        WHEN 4.
          temp13 = `Apr`.
        WHEN 5.
          temp13 = `May`.
        WHEN 6.
          temp13 = `Jun`.
        WHEN 7.
          temp13 = `Jul`.
        WHEN 8.
          temp13 = `Aug`.
        WHEN 9.
          temp13 = `Sep`.
        WHEN 10.
          temp13 = `Oct`.
        WHEN 11.
          temp13 = `Nov`.
        WHEN OTHERS.
          temp13 = `Dec`.
      ENDCASE.
      temp10-title = temp13.
      temp10-type = /z2ui5/cl_cci_data_grid=>cs_type-number.
      temp10-editable = abap_true.
      temp10-decimals = 0.
      temp10-width = `90`.
      temp10-calc = /z2ui5/cl_cci_data_grid=>cs_calc-sum.
      INSERT temp10 INTO TABLE t_column.
      IF lv_months IS INITIAL.
        temp11 = lv_field.
      ELSE.
        temp11 = |{ lv_months },{ lv_field }|.
      ENDIF.
      lv_months = temp11.
    ENDDO.

    CLEAR temp12.
    temp12-field = `TOTAL`.
    temp12-title = `Year`.
    temp12-decimals = 0.
    temp12-width = `110`.
    temp12-calc = /z2ui5/cl_cci_data_grid=>cs_calc-sum.
    temp12-sum_of = lv_months.
    INSERT temp12 INTO TABLE t_column.

  ENDMETHOD.

  METHOD plan_init.

    TYPES:
      BEGIN OF ty_s_centre,
        kostl TYPE string,
        ktext TYPE string,
        dept  TYPE string,
        base  TYPE i,
      END OF ty_s_centre.
    DATA lt_centre TYPE STANDARD TABLE OF ty_s_centre WITH DEFAULT KEY.

    DATA temp13 LIKE lt_centre.
    DATA temp14 LIKE LINE OF temp13.
    DATA ls_centre LIKE LINE OF lt_centre.
      DATA temp15 TYPE ty_s_plan.
      DATA ls_plan LIKE temp15.
    CLEAR temp13.
    temp14-kostl = `1000`.
    temp14-ktext = `Sales North`.
    temp14-dept = `Sales`.
    temp14-base = 42000.
    INSERT temp14 INTO TABLE temp13.
    temp14-kostl = `1010`.
    temp14-ktext = `Sales South`.
    temp14-dept = `Sales`.
    temp14-base = 38500.
    INSERT temp14 INTO TABLE temp13.
    temp14-kostl = `1020`.
    temp14-ktext = `Key accounts`.
    temp14-dept = `Sales`.
    temp14-base = 21000.
    INSERT temp14 INTO TABLE temp13.
    temp14-kostl = `2000`.
    temp14-ktext = `Assembly`.
    temp14-dept = `Production`.
    temp14-base = 96000.
    INSERT temp14 INTO TABLE temp13.
    temp14-kostl = `2010`.
    temp14-ktext = `Paint shop`.
    temp14-dept = `Production`.
    temp14-base = 54000.
    INSERT temp14 INTO TABLE temp13.
    temp14-kostl = `2020`.
    temp14-ktext = `Maintenance`.
    temp14-dept = `Production`.
    temp14-base = 31000.
    INSERT temp14 INTO TABLE temp13.
    temp14-kostl = `3000`.
    temp14-ktext = `Finance`.
    temp14-dept = `Administration`.
    temp14-base = 27500.
    INSERT temp14 INTO TABLE temp13.
    temp14-kostl = `3010`.
    temp14-ktext = `IT services`.
    temp14-dept = `Administration`.
    temp14-base = 44000.
    INSERT temp14 INTO TABLE temp13.
    lt_centre = temp13.

    CLEAR t_plan.
    LOOP AT lt_centre INTO ls_centre.
      CLEAR temp15.
      temp15-kostl = ls_centre-kostl.
      temp15-ktext = ls_centre-ktext.
      temp15-dept = ls_centre-dept.
      temp15-m01 = month( base = ls_centre-base month = 1 ).
      temp15-m02 = month( base = ls_centre-base month = 2 ).
      temp15-m03 = month( base = ls_centre-base month = 3 ).
      temp15-m04 = month( base = ls_centre-base month = 4 ).
      temp15-m05 = month( base = ls_centre-base month = 5 ).
      temp15-m06 = month( base = ls_centre-base month = 6 ).
      temp15-m07 = month( base = ls_centre-base month = 7 ).
      temp15-m08 = month( base = ls_centre-base month = 8 ).
      temp15-m09 = month( base = ls_centre-base month = 9 ).
      temp15-m10 = month( base = ls_centre-base month = 10 ).
      temp15-m11 = month( base = ls_centre-base month = 11 ).
      temp15-m12 = month( base = ls_centre-base month = 12 ).
      ls_plan = temp15.
      ls_plan-total = ls_plan-m01 + ls_plan-m02 + ls_plan-m03 + ls_plan-m04 + ls_plan-m05 + ls_plan-m06
                    + ls_plan-m07 + ls_plan-m08 + ls_plan-m09 + ls_plan-m10 + ls_plan-m11 + ls_plan-m12.
      INSERT ls_plan INTO TABLE t_plan.
    ENDLOOP.

    info = `Click a cell and type, or paste a block copied from Excel with Ctrl+V - longer than the rows below, it adds cost centres. Ctrl+Z undoes.`.
    total = total_text( ).

  ENDMETHOD.

  METHOD month.

    " a season: more in spring and autumn, less in summer and December
    DATA temp16 TYPE i.
    DATA lv_factor LIKE temp16.
    CASE month.
      WHEN 7 OR 8.
        temp16 = 85.
      WHEN 12.
        temp16 = 80.
      WHEN 3 OR 4 OR 9 OR 10.
        temp16 = 110.
      WHEN OTHERS.
        temp16 = 100.
    ENDCASE.
    lv_factor = temp16.
    " in whole hundreds
    result = base * lv_factor DIV 10000 * 100.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp17 TYPE string_table.
    DATA table TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA columns TYPE REF TO /z2ui5/cl_ui5_view_builder.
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
                  v = `abap2UI5 - DataGrid` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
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

    CLEAR temp17.
    INSERT `${$parameters>/count}` INTO TABLE temp17.
    INSERT `${$parameters>/fields}` INTO TABLE temp17.
    INSERT `${$parameters>/added}` INTO TABLE temp17.
    INSERT `${$parameters>/action}` INTO TABLE temp17.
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
                                          t_arg = temp17 )
        selectionchange = client->_event( val = `SELECT`
                                          arg = `${$parameters>/rows}` )
        rowpress        = client->_event( val = `ROW`
                                          arg = `${$parameters>/row}` ) ).

    table = box->ele( `Table`
                      )->a( n = `items`
                            v = client->_bind( t_log )
                      )->a( n = `headerText`
                            v = `Changed cells, newest first`
                      )->a( n = `noDataText`
                            v = `Nothing changed yet`
                      )->a( n = `class`
                            v = `sapUiSmallMarginTop` ).

    columns = table->ele( `columns` ).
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
