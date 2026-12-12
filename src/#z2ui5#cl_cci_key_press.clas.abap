"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - KeyPress</p>
"!
"! The ABAP half of the z2ui5_cci.cc.KeyPress custom control: the view
"! builder that emits its XML element.
"!
"! A key pressed while the focus is in one part of the page raises an event:
"! Delete in a list, Enter in a form, F2 on a table. abap2UI5 binds a key for
"! the whole page (cs_event-keyboard_shortcut) - right for Ctrl+S, wrong for
"! a key that means something only where the focus is, because a key bound
"! for the page is taken from every input field. This control listens inside
"! one control, and by default not while the user types in a field.
"!
"! It draws nothing: put it anywhere in the view.
"!
"! The JavaScript ships with this repository as an ABAP class (src/01); see
"! z2ui5_cl_cci for how the abap2UI5 frontend finds it.
CLASS /z2ui5/cl_cci_key_press DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! Emit &lt;z2ui5_cci:KeyPress/&gt; into an existing view.
    "!
    "! Mirrors z2ui5_cl_ui5_view_builder=>tag: the element is added as a child and the
    "! cursor stays on the current node, so the caller can keep chaining.
    "!
    "! @parameter view   | the builder positioned at the parent element
    "! @parameter keys   | the keys, comma separated, each as the browser names
    "!                     it with its modifiers before it: Delete, Ctrl+Enter, F2
    "! @parameter within | the id of the control the focus has to be in - a
    "!                     list, a table, a panel; empty: the whole page
    "! @parameter inputs | `true` / `false` - never abap_true (X) or abap_false (dropped: the default stays) - pass z2ui5_cl_cci=>bool( flag ).
    "!                     true: also while the user types in a field; default false
    "! @parameter press  | raised when one of the keys is pressed; its
    "!                     parameter key is the entry of keys that matched
    "! @parameter result | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        keys          TYPE string
        within        TYPE string OPTIONAL
        inputs        TYPE string OPTIONAL
        press         TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_key_press IMPLEMENTATION.

  METHOD render.

    " an attribute the caller left empty is dropped by tag( ) - it would
    " override the control's own default with an empty string
    DATA temp1 TYPE /z2ui5/cl_cci=>ty_t_attr.
    DATA temp2 LIKE LINE OF temp1.
    DATA temp3 LIKE LINE OF temp1.
    DATA temp4 LIKE LINE OF temp1.
    DATA temp5 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |keys={ keys }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |within={ within }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |inputs={ inputs }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |press={ press }|.
    INSERT temp5 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `KeyPress`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
