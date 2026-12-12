"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - WakeLock</p>
"!
"! The ABAP half of the z2ui5_cci.cc.WakeLock custom control: the view builder
"! that emits its XML element.
"!
"! The control keeps the screen of the device on while the view is shown - a
"! wall screen nobody touches, a terminal on a forklift, a hand-held scanner
"! between two scans. It shows nothing and asks the browser for a screen wake
"! lock (Screen Wake Lock API). The browser takes the lock away whenever the
"! page is hidden and the control asks again when it comes back.
"!
"! It needs https, and the browser may refuse - in battery saving mode, or
"! where the API is missing. <em>status</em> then says so; nothing else
"! happens.
"!
"! The JavaScript ships with this repository as an ABAP class (src/01); see
"! z2ui5_cl_cci for how the abap2UI5 frontend finds it.
CLASS /z2ui5/cl_cci_wake_lock DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values the control writes into status
      BEGIN OF cs_status,
        "! the lock is held
        active      TYPE string VALUE `active`,
        "! not held: switched off, or the page is hidden
        released    TYPE string VALUE `released`,
        "! the browser has no Screen Wake Lock API, or the page is not https
        unsupported TYPE string VALUE `unsupported`,
        "! the browser refused the request
        denied      TYPE string VALUE `denied`,
      END OF cs_status.

    "! Emit &lt;z2ui5_cci:WakeLock/&gt; into an existing view.
    "!
    "! Mirrors z2ui5_cl_ui5_view_builder=>tag: the element is added as a child and the
    "! cursor stays on the current node, so the caller can keep chaining.
    "!
    "! @parameter view   | the builder positioned at the parent element
    "! @parameter active | `true` / `false` or a binding, default true - pass
    "!                     an ABAP flag through z2ui5_cl_cci=>bool( )
    "! @parameter status | bind; the control writes a value of cs_status
    "! @parameter change | client->_event( ... ) fired when the status
    "!                     changes; parameter status
    "! @parameter result | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        active        TYPE string OPTIONAL
        status        TYPE string OPTIONAL
        change        TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_wake_lock IMPLEMENTATION.

  METHOD render.

    DATA temp1 TYPE /z2ui5/cl_cci=>ty_t_attr.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |active={ active }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |status={ status }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |change={ change }|.
    INSERT temp4 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `WakeLock`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
