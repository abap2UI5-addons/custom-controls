"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - KeyPress demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_24</em>
"!
"! A list whose selected row goes with the Delete key - while the focus is in
"! the list. In the input field above it the same key deletes a character,
"! as it should: a key bound for the whole page would be taken from it.
CLASS /z2ui5/cl_cci_sample_24 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_row,
        title    TYPE string,
        selected TYPE abap_bool,
      END OF ty_s_row.
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH DEFAULT KEY.

    DATA t_rows TYPE ty_t_row.
    DATA note   TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_24 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_cci_sample_24=>ty_t_row.
      DATA temp2 LIKE LINE OF temp1.
        DATA lv_index TYPE i.
        DATA temp3 LIKE sy-subrc.
        DATA temp5 LIKE sy-subrc.
        DATA temp6 LIKE sy-tabix.
            FIELD-SYMBOLS <temp3> LIKE LINE OF t_rows.
            DATA temp4 LIKE sy-tabix.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      CLEAR temp1.
      CLEAR temp2.
      temp2-title = `Hexagon nut M8`.
      temp2-selected = abap_true.
      INSERT temp2 INTO TABLE temp1.
      CLEAR temp2.
      temp2-title = `Washer 8.4`.
      INSERT temp2 INTO TABLE temp1.
      CLEAR temp2.
      temp2-title = `Bolt M8 x 40`.
      INSERT temp2 INTO TABLE temp1.
      CLEAR temp2.
      temp2-title = `Spring ring`.
      INSERT temp2 INTO TABLE temp1.
      t_rows = temp1.
      note = `Delete a character of this text: the list keeps its rows`.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      IF client->get( )-event = `DELETE`.
        " the selection is bound: the row that has it goes, the next one takes it
        temp5 = sy-subrc.
        temp6 = sy-tabix.
        READ TABLE t_rows WITH KEY selected = abap_true TRANSPORTING NO FIELDS.
        IF sy-subrc = 0.
          temp3 = sy-tabix.
        ELSE.
          temp3 = 0.
        ENDIF.
        sy-subrc = temp5.
        sy-tabix = temp6.
        lv_index = temp3.
        IF lv_index > 0.
          DELETE t_rows INDEX lv_index.
          lv_index = nmin( val1 = lv_index
                           val2 = lines( t_rows ) ).
          IF lv_index > 0.
            temp4 = sy-tabix.
            READ TABLE t_rows INDEX lv_index ASSIGNING <temp3>.
            sy-tabix = temp4.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            <temp3>-selected = abap_true.
          ENDIF.
        ENDIF.
      ENDIF.
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc` ).

    /z2ui5/cl_cci=>xmlns( root ).

    page = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - KeyPress` ).

    page->tag( `Input`
        )->a( n = `value`
              v = client->_bind( note )
        )->a( n = `class`
              v = `sapUiSmallMargin`
        )->a( n = `width`
              v = `30rem` ).

    page->ele( `List`
        )->a( n = `id`
              v = `parts`
        )->a( n = `headerText`
              v = `Click a row, then press Delete`
        )->a( n = `mode`
              v = `SingleSelectMaster`
        )->a( n = `items`
              v = client->_bind( t_rows )
        )->ele( `items`
            )->tag( `StandardListItem`
                )->a( n = `title`
                      v = `{TITLE}`
                )->a( n = `selected`
                      v = `{SELECTED}` ).

    " Delete, while the focus is in the list - and nowhere else
    /z2ui5/cl_cci_key_press=>render( view   = page
                                    keys   = `Delete`
                                    within = `parts`
                                    press  = client->_event( `DELETE` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
