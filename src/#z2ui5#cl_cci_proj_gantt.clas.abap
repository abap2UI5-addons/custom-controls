"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ProjectGantt</p>
"!
"! The ABAP half of the z2ui5_cci.cc.ProjectGantt custom control: the view
"! builder that emits its XML element and the types of a task, a link and a
"! grid column.
"!
"! A project plan: the tasks in a tree on the left - phases as summary tasks
"! (type project) that take their dates from the tasks below them, tasks,
"! milestones - their bars on a time axis on the right, and the links
"! between them: finish-to-start, start-to-start, finish-to-finish,
"! start-to-finish. The user drags a bar, stretches it, drags its progress,
"! draws a link or deletes one; each raises a normal abap2UI5 event, and the
"! bound tables hold the new dates, progress and links. There is no editor
"! dialog - what a task is called and holds is changed in ABAP.
"!
"! A date travels as text in the shape of the Gantt: `2026-12-04`, or with a
"! time `2026-12-04 06:30` - z2ui5_cl_cci_gantt=>date( ) and datetime( )
"! write it, to_date( ) and to_time( ) read it back. A row keeps the shape it
"! came in: a task with an end gets an end back, one with a duration in days
"! a duration. An end without a time is the whole of that day.
"!
"! The JavaScript draws with dhtmlxGantt, Community Edition (MIT), shipped
"! with this repository as classes under src/01 and served by the abap2UI5
"! core. Critical path, auto-scheduling, resources and baselines are part of
"! its PRO edition and not available.
CLASS /z2ui5/cl_cci_proj_gantt DEFINITION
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
      "! Values of ty_s_task-type
      BEGIN OF cs_type,
        task      TYPE string VALUE `task`,
        "! a summary task: its bar spans the tasks below it
        project   TYPE string VALUE `project`,
        "! a point in time: a start, no end
        milestone TYPE string VALUE `milestone`,
      END OF cs_type.

    CONSTANTS:
      "! Values of ty_s_link-type
      BEGIN OF cs_link,
        finish_to_start  TYPE string VALUE `FS`,
        start_to_start   TYPE string VALUE `SS`,
        finish_to_finish TYPE string VALUE `FF`,
        start_to_finish  TYPE string VALUE `SF`,
      END OF cs_link.

    CONSTANTS:
      "! Values of the parameter scale: the unit of a column
      BEGIN OF cs_scale,
        day     TYPE string VALUE `day`,
        week    TYPE string VALUE `week`,
        month   TYPE string VALUE `month`,
        quarter TYPE string VALUE `quarter`,
      END OF cs_scale.

    CONSTANTS:
      "! Values of ty_s_column-name
      BEGIN OF cs_column,
        text     TYPE string VALUE `text`,
        start    TYPE string VALUE `start`,
        end      TYPE string VALUE `end`,
        duration TYPE string VALUE `duration`,
        progress TYPE string VALUE `progress`,
      END OF cs_column.

    TYPES:
      "! One task, summary task or milestone.
      BEGIN OF ty_s_task,
        "! unique in the table; what the events and links name it by
        id       TYPE string,
        "! id of the summary task it belongs to
        parent   TYPE string,
        "! the name in the grid and on the bar
        text     TYPE string,
        "! z2ui5_cl_cci_gantt=>date( ) or datetime( ) - written back
        start    TYPE string,
        "! z2ui5_cl_cci_gantt=>date( ) or datetime( ) - written back; empty:
        "! the end follows from duration
        end      TYPE string,
        "! days, when end is empty - written back
        duration TYPE i,
        "! 0 to 100 - written back
        progress TYPE i,
        "! a value of cs_type, default task
        type     TYPE string,
        "! a summary task is drawn closed - written back when the user
        "! opens or closes it
        closed   TYPE abap_bool,
        "! a value of cs_state - the colour of the bar
        state    TYPE string,
        "! any CSS colour; overrides the colour of the state
        color    TYPE string,
        "! cannot be dragged
        readonly TYPE abap_bool,
      END OF ty_s_task.
    TYPES ty_t_task TYPE STANDARD TABLE OF ty_s_task WITH DEFAULT KEY.

    TYPES:
      "! One dependency between two tasks.
      BEGIN OF ty_s_link,
        "! unique in the table; a link the user draws gets SOURCE-TARGET
        id     TYPE string,
        "! id of the task the link starts at
        source TYPE string,
        "! id of the task the link ends at
        target TYPE string,
        "! a value of cs_link, default FS
        type   TYPE string,
      END OF ty_s_link.
    TYPES ty_t_link TYPE STANDARD TABLE OF ty_s_link WITH DEFAULT KEY.

    TYPES:
      "! One column of the grid.
      BEGIN OF ty_s_column,
        "! a value of cs_column
        name  TYPE string,
        "! the header; default the one of the language
        title TYPE string,
        "! in pixels; default the column's own
        width TYPE i,
        "! left, center or right
        align TYPE string,
      END OF ty_s_column.
    TYPES ty_t_column TYPE STANDARD TABLE OF ty_s_column WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:ProjectGantt/&gt; into an existing view.
    "!
    "! Boolean parameters take `true` / `false` - pass an ABAP flag through
    "! z2ui5_cl_cci=>bool( ).
    "!
    "! @parameter view          | the builder positioned at the parent element
    "! @parameter tasks         | bind of a ty_t_task table - two-way, to read
    "!                            changes back
    "! @parameter links         | bind of a ty_t_link table - two-way, for
    "!                            new and deleted links
    "! @parameter columns       | bind of a ty_t_column table; default text,
    "!                            start and duration
    "! @parameter scale         | a value of cs_scale, default day
    "! @parameter progressscale | 100: progress in percent (default); 1: a
    "!                            share from 0 to 1, in a table of the app's
    "! @parameter editable      | bars can be dragged and linked, default true
    "! @parameter todaymarker   | the column of today tinted, default true
    "! @parameter locale        | de, en ...; default the language of UI5
    "! @parameter gridwidth     | the width of the grid in pixels; default
    "!                            the sum of its columns
    "! @parameter height        | CSS height; default as high as its rows
    "! @parameter width         | CSS width, default 100%
    "! @parameter taskpress     | client->_event( ... ) on a click on a task;
    "!                            parameter id
    "! @parameter taskchange    | client->_event( ... ) when a bar was dragged,
    "!                            stretched or its progress dragged;
    "!                            parameters id, start, end, progress
    "! @parameter linkadd       | client->_event( ... ) when the user drew a
    "!                            link; parameters id, source, target, type
    "! @parameter linkdelete    | client->_event( ... ) when the user deleted
    "!                            a link; parameter id
    "! @parameter result        | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        tasks         TYPE string
        links         TYPE string OPTIONAL
        columns       TYPE string OPTIONAL
        scale         TYPE string OPTIONAL
        progressscale TYPE string OPTIONAL
        editable      TYPE string OPTIONAL
        todaymarker   TYPE string OPTIONAL
        locale        TYPE string OPTIONAL
        gridwidth     TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        taskpress     TYPE string OPTIONAL
        taskchange    TYPE string OPTIONAL
        linkadd       TYPE string OPTIONAL
        linkdelete    TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_proj_gantt IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |tasks={ tasks }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |links={ links }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |columns={ columns }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |scale={ scale }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |progressScale={ progressscale }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |editable={ editable }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |todayMarker={ todaymarker }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |locale={ locale }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |gridWidth={ gridwidth }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |height={ height }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |width={ width }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |taskPress={ taskpress }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |taskChange={ taskchange }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |linkAdd={ linkadd }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |linkDelete={ linkdelete }|.
    INSERT temp16 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `ProjectGantt`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
