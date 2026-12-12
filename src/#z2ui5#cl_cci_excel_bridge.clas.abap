"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ExcelBridge</p>
"!
"! The ABAP half of the z2ui5_cci.cc.ExcelBridge custom control: the view
"! builder that emits its XML element.
"!
"! For an app shown in the task pane of an Excel add-in
"! (abap2UI5-addons/embed-excel): the control writes a bound table into the
"! workbook and reads the user's selection into a bound table, through the
"! Office.js the add-in's host page loads. It draws nothing. In a plain
"! browser it is an invisible placeholder, and write and read fire `onerror`
"! with the code NotAvailable - the same view runs unchanged in both places.
"!
"! write and read are frontend actions on the control's id, from a button
"! (no roundtrip) or after a roundtrip:
"!
"!   client-&gt;follow_up_action( val   = client-&gt;cs_event-control_by_id
"!                             t_arg = VALUE #( ( `excel` )
"!                                              ( `write` ) ) )      " or `read`
"!
"! Limits: more than `maxcells` cells (header included, at most 100000) are
"! refused with the code TooLarge - nothing written, nothing read. Strings
"! are written as text (number format @: leading zeros stay, a leading = is
"! no formula), numbers as numbers, an ISO date or timestamp - how abap2UI5
"! sends an ABAP d or timestamp - as an Excel date. A read hands numbers back
"! as numbers and a date cell as the ISO text an ABAP d takes.
"!
"! Moved here from the abap2UI5 framework (z2ui5.cc.ExcelBridge) on
"! 2026-12-12: same attributes and events, the namespace is z2ui5_cci.cc.
"! The JavaScript ships with this repository as an ABAP class (src/01); see
"! z2ui5_cl_cci for how the abap2UI5 frontend finds it.
CLASS /z2ui5/cl_cci_excel_bridge DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "! Emit &lt;z2ui5_cci:ExcelBridge/&gt; into an existing view.
    "!
    "! Mirrors z2ui5_cl_ui5_view_builder=&gt;tag: the element is added as a
    "! child and the cursor stays on the current node, so the caller can keep
    "! chaining.
    "!
    "! Boolean parameters take `true` / `false` or a binding - pass an ABAP
    "! flag through z2ui5_cl_cci=&gt;bool( ).
    "!
    "! @parameter view              | the builder positioned at the parent element
    "! @parameter id                | control id - what cs_event-control_by_id names
    "! @parameter rows              | client-&gt;_bind( ) of the table to write
    "! @parameter columns           | the fields to write, in order: a table of a
    "!                                structure with key, header and number_format
    "!                                bound with client-&gt;_bind( ), or
    "!                                `MATNR,MAKTX`; empty: every field
    "! @parameter numberformats     | bind: Excel number formats along the columns
    "!                                (a table of strings) or by column key (a
    "!                                structure); NUMBER_FORMAT of a column wins
    "! @parameter target            | a cell address (default A1), `selection` (at the
    "!                                selection's top-left cell) or `newSheet`
    "! @parameter sheetname         | the sheet of a cell address (default: the
    "!                                active one), the name of a new sheet
    "! @parameter astable           | `true` (the default): an Excel table with a header row
    "! @parameter header            | `true` (the default): a header row on a plain range
    "! @parameter maxcells          | the most cells one write or read moves,
    "!                                default 20000, at most 100000
    "! @parameter selection         | bind: a read writes the selected range here, as
    "!                                rows of a structure with components col1,
    "!                                col2, ... (a component left out is skipped)
    "! @parameter selectionaddress  | bind: the address of what was read or selected
    "! @parameter readtext          | `true`: read what the cells show instead of their values
    "! @parameter selectionchange   | `true`: report every new selection (onselectionchange)
    "! @parameter available         | bind: the control writes true once Excel answered
    "! @parameter onwritten         | client-&gt;_event( ... ) after a write; parameters
    "!                                address, rowCount, columnCount
    "! @parameter onread            | client-&gt;_event( ... ) after a read; parameters
    "!                                address, rowCount, columnCount
    "! @parameter onselectionchange | client-&gt;_event( ... ) when the user selected
    "!                                something else; parameter address
    "! @parameter onerror           | client-&gt;_event( ... ) when a write or read
    "!                                failed; parameters message and code -
    "!                                NotAvailable, NoData, TooLarge, InvalidTarget
    "!                                or what Excel reports (AccessDenied, ...)
    "! @parameter result            | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view              TYPE REF TO /z2ui5/cl_ui5_view_builder
        id                TYPE string OPTIONAL
        rows              TYPE string OPTIONAL
        columns           TYPE string OPTIONAL
        numberformats     TYPE string OPTIONAL
        target            TYPE string OPTIONAL
        sheetname         TYPE string OPTIONAL
        astable           TYPE string OPTIONAL
        header            TYPE string OPTIONAL
        maxcells          TYPE string OPTIONAL
        selection         TYPE string OPTIONAL
        selectionaddress  TYPE string OPTIONAL
        readtext          TYPE string OPTIONAL
        selectionchange   TYPE string OPTIONAL
        available         TYPE string OPTIONAL
        onwritten         TYPE string OPTIONAL
        onread            TYPE string OPTIONAL
        onselectionchange TYPE string OPTIONAL
        onerror           TYPE string OPTIONAL
      RETURNING
        VALUE(result)     TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_excel_bridge IMPLEMENTATION.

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
    DATA temp17 LIKE LINE OF temp1.
    DATA temp18 LIKE LINE OF temp1.
    DATA temp19 LIKE LINE OF temp1.
    CLEAR temp1.
    temp2 = |id={ id }|.
    INSERT temp2 INTO TABLE temp1.
    temp3 = |rows={ rows }|.
    INSERT temp3 INTO TABLE temp1.
    temp4 = |columns={ columns }|.
    INSERT temp4 INTO TABLE temp1.
    temp5 = |numberFormats={ numberformats }|.
    INSERT temp5 INTO TABLE temp1.
    temp6 = |target={ target }|.
    INSERT temp6 INTO TABLE temp1.
    temp7 = |sheetName={ sheetname }|.
    INSERT temp7 INTO TABLE temp1.
    temp8 = |asTable={ astable }|.
    INSERT temp8 INTO TABLE temp1.
    temp9 = |header={ header }|.
    INSERT temp9 INTO TABLE temp1.
    temp10 = |maxCells={ maxcells }|.
    INSERT temp10 INTO TABLE temp1.
    temp11 = |selection={ selection }|.
    INSERT temp11 INTO TABLE temp1.
    temp12 = |selectionAddress={ selectionaddress }|.
    INSERT temp12 INTO TABLE temp1.
    temp13 = |readText={ readtext }|.
    INSERT temp13 INTO TABLE temp1.
    temp14 = |selectionChange={ selectionchange }|.
    INSERT temp14 INTO TABLE temp1.
    temp15 = |available={ available }|.
    INSERT temp15 INTO TABLE temp1.
    temp16 = |OnWritten={ onwritten }|.
    INSERT temp16 INTO TABLE temp1.
    temp17 = |OnRead={ onread }|.
    INSERT temp17 INTO TABLE temp1.
    temp18 = |OnSelectionChange={ onselectionchange }|.
    INSERT temp18 INTO TABLE temp1.
    temp19 = |OnError={ onerror }|.
    INSERT temp19 INTO TABLE temp1.
    result = /z2ui5/cl_cci=>tag(
        view = view
        name = `ExcelBridge`
        a    = temp1 ).

  ENDMETHOD.

ENDCLASS.
