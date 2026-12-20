"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Nlp</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Nlp custom control: the view builder
"! that emits its XML element, plus the rows it writes back.
"!
"! What is in an English text - people, places, organisations, dates,
"! amounts, percentages, e-mail addresses, phone numbers, URLs and the
"! patterns of the app - found by compromise in the browser, marked in the
"! text and written back as a table:
"!
"!   z2ui5_cl_cci_nlp=&gt;render( view     = box
"!                             value    = client-&gt;_bind( mv_text )
"!                             entities = client-&gt;_bind( mt_entity )
"!                             analyzed = client-&gt;_event( `ANALYZED` ) ).
"!
"! The rows reach ABAP with the next roundtrip: analyzed fires once the
"! control has written something new into them. A date comes as ISO 8601
"! in start and end - "next Friday" is counted from today -, an amount, a
"! percentage or a number with its value in number.
"!
"! A pattern of the app is a match in the syntax of compromise
"! (https://compromise.cool): name `Item`, match
"! `[&lt;qty&gt;#Value] #Plural of [&lt;material&gt;#Noun+]` gives rows of kind
"! Item and, for each named group, Item.qty and Item.material with the index
"! of their hit.
"!
"! compromise works by rules on English text, in the browser, without a
"! model and without a network: quick and the same every time, but no
"! language model. compromise (MIT) and its dates plugin ship with this
"! repository as classes under src/01 and are served by the abap2UI5 core.
CLASS /z2ui5/cl_cci_nlp DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! The kinds compromise finds by itself - for the parameter kinds, comma
      "! separated, and the field kind of an entity.
      BEGIN OF cs_kind,
        date         TYPE string VALUE `Date`,
        money        TYPE string VALUE `Money`,
        percent      TYPE string VALUE `Percent`,
        email        TYPE string VALUE `Email`,
        url          TYPE string VALUE `Url`,
        phone        TYPE string VALUE `Phone`,
        person       TYPE string VALUE `Person`,
        organization TYPE string VALUE `Organization`,
        place        TYPE string VALUE `Place`,
        "! a number that is not part of one of the kinds above
        number       TYPE string VALUE `Number`,
      END OF cs_kind.

    TYPES:
      "! A pattern of the app.
      BEGIN OF ty_s_pattern,
        "! the kind of its rows - letters, digits and _, starting with a letter
        name  TYPE string,
        "! a match in the syntax of compromise, e.g. `#Value #Plural of #Noun+`
        match TYPE string,
      END OF ty_s_pattern.
    TYPES ty_t_pattern TYPE STANDARD TABLE OF ty_s_pattern WITH DEFAULT KEY.

    TYPES:
      "! What was found - written back by the control.
      BEGIN OF ty_s_entity,
        "! a value of cs_kind, the name of a pattern, or pattern.group
        kind   TYPE string,
        "! as it stands in the text
        text   TYPE string,
        "! lower case, without the punctuation - `mr brooks`, `$4500`
        normal TYPE string,
        "! where it starts in the text, counted from 0, and how long it is
        offset TYPE i,
        length TYPE i,
        "! the value of an amount, a percentage, a number - `4500`, `12`;
        "! the first number in a hit of a pattern
        number TYPE string,
        "! a date: its first and its last moment, ISO 8601 with the offset of
        "! the browser's time zone - `2027-01-15T00:00:00.000+01:00`
        start  TYPE string,
        end    TYPE string,
        "! the first, second ... of its kind; a group the index of its hit
        index  TYPE i,
      END OF ty_s_entity.
    TYPES ty_t_entity TYPE STANDARD TABLE OF ty_s_entity WITH DEFAULT KEY.

    TYPES:
      "! A word - written back where terms is bound.
      BEGIN OF ty_s_term,
        text     TYPE string,
        "! lower case
        normal   TYPE string,
        "! the word without its ending - pallets: pallet, shipped: ship
        root     TYPE string,
        "! compromise's tags, separated by a space - `Noun Plural`
        tags     TYPE string,
        "! the number of its sentence, from 1
        sentence TYPE i,
        offset   TYPE i,
        length   TYPE i,
      END OF ty_s_term.
    TYPES ty_t_term TYPE STANDARD TABLE OF ty_s_term WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Nlp/&gt; into an existing view.
    "!
    "! @parameter view        | the builder positioned at the parent element
    "! @parameter value       | the English text, usually client-&gt;_bind( ... )
    "! @parameter entities    | bind of a ty_t_entity table - written back
    "! @parameter terms       | bind of a ty_t_term table - written back; leave
    "!                          it out where the words are not needed
    "! @parameter kinds       | values of cs_kind, comma separated - `Date,Money`;
    "!                          default all
    "! @parameter patterns    | bind of a ty_t_pattern table
    "! @parameter today       | the day "next Friday" is counted from, YYYY-MM-DD;
    "!                          default today in the browser
    "! @parameter highlight   | `false`: nothing is drawn, the text is only
    "!                          analysed; default true
    "! @parameter labels      | `false`: no kind behind a mark; default true
    "! @parameter legend      | `false`: no legend below the text; default true
    "! @parameter width       | CSS width
    "! @parameter liburl      | overrides where compromise is loaded from
    "! @parameter datesurl    | overrides where its dates plugin is loaded from
    "! @parameter analyzed    | client-&gt;_event( ... ) fired when entities (and
    "!                          terms) were written with something new;
    "!                          parameter count
    "! @parameter entitypress | client-&gt;_event( ... ) fired when a mark is
    "!                          pressed; parameters kind, text, normal, offset,
    "!                          index
    "! @parameter error       | client-&gt;_event( ... ) fired once per message
    "!                          about a pattern or the text; parameter message
    "! @parameter result      | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        value         TYPE string
        entities      TYPE string OPTIONAL
        terms         TYPE string OPTIONAL
        kinds         TYPE string OPTIONAL
        patterns      TYPE string OPTIONAL
        today         TYPE string OPTIONAL
        highlight     TYPE string OPTIONAL
        labels        TYPE string OPTIONAL
        legend        TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        datesurl      TYPE string OPTIONAL
        analyzed      TYPE string OPTIONAL
        entitypress   TYPE string OPTIONAL
        error         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_nlp IMPLEMENTATION.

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
    temp2 = |value={ value }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |entities={ entities }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |terms={ terms }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |kinds={ kinds }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |patterns={ patterns }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |today={ today }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |highlight={ highlight }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |labels={ labels }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |legend={ legend }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |width={ width }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |libUrl={ liburl }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |datesUrl={ datesurl }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |analyzed={ analyzed }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |entityPress={ entitypress }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |error={ error }|.
    INSERT temp16 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Nlp`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
