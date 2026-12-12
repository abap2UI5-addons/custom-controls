"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - SignaturePad</p>
"!
"! The ABAP half of the z2ui5_cci.cc.SignaturePad custom control: the view
"! builder that emits its XML element.
"!
"! The JavaScript ships with this repository as an ABAP class (src/01,
"! generated from app/webapp by 'npm run build'); the abap2UI5 core serves it
"! and its frontend loads it under the reserved resourceRoot. Nothing of this
"! control is known to abap2UI5.
"!
"! The signature arrives as a base64 PNG data URL in the bound `value` - the
"! same shape the framework's CameraPicture uses for photos. Clearing is
"! backend-driven: set the bound variable to empty and the pad is blank after
"! the next roundtrip.
CLASS /z2ui5/cl_cci_signature DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! Emit &lt;z2ui5_cci:SignaturePad/&gt; into an existing view.
    "!
    "! Mirrors z2ui5_cl_ui5_view_builder=>tag: the element is added as a child and the
    "! cursor stays on the current node, so the caller can keep chaining.
    "!
    "! @parameter view      | the builder positioned at the parent element
    "! @parameter value     | bind two-way to receive the base64 PNG
    "! @parameter width     | CSS size; a bare number is treated as px
    "! @parameter height    | CSS size; a bare number is treated as px
    "! @parameter linewidth | stroke width in CSS pixels
    "! @parameter linecolor | stroke colour, any CSS colour
    "! @parameter editable  | `true` / `false` - never abap_true (X) or abap_false (dropped: the default stays) - pass z2ui5_cl_cci=>bool( flag )
    "! @parameter change    | client->_event( ... ) fired when a stroke ends
    "! @parameter result    | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        value         TYPE string OPTIONAL
        width         TYPE string OPTIONAL
        height        TYPE string OPTIONAL
        linewidth     TYPE string OPTIONAL
        linecolor     TYPE string OPTIONAL
        editable      TYPE string OPTIONAL
        change        TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_signature IMPLEMENTATION.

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
    temp2 = |value={ value }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |width={ width }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |height={ height }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |lineWidth={ linewidth }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |lineColor={ linecolor }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |editable={ editable }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |change={ change }|.
    INSERT temp8 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag(
        view = view
        name = `SignaturePad`
        a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
