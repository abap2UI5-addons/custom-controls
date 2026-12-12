"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Survey</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Survey custom control: the type of
"! its answers and the view builder that emits its XML element.
"!
"! A questionnaire: a supplier self-assessment, a customer satisfaction
"! survey after a service order, a safety checklist. Send the form as the
"! JSON of the SurveyJS Form Library - pages, questions of every kind,
"! validation, conditions (visibleIf) - in a string template. The user
"! fills it in, SurveyJS checks it, complete is raised when it is done.
"! The answers come back as JSON (data, two-way) and as rows of
"! ty_t_answer (answers), which ABAP reads without parsing JSON.
"!
"! Drawn with the SurveyJS Form Library (survey-core and survey-js-ui, MIT),
"! which ships with this repository as classes under src/01 and is served
"! by the abap2UI5 core - not the Survey Creator, which is commercial. What
"! in a form would make the browser ask another host (choices by URL, a
"! picture of another host, a page to go to) is left out; HTML in a form
"! is cleaned by DOMPurify.
CLASS /z2ui5/cl_cci_survey DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values of the parameter mode
      BEGIN OF cs_mode,
        edit    TYPE string VALUE `Edit`,
        "! the answers shown, nothing changed
        display TYPE string VALUE `Display`,
      END OF cs_mode.

    TYPES:
      "! One answer, as the control writes it back
      BEGIN OF ty_s_answer,
        "! the name of the question in the form
        name  TYPE string,
        "! its title
        title TYPE string,
        "! the value as stored: text, a number, a list or an object as JSON
        value TYPE string,
        "! the value as shown: the texts of the chosen choices
        text  TYPE string,
      END OF ty_s_answer.
    TYPES ty_t_answer TYPE STANDARD TABLE OF ty_s_answer WITH EMPTY KEY.

    "! Emit &lt;z2ui5_cci:Survey/&gt; into an existing view.
    "!
    "! @parameter view       | the builder positioned at the parent element
    "! @parameter definition | bind of the form: SurveyJS JSON - bound, as UI5
    "!                         would read JSON written into the view as a binding
    "! @parameter data       | bind of the answers as a JSON object (two-way)
    "! @parameter answers    | bind of a ty_t_answer table - written back
    "! @parameter mode       | a value of cs_mode, default edit
    "! @parameter completed  | bind of a flag: the form was completed (two-way);
    "!                         set it back to false to fill it in again
    "! @parameter complete   | event raised when the user completes the form
    "! @parameter change     | event raised when an answer changes;
    "!                         $parameters>/name names the question
    "! @parameter error      | event raised when the form cannot be read;
    "!                         $parameters>/message says why
    "! @parameter width      | CSS width, default 100%
    "! @parameter height     | CSS height, default as high as the form
    "! @parameter liburl     | overrides where survey-core is loaded from
    "! @parameter uiurl      | overrides where survey-js-ui is loaded from
    "! @parameter cssurl     | overrides where its stylesheet is loaded from
    "! @parameter purifyurl  | overrides where DOMPurify is loaded from
    "! @parameter result     | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        definition    TYPE string OPTIONAL
        data          TYPE string OPTIONAL
        answers       TYPE string OPTIONAL
        mode          TYPE string OPTIONAL
        completed     TYPE string OPTIONAL
        complete      TYPE string OPTIONAL
        change        TYPE string OPTIONAL
        error         TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        liburl        TYPE string OPTIONAL
        uiurl         TYPE string OPTIONAL
        cssurl        TYPE string OPTIONAL
        purifyurl     TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_survey IMPLEMENTATION.

  METHOD render.

    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Survey`
                                a    = VALUE #( ( |definition={ definition }| )
                                                ( |data={ data }| )
                                                ( |answers={ answers }| )
                                                ( |mode={ mode }| )
                                                ( |completed={ completed }| )
                                                ( |complete={ complete }| )
                                                ( |change={ change }| )
                                                ( |error={ error }| )
                                                ( |width={ width }| )
                                                ( |height={ height }| )
                                                ( |libUrl={ liburl }| )
                                                ( |uiUrl={ uiurl }| )
                                                ( |cssUrl={ cssurl }| )
                                                ( |purifyUrl={ purifyurl }| ) ) ).

  ENDMETHOD.

ENDCLASS.
