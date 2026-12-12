"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Scheduler</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Scheduler custom control: the view
"! builder that emits its XML element and the types of a resource and an
"! event.
"!
"! Events on resources over time: the service orders of technicians, the
"! bookings of rooms, the jobs of machines. Every row of the event table is
"! an entry with a resource, a start, an end, a title, a text and a state;
"! the resource table holds the lines, optionally under a parent or in a
"! group. The user drags an entry to another time or resource or stretches
"! it, selects a free range to create one and goes from day to day or view
"! to view; each raises a normal abap2UI5 event, and the new start, end and
"! resource, the view and the date are written back into the bound fields.
"!
"! A date travels as text in the shape of the Gantt: `2026-12-04`, or with a
"! time `2026-12-04 06:30` - z2ui5_cl_cci_gantt=>date( ) and datetime( )
"! write it, to_date( ) and to_time( ) read it back. A row keeps the shape it
"! came in. An end without a time is the whole of that day, an end with a
"! time the moment the entry ends; an entry without times is drawn all day.
"!
"! The JavaScript draws with EventCalendar (vkurko), shipped with this
"! repository as classes under src/01 and served by the abap2UI5 core.
CLASS /z2ui5/cl_cci_scheduler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of ty_s_event-state and ty_s_resource-state: the semantic
      "! colours of the UI5 theme
      BEGIN OF cs_state,
        "! no colour of its own: the resource's, else the default blue
        none        TYPE string VALUE ``,
        "! grey
        neutral     TYPE string VALUE `None`,
        success     TYPE string VALUE `Success`,
        warning     TYPE string VALUE `Warning`,
        error       TYPE string VALUE `Error`,
        information TYPE string VALUE `Information`,
      END OF cs_state.

    CONSTANTS:
      "! Values of the parameter viewname: the views of the calendar
      BEGIN OF cs_view,
        "! the resources as lines, a day of hours
        resource_timeline_day   TYPE string VALUE `resourceTimelineDay`,
        "! the resources as lines, a week of days
        resource_timeline_week  TYPE string VALUE `resourceTimelineWeek`,
        "! the resources as lines, a month of days
        resource_timeline_month TYPE string VALUE `resourceTimelineMonth`,
        "! a column of hours per resource, one day
        resource_time_grid_day  TYPE string VALUE `resourceTimeGridDay`,
        "! a column of hours per resource and day, one week
        resource_time_grid_week TYPE string VALUE `resourceTimeGridWeek`,
        "! a column of hours per day, one week - without resources
        time_grid_week          TYPE string VALUE `timeGridWeek`,
        "! a month of days
        day_grid_month          TYPE string VALUE `dayGridMonth`,
        "! the entries of a week as a list
        list_week               TYPE string VALUE `listWeek`,
      END OF cs_view.

    TYPES:
      "! One line: a technician, a room, a machine.
      BEGIN OF ty_s_resource,
        "! unique in the table; what an event names in its resource
        key    TYPE string,
        "! the name of the line
        title  TYPE string,
        "! key of another resource this one is drawn below
        parent TYPE string,
        "! a group: the resources of a group are drawn below a line of its name
        group  TYPE string,
        "! a value of cs_state - the colour of its events that have none
        state  TYPE string,
        "! any CSS colour; overrides the colour of the state
        color  TYPE string,
      END OF ty_s_resource.
    TYPES ty_t_resource TYPE STANDARD TABLE OF ty_s_resource WITH DEFAULT KEY.

    TYPES:
      "! One entry.
      BEGIN OF ty_s_event,
        "! unique in the table; what the events of the control name it by
        key      TYPE string,
        "! key of the resource (ty_s_resource) - written back when it is
        "! dragged to another one
        resource TYPE string,
        "! z2ui5_cl_cci_gantt=>date( ) or datetime( ) - written back
        start    TYPE string,
        "! z2ui5_cl_cci_gantt=>date( ) or datetime( ) - written back
        end      TYPE string,
        "! the first line of the entry
        title    TYPE string,
        "! a second, smaller line
        text     TYPE string,
        "! a value of cs_state - the colour of the entry
        state    TYPE string,
        "! any CSS colour; overrides the colour of the state
        color    TYPE string,
        "! drawn on whole days, whatever the times
        all_day  TYPE abap_bool,
        "! cannot be dragged or stretched
        readonly TYPE abap_bool,
      END OF ty_s_event.
    TYPES ty_t_event TYPE STANDARD TABLE OF ty_s_event WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Scheduler/&gt; into an existing view.
    "!
    "! Boolean parameters take `true` / `false` - pass an ABAP flag through
    "! z2ui5_cl_cci=>bool( ).
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter events       | bind of a ty_t_event table - two-way, to read
    "!                           moves back
    "! @parameter resources    | bind of a ty_t_resource table; without it
    "!                           the views without resources only
    "! @parameter viewname     | a value of cs_view, default
    "!                           resourceTimelineWeek - bind it to read the
    "!                           view the user chose back
    "! @parameter date         | the date shown, date( ); default today -
    "!                           bind it to read the date back
    "! @parameter viewbuttons  | the views the toolbar offers, values of
    "!                           cs_view comma separated; default none
    "! @parameter slotduration | the length of a slot: 00:30, 15 (minutes),
    "!                           1h; default the view's
    "! @parameter slotwidth    | the width of a slot of a timeline in pixels;
    "!                           default 32
    "! @parameter mintime      | the first hour of a day shown: 06:00
    "! @parameter maxtime      | the last hour of a day shown: 20:00
    "! @parameter firstday     | the first day of a week: 0 Sunday, 1 Monday
    "!                           (default)
    "! @parameter locale       | de, en-US ...; default the language of UI5
    "! @parameter editable     | entries can be dragged and stretched,
    "!                           default true
    "! @parameter selectable   | a free range can be selected, default true
    "! @parameter nowindicator | a line at the time it is now, default true
    "! @parameter height       | CSS height; default as high as the content
    "! @parameter width        | CSS width, default 100%
    "! @parameter eventpress   | client->_event( ... ) on a click on an
    "!                           entry; parameter key
    "! @parameter eventchange  | client->_event( ... ) when an entry was
    "!                           dragged or stretched; parameters key,
    "!                           start, end, resource
    "! @parameter select       | client->_event( ... ) when a free range was
    "!                           selected; parameters start, end, resource,
    "!                           allDay
    "! @parameter dateschange  | client->_event( ... ) when the user went to
    "!                           other dates or another view; parameters
    "!                           start, end, view, date
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        events        TYPE string
        resources     TYPE string OPTIONAL
        viewname      TYPE string OPTIONAL
        date          TYPE string OPTIONAL
        viewbuttons   TYPE string OPTIONAL
        slotduration  TYPE string OPTIONAL
        slotwidth     TYPE string OPTIONAL
        mintime       TYPE string OPTIONAL
        maxtime       TYPE string OPTIONAL
        firstday      TYPE string OPTIONAL
        locale        TYPE string OPTIONAL
        editable      TYPE string OPTIONAL
        selectable    TYPE string OPTIONAL
        nowindicator  TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        eventpress    TYPE string OPTIONAL
        eventchange   TYPE string OPTIONAL
        select        TYPE string OPTIONAL
        dateschange   TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_scheduler IMPLEMENTATION.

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
    DATA temp18 LIKE LINE OF temp1.
    DATA temp19 LIKE LINE OF temp1.
    DATA temp20 LIKE LINE OF temp1.
    DATA temp21 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |events={ events }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |resources={ resources }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |view={ viewname }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |date={ date }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |viewButtons={ viewbuttons }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |slotDuration={ slotduration }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |slotWidth={ slotwidth }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |minTime={ mintime }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |maxTime={ maxtime }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |firstDay={ firstday }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |locale={ locale }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |editable={ editable }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |selectable={ selectable }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |nowIndicator={ nowindicator }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |height={ height }|.
    INSERT temp16 INTO TABLE temp1.
    temp17 = |width={ width }|.
    INSERT temp17 INTO TABLE temp1.
    temp18 = |eventPress={ eventpress }|.
    INSERT temp18 INTO TABLE temp1.
    temp19 = |eventChange={ eventchange }|.
    INSERT temp19 INTO TABLE temp1.
    temp20 = |select={ select }|.
    INSERT temp20 INTO TABLE temp1.
    temp21 = |datesChange={ dateschange }|.
    INSERT temp21 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Scheduler`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
