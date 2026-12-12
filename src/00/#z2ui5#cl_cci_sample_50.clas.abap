"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Terminal demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_50</em>
"!
"! The support console of a warehouse: a key user types a command, ABAP
"! answers in the same roundtrip. Try help, stock M-4711, bin 02-03-1,
"! orders, move M-4711 02-03-1 05-01-2 10, history. A command it does not
"! know comes back red. The line is edited in the browser - the arrow keys,
"! the history with up and down, Ctrl+L clears the screen.
"!
"! The warehouse, its bins and its stock are made up.
CLASS /z2ui5/cl_cci_sample_50 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    TYPES:
      BEGIN OF ty_s_stock,
        material TYPE string,
        text     TYPE string,
        bin      TYPE string,
        quantity TYPE i,
        unit     TYPE string,
      END OF ty_s_stock.
    TYPES ty_t_stock TYPE STANDARD TABLE OF ty_s_stock WITH DEFAULT KEY.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA output       TYPE string.
    DATA output_id    TYPE i.
    DATA output_state TYPE string.
    DATA prompt       TYPE string.

  PROTECTED SECTION.
    DATA client   TYPE REF TO /z2ui5/if_client.
    DATA t_stock  TYPE ty_t_stock.
    DATA t_done   TYPE string_table.

    METHODS view_display.
    "! the answer to one command into output
    METHODS answer
      IMPORTING
        command TYPE string.
    METHODS say
      IMPORTING
        text  TYPE string
        state TYPE string DEFAULT /z2ui5/cl_cci_terminal=>cs_state-none.
    METHODS stock_of
      IMPORTING
        material      TYPE string
      RETURNING
        VALUE(result) TYPE string.
    METHODS bin_of
      IMPORTING
        bin           TYPE string
      RETURNING
        VALUE(result) TYPE string.
    METHODS move
      IMPORTING
        words TYPE string_table.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_50 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_cci_sample_50=>ty_t_stock.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      CLEAR temp1.
      temp2-material = `M-4711`.
      temp2-text = `Corrugated box 600x400`.
      temp2-bin = `02-03-1`.
      temp2-quantity = 480.
      temp2-unit = `PC`.
      INSERT temp2 INTO TABLE temp1.
      temp2-material = `M-4711`.
      temp2-text = `Corrugated box 600x400`.
      temp2-bin = `05-01-2`.
      temp2-quantity = 120.
      temp2-unit = `PC`.
      INSERT temp2 INTO TABLE temp1.
      temp2-material = `M-2210`.
      temp2-text = `Stretch film 500 mm`.
      temp2-bin = `02-03-1`.
      temp2-quantity = 36.
      temp2-unit = `RL`.
      INSERT temp2 INTO TABLE temp1.
      temp2-material = `M-0815`.
      temp2-text = `Pallet EUR 1200x800`.
      temp2-bin = `07-00-1`.
      temp2-quantity = 64.
      temp2-unit = `PC`.
      INSERT temp2 INTO TABLE temp1.
      t_stock = temp1.
      prompt = `WH01> `.
      say( |Warehouse WH01 - support console\nType help for the commands.| ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( `COMMAND` ) IS NOT INITIAL.
      answer( client->get_event_arg( ) ).
    ENDIF.

  ENDMETHOD.

  METHOD say.

    output       = text.
    output_state = state.
    output_id    = output_id + 1.

  ENDMETHOD.

  METHOD answer.

    DATA lv_line TYPE string.
    DATA lt_word TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_verb TYPE string.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_word.
    DATA temp2 LIKE sy-tabix.
    DATA temp3 TYPE string.
    DATA temp4 TYPE string.
    DATA lv_arg TYPE string.
          DATA lv_stock TYPE string.
        DATA lv_bin TYPE string.
        DATA lv_history TYPE string.
        DATA lv_done LIKE LINE OF t_done.
    lv_line = condense( command ).
    IF lv_line IS INITIAL.
      say( `` ).
      RETURN.
    ENDIF.
    INSERT lv_line INTO TABLE t_done.
    SPLIT lv_line AT ` ` INTO TABLE lt_word.
    DELETE lt_word WHERE table_line IS INITIAL.
    temp2 = sy-tabix.
    READ TABLE lt_word INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_verb = to_lower( <temp1> ).
    CLEAR temp3.
    READ TABLE lt_word INTO temp4 INDEX 2.
    IF sy-subrc = 0.
      temp3 = temp4.
    ENDIF.
    lv_arg = to_upper( temp3 ).

    CASE lv_verb.
      WHEN `help`.
        say( |help                         this list\n|
          && |stock <material>             stock of a material by bin\n|
          && |bin <bin>                    what lies in a bin\n|
          && |orders                       open transfer orders\n|
          && |move <material> <from> <to> <quantity>\n|
          && |                             move stock from one bin to another\n|
          && |history                      the commands of this session| ).
      WHEN `stock`.
        IF lv_arg IS INITIAL.
          say( text  = `stock needs a material, e.g. stock M-4711`
               state = /z2ui5/cl_cci_terminal=>cs_state-warning ).
        ELSE.
          lv_stock = stock_of( lv_arg ).
          IF lv_stock IS INITIAL.
            say( text  = |No stock of { lv_arg }.|
                 state = /z2ui5/cl_cci_terminal=>cs_state-warning ).
          ELSE.
            say( lv_stock ).
          ENDIF.
        ENDIF.
      WHEN `bin`.
        lv_bin = bin_of( lv_arg ).
        IF lv_bin IS INITIAL.
          say( text  = |Bin { lv_arg } is empty or does not exist.|
               state = /z2ui5/cl_cci_terminal=>cs_state-warning ).
        ELSE.
          say( lv_bin ).
        ENDIF.
      WHEN `orders`.
        say( |TO       Material  From     To       Quantity  Status\n|
          && |4000117  M-4711    02-03-1  10-GI-1      40 PC  open\n|
          && |4000118  M-2210    02-03-1  10-GI-1       6 RL  open\n|
          && |4000121  M-0815    07-00-1  01-GR-2      12 PC  in progress| ).
      WHEN `move`.
        move( lt_word ).
      WHEN `history`.
        lv_history = ``.
        LOOP AT t_done INTO lv_done.
          lv_history = |{ lv_history }{ sy-tabix WIDTH = 4 ALIGN = RIGHT }  { lv_done }\n|.
        ENDLOOP.
        say( lv_history ).
      WHEN OTHERS.
        say( text  = |{ lv_verb }: command not found - type help|
             state = /z2ui5/cl_cci_terminal=>cs_state-error ).
    ENDCASE.

  ENDMETHOD.

  METHOD stock_of.

    DATA ls_stock LIKE LINE OF t_stock.
    LOOP AT t_stock INTO ls_stock WHERE material = material.
      result = |{ result }{ ls_stock-bin }  { ls_stock-quantity WIDTH = 6 ALIGN = RIGHT } { ls_stock-unit }  { ls_stock-text }\n|.
    ENDLOOP.

  ENDMETHOD.

  METHOD bin_of.

    DATA ls_stock LIKE LINE OF t_stock.
    LOOP AT t_stock INTO ls_stock WHERE bin = bin.
      result = |{ result }{ ls_stock-material }  { ls_stock-quantity WIDTH = 6 ALIGN = RIGHT } { ls_stock-unit }  { ls_stock-text }\n|.
    ENDLOOP.

  ENDMETHOD.

  METHOD move.
    DATA lv_material TYPE string.
    FIELD-SYMBOLS <temp3> LIKE LINE OF words.
    DATA temp4 LIKE sy-tabix.
    DATA lv_from TYPE string.
    FIELD-SYMBOLS <temp5> LIKE LINE OF words.
    DATA temp6 LIKE sy-tabix.
    DATA lv_to TYPE string.
    FIELD-SYMBOLS <temp8> LIKE LINE OF words.
    DATA temp9 LIKE sy-tabix.
    DATA lv_text LIKE LINE OF words.
    FIELD-SYMBOLS <temp10> LIKE LINE OF words.
    DATA temp11 LIKE sy-tabix.
    DATA temp5 TYPE i.
    DATA lv_quantity LIKE temp5.
    FIELD-SYMBOLS <temp6> TYPE /z2ui5/cl_cci_sample_50=>ty_s_stock.
      DATA lr_from LIKE REF TO <temp6>.
    FIELD-SYMBOLS <temp7> TYPE /z2ui5/cl_cci_sample_50=>ty_s_stock.
      DATA lr_to LIKE REF TO <temp7>.
      DATA temp8 TYPE /z2ui5/cl_cci_sample_50=>ty_s_stock.

    IF lines( words ) <> 5.
      say( text  = `move needs: material, from bin, to bin, quantity - e.g. move M-4711 02-03-1 05-01-2 10`
           state = /z2ui5/cl_cci_terminal=>cs_state-warning ).
      RETURN.
    ENDIF.
    temp4 = sy-tabix.
    READ TABLE words INDEX 2 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_material = to_upper( <temp3> ).
    temp6 = sy-tabix.
    READ TABLE words INDEX 3 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_from = to_upper( <temp5> ).
    temp9 = sy-tabix.
    READ TABLE words INDEX 4 ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_to = to_upper( <temp8> ).
    temp11 = sy-tabix.
    READ TABLE words INDEX 5 ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_text = <temp10>.
    IF lv_text CN `0123456789`.
      say( text  = |{ lv_text } is not a quantity.|
           state = /z2ui5/cl_cci_terminal=>cs_state-error ).
      RETURN.
    ENDIF.
    temp5 = lv_text.
    lv_quantity = temp5.
    READ TABLE t_stock WITH KEY material = lv_material bin = lv_from ASSIGNING <temp6>.
    IF sy-subrc = 0.
      GET REFERENCE OF <temp6> INTO lr_from.
    ELSE.
      CLEAR lr_from.
    ENDIF.
    IF lr_from IS NOT BOUND OR lr_from->quantity < lv_quantity.
      say( text  = |Not enough { lv_material } in { lv_from }.|
           state = /z2ui5/cl_cci_terminal=>cs_state-error ).
      RETURN.
    ENDIF.
    lr_from->quantity = lr_from->quantity - lv_quantity.
    READ TABLE t_stock WITH KEY material = lv_material bin = lv_to ASSIGNING <temp7>.
    IF sy-subrc = 0.
      GET REFERENCE OF <temp7> INTO lr_to.
    ELSE.
      CLEAR lr_to.
    ENDIF.
    IF lr_to IS BOUND.
      lr_to->quantity = lr_to->quantity + lv_quantity.
    ELSE.
      CLEAR temp8.
      temp8-material = lv_material.
      temp8-text = lr_from->text.
      temp8-bin = lv_to.
      temp8-quantity = lv_quantity.
      temp8-unit = lr_from->unit.
      INSERT temp8 INTO TABLE t_stock.
    ENDIF.
    say( text  = |{ lv_quantity } { lr_from->unit } { lv_material } moved from { lv_from } to { lv_to }.|
         state = /z2ui5/cl_cci_terminal=>cs_state-success ).

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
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
                  v = `abap2UI5 - Terminal` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    /z2ui5/cl_cci_terminal=>render( view        = box
                                   output      = client->_bind( output )
                                   outputid    = client->_bind( output_id )
                                   outputstate = client->_bind( output_state )
                                   prompt      = client->_bind( prompt )
                                   command     = client->_event( val = `COMMAND`
                                                                 arg = `${$parameters>/command}` )
                                   height      = `28rem` ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
