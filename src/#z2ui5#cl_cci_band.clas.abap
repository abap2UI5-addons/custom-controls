"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - bands and levels</p>
"!
"! A number turned into a colour of the UI5 theme, the way a plan, a heatmap
"! or a list shows a level: the values of z2ui5_cl_cci_floor_plan=>cs_state
"! (Success, Warning, Error, Information, empty), which ObjectStatus,
"! the FloorPlan items and its lines take as they are.
"!
"! <ul><li><em>state( )</em> - two thresholds: above the one a warning,
"! above the other an error; or, with low_is_bad, below them</li>
"! <li><em>state_by_bands( )</em> - any number of bands, each up to a
"! value: a fill level that is fine in the middle, a warning when nearly
"! empty and an error above 100 %</li>
"! <li><em>levels( )</em> - values ranked into n equal parts (terciles for
"! three): which lanes moved most, which least - relative, without a
"! threshold</li></ul>
"!
"! Nothing here needs a browser.
CLASS /z2ui5/cl_cci_band DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES ty_number TYPE /z2ui5/cl_cci_floor_plan=>ty_number.
    TYPES:
      "! One band: the values up to and including upto
      BEGIN OF ty_s_band,
        upto  TYPE ty_number,
        "! a value of z2ui5_cl_cci_floor_plan=>cs_state
        state TYPE string,
      END OF ty_s_band.
    TYPES ty_t_band TYPE STANDARD TABLE OF ty_s_band WITH DEFAULT KEY.
    TYPES:
      "! A value to rank
      BEGIN OF ty_s_value,
        key   TYPE string,
        value TYPE ty_number,
      END OF ty_s_value.
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_s_value WITH DEFAULT KEY.
    TYPES:
      "! A value and its level, 1 the lowest part
      BEGIN OF ty_s_level,
        key   TYPE string,
        value TYPE ty_number,
        level TYPE i,
      END OF ty_s_level.
    TYPES ty_t_level TYPE STANDARD TABLE OF ty_s_level WITH DEFAULT KEY.

    "! The state of a value by two thresholds.
    "!
    "! Without low_is_bad: above error an error, above warning a warning,
    "! else success. With low_is_bad: below error an error, below warning a
    "! warning, else success. A value equal to a threshold is still on the
    "! good side of it.
    "!
    "! @parameter val        | the value - a share, a count, an age
    "! @parameter warning    | the threshold of a warning
    "! @parameter error      | the threshold of an error
    "! @parameter low_is_bad | abap_true: the lower the worse
    "! @parameter result     | Success, Warning or Error
    CLASS-METHODS state
      IMPORTING
        val           TYPE ty_number
        warning       TYPE ty_number
        error         TYPE ty_number
        low_is_bad    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    "! The state of the first band the value is in - the bands ascending by
    "! upto, a value equal to upto inside the band.
    "!
    "! @parameter val    | the value
    "! @parameter bands  | the bands, ascending
    "! @parameter above  | the state of a value above the last band
    "! @parameter result | the state of the band
    CLASS-METHODS state_by_bands
      IMPORTING
        val           TYPE ty_number
        bands         TYPE ty_t_band
        above         TYPE string DEFAULT /z2ui5/cl_cci_floor_plan=>cs_state-error
      RETURNING
        VALUE(result) TYPE string.

    "! The values ranked into levels equal parts, lowest first.
    "!
    "! The values are sorted ascending (by key where they are equal) and
    "! split into levels parts of the same number of values; the first part
    "! is level 1, the last one level <em>levels</em>. With fewer values than
    "! levels the levels are spread over the range.
    "!
    "! @parameter values    | the values, one per key
    "! @parameter levels    | the number of parts; less than 1 counts as 1
    "! @parameter keep_zero | abap_true: values of 0 and below are ranked too;
    "!                        else they are left out - nothing moved, nothing
    "!                        to rank
    "! @parameter result    | the values ranked, ascending
    CLASS-METHODS levels
      IMPORTING
        values        TYPE ty_t_value
        levels        TYPE i DEFAULT 3
        keep_zero     TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE ty_t_level.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_band IMPLEMENTATION.

  METHOD state.

    IF low_is_bad = abap_true.
      IF val < error.
        result = /z2ui5/cl_cci_floor_plan=>cs_state-error.
      ELSEIF val < warning.
        result = /z2ui5/cl_cci_floor_plan=>cs_state-warning.
      ELSE.
        result = /z2ui5/cl_cci_floor_plan=>cs_state-success.
      ENDIF.
      RETURN.
    ENDIF.

    IF val > error.
      result = /z2ui5/cl_cci_floor_plan=>cs_state-error.
    ELSEIF val > warning.
      result = /z2ui5/cl_cci_floor_plan=>cs_state-warning.
    ELSE.
      result = /z2ui5/cl_cci_floor_plan=>cs_state-success.
    ENDIF.

  ENDMETHOD.

  METHOD state_by_bands.

    DATA ls_band LIKE LINE OF bands.
    LOOP AT bands INTO ls_band.
      IF val <= ls_band-upto.
        result = ls_band-state.
        RETURN.
      ENDIF.
    ENDLOOP.
    result = above.

  ENDMETHOD.

  METHOD levels.

    DATA lt_value LIKE values.
    DATA temp24 TYPE i.
    DATA lv_levels LIKE temp24.
    DATA lv_count TYPE i.
    DATA ls_value LIKE LINE OF lt_value.
      DATA temp25 TYPE /z2ui5/cl_cci_band=>ty_s_level.
    lt_value = values.
    IF keep_zero = abap_false.
      DELETE lt_value WHERE value <= 0.
    ENDIF.
    SORT lt_value BY value ASCENDING key ASCENDING.

    IF levels < 1.
      temp24 = 1.
    ELSE.
      temp24 = levels.
    ENDIF.
    lv_levels = temp24.
    lv_count  = lines( lt_value ).

    LOOP AT lt_value INTO ls_value.
      CLEAR temp25.
      temp25-key = ls_value-key.
      temp25-value = ls_value-value.
      temp25-level = ( sy-tabix - 1 ) * lv_levels DIV lv_count + 1.
      INSERT temp25 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
