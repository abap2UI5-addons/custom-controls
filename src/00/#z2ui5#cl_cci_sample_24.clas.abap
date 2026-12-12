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
    TYPES ty_t_row TYPE STANDARD TABLE OF ty_s_row WITH EMPTY KEY.

    DATA t_rows TYPE ty_t_row.
    DATA note   TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_24 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      t_rows = VALUE #( ( title = `Hexagon nut M8` selected = abap_true )
                        ( title = `Washer 8.4` )
                        ( title = `Bolt M8 x 40` )
                        ( title = `Spring ring` ) ).
      note = `Delete a character of this text: the list keeps its rows`.
      view_display( ).
    ELSEIF client->check_on_event( ).
      IF client->get( )-event = `DELETE`.
        " the selection is bound: the row that has it goes, the next one takes it
        DATA(lv_index) = line_index( t_rows[ selected = abap_true ] ).
        IF lv_index > 0.
          DELETE t_rows INDEX lv_index.
          lv_index = nmin( val1 = lv_index
                           val2 = lines( t_rows ) ).
          IF lv_index > 0.
            t_rows[ lv_index ]-selected = abap_true.
          ENDIF.
        ENDIF.
      ENDIF.
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA(view) = /z2ui5/cl_ui5_view_builder=>factory( ).

    DATA(root) = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc` ).

    /z2ui5/cl_cci=>xmlns( root ).

    DATA(page) = root->a( n = `displayBlock`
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
