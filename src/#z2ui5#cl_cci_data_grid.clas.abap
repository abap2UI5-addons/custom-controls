"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - DataGrid</p>
"!
"! The ABAP half of the z2ui5_cci.cc.DataGrid custom control: the view
"! builder that emits its XML element, and the types of a column and of a
"! changed cell.
"!
"! A grid of cells to type into and to paste into, like a spreadsheet - for
"! mass data entry where sap.ui.table is too rigid: planning values per
"! month, a price list, quantities per plant. The app binds its own table as
"! the rows and describes the columns in a ty_t_column table: the component
"! of the row (field), a title, a type, whether it can be edited, a width, a
"! calculation under it. The user moves with the arrow keys, Tab and Enter,
"! types, deletes a range and pastes a range copied from Excel - with
"! addrows a paste longer than the rows below appends rows - and undoes the
"! last action with Ctrl+Z (Ctrl+Y does it again); every edit is written
"! into the bound rows - numbers as numbers - and raises one event per
"! action, with the cells it changed in a ty_t_change table.
"!
"! The JavaScript draws with Tabulator, shipped with this repository as
"! classes under src/01 and served by the abap2UI5 core.
CLASS /z2ui5/cl_cci_data_grid DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_column-type
      BEGIN OF cs_type,
        text    TYPE string VALUE `text`,
        number  TYPE string VALUE `number`,
        integer TYPE string VALUE `integer`,
        date    TYPE string VALUE `date`,
        boolean TYPE string VALUE `boolean`,
        select  TYPE string VALUE `select`,
      END OF cs_type.

    CONSTANTS:
      "! Values of ty_s_column-calc: what is shown under a column, and under
      "! the column of every group
      BEGIN OF cs_calc,
        none  TYPE string VALUE ``,
        sum   TYPE string VALUE `sum`,
        avg   TYPE string VALUE `avg`,
        count TYPE string VALUE `count`,
        min   TYPE string VALUE `min`,
        max   TYPE string VALUE `max`,
      END OF cs_calc.

    CONSTANTS:
      "! Values of the parameter selectionmode
      BEGIN OF cs_selection_mode,
        none   TYPE string VALUE `None`,
        single TYPE string VALUE `Single`,
        multi  TYPE string VALUE `Multi`,
      END OF cs_selection_mode.

    TYPES:
      "! One column of the grid.
      BEGIN OF ty_s_column,
        "! the component of the bound rows, in upper case - KOSTL, M01
        field         TYPE string,
        "! the header
        title         TYPE string,
        "! a value of cs_type, default text
        type          TYPE string,
        "! the user can type into it
        editable      TYPE abap_bool,
        "! 120, 120px, 8rem or 20% - default as wide as the values
        width         TYPE string,
        "! the least width, same units
        min_width     TYPE string,
        "! stays on the left when the grid scrolls sideways
        frozen        TYPE abap_bool,
        "! left, center or right - default right for numbers
        align         TYPE string,
        "! places after the decimal separator of a number, default 2
        decimals      TYPE i,
        "! the values of a select, comma separated
        options       TYPE string,
        "! a value of cs_calc
        calc          TYPE string,
        "! a field above the column that filters the rows
        header_filter TYPE abap_bool,
        "! comma separated fields this column adds up per row - worked out
        "! in the browser on every edit, never edited itself
        sum_of        TYPE string,
      END OF ty_s_column.
    TYPES ty_t_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.

    TYPES:
      "! One cell the user changed.
      BEGIN OF ty_s_change,
        "! the line of the bound table, counted from 1 like sy-tabix
        row   TYPE i,
        "! the component
        field TYPE string,
        "! the value before, as text
        old   TYPE string,
        "! the value now, as text - the row holds it in its own type
        new   TYPE string,
      END OF ty_s_change.
    TYPES ty_t_change TYPE STANDARD TABLE OF ty_s_change WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:DataGrid/&gt; into an existing view.
    "!
    "! Boolean parameters take `true` / `false` - pass an ABAP flag through
    "! z2ui5_cl_cci=>bool( ).
    "!
    "! @parameter view            | the builder positioned at the parent element
    "! @parameter columns         | bind of a ty_t_column table
    "! @parameter rows            | bind of the app's table - two-way, every
    "!                              edit is written back into it
    "! @parameter changes         | bind of a ty_t_change table: the cells the
    "!                              last action changed
    "! @parameter groupby         | a field to group the rows by; the calc of
    "!                              a column is shown per group too
    "! @parameter selectionmode   | a value of cs_selection_mode: a column of
    "!                              check boxes, default none
    "! @parameter selectedfield   | the component of the rows the check boxes
    "!                              write, default SELECTED (abap_bool)
    "! @parameter editable        | false: nothing can be edited, default true
    "! @parameter addrows         | true: a paste of more lines than there are
    "!                              rows below the selected cell appends rows
    "!                              to the bound table (initial values in the
    "!                              columns not pasted into), default false
    "! @parameter language        | the language of numbers and dates (de,
    "!                              en-US ...); default UI5's
    "! @parameter height          | CSS height, default 400px; auto: as high as
    "!                              the rows
    "! @parameter width           | CSS width, default 100%
    "! @parameter change          | client->_event( ... ) once per edit, paste,
    "!                              deletion, undo or redo; parameters count,
    "!                              fields, added (rows appended by a paste,
    "!                              negative for rows an undo dropped) and
    "!                              action (edit, paste, delete, undo, redo)
    "! @parameter selectionchange | client->_event( ... ) when a check box
    "!                              changed; parameter rows (comma separated,
    "!                              from 1)
    "! @parameter rowpress        | client->_event( ... ) on a click on the
    "!                              number of a row; parameter row (from 1)
    "! @parameter result          | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view            TYPE REF TO /z2ui5/cl_ui5_view_builder
        columns         TYPE string
        rows            TYPE string
        changes         TYPE string OPTIONAL
        groupby         TYPE string OPTIONAL
        selectionmode   TYPE string OPTIONAL
        selectedfield   TYPE string OPTIONAL
        editable        TYPE string OPTIONAL
        addrows         TYPE string OPTIONAL
        language        TYPE string OPTIONAL
        height          TYPE string OPTIONAL
        width           TYPE string OPTIONAL
        change          TYPE string OPTIONAL
        selectionchange TYPE string OPTIONAL
        rowpress        TYPE string OPTIONAL
      RETURNING
        VALUE(result)   TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_data_grid IMPLEMENTATION.

  METHOD render.

    DATA temp1 TYPE /z2ui5/cl_cci=>ty_t_attr.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    DATA temp5 LIKE LINE OF temp1.
    DATA temp6 LIKE LINE OF temp1.
    DATA temp7 LIKE LINE OF temp1.
    DATA temp8 LIKE LINE OF temp1.
    DATA temp9 LIKE LINE OF temp1.
    DATA temp10 LIKE LINE OF temp1.
    DATA temp11 LIKE LINE OF temp1.
    DATA temp12 LIKE LINE OF temp1.
    DATA temp13 LIKE LINE OF temp1.
    DATA temp14 LIKE LINE OF temp1.
    DATA temp15 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |columns={ columns }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |rows={ rows }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |changes={ changes }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |groupBy={ groupby }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |selectionMode={ selectionmode }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |selectedField={ selectedfield }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |editable={ editable }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |addRows={ addrows }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |language={ language }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |height={ height }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |width={ width }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |change={ change }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |selectionChange={ selectionchange }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |rowPress={ rowpress }|.
    INSERT temp15 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `DataGrid`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
