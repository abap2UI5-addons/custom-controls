"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Diagram</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Diagram custom control: the view builder
"! that emits its XML element.
"!
"! A diagram written as mermaid text - the order-to-cash process, the states
"! of a document, the tables of an app, a project plan - drawn in the
"! colours and the font of the UI5 theme:
"!
"!   z2ui5_cl_cci_diagram=&gt;render( view   = box
"!                                 source = client-&gt;_bind( mv_text ) ).
"!
"! A press on a node of a flowchart, a class, a state or an entity raises
"! node_press with the node's key, its id in the text. A text mermaid cannot
"! read is shown with its message and raises error.
"!
"! mermaid draws with securityLevel strict: a label is text, a click
"! directive is not run, a picture of another host is not loaded. The text
"! cannot change the theme or the security settings through front matter or
"! an init directive. mermaid ships with this repository as classes under
"! src/01 and is served by the abap2UI5 core; a label with $$ math $$ is
"! drawn by the KaTeX of this repository. No Content-Security-Policy
"! exception is needed.
CLASS /z2ui5/cl_cci_diagram DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! Emit &lt;z2ui5_cci:Diagram/&gt; into an existing view.
    "!
    "! @parameter view       | the builder positioned at the parent element
    "! @parameter source     | the mermaid text, usually client-&gt;_bind( ... )
    "! @parameter width      | CSS width; default 100%
    "! @parameter height     | CSS height, scrolled when the diagram is
    "!                         higher; default as high as the diagram
    "! @parameter liburl     | overrides where mermaid is loaded from
    "! @parameter katexurl   | overrides where KaTeX is loaded from
    "! @parameter node_press | client-&gt;_event( ... ) raised when a node is
    "!                         pressed; parameter key, the node's id
    "! @parameter error      | client-&gt;_event( ... ) raised when the text is
    "!                         no diagram; parameter message
    "! @parameter result     | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        source        TYPE string
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        katexurl      TYPE string OPTIONAL
        node_press    TYPE string OPTIONAL
        error         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_diagram IMPLEMENTATION.

  METHOD render.

    DATA temp1 TYPE /z2ui5/cl_cci=>ty_t_attr.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    DATA temp5 LIKE LINE OF temp1.
    DATA temp6 LIKE LINE OF temp1.
    DATA temp7 LIKE LINE OF temp1.
    DATA temp8 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |source={ source }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |width={ width }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |height={ height }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |libUrl={ liburl }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |katexUrl={ katexurl }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |nodePress={ node_press }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |error={ error }|.
    INSERT temp8 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Diagram`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
