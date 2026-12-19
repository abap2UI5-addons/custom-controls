"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Gantt</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Gantt custom control: the view builder
"! that emits its XML element, the types of a task and a row, and the
"! conversion of a date and a time into the text the control reads and back.
"!
"! Bars on a time axis: production orders on the work centres that make
"! them, trucks at the doors of a dock in slots of an hour, the steps of a
"! project. Every row of the task table is a bar with a start, an end, a
"! progress, a state and the keys of the tasks it depends on; with a row
"! table the bars are drawn on the line of their row, several on one line.
"! The user clicks a bar, drags it to another time or stretches it, and drags
"! its progress; each raises a normal abap2UI5 event, and the new start, end
"! and progress are written back into the bound table.
"!
"! A date travels as text: `2026-12-04`, or with a time `2026-12-04 06:30` -
"! date( ) and datetime( ) write it, to_date( ) and to_time( ) read it back.
"! A row keeps the shape it came in: a bar that is moved gets a start and an
"! end of the same shape. An end without a time is the whole of that day, an
"! end with a time the moment the task ends.
"!
"! The JavaScript draws with frappe-gantt, shipped with this repository as
"! classes under src/01 and served by the abap2UI5 core.
CLASS /z2ui5/cl_cci_gantt DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_task-state: the semantic colours of the UI5 theme
      BEGIN OF cs_state,
        none        TYPE string VALUE ``,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    CONSTANTS:
      "! Values of the parameter viewmode: the width of a column
      BEGIN OF cs_view_mode,
        hour        TYPE string VALUE `Hour`,
        quarter_day TYPE string VALUE `Quarter Day`,
        half_day    TYPE string VALUE `Half Day`,
        day         TYPE string VALUE `Day`,
        week        TYPE string VALUE `Week`,
        month       TYPE string VALUE `Month`,
      END OF cs_view_mode.

    TYPES:
      "! One bar.
      BEGIN OF ty_s_task,
        "! unique in the table; what the events name the task by
        key       TYPE string,
        "! key of the row (ty_s_row) the bar is drawn on - with a row table
        row       TYPE string,
        "! the text on the bar
        name      TYPE string,
        "! date( ) or datetime( ) - written back when the bar is moved
        start     TYPE string,
        "! date( ) or datetime( ) - written back when the bar is moved
        end       TYPE string,
        "! 0 to 100 - written back when the progress is dragged
        progress  TYPE i,
        "! a value of cs_state - the colour of the bar
        state     TYPE string,
        "! any CSS colour; overrides the colour of the state
        color     TYPE string,
        "! CSS class names of the bar, for a stylesheet of the app's
        css_class TYPE string,
        "! comma separated keys of the tasks this one follows - an arrow
        "! from each of them
        depends   TYPE string,
      END OF ty_s_task.
    TYPES ty_t_task TYPE STANDARD TABLE OF ty_s_task WITH DEFAULT KEY.

    TYPES:
      "! One line of the chart: a work centre, a door, a resource.
      BEGIN OF ty_s_row,
        key  TYPE string,
        "! the name in the column on the left
        text TYPE string,
        "! a second, smaller line under it
        info TYPE string,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Gantt/&gt; into an existing view.
    "!
    "! Boolean parameters take `true` / `false` - pass an ABAP flag through
    "! z2ui5_cl_cci=>bool( ).
    "!
    "! @parameter view             | the builder positioned at the parent element
    "! @parameter tasks            | bind of a ty_t_task table - client-&gt;_bind( )
    "!                               is two-way, moves are written back
    "! @parameter rows             | bind of a ty_t_row table; without it
    "!                               every task is a line of its own
    "! @parameter viewmode         | a value of cs_view_mode, default Day
    "! @parameter editable         | bars can be moved and stretched, default true
    "! @parameter progresseditable | the progress can be dragged, default false
    "! @parameter popup            | a click on a bar opens a popup with its
    "!                               dates, default true
    "! @parameter scrollto         | `start` (the first task, default),
    "!                               `today` or a date( ) / datetime( )
    "! @parameter snapat           | the step a drag snaps to: 1h, 6h, 1d -
    "!                               default an hour in the views of hours,
    "!                               else a day
    "! @parameter barheight        | the height of a bar in pixels, default 26
    "! @parameter columnwidth      | the width of a column in pixels; default
    "!                               the view mode's own
    "! @parameter rowheaderwidth   | CSS width of the column of the row
    "!                               names, default 12rem
    "! @parameter language         | the language of the axis (de, en ...);
    "!                               default the page's
    "! @parameter width            | CSS width, default 100%
    "! @parameter taskpress        | client->_event( ... ) on a click on a
    "!                               bar; parameter key
    "! @parameter datechange       | client->_event( ... ) when a bar was moved
    "!                               or stretched; parameters key, start, end
    "! @parameter progresschange   | client->_event( ... ) when the progress
    "!                               was dragged; parameters key, progress
    "! @parameter result           | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view             TYPE REF TO /z2ui5/cl_ui5_view_builder
        tasks            TYPE string
        rows             TYPE string OPTIONAL
        viewmode         TYPE string OPTIONAL
        editable         TYPE string OPTIONAL
        progresseditable TYPE string OPTIONAL
        popup            TYPE string OPTIONAL
        scrollto         TYPE string OPTIONAL
        snapat           TYPE string OPTIONAL
        barheight        TYPE string OPTIONAL
        columnwidth      TYPE string OPTIONAL
        rowheaderwidth   TYPE string OPTIONAL
        language         TYPE string OPTIONAL
        width            TYPE string OPTIONAL
        taskpress        TYPE string OPTIONAL
        datechange       TYPE string OPTIONAL
        progresschange   TYPE string OPTIONAL
      RETURNING
        VALUE(result)    TYPE REF TO /z2ui5/cl_ui5_view_builder.

    "! A date as the control reads it: `2026-12-04`.
    "!
    "! @parameter val    | the date
    "! @parameter result | YYYY-MM-DD
    CLASS-METHODS date
      IMPORTING
        val           TYPE d
      RETURNING
        VALUE(result) TYPE string.

    "! A date and a time as the control reads them: `2026-12-04 06:30`. The
    "! seconds are left out - the chart shows minutes.
    "!
    "! @parameter date   | the date
    "! @parameter time   | the time
    "! @parameter result | YYYY-MM-DD HH:MM
    CLASS-METHODS datetime
      IMPORTING
        date          TYPE d
        time          TYPE t
      RETURNING
        VALUE(result) TYPE string.

    "! The date of a start or an end the control wrote back - `2026-12-04`,
    "! `2026-12-04 06:30` or compact `20261204063000`. Initial for anything
    "! else.
    "!
    "! @parameter val    | the text of the control
    "! @parameter result | the date
    CLASS-METHODS to_date
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE d.

    "! The time of a start or an end the control wrote back; initial
    "! (midnight) when it has none.
    "!
    "! @parameter val    | the text of the control
    "! @parameter result | the time
    CLASS-METHODS to_time
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE t.

  PROTECTED SECTION.
  PRIVATE SECTION.

    "! the digits of a text, in their order
    CLASS-METHODS digits
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS /z2ui5/cl_cci_gantt IMPLEMENTATION.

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
    DATA temp16 LIKE LINE OF temp1.
    DATA temp17 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |tasks={ tasks }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |rows={ rows }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |viewMode={ viewmode }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |editable={ editable }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |progressEditable={ progresseditable }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |popup={ popup }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |scrollTo={ scrollto }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |snapAt={ snapat }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |barHeight={ barheight }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |columnWidth={ columnwidth }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |rowHeaderWidth={ rowheaderwidth }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |language={ language }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |width={ width }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |taskPress={ taskpress }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |dateChange={ datechange }|.
    INSERT temp16 INTO TABLE temp1.
    temp17 = |progressChange={ progresschange }|.
    INSERT temp17 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Gantt`
                                a    = temp1 ).

  ENDMETHOD.

  METHOD date.

    result = |{ val(4) }-{ val+4(2) }-{ val+6(2) }|.

  ENDMETHOD.

  METHOD datetime.

    result = |{ date(4) }-{ date+4(2) }-{ date+6(2) } { time(2) }:{ time+2(2) }|.

  ENDMETHOD.

  METHOD digits.

    DATA lv_offset TYPE i.
    DATA lv_length TYPE i.
      DATA lv_char TYPE string.
    lv_length = strlen( val ).
    WHILE lv_length > lv_offset.
      lv_char = substring( val = val
                                 off = lv_offset
                                 len = 1 ).
      IF lv_char CO `0123456789`.
        result = result && lv_char.
      ENDIF.
      lv_offset = lv_offset + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD to_date.

    DATA lv_digits TYPE string.
    lv_digits = digits( val ).
    IF strlen( lv_digits ) < 8.
      RETURN.
    ENDIF.
    result = lv_digits(8).

  ENDMETHOD.

  METHOD to_time.

    DATA lv_digits TYPE string.
    DATA lv_time TYPE string.
    lv_digits = digits( val ).
    IF strlen( lv_digits ) < 12.
      RETURN.
    ENDIF.
    lv_time = substring( val = lv_digits
                               off = 8 ) && `000000`.
    result = lv_time(6).

  ENDMETHOD.

ENDCLASS.
