"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - NativeBridgeScan</p>
"!
"! The ABAP half of the z2ui5_cci.cc.NativeBridgeScan custom control: the
"! view builder that emits its XML element.
"!
"! A scan button for an app running inside the abap2UI5 native mobile shell
"! (abap2UI5-addons/embed-mobile). The shell injects window.abap2ui5Native
"! (bridge contract v1, see that repository's bridge/README.md); a press
"! calls its scanBarcode( ) - the device's own scanner - writes the code
"! into `value` and fires `onscan`. A failure or a cancelled scan fires
"! `onerror` with the bridge's message: `cancelled` when the user closed the
"! scanner, else what the shell reports (`unsupported`, ...).
"!
"! Outside the shell there is no bridge: the control renders an invisible
"! placeholder, so the same view runs unchanged in a browser. `showinbrowser`
"! renders the button anyway, and a press then fires `onerror` with the
"! message `native shell not available`. For scanning in a browser with its camera use
"! z2ui5_cl_cci_barcode_scan.
"!
"! Moved here from the abap2UI5 framework (z2ui5.cc.NativeBridgeScan) on
"! 2026-12-12: same attributes and events, the namespace is z2ui5_cci.cc.
"! The JavaScript ships with this repository as an ABAP class (src/01); see
"! z2ui5_cl_cci for how the abap2UI5 frontend finds it.
CLASS /z2ui5/cl_cci_native_scan DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! Emit &lt;z2ui5_cci:NativeBridgeScan/&gt; into an existing view.
    "!
    "! Mirrors z2ui5_cl_ui5_view_builder=&gt;tag: the element is added as a
    "! child and the cursor stays on the current node, so the caller can keep
    "! chaining.
    "!
    "! @parameter view          | the builder positioned at the parent element
    "! @parameter id            | control id
    "! @parameter value         | client-&gt;_bind( ) of a string; receives the scanned code
    "! @parameter text          | button text, default Scan
    "! @parameter icon          | button icon, default sap-icon://bar-code
    "! @parameter enabled       | `true` / `false` or a binding - pass an ABAP flag
    "!                            through z2ui5_cl_cci=&gt;bool( )
    "! @parameter showinbrowser | `true`: the button outside the shell as well
    "! @parameter onscan        | client-&gt;_event( ... ) fired with the scanned
    "!                            code in the event parameter `value`
    "! @parameter onerror       | client-&gt;_event( ... ) fired when the scan failed
    "!                            or was cancelled; the reason is the event
    "!                            parameter `message`
    "! @parameter result        | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        id            TYPE string OPTIONAL
        value         TYPE string OPTIONAL
        text          TYPE string OPTIONAL
        icon          TYPE string OPTIONAL
        enabled       TYPE string OPTIONAL
        showinbrowser TYPE string OPTIONAL
        onscan        TYPE string OPTIONAL
        onerror       TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_native_scan IMPLEMENTATION.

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
    CLEAR temp1.
    temp2 = |id={ id }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |value={ value }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |text={ text }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |icon={ icon }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |enabled={ enabled }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |showInBrowser={ showinbrowser }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |OnScan={ onscan }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |OnError={ onerror }|.
    INSERT temp9 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `NativeBridgeScan`
                                a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
