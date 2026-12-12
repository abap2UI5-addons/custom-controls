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
    TYPES ty_t_stock TYPE STANDARD TABLE OF ty_s_stock WITH EMPTY KEY.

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

    me->client = client.

    IF client->check_on_init( ).
      t_stock = VALUE #( ( material = `M-4711` text = `Corrugated box 600x400` bin = `02-03-1` quantity = 480 unit = `PC` )
                         ( material = `M-4711` text = `Corrugated box 600x400` bin = `05-01-2` quantity = 120 unit = `PC` )
                         ( material = `M-2210` text = `Stretch film 500 mm` bin = `02-03-1` quantity = 36 unit = `RL` )
                         ( material = `M-0815` text = `Pallet EUR 1200x800` bin = `07-00-1` quantity = 64 unit = `PC` ) ).
      prompt = `WH01> `.
      say( |Warehouse WH01 - support console\nType help for the commands.| ).
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( `COMMAND` ).
      answer( client->get_event_arg( ) ).
    ENDIF.

  ENDMETHOD.

  METHOD say.

    output       = text.
    output_state = state.
    output_id    = output_id + 1.

  ENDMETHOD.

  METHOD answer.

    DATA(lv_line) = condense( command ).
    IF lv_line IS INITIAL.
      say( `` ).
      RETURN.
    ENDIF.
    INSERT lv_line INTO TABLE t_done.
    SPLIT lv_line AT ` ` INTO TABLE DATA(lt_word).
    DELETE lt_word WHERE table_line IS INITIAL.
    DATA(lv_verb) = to_lower( lt_word[ 1 ] ).
    DATA(lv_arg) = to_upper( VALUE #( lt_word[ 2 ] OPTIONAL ) ).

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
          DATA(lv_stock) = stock_of( lv_arg ).
          IF lv_stock IS INITIAL.
            say( text  = |No stock of { lv_arg }.|
                 state = /z2ui5/cl_cci_terminal=>cs_state-warning ).
          ELSE.
            say( lv_stock ).
          ENDIF.
        ENDIF.
      WHEN `bin`.
        DATA(lv_bin) = bin_of( lv_arg ).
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
        DATA(lv_history) = ``.
        LOOP AT t_done INTO DATA(lv_done).
          lv_history = |{ lv_history }{ sy-tabix WIDTH = 4 ALIGN = RIGHT }  { lv_done }\n|.
        ENDLOOP.
        say( lv_history ).
      WHEN OTHERS.
        say( text  = |{ lv_verb }: command not found - type help|
             state = /z2ui5/cl_cci_terminal=>cs_state-error ).
    ENDCASE.

  ENDMETHOD.

  METHOD stock_of.

    LOOP AT t_stock INTO DATA(ls_stock) WHERE material = material.
      result = |{ result }{ ls_stock-bin }  { ls_stock-quantity WIDTH = 6 ALIGN = RIGHT } { ls_stock-unit }  { ls_stock-text }\n|.
    ENDLOOP.

  ENDMETHOD.

  METHOD bin_of.

    LOOP AT t_stock INTO DATA(ls_stock) WHERE bin = bin.
      result = |{ result }{ ls_stock-material }  { ls_stock-quantity WIDTH = 6 ALIGN = RIGHT } { ls_stock-unit }  { ls_stock-text }\n|.
    ENDLOOP.

  ENDMETHOD.

  METHOD move.

    IF lines( words ) <> 5.
      say( text  = `move needs: material, from bin, to bin, quantity - e.g. move M-4711 02-03-1 05-01-2 10`
           state = /z2ui5/cl_cci_terminal=>cs_state-warning ).
      RETURN.
    ENDIF.
    DATA(lv_material) = to_upper( words[ 2 ] ).
    DATA(lv_from) = to_upper( words[ 3 ] ).
    DATA(lv_to) = to_upper( words[ 4 ] ).
    DATA(lv_text) = words[ 5 ].
    IF lv_text CN `0123456789`.
      say( text  = |{ lv_text } is not a quantity.|
           state = /z2ui5/cl_cci_terminal=>cs_state-error ).
      RETURN.
    ENDIF.
    DATA(lv_quantity) = CONV i( lv_text ).
    DATA(lr_from) = REF #( t_stock[ material = lv_material bin = lv_from ] OPTIONAL ).
    IF lr_from IS NOT BOUND OR lr_from->quantity < lv_quantity.
      say( text  = |Not enough { lv_material } in { lv_from }.|
           state = /z2ui5/cl_cci_terminal=>cs_state-error ).
      RETURN.
    ENDIF.
    lr_from->quantity = lr_from->quantity - lv_quantity.
    DATA(lr_to) = REF #( t_stock[ material = lv_material bin = lv_to ] OPTIONAL ).
    IF lr_to IS BOUND.
      lr_to->quantity = lr_to->quantity + lv_quantity.
    ELSE.
      INSERT VALUE #( material = lv_material
                      text     = lr_from->text
                      bin      = lv_to
                      quantity = lv_quantity
                      unit     = lr_from->unit ) INTO TABLE t_stock.
    ENDIF.
    say( text  = |{ lv_quantity } { lr_from->unit } { lv_material } moved from { lv_from } to { lv_to }.|
         state = /z2ui5/cl_cci_terminal=>cs_state-success ).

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
                  v = `abap2UI5 - Terminal` ).

    DATA(box) = page->ele( `VBox`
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
