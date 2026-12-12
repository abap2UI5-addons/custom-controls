"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - DiffView</p>
"!
"! The ABAP half of the z2ui5_cci.cc.DiffView custom control: the view builder
"! that emits its XML element.
"!
"! What changed between two texts - two versions of a contract clause, of a
"! long text, of a configuration, of a source - side by side or inline: the
"! lines that went red, the lines that came green, and the words that changed
"! inside a line marked. Bind the two texts, or a unified diff made elsewhere
"! (git, a transport comparison), which may span several files.
"!
"! The diff of two texts is made in the browser by jsdiff, which diff2html
"! carries anyway; both ship with this repository as a class under src/01 and
"! are served by the abap2UI5 core. The texts are escaped by diff2html and
"! the HTML is cleaned by DOMPurify before it reaches the page.
CLASS /z2ui5/cl_cci_diff_view DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of the parameter layout
      BEGIN OF cs_layout,
        side_by_side TYPE string VALUE `SideBySide`,
        inline       TYPE string VALUE `Inline`,
      END OF cs_layout.

    "! Emit &lt;z2ui5_cci:DiffView/&gt; into an existing view.
    "!
    "! @parameter view      | the builder positioned at the parent element
    "! @parameter oldvalue  | the text before, usually client-&gt;_bind( ... )
    "! @parameter newvalue  | the text after
    "! @parameter oldname   | its name in the header, e.g. a version
    "! @parameter newname   | the name of the text after
    "! @parameter diff      | a unified diff made elsewhere; when set, the two
    "!                        texts are not used
    "! @parameter layout    | a value of cs_layout, default side by side
    "! @parameter context   | the unchanged lines around a change, default 3;
    "!                        `-1`: the whole text
    "! @parameter wordlevel | `false`: mark changed characters, not words
    "! @parameter added     | bind of an integer: the lines the diff adds,
    "!                        written back
    "! @parameter deleted   | bind of an integer: the lines it deletes
    "! @parameter width     | CSS width, default 100%
    "! @parameter height    | CSS height; empty: as high as the diff
    "! @parameter liburl    | overrides where diff2html is loaded from
    "! @parameter cssurl    | overrides where its stylesheet is loaded from
    "! @parameter purifyurl | overrides where DOMPurify is loaded from
    "! @parameter result    | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        oldvalue      TYPE string OPTIONAL
        newvalue      TYPE string OPTIONAL
        oldname       TYPE string OPTIONAL
        newname       TYPE string OPTIONAL
        diff          TYPE string OPTIONAL
        layout        TYPE string OPTIONAL
        context       TYPE string OPTIONAL
        wordlevel     TYPE string OPTIONAL
        added         TYPE string OPTIONAL
        deleted       TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        cssurl        TYPE string OPTIONAL
        purifyurl     TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_diff_view IMPLEMENTATION.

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
    temp2 = |oldValue={ oldvalue }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |newValue={ newvalue }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |oldName={ oldname }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |newName={ newname }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |diff={ diff }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |layout={ layout }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |context={ context }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |wordLevel={ wordlevel }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |added={ added }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |deleted={ deleted }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |width={ width }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |height={ height }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |libUrl={ liburl }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |cssUrl={ cssurl }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |purifyUrl={ purifyurl }|.
    INSERT temp16 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `DiffView`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
