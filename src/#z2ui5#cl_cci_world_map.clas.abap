"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - WorldMap</p>
"!
"! The ABAP half of the z2ui5_cci.cc.WorldMap custom control: the view builder
"! that emits its XML element, plus the types of a marker, a line and a
"! region.
"!
"! A map of the world on jsvectormap: <em>markers</em> are places by latitude
"! and longitude - plants, warehouses, customers - with a colour or a state
"! of the theme (cs_state of z2ui5_cl_cci_floor_plan), a size and a tooltip;
"! <em>lines</em> join two markers by their key - a route, coloured, dashed
"! or moving; <em>regions</em> colour the countries (ISO 3166-1 alpha-2,
"! DE) by a value in equal bands with a legend, or by a colour or state of
"! their own. Zoom with the buttons or the wheel, pan by dragging;
"! <em>focus</em> zooms onto countries when the map is drawn -
"! cs_focus-europe for Europe, which jsvectormap has no map of its own for.
"!
"! A click on a marker raises <em>markerpress</em> with its key and name, a
"! click on a country <em>regionpress</em> with its code, name and value.
"!
"! Offline: jsvectormap 1.7.0, its stylesheet and the maps ship with this
"! repository (src/01) and are served by the abap2UI5 endpoint - no CDN, no
"! tile server.
CLASS /z2ui5/cl_cci_world_map DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! A latitude or a longitude in degrees
    TYPES ty_coord TYPE p LENGTH 8 DECIMALS 5.
    "! The value of a country
    TYPES ty_value TYPE p LENGTH 16 DECIMALS 3.
    TYPES:
      "! A place on the map
      BEGIN OF ty_s_marker,
        "! what a line and the event name it by
        key     TYPE string,
        "! shown in the tooltip; empty: the key
        name    TYPE string,
        lat     TYPE ty_coord,
        lon     TYPE ty_coord,
        "! any CSS colour; wins over state
        color   TYPE string,
        "! a value of z2ui5_cl_cci_floor_plan=&gt;cs_state
        state   TYPE string,
        "! the radius in px; 0: 6
        size    TYPE i,
        "! the tooltip instead of the name
        tooltip TYPE string,
      END OF ty_s_marker.
    TYPES ty_t_marker TYPE STANDARD TABLE OF ty_s_marker WITH DEFAULT KEY.
    TYPES:
      "! A line from one marker to another
      BEGIN OF ty_s_line,
        "! ty_s_marker-key of its start
        from    TYPE string,
        "! ty_s_marker-key of its end
        to      TYPE string,
        "! any CSS colour; wins over state
        color   TYPE string,
        "! a value of z2ui5_cl_cci_floor_plan=&gt;cs_state
        state   TYPE string,
        "! the width in px; 0: 2
        width   TYPE i,
        "! a dash pattern: `6 4`
        dash    TYPE string,
        "! the dashes move along the line - goods on their way
        animate TYPE abap_bool,
      END OF ty_s_line.
    TYPES ty_t_line TYPE STANDARD TABLE OF ty_s_line WITH DEFAULT KEY.
    TYPES:
      "! A country, coloured by its value or a colour of its own
      BEGIN OF ty_s_region,
        "! ISO 3166-1 alpha-2: DE, FR, US
        code    TYPE string,
        value   TYPE ty_value,
        "! any CSS colour; wins over state and value
        color   TYPE string,
        "! a value of z2ui5_cl_cci_floor_plan=&gt;cs_state; wins over value
        state   TYPE string,
        "! the tooltip instead of `name: value`
        tooltip TYPE string,
      END OF ty_s_region.
    TYPES ty_t_region TYPE STANDARD TABLE OF ty_s_region WITH DEFAULT KEY.

    CONSTANTS:
      "! The maps that ship with this repository
      BEGIN OF cs_map,
        "! the world in the Miller projection (default)
        world      TYPE string VALUE `world`,
        "! the world in the Mercator projection
        world_merc TYPE string VALUE `world_merc`,
      END OF cs_map.

    CONSTANTS:
      "! Country lists for <em>focus</em>
      BEGIN OF cs_focus,
        "! Europe from Portugal to Finland and Greece - without FR and NO,
        "! whose shapes on the map take in French Guiana and Svalbard (the
        "! countries around them frame them all the same)
        europe TYPE string VALUE `PT,ES,IE,GB,BE,NL,DE,DK,SE,FI,PL,CZ,AT,CH,IT,SI,HR,HU,SK,RO,BG,GR`,
      END OF cs_focus.

    "! Emit &lt;z2ui5_cci:WorldMap/&gt; into an existing view.
    "!
    "! Bind the three tables WITHOUT omit_initial: a latitude or a value of
    "! 0 is one.
    "!
    "! @parameter view         | the builder positioned at the parent element
    "! @parameter markers      | bind of a ty_t_marker table
    "! @parameter lines        | bind of a ty_t_line table
    "! @parameter regions      | bind of a ty_t_region table
    "! @parameter map          | cs_map; default world
    "! @parameter legendtitle  | the title of the legend of the regions;
    "!                           empty: no legend
    "! @parameter steps        | the number of bands, 1 to 12, default 5
    "! @parameter min          | lower end of the scale as text; empty: the
    "!                           smallest value
    "! @parameter max          | upper end of the scale as text; empty: the
    "!                           largest value
    "! @parameter colorlow     | the colour of the lowest band (hex)
    "! @parameter colorhigh    | the colour of the highest band (hex)
    "! @parameter regioncolor  | the colour of a country without a value
    "! @parameter focus        | comma separated country codes to zoom onto,
    "!                           e.g. cs_focus-europe
    "! @parameter curvature    | how far a line bends: `0` straight, default
    "!                           `0.2`
    "! @parameter zoombuttons  | `true` / `false`, default true
    "! @parameter zoomonscroll | `true` / `false` - zoom with the mouse
    "!                           wheel, default true
    "! @parameter width        | CSS width, default 100%
    "! @parameter height       | CSS height, default 400px
    "! @parameter liburl       | overrides where jsvectormap is loaded from
    "! @parameter cssurl       | overrides where its stylesheet is loaded from
    "! @parameter markerpress  | client-&gt;_event( ... ) fired on a click on
    "!                           a marker; parameters key, name
    "! @parameter regionpress  | client-&gt;_event( ... ) fired on a click on
    "!                           a country; parameters code, name, value
    "! @parameter result       | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        markers       TYPE string OPTIONAL
        lines         TYPE string OPTIONAL
        regions       TYPE string OPTIONAL
        map           TYPE string OPTIONAL
        legendtitle   TYPE string OPTIONAL
        steps         TYPE string OPTIONAL
        min           TYPE string OPTIONAL
        max           TYPE string OPTIONAL
        colorlow      TYPE string OPTIONAL
        colorhigh     TYPE string OPTIONAL
        regioncolor   TYPE string OPTIONAL
        focus         TYPE string OPTIONAL
        curvature     TYPE string OPTIONAL
        zoombuttons   TYPE string OPTIONAL
        zoomonscroll  TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        cssurl        TYPE string OPTIONAL
        markerpress   TYPE string OPTIONAL
        regionpress   TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_world_map IMPLEMENTATION.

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
    DATA temp22 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |markers={ markers }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |lines={ lines }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |regions={ regions }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |map={ map }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |legendTitle={ legendtitle }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |steps={ steps }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |min={ min }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |max={ max }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |colorLow={ colorlow }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |colorHigh={ colorhigh }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |regionColor={ regioncolor }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |focus={ focus }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |curvature={ curvature }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |zoomButtons={ zoombuttons }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |zoomOnScroll={ zoomonscroll }|.
    INSERT temp16 INTO TABLE temp1.
    temp17 = |width={ width }|.
    INSERT temp17 INTO TABLE temp1.
    temp18 = |height={ height }|.
    INSERT temp18 INTO TABLE temp1.
    temp19 = |libUrl={ liburl }|.
    INSERT temp19 INTO TABLE temp1.
    temp20 = |cssUrl={ cssurl }|.
    INSERT temp20 INTO TABLE temp1.
    temp21 = |markerPress={ markerpress }|.
    INSERT temp21 INTO TABLE temp1.
    temp22 = |regionPress={ regionpress }|.
    INSERT temp22 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `WorldMap`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
