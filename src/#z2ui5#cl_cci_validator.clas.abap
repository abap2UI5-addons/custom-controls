"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Validator</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Validator custom control: the view builder
"! that emits its XML element, plus the rule type the form is checked against.
"!
"! The app declares what each field has to satisfy, binds the rule table, and
"! raises <em>trigger</em> when it wants the form checked. The control marks
"! every offending field and writes <em>valid</em> and <em>errors</em> back
"! into the model, so the roundtrip that raised the trigger already brings the
"! verdict home - no second call, no JavaScript in the app.
"!
"! A view rebuilt by view_display does not run the last check again: the
"! trigger value a new control instance is built with counts only when it is
"! not the value the previous instance at the same binding last had.
"!
"! Ported from abap2UI5-addons/custom-controls-obsolet (z2ui5_cl_cc_validator). The
"! original evaluated a JSON schema with ajv from a CDN and could only address
"! three fixed field names; this one takes a table of rules, needs no external
"! library and reports its result to ABAP.
CLASS /z2ui5/cl_cci_validator DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES:
      "! One rule. <em>field</em> is the control id as the app wrote it in the
      "! view; it is resolved against the view the control sits in.
      "!
      "! Leave a constraint initial and it is not checked (bind with
      "! omit_initial, see rules below). An empty field only fails <em>required</em> -
      "! every other constraint measures a filled value. Empty is an empty
      "! text, an unticked CheckBox or RadioButton, a Switch that is off, and a
      "! MultiComboBox or MultiInput with nothing selected (its typed text is
      "! not its value).
      "!
      "! A field may have several rules; they are checked in table order and
      "! the first that fails gives the field its message and its one row in
      "! the errors table.
      BEGIN OF ty_s_rule,
        field     TYPE string,
        "! `number`, `integer` or empty for a plain string
        type      TYPE string,
        "! `email` or `date`
        format    TYPE string,
        "! regular expression the value has to match
        pattern   TYPE string,
        required  TYPE abap_bool,
        minlength TYPE i,
        maxlength TYPE i,
        "! lowest number allowed - text, so that a limit of 0 survives
        "! omit_initial: empty means no limit. `0`, `-5` or `2.5`
        minimum   TYPE string,
        "! highest number allowed, like minimum
        maximum   TYPE string,
        "! overrides the generated text, e.g. for a translated message
        message   TYPE string,
      END OF ty_s_rule.
    TYPES ty_t_rule TYPE STANDARD TABLE OF ty_s_rule WITH DEFAULT KEY.

    TYPES:
      "! One rejected field, as the control writes it back.
      BEGIN OF ty_s_error,
        field   TYPE string,
        message TYPE string,
      END OF ty_s_error.
    TYPES ty_t_error TYPE STANDARD TABLE OF ty_s_error WITH DEFAULT KEY.

    "! Emit &lt;z2ui5_cci:Validator/&gt; into an existing view.
    "!
    "! Bind `rules` with omit_initial, or every constraint the app left alone
    "! arrives as 0 and rejects everything:
    "!
    "!   rules = client->_bind( val          = mt_rules
    "!                          omit_initial = abap_true )
    "!
    "! @parameter view      | the builder positioned at the parent element
    "! @parameter rules     | bind of a ty_t_rule table, see above
    "! @parameter trigger   | bind an integer; raising it runs the check
    "! @parameter valid     | bind two-way to receive the verdict
    "! @parameter errors    | bind two-way to receive a ty_t_error table
    "! @parameter validated | client->_event( ... ) fired after every check
    "! @parameter result    | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        rules         TYPE string
        trigger       TYPE string
        valid         TYPE string OPTIONAL
        errors        TYPE string OPTIONAL
        validated     TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_validator IMPLEMENTATION.

  METHOD render.

    DATA temp1 TYPE /z2ui5/cl_cci=>ty_t_attr.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    DATA temp5 LIKE LINE OF temp1.
    DATA temp6 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |rules={ rules }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |trigger={ trigger }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |valid={ valid }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |errors={ errors }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |validated={ validated }|.
    INSERT temp6 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag(
        view = view
        name = `Validator`
        a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
