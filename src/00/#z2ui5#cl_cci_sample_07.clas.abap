"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - demo Font Awesome</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_07</em>
"!
"! One <em>FontAwesome</em> element in the view is the whole setup. After it,
"! two things work that do not otherwise:
"!
"!   sap-icon://fa-brands/github  a Font Awesome icon wherever UI5 takes one
"!   class="fa-solid fa-heart"    Font Awesome's own class names, including
"!                                its animations
"!
"! Both are shown side by side below, with the icon collection and the
"! animation picked from the two dropdowns.
"!
"! Both work out of the box: the stylesheet, the fonts and the table of the
"! icons ship with this repository, for the collections of Font Awesome Free.
CLASS /z2ui5/cl_cci_sample_07 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    TYPES:
      BEGIN OF ty_s_key,
        key  TYPE string,
        text TYPE string,
        "! an icon that exists in this collection
        icon TYPE string,
      END OF ty_s_key.

    DATA t_collection TYPE STANDARD TABLE OF ty_s_key WITH DEFAULT KEY.
    DATA t_animation  TYPE STANDARD TABLE OF ty_s_key WITH DEFAULT KEY.
    DATA collection   TYPE string.
    DATA animation    TYPE string.
    DATA icon         TYPE string.
    DATA icon_uri     TYPE string.
    DATA css_class    TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS model_init.
    METHODS model_refresh.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_07 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.
    IF client->check_on_init( ) IS NOT INITIAL.
      model_init( ).
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA result TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    page = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = `xmlns:core`
              v = `sap.ui.core`
        )->a( n = |xmlns:{ /z2ui5/cl_cci=>c_ns }|
              v = /z2ui5/cl_cci=>c_ns_uri
        )->a( n = `displayBlock`
              v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - Font Awesome` ).

    " one element, and both ways of using Font Awesome are available
    /z2ui5/cl_cci_font_awesome=>render( page ).

    box = page->ele( `VBox`
                    )->a( n = `class`
                          v = `sapUiMediumMargin` ).

    box->tag( `Label`
           )->a( n = `text`
                 v = `collection`
       )->ele( `ComboBox`
           )->a( n = `selectedKey`
                 v = client->_bind( collection )
           )->a( n = `items`
                 v = client->_bind( t_collection )
           )->a( n = `width`
                 v = `20rem`
           )->a( n = `change`
                 v = client->_event( `COLLECTION` )
           )->ele( `items`
               )->tag( n  = `Item`
                       ns = `core`
                   )->a( n = `key`
                         v = `{KEY}`
                   )->a( n = `text`
                         v = `{TEXT}` ).

    box->tag( `Label`
           )->a( n = `text`
                 v = `icon name`
           )->a( n = `class`
                 v = `sapUiSmallMarginTop`
       )->tag( `Input`
           )->a( n = `value`
                 v = client->_bind( icon )
           )->a( n = `width`
                 v = `20rem`
           )->a( n = `change`
                 v = client->_event( `REFRESH` )

       )->tag( `Label`
           )->a( n = `text`
                 v = `animation class`
           )->a( n = `class`
                 v = `sapUiSmallMarginTop` ).

    box->ele( `ComboBox`
        )->a( n = `selectedKey`
              v = client->_bind( animation )
        )->a( n = `items`
              v = client->_bind( t_animation )
        )->a( n = `width`
              v = `20rem`
        )->a( n = `change`
              v = client->_event( `REFRESH` )
        )->ele( `items`
            )->tag( n  = `Item`
                    ns = `core`
                )->a( n = `key`
                      v = `{KEY}`
                )->a( n = `text`
                      v = `{TEXT}` ).

    result = box->ele( `Panel`
                       )->a( n = `headerText`
                             v = `Result`
                       )->a( n = `class`
                             v = `sapUiSmallMarginTop`
                       )->ele( `content`
                           )->ele( `HBox`
                               )->a( n = `alignItems`
                                     v = `Center`
                               )->a( n = `class`
                                     v = `sapUiSmallMargin` ).

    " as a UI5 icon, through the IconPool the control filled
    result->tag( n  = `Icon`
                 ns = `core`
              )->a( n = `src`
                    v = client->_bind( icon_uri )
              )->a( n = `size`
                    v = `4rem`
              )->a( n = `color`
                    v = `#0a6ed1`
              )->a( n = `class`
                    v = client->_bind( css_class )

          )->tag( `Button`
              )->a( n = `text`
                    v = `a button with the same icon`
              )->a( n = `icon`
                    v = client->_bind( icon_uri )
              )->a( n = `class`
                    v = `sapUiMediumMarginBegin` ).

    result->tag( `Text`
              )->a( n = `text`
                    v = client->_bind( icon_uri ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 LIKE sy-subrc.
          FIELD-SYMBOLS <temp2> LIKE LINE OF t_collection.
          DATA temp3 LIKE sy-tabix.

    CASE client->get( )-event.

      WHEN `COLLECTION`.
        " switching the collection brings an icon that exists in it
        READ TABLE t_collection WITH KEY key = collection TRANSPORTING NO FIELDS.
        temp1 = sy-subrc.
        IF temp1 = 0.
          temp3 = sy-tabix.
          READ TABLE t_collection WITH KEY key = collection ASSIGNING <temp2>.
          sy-tabix = temp3.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          icon = <temp2>-icon.
        ENDIF.
        model_refresh( ).

      WHEN `REFRESH`.
        model_refresh( ).

    ENDCASE.

  ENDMETHOD.

  METHOD model_init.

    " Collection AND a matching icon: the two are not interchangeable. `github`
    " exists in fa-brands only, `heart` in fa-solid/fa-regular only - pairing a
    " collection with an icon it does not carry renders nothing at all, which
    " looks like a broken control rather than a wrong combination.
    DATA temp4 LIKE t_collection.
    DATA temp5 LIKE LINE OF temp4.
    DATA temp6 LIKE t_animation.
    DATA temp7 LIKE LINE OF temp6.
    FIELD-SYMBOLS <temp8> LIKE LINE OF t_collection.
    DATA temp9 LIKE sy-tabix.
    CLEAR temp4.
    temp5-key = /z2ui5/cl_cci_font_awesome=>cs_collection-solid.
    temp5-text = `fa-solid`.
    temp5-icon = `heart`.
    INSERT temp5 INTO TABLE temp4.
    temp5-key = /z2ui5/cl_cci_font_awesome=>cs_collection-regular.
    temp5-text = `fa-regular`.
    temp5-icon = `face-smile`.
    INSERT temp5 INTO TABLE temp4.
    temp5-key = /z2ui5/cl_cci_font_awesome=>cs_collection-brands.
    temp5-text = `fa-brands`.
    temp5-icon = `github`.
    INSERT temp5 INTO TABLE temp4.
    t_collection = temp4.

    CLEAR temp6.
    temp7-key = ``.
    temp7-text = `none`.
    INSERT temp7 INTO TABLE temp6.
    temp7-key = `fa-beat`.
    temp7-text = `fa-beat`.
    INSERT temp7 INTO TABLE temp6.
    temp7-key = `fa-bounce`.
    temp7-text = `fa-bounce`.
    INSERT temp7 INTO TABLE temp6.
    temp7-key = `fa-fade`.
    temp7-text = `fa-fade`.
    INSERT temp7 INTO TABLE temp6.
    temp7-key = `fa-flip`.
    temp7-text = `fa-flip`.
    INSERT temp7 INTO TABLE temp6.
    temp7-key = `fa-shake`.
    temp7-text = `fa-shake`.
    INSERT temp7 INTO TABLE temp6.
    temp7-key = `fa-spin`.
    temp7-text = `fa-spin`.
    INSERT temp7 INTO TABLE temp6.
    t_animation = temp6.

    collection = /z2ui5/cl_cci_font_awesome=>cs_collection-brands.
    temp9 = sy-tabix.
    READ TABLE t_collection WITH KEY key = collection ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    icon       = <temp8>-icon.
    animation  = `fa-bounce`.
    model_refresh( ).

  ENDMETHOD.

  METHOD model_refresh.

    icon_uri  = |sap-icon://{ collection }/{ icon }|.
    css_class = animation.

  ENDMETHOD.

ENDCLASS.
