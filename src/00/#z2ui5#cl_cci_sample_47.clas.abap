"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ImageCrop demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_47</em>
"!
"! A damage report at the goods receipt. A pallet came in broken; the
"! warehouse worker takes a photo with the phone, cuts it to the damage,
"! and reports it. The photo comes back into ABAP as a data URL - at most
"! 1600 x 1200 pixels and 150 KB, whatever the camera made - ready to be
"! stored as an attachment of the delivery.
"!
"! The delivery, the supplier and the material are made up.
CLASS /z2ui5/cl_cci_sample_47 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA title      TYPE string.
    DATA supplier   TYPE string.
    DATA material   TYPE string.
    DATA delivered  TYPE i.
    DATA damaged    TYPE i.
    DATA kind       TYPE string.
    DATA note       TYPE string.
    DATA photo      TYPE string.
    DATA frame      TYPE string.
    DATA photo_info TYPE string.

  PROTECTED SECTION.
    DATA client   TYPE REF TO /z2ui5/if_client.
    DATA delivery TYPE string.

    METHODS view_display.
    METHODS on_event.
    "! the size of the photo in KB, from the length of its base64
    METHODS photo_kb
      RETURNING
        VALUE(result) TYPE i.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_47 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      delivery  = `180004711`.
      title     = |Goods receipt - delivery { delivery }|.
      supplier  = `Kranich Verpackungen GmbH, Bremen`.
      material  = `M-2210 Corrugated box 600 x 400 x 300`.
      delivered = 480.
      damaged   = 24.
      kind      = `CRUSHED`.
      frame     = `4:3`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.
      WHEN `PHOTO`.
        IF photo IS INITIAL.
          photo_info = `No photo`.
        ELSE.
          photo_info = |Photo { client->get_event_arg( ) } x { client->get_event_arg( 2 ) } pixels, { photo_kb( ) } KB|.
        ENDIF.
      WHEN `FRAME`.
        view_display( ).
      WHEN `REPORT`.
        IF photo IS INITIAL.
          client->message_box_display( text = `Please add a photo of the damage.`
                                       type = `warning` ).
          RETURN.
        ENDIF.
        client->message_toast_display( |Damage of { damaged } pieces reported for delivery { delivery }, with a photo of { photo_kb( ) } KB.| ).
    ENDCASE.

  ENDMETHOD.

  METHOD photo_kb.

    DATA lv_base64 TYPE string.
    lv_base64 = substring_after( val = photo
                                       sub = `,` ).
    result = ( strlen( lv_base64 ) * 3 DIV 4 + 512 ) DIV 1024.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA quantity TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA kinds TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA items TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA frames TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA buttons TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp1 TYPE string_table.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = `xmlns:core`
              v = `sap.ui.core` ).

    /z2ui5/cl_cci=>xmlns( root ).

    page = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - ImageCrop`
            )->ele( `content` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    box->ele( `ObjectHeader`
        )->a( n = `title`
              v = client->_bind( title )
        )->a( n = `number`
              v = client->_bind( delivered )
        )->a( n = `numberUnit`
              v = `pieces delivered`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom`
        )->ele( `attributes`
            )->tag( `ObjectAttribute`
                )->a( n = `title`
                      v = `Supplier`
                )->a( n = `text`
                      v = client->_bind( supplier )
            )->tag( `ObjectAttribute`
                )->a( n = `title`
                      v = `Material`
                )->a( n = `text`
                      v = client->_bind( material ) ).

    form = box->ele( `HBox`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `alignItems`
              v = `End`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    quantity = form->ele( `VBox`
        )->a( n = `class`
              v = `sapUiMediumMarginEnd` ).
    quantity->tag( `Label`
        )->a( n = `text`
              v = `Damaged pieces`
        )->a( n = `labelFor`
              v = `damaged` ).
    quantity->tag( `StepInput`
        )->a( n = `id`
              v = `damaged`
        )->a( n = `value`
              v = client->_bind( damaged )
        )->a( n = `min`
              v = `1`
        )->a( n = `max`
              v = client->_bind( delivered )
        )->a( n = `width`
              v = `10rem` ).

    kinds = form->ele( `VBox`
        )->a( n = `class`
              v = `sapUiMediumMarginEnd` ).
    kinds->tag( `Label`
        )->a( n = `text`
              v = `Damage`
        )->a( n = `labelFor`
              v = `kind` ).
    items = kinds->ele( `Select`
        )->a( n = `id`
              v = `kind`
        )->a( n = `selectedKey`
              v = client->_bind( kind )
        )->ele( `items` ).
    items->tag( n  = `Item`
                ns = `core`
        )->a( n = `key`
              v = `CRUSHED`
        )->a( n = `text`
              v = `Crushed` ).
    items->tag( n  = `Item`
                ns = `core`
        )->a( n = `key`
              v = `WET`
        )->a( n = `text`
              v = `Wet` ).
    items->tag( n  = `Item`
                ns = `core`
        )->a( n = `key`
              v = `TORN`
        )->a( n = `text`
              v = `Torn` ).
    items->tag( n  = `Item`
                ns = `core`
        )->a( n = `key`
              v = `MISSING`
        )->a( n = `text`
              v = `Missing` ).

    frames = form->ele( `VBox` ).
    frames->tag( `Label`
        )->a( n = `text`
              v = `Frame` ).
    buttons = frames->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( frame )
        )->a( n = `selectionChange`
              v = client->_event( `FRAME` )
        )->a( n = `width`
              v = `14rem`
        )->ele( `items` ).
    buttons->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = `4:3`
        )->a( n = `text`
              v = `4:3` ).
    buttons->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = `1`
        )->a( n = `text`
              v = `Square` ).
    buttons->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = ``
        )->a( n = `text`
              v = `Free` ).

    CLEAR temp1.
    INSERT `${$parameters>/width}` INTO TABLE temp1.
    INSERT `${$parameters>/height}` INTO TABLE temp1.
    /z2ui5/cl_cci_image_crop=>render( view        = box
                                     value       = client->_bind( photo )
                                     aspectratio = client->_bind( frame )
                                     maxwidth    = `1600`
                                     maxheight   = `1200`
                                     maxbytes    = `153600`
                                     mimetype    = /z2ui5/cl_cci_image_crop=>cs_type-jpeg
                                     capture     = /z2ui5/cl_cci_image_crop=>cs_capture-environment
                                     change      = client->_event( val   = `PHOTO`
                                                                   t_arg = temp1 )
                                     height      = `26rem` ).

    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( photo_info )
        )->a( n = `class`
              v = `sapUiTinyMarginTop` ).

    box->tag( `TextArea`
        )->a( n = `value`
              v = client->_bind( note )
        )->a( n = `placeholder`
              v = `What happened - e.g. the lower layer of the pallet was crushed by a forklift`
        )->a( n = `rows`
              v = `3`
        )->a( n = `width`
              v = `100%`
        )->a( n = `class`
              v = `sapUiSmallMarginTop` ).

    page->end( )->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`
                      v = `Report damage`
                )->a( n = `type`
                      v = `Emphasized`
                )->a( n = `press`
                      v = client->_event( `REPORT` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
