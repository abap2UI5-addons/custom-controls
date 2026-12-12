"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Font Awesome</p>
"!
"! The ABAP half of the z2ui5_cci.cc.FontAwesome custom control: the view builder
"! that emits its XML element.
"!
"! Put it once into a view and Font Awesome is available two ways:
"!
"!   as UI5 icons  <em>sap-icon://fa-solid/heart</em> in any icon property
"!   as CSS classes <em>class="fa-brands fa-github"</em> on any control, and
"!                  the Font Awesome animations like <em>fa-bounce</em>
"!
"! Both work out of the box for the collections of Font Awesome Free
"! (fa-solid, fa-regular, fa-brands): the stylesheet ships with this
"! repository, the webfonts inline, and so does the table of the icons and
"! their code points the IconPool is filled from. Fonts of your own - Font
"! Awesome Pro, another version - come from the directory <em>fonturi</em>
"! names: the font files and their metadata JSON next to them.
"!
"! Ported from abap2UI5-addons/js-libraries-obsolet (z2ui5_cl_cc_font_awesome).
CLASS /z2ui5/cl_cci_font_awesome DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! For cssurl: load no stylesheet - the app ships its own or uses the
    "! icons only. A text with one space; a character literal ' ' would not
    "! do, it turns into an empty string and the default stylesheet loads.
    CONSTANTS c_no_css TYPE string VALUE ` ` ##NEEDED.

    CONSTANTS:
      "! The icon collections the control can register. Use them as the
      "! collection part of an icon URI: <em>sap-icon://fa-solid/heart</em>.
      BEGIN OF cs_collection,
        regular       TYPE string VALUE `fa-regular`,
        solid         TYPE string VALUE `fa-solid`,
        light         TYPE string VALUE `fa-light`,
        thin          TYPE string VALUE `fa-thin`,
        duotone       TYPE string VALUE `fa-duotone`,
        brands        TYPE string VALUE `fa-brands`,
        sharp_solid   TYPE string VALUE `fa-sharp-solid`,
        sharp_regular TYPE string VALUE `fa-sharp-regular`,
        sharp_light   TYPE string VALUE `fa-sharp-light`,
      END OF cs_collection.

    "! Emit &lt;z2ui5_cci:FontAwesome/&gt; into an existing view.
    "!
    "! @parameter view        | the builder positioned at the parent element
    "! @parameter fonturi     | directory holding webfonts of your own and
    "!                          their metadata JSON; empty: the icons that
    "!                          ship with this repository
    "! @parameter collections | comma separated cs_collection values; empty
    "!                          registers all of them (without fonturi: the
    "!                          three of Font Awesome Free)
    "! @parameter cssurl      | Font Awesome stylesheet for the class names;
    "!                          pass c_no_css to load none
    "! @parameter result      | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        fonturi       TYPE string OPTIONAL
        collections   TYPE string OPTIONAL
        cssurl        TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_font_awesome IMPLEMENTATION.

  METHOD render.

    DATA temp1 TYPE /z2ui5/cl_cci=>ty_t_attr.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |fontUri={ fonturi }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |collections={ collections }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |cssUrl={ cssurl }|.
    INSERT temp4 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag(
        view = view
        name = `FontAwesome`
        a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
