"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ProjectGantt demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_41</em>
"!
"! A small IT rollout: three phases as summary tasks - preparation, pilot,
"! rollout - with their tasks, finish-to-start links between them and two
"! milestones, the pilot sign-off and the go-live. A phase has no dates of
"! its own; its bar spans its tasks.
"!
"! <ul><li>Drag a bar to another day, stretch it or drag its progress:
"! the row in ABAP holds the new start, end or duration and progress, and
"! the change is listed below the chart.</li>
"! <li>Draw a link from the end of a bar to the start of another, or
"! double-click a link to delete it: the link table follows, and that is
"! listed too.</li>
"! <li>Day, week and month are switched in the browser - the buttons and the
"! chart are bound to the same field.</li></ul>
"!
"! The critical path and auto-scheduling are part of dhtmlxGantt PRO and not
"! shown. The tasks are made up; the dates start this week.
CLASS /z2ui5/cl_cci_sample_41 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_log,
        title       TYPE string,
        description TYPE string,
      END OF ty_s_log.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_task   TYPE /z2ui5/cl_cci_proj_gantt=>ty_t_task.
    DATA t_link   TYPE /z2ui5/cl_cci_proj_gantt=>ty_t_link.
    DATA t_column TYPE /z2ui5/cl_cci_proj_gantt=>ty_t_column.
    DATA t_log    TYPE STANDARD TABLE OF ty_s_log WITH DEFAULT KEY.
    DATA scale    TYPE string.
    DATA info     TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS plan.
    "! a line on top of the list of changes
    METHODS add_log
      IMPORTING
        title       TYPE string
        description TYPE string.
    "! the text of a task
    METHODS task_text
      IMPORTING
        id            TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_41 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      plan( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE /z2ui5/cl_cci_proj_gantt=>ty_s_task.
        DATA temp2 TYPE /z2ui5/cl_cci_proj_gantt=>ty_s_task.
        DATA ls_task LIKE temp1.
        DATA lv_id TYPE string.
        DATA temp3 TYPE /z2ui5/cl_cci_proj_gantt=>ty_s_task.
        DATA temp4 TYPE /z2ui5/cl_cci_proj_gantt=>ty_s_task.
        DATA lv_start TYPE d.
        DATA lv_text TYPE string.

    CASE client->get( )-event.

      WHEN `TASK`.
        CLEAR temp1.
        READ TABLE t_task INTO temp2 WITH KEY id = client->get_event_arg( ).
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_task = temp1.
        info = |{ ls_task-text }: { ls_task-start }, { ls_task-progress } % done.|.

      WHEN `CHANGED`.
        " the table holds the new dates and progress already - the event
        " says which task changed and how
        lv_id = client->get_event_arg( ).
        CLEAR temp3.
        READ TABLE t_task INTO temp4 WITH KEY id = lv_id.
        IF sy-subrc = 0.
          temp3 = temp4.
        ENDIF.
        ls_task = temp3.
        lv_start = /z2ui5/cl_cci_gantt=>to_date( ls_task-start ).
        lv_text = |starts { lv_start DATE = ISO }, ends { client->get_event_arg( 3 ) }|.
        IF ls_task-end IS INITIAL AND ls_task-type <> /z2ui5/cl_cci_proj_gantt=>cs_type-milestone.
          lv_text = |{ lv_text } ({ ls_task-duration } days)|.
        ENDIF.
        add_log( title       = |{ ls_task-text } changed|
                 description = |{ lv_text }, { ls_task-progress } % done| ).

      WHEN `LINK_ADDED`.
        add_log( title       = |Link { client->get_event_arg( ) } added|
                 description = |{ task_text( client->get_event_arg( 2 ) ) } -> { task_text( client->get_event_arg( 3 ) ) }, { client->get_event_arg( 4 ) }| ).

      WHEN `LINK_DELETED`.
        add_log( title       = |Link { client->get_event_arg( ) } deleted|
                 description = |{ lines( t_link ) } links left| ).

    ENDCASE.

  ENDMETHOD.

  METHOD add_log.

    DATA temp5 TYPE /z2ui5/cl_cci_sample_41=>ty_s_log.
    CLEAR temp5.
    temp5-title = title.
    temp5-description = description.
    INSERT temp5 INTO t_log INDEX 1.
    info = |{ title }: { description }.|.

  ENDMETHOD.

  METHOD task_text.

    DATA temp6 TYPE string.
    DATA temp7 TYPE /z2ui5/cl_cci_proj_gantt=>ty_s_task.
    CLEAR temp6.
    READ TABLE t_task INTO temp7 WITH KEY id = id.
    IF sy-subrc = 0.
      temp6 = temp7-text.
    ENDIF.
    result = temp6.
    IF result IS INITIAL.
      result = id.
    ENDIF.

  ENDMETHOD.

  METHOD plan.
    DATA temp8 TYPE d.
    DATA temp1 TYPE d.
    DATA lv_monday LIKE temp8.
    DATA temp9 TYPE /z2ui5/cl_cci_proj_gantt=>ty_t_task.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp2 TYPE d.
    DATA temp3 TYPE d.
    DATA temp4 TYPE d.
    DATA temp5 TYPE d.
    DATA temp6 TYPE d.
    DATA temp7 TYPE d.
    DATA temp15 TYPE d.
    DATA temp16 TYPE d.
    DATA temp17 TYPE d.
    DATA temp18 TYPE d.
    DATA temp11 TYPE /z2ui5/cl_cci_proj_gantt=>ty_t_link.
    DATA temp12 LIKE LINE OF temp11.
    DATA temp13 TYPE /z2ui5/cl_cci_proj_gantt=>ty_t_column.
    DATA temp14 LIKE LINE OF temp13.

    scale = /z2ui5/cl_cci_proj_gantt=>cs_scale-day.
    info = `Drag a bar, stretch it, drag its progress or draw a link.`.

    " the Monday of this week: 1900-01-01 was a Monday
    temp1 = '19000101'.
    temp8 = sy-datum - ( ( sy-datum - temp1 ) MOD 7 ).
    lv_monday = temp8.

    " the phases have no dates: their bars span their tasks
    CLEAR temp9.
    CLEAR temp10.
    temp10-id = `P1`.
    temp10-text = `Preparation`.
    temp10-type = /z2ui5/cl_cci_proj_gantt=>cs_type-project.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `T11`.
    temp10-parent = `P1`.
    temp10-text = `Inventory of devices`.
    temp10-duration = 3.
    temp10-progress = 100.
    temp10-start = /z2ui5/cl_cci_gantt=>date( lv_monday ).
    temp10-state = /z2ui5/cl_cci_proj_gantt=>cs_state-success.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `T12`.
    temp10-parent = `P1`.
    temp10-text = `Build the client image`.
    temp10-duration = 4.
    temp10-progress = 60.
    temp2 = lv_monday + 3.
    temp10-start = /z2ui5/cl_cci_gantt=>date( temp2 ).
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `P2`.
    temp10-text = `Pilot`.
    temp10-type = /z2ui5/cl_cci_proj_gantt=>cs_type-project.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `T21`.
    temp10-parent = `P2`.
    temp10-text = `Pilot rollout, 20 users`.
    temp10-duration = 3.
    temp3 = lv_monday + 7.
    temp10-start = /z2ui5/cl_cci_gantt=>date( temp3 ).
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `T22`.
    temp10-parent = `P2`.
    temp10-text = `Collect feedback`.
    temp10-duration = 2.
    temp4 = lv_monday + 10.
    temp10-start = /z2ui5/cl_cci_gantt=>date( temp4 ).
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `M1`.
    temp10-parent = `P2`.
    temp10-text = `Pilot sign-off`.
    temp10-type = /z2ui5/cl_cci_proj_gantt=>cs_type-milestone.
    temp5 = lv_monday + 14.
    temp10-start = /z2ui5/cl_cci_gantt=>date( temp5 ).
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `P3`.
    temp10-text = `Rollout`.
    temp10-type = /z2ui5/cl_cci_proj_gantt=>cs_type-project.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `T31`.
    temp10-parent = `P3`.
    temp10-text = `Wave 1 - head office`.
    temp6 = lv_monday + 14.
    temp10-start = /z2ui5/cl_cci_gantt=>date( temp6 ).
    temp7 = lv_monday + 17.
    temp10-end = /z2ui5/cl_cci_gantt=>date( temp7 ).
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `T32`.
    temp10-parent = `P3`.
    temp10-text = `Wave 2 - plants`.
    temp15 = lv_monday + 21.
    temp10-start = /z2ui5/cl_cci_gantt=>date( temp15 ).
    temp16 = lv_monday + 25.
    temp10-end = /z2ui5/cl_cci_gantt=>date( temp16 ).
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `T33`.
    temp10-parent = `P3`.
    temp10-text = `User training`.
    temp10-duration = 3.
    temp17 = lv_monday + 14.
    temp10-start = /z2ui5/cl_cci_gantt=>date( temp17 ).
    temp10-state = /z2ui5/cl_cci_proj_gantt=>cs_state-warning.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-id = `M2`.
    temp10-parent = `P3`.
    temp10-text = `Go-live`.
    temp10-type = /z2ui5/cl_cci_proj_gantt=>cs_type-milestone.
    temp18 = lv_monday + 28.
    temp10-start = /z2ui5/cl_cci_gantt=>date( temp18 ).
    temp10-state = /z2ui5/cl_cci_proj_gantt=>cs_state-error.
    INSERT temp10 INTO TABLE temp9.
    t_task = temp9.

    CLEAR temp11.
    temp12-id = `L1`.
    temp12-source = `T11`.
    temp12-target = `T12`.
    temp12-type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start.
    INSERT temp12 INTO TABLE temp11.
    temp12-id = `L2`.
    temp12-source = `T12`.
    temp12-target = `T21`.
    temp12-type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start.
    INSERT temp12 INTO TABLE temp11.
    temp12-id = `L3`.
    temp12-source = `T21`.
    temp12-target = `T22`.
    temp12-type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start.
    INSERT temp12 INTO TABLE temp11.
    temp12-id = `L4`.
    temp12-source = `T22`.
    temp12-target = `M1`.
    temp12-type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start.
    INSERT temp12 INTO TABLE temp11.
    temp12-id = `L5`.
    temp12-source = `M1`.
    temp12-target = `T31`.
    temp12-type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start.
    INSERT temp12 INTO TABLE temp11.
    temp12-id = `L6`.
    temp12-source = `T31`.
    temp12-target = `T33`.
    temp12-type = /z2ui5/cl_cci_proj_gantt=>cs_link-start_to_start.
    INSERT temp12 INTO TABLE temp11.
    temp12-id = `L7`.
    temp12-source = `T31`.
    temp12-target = `T32`.
    temp12-type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start.
    INSERT temp12 INTO TABLE temp11.
    temp12-id = `L8`.
    temp12-source = `T32`.
    temp12-target = `M2`.
    temp12-type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start.
    INSERT temp12 INTO TABLE temp11.
    t_link = temp11.

    CLEAR temp13.
    CLEAR temp14.
    temp14-name = /z2ui5/cl_cci_proj_gantt=>cs_column-text.
    temp14-width = 220.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-name = /z2ui5/cl_cci_proj_gantt=>cs_column-start.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-name = /z2ui5/cl_cci_proj_gantt=>cs_column-duration.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-name = /z2ui5/cl_cci_proj_gantt=>cs_column-progress.
    temp14-title = `Done`.
    INSERT temp14 INTO TABLE temp13.
    t_column = temp13.

    CLEAR t_log.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp15 TYPE string_table.
    DATA temp19 TYPE string_table.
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
                  v = `abap2UI5 - ProjectGantt` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    " bound to the same field as the chart's scale: the chart follows the
    " buttons in the browser, without a roundtrip
    box->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( scale )
        )->a( n = `class`
              v = `sapUiSmallMarginBottom`

        )->ele( `items`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_proj_gantt=>cs_scale-day
                )->a( n = `text`
                      v = `Days`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_proj_gantt=>cs_scale-week
                )->a( n = `text`
                      v = `Weeks`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = /z2ui5/cl_cci_proj_gantt=>cs_scale-month
                )->a( n = `text`
                      v = `Months` ).

    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    CLEAR temp15.
    INSERT `${$parameters>/id}` INTO TABLE temp15.
    INSERT `${$parameters>/start}` INTO TABLE temp15.
    INSERT `${$parameters>/end}` INTO TABLE temp15.
    INSERT `${$parameters>/progress}` INTO TABLE temp15.
    CLEAR temp19.
    INSERT `${$parameters>/id}` INTO TABLE temp19.
    INSERT `${$parameters>/source}` INTO TABLE temp19.
    INSERT `${$parameters>/target}` INTO TABLE temp19.
    INSERT `${$parameters>/type}` INTO TABLE temp19.
    /z2ui5/cl_cci_proj_gantt=>render(
        view       = box
        tasks      = client->_bind( t_task )
        links      = client->_bind( t_link )
        columns    = client->_bind( t_column )
        scale      = client->_bind( scale )
        taskpress  = client->_event( val = `TASK`
                                     arg = `${$parameters>/id}` )
        taskchange = client->_event( val   = `CHANGED`
                                     t_arg = temp15 )
        linkadd    = client->_event( val   = `LINK_ADDED`
                                     t_arg = temp19 )
        linkdelete = client->_event( val = `LINK_DELETED`
                                     arg = `${$parameters>/id}` ) ).

    box->ele( `List`
        )->a( n = `headerText`
              v = `Changes`
        )->a( n = `noDataText`
              v = `Nothing changed yet`
        )->a( n = `class`
              v = `sapUiSmallMarginTop`
        )->a( n = `items`
              v = client->_bind( t_log )
        )->ele( `items`
            )->tag( `StandardListItem`
                )->a( n = `title`
                      v = `{TITLE}`
                )->a( n = `description`
                      v = `{DESCRIPTION}` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
