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
    DATA t_log    TYPE STANDARD TABLE OF ty_s_log WITH EMPTY KEY.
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

    IF client->check_on_init( ).
      plan( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `TASK`.
        DATA(ls_task) = VALUE #( t_task[ id = client->get_event_arg( ) ] OPTIONAL ).
        info = |{ ls_task-text }: { ls_task-start }, { ls_task-progress } % done.|.

      WHEN `CHANGED`.
        " the table holds the new dates and progress already - the event
        " says which task changed and how
        DATA(lv_id) = client->get_event_arg( ).
        ls_task = VALUE #( t_task[ id = lv_id ] OPTIONAL ).
        DATA(lv_start) = /z2ui5/cl_cci_gantt=>to_date( ls_task-start ).
        DATA(lv_text) = |starts { lv_start DATE = ISO }, ends { client->get_event_arg( 3 ) }|.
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

    INSERT VALUE #( title       = title
                    description = description ) INTO t_log INDEX 1.
    info = |{ title }: { description }.|.

  ENDMETHOD.

  METHOD task_text.

    result = VALUE #( t_task[ id = id ]-text OPTIONAL ).
    IF result IS INITIAL.
      result = id.
    ENDIF.

  ENDMETHOD.

  METHOD plan.

    scale = /z2ui5/cl_cci_proj_gantt=>cs_scale-day.
    info = `Drag a bar, stretch it, drag its progress or draw a link.`.

    " the Monday of this week: 1900-01-01 was a Monday
    DATA(lv_monday) = CONV d( sy-datum - ( ( sy-datum - CONV d( '19000101' ) ) MOD 7 ) ).

    " the phases have no dates: their bars span their tasks
    t_task = VALUE #(
      ( id = `P1` text = `Preparation` type = /z2ui5/cl_cci_proj_gantt=>cs_type-project )
      ( id = `T11` parent = `P1` text = `Inventory of devices` duration = 3 progress = 100
        start = /z2ui5/cl_cci_gantt=>date( lv_monday ) state = /z2ui5/cl_cci_proj_gantt=>cs_state-success )
      ( id = `T12` parent = `P1` text = `Build the client image` duration = 4 progress = 60
        start = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 3 ) ) )
      ( id = `P2` text = `Pilot` type = /z2ui5/cl_cci_proj_gantt=>cs_type-project )
      ( id = `T21` parent = `P2` text = `Pilot rollout, 20 users` duration = 3
        start = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 7 ) ) )
      ( id = `T22` parent = `P2` text = `Collect feedback` duration = 2
        start = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 10 ) ) )
      ( id = `M1` parent = `P2` text = `Pilot sign-off` type = /z2ui5/cl_cci_proj_gantt=>cs_type-milestone
        start = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 14 ) ) )
      ( id = `P3` text = `Rollout` type = /z2ui5/cl_cci_proj_gantt=>cs_type-project )
      ( id = `T31` parent = `P3` text = `Wave 1 - head office`
        start = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 14 ) )
        end = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 17 ) ) )
      ( id = `T32` parent = `P3` text = `Wave 2 - plants`
        start = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 21 ) )
        end = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 25 ) ) )
      ( id = `T33` parent = `P3` text = `User training` duration = 3
        start = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 14 ) ) state = /z2ui5/cl_cci_proj_gantt=>cs_state-warning )
      ( id = `M2` parent = `P3` text = `Go-live` type = /z2ui5/cl_cci_proj_gantt=>cs_type-milestone
        start = /z2ui5/cl_cci_gantt=>date( CONV d( lv_monday + 28 ) ) state = /z2ui5/cl_cci_proj_gantt=>cs_state-error ) ).

    t_link = VALUE #( ( id = `L1` source = `T11` target = `T12` type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start )
                      ( id = `L2` source = `T12` target = `T21` type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start )
                      ( id = `L3` source = `T21` target = `T22` type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start )
                      ( id = `L4` source = `T22` target = `M1`  type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start )
                      ( id = `L5` source = `M1`  target = `T31` type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start )
                      ( id = `L6` source = `T31` target = `T33` type = /z2ui5/cl_cci_proj_gantt=>cs_link-start_to_start )
                      ( id = `L7` source = `T31` target = `T32` type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start )
                      ( id = `L8` source = `T32` target = `M2`  type = /z2ui5/cl_cci_proj_gantt=>cs_link-finish_to_start ) ).

    t_column = VALUE #( ( name = /z2ui5/cl_cci_proj_gantt=>cs_column-text width = 220 )
                        ( name = /z2ui5/cl_cci_proj_gantt=>cs_column-start )
                        ( name = /z2ui5/cl_cci_proj_gantt=>cs_column-duration )
                        ( name = /z2ui5/cl_cci_proj_gantt=>cs_column-progress title = `Done` ) ).

    CLEAR t_log.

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
                  v = `abap2UI5 - ProjectGantt` ).

    DATA(box) = page->ele( `VBox`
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

    /z2ui5/cl_cci_proj_gantt=>render(
        view       = box
        tasks      = client->_bind( t_task )
        links      = client->_bind( t_link )
        columns    = client->_bind( t_column )
        scale      = client->_bind( scale )
        taskpress  = client->_event( val = `TASK`
                                     arg = `${$parameters>/id}` )
        taskchange = client->_event( val   = `CHANGED`
                                     t_arg = VALUE #( ( `${$parameters>/id}` )
                                                      ( `${$parameters>/start}` )
                                                      ( `${$parameters>/end}` )
                                                      ( `${$parameters>/progress}` ) ) )
        linkadd    = client->_event( val   = `LINK_ADDED`
                                     t_arg = VALUE #( ( `${$parameters>/id}` )
                                                      ( `${$parameters>/source}` )
                                                      ( `${$parameters>/target}` )
                                                      ( `${$parameters>/type}` ) ) )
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
