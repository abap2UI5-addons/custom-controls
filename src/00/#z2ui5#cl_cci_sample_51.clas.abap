"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Panorama demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_51</em>
"!
"! A rack inspection in the warehouse. Once a year every aisle is checked;
"! the inspector stands in the aisle with a 360-degree camera, and the
"! findings are marked on the photo where they are: a bent upright, a
"! missing lock pin. Turn the photo, press a finding to change it, click
"! the photo where something is wrong to add one. The table of findings is
"! what a real app would store with the inspection; Look at turns the photo
"! to a finding.
"!
"! The warehouse, the aisle, the photo and the findings are made up - the
"! photo is drawn by tools/panorama-photo.mjs.
CLASS /z2ui5/cl_cci_sample_51 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA title     TYPE string.
    DATA inspector TYPE string.
    DATA photo     TYPE string.
    DATA pitch     TYPE /z2ui5/cl_cci_panorama=>ty_angle.
    DATA yaw       TYPE /z2ui5/cl_cci_panorama=>ty_angle.
    DATA hfov      TYPE /z2ui5/cl_cci_panorama=>ty_angle.
    DATA t_finding TYPE /z2ui5/cl_cci_panorama=>ty_t_hot_spot.
    DATA text      TYPE string.
    DATA state     TYPE string.
    DATA info      TYPE string.
    DATA editing   TYPE abap_bool.

  PROTECTED SECTION.
    DATA client   TYPE REF TO /z2ui5/if_client.
    DATA selected TYPE string.
    DATA counter  TYPE i.

    METHODS view_display.
    METHODS on_event.
    METHODS findings_build.
    METHODS select
      IMPORTING
        key TYPE string.
    METHODS info_build.
    "! the photo of the aisle: a JPEG of 1024 x 512 pixels, base64
    METHODS photo_base64
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_51 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      title     = `Rack inspection - warehouse WH01, aisle 07`.
      inspector = `J. Novak, certified rack inspector`.
      photo     = |data:image/jpeg;base64,{ photo_base64( ) }|.
      " it starts at the left rack, where the worst finding is
      yaw       = -100.
      hfov      = 110.
      findings_build( ).
      info_build( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA lv_key TYPE string.
        DATA temp1 TYPE /z2ui5/cl_cci_panorama=>ty_s_hot_spot.
        DATA temp5 TYPE /z2ui5/cl_cci_panorama=>ty_angle.
        DATA temp6 TYPE /z2ui5/cl_cci_panorama=>ty_angle.
        DATA temp2 TYPE /z2ui5/cl_cci_panorama=>ty_s_hot_spot.
        DATA temp3 TYPE /z2ui5/cl_cci_panorama=>ty_s_hot_spot.
        DATA ls_finding LIKE temp2.
        DATA temp4 LIKE LINE OF t_finding.
        DATA lr_finding LIKE REF TO temp4.

    CASE client->get( )-event.
      WHEN `FINDING`.
        select( client->get_event_arg( ) ).
      WHEN `PICK`.
        counter = counter + 1.
        lv_key = |N{ counter }|.
        CLEAR temp1.
        temp1-key = lv_key.
        temp5 = client->get_event_arg( ).
        temp1-pitch = temp5.
        temp6 = client->get_event_arg( 2 ).
        temp1-yaw = temp6.
        temp1-text = `New finding`.
        temp1-state = /z2ui5/cl_cci_panorama=>cs_state-warning.
        INSERT temp1 INTO TABLE t_finding.
        select( lv_key ).
        client->message_toast_display( `Finding added - describe it below.` ).
      WHEN `LOOK`.
        select( client->get_event_arg( ) ).
        CLEAR temp2.
        READ TABLE t_finding INTO temp3 WITH KEY key = selected.
        IF sy-subrc = 0.
          temp2 = temp3.
        ENDIF.
        ls_finding = temp2.
        pitch = ls_finding-pitch.
        yaw   = ls_finding-yaw.
        hfov  = 60.
      WHEN `SAVE`.
        LOOP AT t_finding REFERENCE INTO lr_finding WHERE key = selected.
          lr_finding->text  = text.
          lr_finding->state = state.
        ENDLOOP.
        info_build( ).
      WHEN `REMOVE`.
        DELETE t_finding WHERE key = selected.
        select( `` ).
      WHEN `REPORT`.
        client->message_box_display( |Inspection of aisle 07 closed: { info }.| ).
    ENDCASE.

  ENDMETHOD.

  METHOD select.
    DATA temp1 TYPE xsdboolean.
    DATA temp5 TYPE /z2ui5/cl_cci_panorama=>ty_s_hot_spot.
    DATA temp6 TYPE /z2ui5/cl_cci_panorama=>ty_s_hot_spot.
    DATA ls_finding LIKE temp5.

    selected = key.
    temp1 = boolc( key IS NOT INITIAL ).
    editing  = temp1.
    CLEAR temp5.
    READ TABLE t_finding INTO temp6 WITH KEY key = key.
    IF sy-subrc = 0.
      temp5 = temp6.
    ENDIF.
    ls_finding = temp5.
    text  = ls_finding-text.
    state = ls_finding-state.
    info_build( ).

  ENDMETHOD.

  METHOD info_build.

    DATA temp1 TYPE i.
    DATA temp8 TYPE i.
    DATA temp9 LIKE LINE OF t_finding.
    DATA lv_red LIKE temp1.
    DATA temp2 TYPE i.
    DATA n TYPE i.
    DATA ls_finding LIKE LINE OF t_finding.
    DATA lv_amber LIKE temp2.
    temp8 = 0.
    LOOP AT t_finding INTO temp9 WHERE state = /z2ui5/cl_cci_panorama=>cs_state-error.
      temp8 = temp8 + 1.
    ENDLOOP.
    temp1 = temp8.
    lv_red = temp1.
    n = 0.
    LOOP AT t_finding INTO ls_finding WHERE state = /z2ui5/cl_cci_panorama=>cs_state-warning.
      n = n + 1.
    ENDLOOP.
    temp2 = n.
    lv_amber = temp2.
    info = |{ lines( t_finding ) } findings, { lv_red } red (unload at once), { lv_amber } amber (repair within 4 weeks)|.

  ENDMETHOD.

  METHOD findings_build.

    DATA temp3 TYPE /z2ui5/cl_cci_panorama=>ty_t_hot_spot.
    DATA temp4 LIKE LINE OF temp3.
    CLEAR temp3.
    temp4-key = `F1`.
    temp4-pitch = `-15`.
    temp4-yaw = `-117`.
    temp4-state = /z2ui5/cl_cci_panorama=>cs_state-error.
    temp4-text = `Upright 07-04 bent at the base - unload the bay`.
    INSERT temp4 INTO TABLE temp3.
    temp4-key = `F2`.
    temp4-pitch = `12`.
    temp4-yaw = `-85`.
    temp4-state = /z2ui5/cl_cci_panorama=>cs_state-warning.
    temp4-text = `Beam 07-06, level 3: lock pin missing`.
    INSERT temp4 INTO TABLE temp3.
    temp4-key = `F3`.
    temp4-pitch = `1`.
    temp4-yaw = `0`.
    temp4-state = /z2ui5/cl_cci_panorama=>cs_state-success.
    temp4-text = `Fire extinguisher sign at the end of the aisle visible`.
    INSERT temp4 INTO TABLE temp3.
    temp4-key = `F4`.
    temp4-pitch = `5`.
    temp4-yaw = `90`.
    temp4-state = /z2ui5/cl_cci_panorama=>cs_state-information.
    temp4-text = `Load sign 1000 kg per level - present, readable`.
    INSERT temp4 INTO TABLE temp3.
    t_finding = temp3.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA temp5 TYPE string_table.
    DATA edit TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA described TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA rated TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA ratings TYPE REF TO /z2ui5/cl_ui5_view_builder.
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
                  v = `abap2UI5 - Panorama`
            )->ele( `content` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    box->ele( `ObjectHeader`
        )->a( n = `title`
              v = client->_bind( title )
        )->a( n = `class`
              v = `sapUiSmallMarginBottom`
        )->ele( `attributes`
            )->tag( `ObjectAttribute`
                )->a( n = `title`
                      v = `Inspector`
                )->a( n = `text`
                      v = client->_bind( inspector ) ).

    CLEAR temp5.
    INSERT `${$parameters>/pitch}` INTO TABLE temp5.
    INSERT `${$parameters>/yaw}` INTO TABLE temp5.
    /z2ui5/cl_cci_panorama=>render( view           = box
                                   src            = client->_bind( photo )
                                   pitch          = client->_bind( pitch )
                                   yaw            = client->_bind( yaw )
                                   hfov           = client->_bind( hfov )
                                   hot_spots      = client->_bind( t_finding )
                                   hot_spot_press = client->_event( val = `FINDING`
                                                                    arg = `${$parameters>/key}` )
                                   pick           = client->_event( val   = `PICK`
                                                                    t_arg = temp5 )
                                   height         = `24rem` ).

    box->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginTop sapUiSmallMarginBottom` ).

    edit = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `End`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `visible`
              v = client->_bind( editing ) ).

    described = edit->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMarginEnd` ).
    described->tag( `Label`
        )->a( n = `text`
              v = `Finding`
        )->a( n = `labelFor`
              v = `text` ).
    described->tag( `Input`
        )->a( n = `id`
              v = `text`
        )->a( n = `value`
              v = client->_bind( text )
        )->a( n = `width`
              v = `24rem` ).

    rated = edit->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMarginEnd` ).
    rated->tag( `Label`
        )->a( n = `text`
              v = `Rating` ).
    ratings = rated->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( state )
        )->a( n = `width`
              v = `22rem`
        )->ele( `items` ).
    ratings->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = /z2ui5/cl_cci_panorama=>cs_state-error
        )->a( n = `text`
              v = `Red` ).
    ratings->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = /z2ui5/cl_cci_panorama=>cs_state-warning
        )->a( n = `text`
              v = `Amber` ).
    ratings->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = /z2ui5/cl_cci_panorama=>cs_state-success
        )->a( n = `text`
              v = `Green` ).
    ratings->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = /z2ui5/cl_cci_panorama=>cs_state-information
        )->a( n = `text`
              v = `Note` ).

    edit->tag( `Button`
        )->a( n = `text`
              v = `Save`
        )->a( n = `type`
              v = `Emphasized`
        )->a( n = `press`
              v = client->_event( `SAVE` )
        )->a( n = `class`
              v = `sapUiTinyMarginEnd`
        )->tag( `Button`
            )->a( n = `text`
                  v = `Remove`
            )->a( n = `press`
                  v = client->_event( `REMOVE` ) ).

    box->ele( `List`
        )->a( n = `headerText`
              v = `Findings - press one to turn the photo to it`
        )->a( n = `items`
              v = client->_bind( t_finding )
        )->a( n = `class`
              v = `sapUiSmallMarginTop`
        )->ele( `items`
            )->tag( `StandardListItem`
                )->a( n = `title`
                      v = `{TEXT}`
                )->a( n = `info`
                      v = `{KEY}`
                )->a( n = `type`
                      v = `Active`
                )->a( n = `press`
                      v = client->_event( val = `LOOK`
                                          arg = `${KEY}` ) ).

    page->end( )->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`
                      v = `Close inspection`
                )->a( n = `type`
                      v = `Emphasized`
                )->a( n = `press`
                      v = client->_event( `REPORT` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD photo_base64.

    " in parts: one statement of the whole photo is too long for abaplint
    DATA temp7 TYPE string_table.
    DATA temp9 TYPE string_table.
    DATA temp11 TYPE string_table.
    DATA temp13 TYPE string_table.
    DATA temp15 TYPE string_table.
    DATA temp17 TYPE string_table.
    CLEAR temp7.
    INSERT `/9j/4AAQSkZJRgABAQAAAQABAAD/4gHYSUNDX1BST0ZJTEUAAQEAAAHIAAAAAAQwAABtbnRyUkdCIFhZWiAH4AABAAEAAAAAAABhY3NwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAA9tYAAQAAAADTLQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA` INTO TABLE temp7.
    INSERT `AAAAAAAAAAAAAAAAAAAAAAAAAAlkZXNjAAAA8AAAACRyWFlaAAABFAAAABRnWFlaAAABKAAAABRiWFlaAAABPAAAABR3dHB0AAABUAAAABRyVFJDAAABZAAAAChnVFJDAAABZAAAAChiVFJDAAABZAAAAChjcHJ0AAABjAAAADxtbHVjAAAAAAAAAAEAAAAMZW5VUwAA` INTO TABLE temp7.
    INSERT `AAgAAAAcAHMAUgBHAEJYWVogAAAAAAAAb6IAADj1AAADkFhZWiAAAAAAAABimQAAt4UAABjaWFlaIAAAAAAAACSgAAAPhAAAts9YWVogAAAAAAAA9tYAAQAAAADTLXBhcmEAAAAAAAQAAAACZmYAAPKnAAANWQAAE9AAAApbAAAAAAAAAABtbHVjAAAAAAAAAAEAAAAM` INTO TABLE temp7.
    INSERT `ZW5VUwAAACAAAAAcAEcAbwBvAGcAbABlACAASQBuAGMALgAgADIAMAAxADb/2wBDAAoHBwgHBgoICAgLCgoLDhgQDg0NDh0VFhEYIx8lJCIfIiEmKzcvJik0KSEiMEExNDk7Pj4+JS5ESUM8SDc9Pjv/2wBDAQoLCw4NDhwQEBw7KCIoOzs7Ozs7Ozs7Ozs7Ozs7Ozs7` INTO TABLE temp7.
    INSERT `Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozs7Ozv/wAARCAIABAADASIAAhEBAxEB/8QAGwABAQADAQEBAAAAAAAAAAAAAAIBBAUGAwf/xABREAACAQMBAAwICggFAwIHAAAAEQECAwQFBhITITEyQVFxc5GxFBUzNWFyktEiJTZCUlNUVYGhFiM0YrLBwuEkJkOC` INTO TABLE temp7.
    INSERT `k3Sj0mNkB0WDorTw8f/EABkBAQADAQEAAAAAAAAAAAAAAAACAwQBBf/EADoRAAIBAwAHBQYFAwQDAAAAAAABAgMEERIhMUFRcbETMjNhwRQ0UoGRoQUiQnLRgrLhIyRDU2Ki8P/aAAwDAQACEQMRAD8A4yCKQRYQJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRS` INTO TABLE temp7.
    INSERT `CAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCA` INTO TABLE temp7.
    INSERT `JQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCALQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQ` INTO TABLE temp7.
    INSERT `RaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRa` INTO TABLE temp7.
    INSERT `CAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCALQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCA` INTO TABLE temp7.
    INSERT `JQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQ` INTO TABLE temp7.
    INSERT `RSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCALQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRa` INTO TABLE temp7.
    INSERT `CAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCA` INTO TABLE temp7.
    INSERT `IQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCALQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQ` INTO TABLE temp7.
    INSERT `RSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRS` INTO TABLE temp7.
    INSERT `CAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCALQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCA` INTO TABLE temp7.
    INSERT `IQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQ` INTO TABLE temp7.
    INSERT `RaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCALQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRS` INTO TABLE temp7.
    INSERT `CAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCA` INTO TABLE temp7.
    INSERT `JQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCALQR6Lx3pH3Ha7Y9w8d6R9x2u2PcQy+B3HmedQR6Lx3pH3Ha7Y9xr52qadk4ddmxpVuxcqSuRMON+J5juXwGDioItBEjhCCPrammi9RXXRt6aaomaeeOY7vjvSPuO12x7iLbW46edQR6Lx3pH3Ha7Y9w8d6R9x2` INTO TABLE temp7.
    INSERT `u2Pccy+Ax5nnUEei8d6R9x2u2PcPHekfcdrtj3DL4DHmedQR6Lx3pH3Ha7Y9w8d6R9x2u2PcMvgMeZ51BHQ1PLxsy9RXi4dOLTTSpppW/POaSJI4Qgi0bumZeNh3q68rDpyqaqVFNS3p5wwc9BHovHekfcdrtj3Dx3pH3Ha7Y9xHL4HceZ51BHovHekfcdrtj3Dx3pH3` INTO TABLE temp7.
    INSERT `Ha7Y9wy+Ax5nnUEei8d6R9x2u2PcPHekfcdrtj3DL4DHmedQR6Lx3pH3Ha7Y9x5jH1GzqGRkTZtVW4or4sreczvR2E4qUk3jUjjaTxk+qCLQQBCCPhpup+DbKqrWTajIxqaJ/U1RCe1jf4D1PjvSPuO12x7iVSEqePNZORalk86gj0XjvSPuO12x7jzOyTUMS/rmk3LG` INTO TABLE temp7.
    INSERT `BTYt27kTct0zCuRto4d47Rg6k9HYJvRWT6II9F470j7jtdse4eO9I+47XbHuKcvgSx5nnUEfbZdq2Jd0eKcLAjDu7rTO6W6lKU729BuRqeDf0OzYo02ii/NqiJvuHMwnPBy7/aWuDVNT4sjlaTic1BFo+eRc3DGuXtrttpTNSfCiKWXhHXqMoIjS8ynKtWsmuzG1ivfo` INTO TABLE temp7.
    INSERT `bcRJ6Xx3pH3Ha7Y9wmpQei0ItNZPOoI9F470j7jtdse4eO9I+47XbHuIZfA7jzPOoI9F470j7jtdse4eO9I+47XbHuGXwGPM86gj0XjvSPuO12x7h470j7jtdse4ZfAY8zzqCOhqeXjZl6ivFw6cWmmlTTSt+ec0kSRwhBFo3dMy8bDvV15WHTlU1UqKalvTzhg56CPR` INTO TABLE temp7.
    INSERT `eO9I+47XbHuHjvSPuO12x7iOXwO48zzqCPReO9I+47XbHuHjvSPuO12x7hl8BjzPOoI9F470j7jtdse4eO9I+47XbHuGXwGPM86gj0XjvSPuO12x7jhXZprvV10UbSmqqZinmjmOpt7gfJBFoIkcIQR2sHVNOxsOizf0q3fuUt3JmHO/M8xseO9I+47XbHuI5fA7g86g` INTO TABLE temp7.
    INSERT `j0XjvSPuO12x7h470j7jtdse45l8BjzPOoI9F470j7jtdse4eO9I+47XbHuGXwGPM86gj0XjvSPuO12x7jXztU07Jw67NjSrdi5UlciYcb8TzHcvgMHFQRaCJHCEEfW1NNF6iuujb001RM088cx3fHekfcdrtj3EW2tx086gj0XjvSPuO12x7h470j7jtdse45l8BjzP` INTO TABLE temp7.
    INSERT `OoI9F470j7jtdse4eO9I+47XbHuGXwGPM86gj0XjvSPuO12x7h470j7jtdse4ZfAY8zzqCOhqeXjZl6ivFw6cWmmlTTSt+ec0kSRwhBFo3dMy8bDvV15WHTlU1UqKalvTzhg56CPReO9I+47XbHuHjvSPuO12x7iOXwO48zzqCPReO9I+47XbHuHjvSPuO12x7hl8Bjz` INTO TABLE temp7.
    INSERT `POoI9F470j7jtdse4eO9I+47XbHuGXwGPM86gj0XjvSPuO12x7jzGPqNnUMjImzaqtxRXxZW85nejsJxUpJvGpHG0njJ9UEWggCEEfDTdT8G2VVWsm1GRjU0T+pqiE9rG/wHqfHekfcdrtj3EqkJU8eayci1LJ51BHovHekfcdrtj3HmdkmoYl/XNJuWMCmxbt3Im5bp` INTO TABLE temp7.
    INSERT `mFcjbRw7x2jB1J6OwTeisn0QR6Lx3pH3Ha7Y9w8d6R9x2u2PcU5fAljzPOoI+2y7VsS7o8U4WBGHd3Wmd0t1KUp3t6DcjU8G/odmxRptFF+bVETfcOZhOeDl3+0tcGqanxZHK0nE5qCLR88i5uGNcvbXbbSmak+FEUsvCOvUZQRGl5lOVatZNdmNrFe/Q24iT0vjvSPu` INTO TABLE temp7.
    INSERT `O12x7hNSg9FoRaayedQR6Lx3pH3Ha7Y9w8d6R9x2u2PcQy+B3HmedQR6Lx3pH3Ha7Y9w8d6R9x2u2PcMvgMeZ51BHovHekfcdrtj3Dx3pH3Ha7Y9wy+Ax5nnUEdDU8vGzL1FeLh04tNNKmmlb885pIkjhCCLRu6Zl42HerrysOnKpqpUU1LennDBz0Eei8d6R9x2u2Pc` INTO TABLE temp7.
    INSERT `PHekfcdrtj3Ecvgdx5nnUEei8d6R9x2u2PcPHekfcdrtj3DL4DHmedQR6Lx3pH3Ha7Y9w8d6R9x2u2PcMvgMeZ51BHovHekfcdrtj3HCuzTXerroo2lNVUzFPNHMdTb3A+SCLQRI4Qgi0EAQgi0EAWgikEASgikEASgikEASgikEASgikEASgikEASgikEASgikEASgi` INTO TABLE temp7.
    INSERT `kEASgjS1jLu4WFF2zMRVt4jfh85t49VVzGtXKuNVREz2E3BqCnuZzSWcFI+GdcrsYN+7blV0W6qo6Yg2Ua2pR8V5fU1/wyRj3kHsNbRcq7m6dTfvTE1zVMTMQjoI5Wxjf0en16jronVSVRpHIa4olHE2Px+vzfXjvqO6jibHY/X53rx31FtLwany6kJ9+PzOygikEZi0` INTO TABLE temp7.
    INSERT `4VEf5ruep/TB20caiP8ANtz1P6YO2jTc/o/aiqlv5slHE1mPjTA9eP4oO6jia1Hxpp/rx/FAtPF+T6Ct3TsoIpBGYtORsij4tjrI7pN/Ej/B2Orp7jS2Rx8WR1kd0m/hx/grHV09xpl7vHmypeIz6I1tRj4uyeqq7jbRrajHxbk9VV3FNPvrmWS7rNTQI+KqPWq7zpI5` INTO TABLE temp7.
    INSERT `+x+Pimj1qu86SJ3Hiy5sjT7iJRx9Cu3bt7Mi5crrimqFtqplcJ2kcTY7H6/O9eO+onSX+jU+XU5Lvx+Z2UEUgjMWEoI49Fdf6VXKNtO12nFe9xYO0iypT0MeaTIxlpZJQRSCKyRKCKQQBKCKQQBKCKQQBKCKQQBKCKQQBKCKQQBKCKQQBKCKQQBKCKQQBKCKQQBKCKQQ` INTO TABLE temp7.
    INSERT `BKCKQQBKCKQQBKCKQQBKCKQQBKCKQQBKCKQQBKCNLWMu7hYUXbMxFW3iN+Hzm3j1VXMa1cq41VETPYTcGoKe5nNJZwUj45ldVnDvXaN6qiiZjpRsI1tRj4tyeqq7jkFmSQlsZ8dJyLmXgU3rsxNczMb0LlN1HP2Px8U0etV3nSROukqskuJGm8xTZKOJsfj9fm+vHfUd` INTO TABLE temp7.
    INSERT `1HE2Ox+vzvXjvqLKXg1Pl1Iz78fmdlBFIIzFpwqI/wA13PU/pg7aONRH+bbnqf0wdtGm5/R+1FVLfzZKOJrMfGmB68fxQd1HE1qPjTT/AF4/igWni/J9BW7p2UEUgjMWnI2RR8Wx1kd0m/iR/g7HV09xpbI4+LI6yO6Tfw4/wVjq6e40y93jzZUvEZ9Ea2ox8XZPVVdx` INTO TABLE temp7.
    INSERT `to1tRj4tyeqq7imn31zLJd1mpoEfFVHrVd50kc/Y/HxTR61XedJE7jxZc2Rp9xEo4+hXbt29mRcuV1xTVC21UyuE7SOJsdj9fnevHfUTpL/RqfLqcl34/M7KCKQRmLCUEceiuv8ASq5Rtp2u04r3uLB2kWVKehjzSZGMtLJKCKQRWSJQRSCAJQRSCAJQRSCAJQRSCAJQ` INTO TABLE temp7.
    INSERT `RSCAJQRSCAJQRSCAJQRSCALQRaCOHSEEWggCEEWggCEEWggCEEWggCEEWggCEEWggCEa2RnWMW9as3apiu7KpiIfKjcRwddj420714/igvoQVSei/MrqScY5R20EWgigsONslj4rjrI7pOhhx/grHV09xobJ4+Ko62O6To4Uf4HH6qnuNUvd482UrxGfRGvqFL03Kj/0` INTO TABLE temp7.
    INSERT `a+6TbR8M6l6fk9VV3SZ495Fr2HK2K7+j9Fyr+R2UcTYtXTb0edvO1d2qYccMKDr1ZVEcETJC6uaNOrLSktpbQtq1SK0Ys+iOFscj9fn+vT31HX3e7VxLf5M4+gRXVXmbnvVbpG2/NfzFG7jKhVcE3s3eZKpaTjVgptLOd/kd5CVHDKPj4Peq41z85Mxh89f5GPt677tL` INTO TABLE temp7.
    INSERT `6tF/YUF3qv0TOPbmP0tu1Peijfn/AGwdrdbcfPg4lq3EbK71pyptxE+zEnc8Ft809psu5XOYaKXdW0ooRtcS0m9r2E7ta+l+RxdYqpuargbSWqnPbB3PBrX0fzOJrVFNvVtPiiE64ie2BZe1dr+bR2PjwYuPZdD8ultXDidnd7f0vyG7WvpfkX4Pa+h+Y8GtfR/OTH/v` INTO TABLE temp7.
    result = concat_lines_of( temp7 ).

    CLEAR temp9.
    INSERT `P/H7l/8Asv8Ay+xx9kdyirTIimpzukd0nRxKqacOzTNURMW6YmJn0HP2SWaLemRVTCndI5fRJ0MbHpu4tm5My6qKZldBsnK5VtDUm8v0KIxtXWlraWEfeFPBMSa+pR8WZPVVdx9Jw45K57DW1HHro07ImLjiLdT7DPSrV1UipU963osnRt3BuNT6pny2PR8UUetV3nTR` INTO TABLE temp9.
    INSERT `ydDi74qtTa4HL6WdDdb9PGtv8Cy5u4xrzUota3u1EaNnKVOLjJPVszrPsjhbHI/X5/r099R2IyqfnUzByNjk0xezqqpiIqrhTP4+80W9zSqUKjjLh1Ka1tWp1IqUeJ3EEXERPAEQInn7cf5vuep/TB3UcS3H+cbvqf0wd5Gq5/R+1FNLfzZCObqWoXsTOxLFuKJpvVKr` INTO TABLE temp9.
    INSERT `bRv8MRvHVRwddj420714/igjbRUqmH59DtVtRyjtoItBGctIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIQRaCAIRrZGdYxb1qzdqmK7sqmIh8qNxHB12PjbTvXj+KC+hBVJ6L8yupJxjlHbQRaCKCw42yWP` INTO TABLE temp9.
    INSERT `iuOsjuk6GHH+CsdXT3Ghsnj4qjrY7pOjhR/gcfqqe41S93jzZSvEZ9Ea2pR8WZPVVdxuI1dTj4ryuqq7iin31zLJd1mnsej4oo9arvOmjl7H66LekW9vK+FV3nQqyqI4ImSF3c0YVpaUltZbb21apBaMWfRHC2OR+vz/AF6e+o6+73auJb/JnH0CK6q8zc96rdI235r+` INTO TABLE temp9.
    INSERT `ZyjdxlQquCb2bvMnUtJxqwU2lnO/yO8hKjhlHx8HvVca5+cmYw+ev8jH29d92l9Wi/sKC71X6Js49uY/S27U96KN+f8AbB2t1tx8+DiWrcRsrvWnKm3ET7MSdzwW3zT2my7lc5hopd1bSihG1xLSb2vYTu1r6X5HF1iqm5quBtJaqc9sHc8GtfR/M4mtUU29W0+KITri` INTO TABLE temp9.
    INSERT `J7YFl7V2v5tHY+PBi49l0Py6W1cOJ2d3t/S/Ibta+l+Rfg9r6H5jwa19H85Mf+8/8fuX/wCy/wDL7HH2R3KKtMiKanO6R3SdHEqppw7NM1RExbpiYmfQc/ZJZot6ZFVMKd0jl9EnQxsem7i2bkzLqopmV0GycrlW0NSby/QojG1daWtpYR94U8ExJr6lHxZk9VV3H0nD` INTO TABLE temp9.
    INSERT `jkrnsNbUceujTsiYuOIt1PsM9KtXVSKlT3reiydG3cG41PqmfLY9HxRR61XedNHJ0OLviq1NrgcvpZ0N1v08a2/wLLm7jGvNSi1re7URo2cpU4uMk9WzOs+yOFscj9fn+vT31HYjKp+dTMHI2OTTF7OqqmIiquFM/j7zRb3NKpQqOMuHUprW1anUipR4ncQRcRE8ARAi` INTO TABLE temp9.
    INSERT `eftx/m+56n9MHdRxLcf5xu+p/TB3karn9H7UU0t/NkI5upahexM7EsW4omm9UqttG/wxG8dVHB12PjbTvXj+KCNtFSqYfn0O1W1HKO2gi0EZy0hBFoIAhBFoIAhBFoIAhBFoIAhBFoIAhBFoIAhBFoIAtBG74pz/ALJd9kxXpmbboqrrxblNNMOZmngg5lDBpoIpBHQS` INTO TABLE temp9.
    INSERT `gikEASgikEASgj627Vd65Fu3TNVVXBEcpseKc/7Jd9kZQNJBG74pz/sl32R4pz/sl32TmUMHDp1OmrWKtO3KXTD2+29ETwfib6OJNm5Y2c3rV2iaK4oh0zwx8CDuo0VoRjo43pMrg2854ko8/r0fG+m+vH8UHokef1+PjjTfXj+KCdp4vyfQjW7h3kEfO5k2re9tttPN` INTO TABLE temp9.
    INSERT `B8t1yL3k6NpTzyeZO6pxeitb4LWb4WtSS0nqXF6jn7KIWlR1sd0m5j5FFrDs0TEzVFumJj0o52yTHqt6ZFyuvbVbpEflJ3dMwbuRg2rtqxNc7nTNVURwTMGio687aDjiOt7db3fIriqEK0tLMtS2aka265Fzydvaxznxy8a7Xh3puXP9Ore4eQ6lVqqiVVG/HpNXKric` INTO TABLE temp9.
    INSERT `W9ERw0Vdxg7OkpJ1ajl8/RGrt6mMUoKPy1/VnG2K005Oku5D3O5NELmUT/M7tNqini0xH4HH2M2osaLbqomf1tU11Pn4P5QblddU1S6pnf5y24rUIVp6MNeWV04Vp04qUtWDcmqmnhqiPxOJsYtVVXM+uI+DNyIie33wbh8divkMzr/5FlO7k7eq0vh6lU7dKrBN8Ts7` INTO TABLE temp9.
    INSERT `lPPBFz4Erh3jYNe/x46DzXd1XvNSoQ4HBsUxVsuyap4abUTHZTH8zr3btVCS3zk43yry+pj+k6d/5prva1TShr/THoVW9OGJat7MeEXOeOw5ed+v13Tqbm/G36OWDoHOyPP+neucsas3WeW9kujO3NOCp7N66nptzp5iblFNNEzEb59CbvkpMPbVPiZf2cOB5/ZNMzpc` INTO TABLE temp9.
    INSERT `dbHdJ07P6rHoop34ooiIfog5eyXzXHWx3SdSPJR6puqVqitKbT3y9DPGnB1pLG5epiMrno/M19RyKatMyY2sw7VXcZNfP835HV1dxXQuavaxTe9FlShT0G8H22O2a40W1MxxpqmO06W0mOQ1dj/mPG9Wf4pOiX3N5NV5pre+pTSt4unF53I1qrdNXGpiemDz+x21Teu5` INTO TABLE temp9.
    INSERT `1FTVNyJhel+479yZ3Spc5xNjnwfDK44arqn8P/6XUq9Kpb1dOPw9SMoVKdWGhLidScOqmXbuLpG2yrXDTt47T6VZO0qU09kn0ov2q5W2U+neMUadD/im4/P+TU69b/lipfL+Dz1i5E7LLt2qNrEUb/o+DEHoaaqK4dNUScOKHs0vUVKYm3D33E/AiTsV4NLduqaJPSun` INTO TABLE temp9.
    INSERT `cQcMYktFeT2fQx0Vbz0tJuLy/NfyfZHn9ej430314/ig6/8AirPDG6UnF1i9F7VtOmKZpmmuHE+tBKxuYyraMk08PbyOXNtKNPSi01q2cz0aCKhTDiXARwrONskuXLOmRVbrqoq3SIdMqeCTo4bqwrFUzMzNumZmeg52yqPimOtp7pOxpWHkZOn2JsWa7kU2qHtYa3jT` INTO TABLE temp9.
    INSERT `LHs8X5sqXiMwgjd8U5/2S77I8U5/2S77Jlyi3BpII3fFOf8AZLvsmvctV2bk27lM01U8MTyHcoHyQRSCAJQRSCAJQRSCAJQRuUaZm3KKa6MW5VTVDiYp4YM+Kc/7Jd9k5lDBpII3fFOf9ku+yYr0zNt0VV14tymmmHMzTwQMoYNNBFII6CUEUggCUEUggCUEfW3arvXI` INTO TABLE temp9.
    INSERT `t26Zqqq4IjlNjxTn/ZLvsjKBpII3fFOf9ku+yPFOf9ku+ycyhg4dOp01axVp25S6Ye323oieD8TfRxJs3LGzm9au0TRXFEOmeGPgQd1GitCMdHG9JlcG3nPElHn9ej430314/ig9Ejz+vx8cab68fxQTtPF+T6Ea3cO8gj53Mm1b3tttp5oPluuRe8nRtKeeTzJ3VOL0` INTO TABLE temp9.
    INSERT `VrfBazfC1qSWk9S4vUc/ZRC0qOtjuk3MfIotYdmiYmaot0xMelHO2SY9VvTIrrr21W6RH5Sd3TMG7kYNq7asTXO50zVVEcEzBoqOvO2g44jre3W93yK4qhCtLSzLUtmpGtuuRc8nb2sc5rajj3Z03JquXOC1VK/A69VqqiVVG/HpNDVK4nS8qIj/AEqu4x06dPtI9pUc` INTO TABLE temp9.
    INSERT `nlb/AERolXnoNU4KKxw1/Vmlsfs0XdJt1Vw5iZj8zrU2qKeLTEfgc3QY2mjWdryuZ7ZPtXXVNUuqZ3+clc1qEK89GGvL6kKUK06UVKWrCNyaqaeGqI/E4mxi1VVcz64j4M3IiJ7ffBuHx2K+QzOv/kWU7uTt6rS+HqVzt0qsE3xOzuU88EXPgSuHeNg17/HjoPNd3Ve8` INTO TABLE temp9.
    INSERT `1KhDgcGxTFWy7JqnhptRMdlMfzOvdu1UJLfOTjfKvL6mP6Tp3/mmu9rVNKGv9MehVb04Ylq3sx4Rc547Dl536/XdOpub8bfo5YOgc7I8/wCneucsas3WeW9kujO3NOCp7N66nptzp5iblFNNEzEb59CbvkpMPbVPiZf2cOB5/ZNMzpcdbHdJ07P6rHoop34ooiIfog5e` INTO TABLE temp9.
    INSERT `yXzXHWx3SdSPJR6puqVqitKbT3y9DPGnB1pLG5epiMrno/M19RyKatMyY2sw7VXcZNfP835HV1dxXQuavaxTe9FlShT0G8H22O2a40W1MxxpqmO06W0mOQ1dj/mPG9Wf4pOiX3N5NV5pre+pTSt4unF53I1qrdNXGpiemDz+x21Teu51FTVNyJhel+479yZ3Spc5xNjn` INTO TABLE temp9.
    INSERT `wfDK44arqn8P/wCl1KvSqW9XTj8PUjKFSnVhoS4nUnDqpl27i6Rtsq1w07eO0+lWTtKlNPZJ9KL9quVtlPp3jFGnQ/4puPz/AJNTr1v+WKl8v4PPWLkTssu3ao2sRRv+j4MQehpqorh01RJw4oezS9RUpibcPfcT8CJOxXg0t26pok9K6dxBwxiS0V5PZ9DHRVvPS0m4` INTO TABLE temp9.
    INSERT `vL81/J9kef16PjfTfXj+KDr/AOKs8MbpScXWL0XtW06Ypmmaa4cT60ErG5jKtoyTTw9vI5c20o09KLTWrZzPRoIqFMOJcBHCs42yS5cs6ZFVuuqirdIh0yp4JOjhurCsVTMzM26ZmZ6DnbKo+KY62nuk7GlYeRk6fYmxZruRTaoe1hreNMsezxfmypeIzCCN3xTn/ZLv` INTO TABLE temp9.
    INSERT `sjxTn/ZLvsmXKLcGkgjd8U5/2S77Jr3LVdm5Nu5TNNVPDE8h3KB8kEUggCUEUggCUEUggCUEUggDoeN9Q+1V9kGK9UzrluqivJqmmqJiY3t+DWQRzCGSEEWgjoIQRaCAIQRaCAFq5XYu03LdU0108ExyG1431D7VX2QaqCGEwbXjfUPtVfZA8b6h9qr7INVBHMIZZ56q` INTO TABLE temp9.
    INSERT `9cyNnl+5dqmuuqiHM+pB3ZUQ5mIjnk886qdmmRVRG2qi3Cjn+DSdqMS7enbZFz/bSTvKrUowhHL0V5L6krelFxc5ywsvzf0MV5lL2tqmblXo4Dhazu3jfT5vREbapREcjmIPSxRasU71MUx6OU4GtVU3dc02FvRU/wA4KbXxv9WWdT1LZsZbWklDFKONa1vbtO3RjWbM` INTO TABLE temp9.
    INSERT `Paw45ajFeVao4J20+g+N+qarcuWax53tKitGlHCNPYub0qkss0dkuRN3TYp2sRG6R3SejsxuePRbo3qIpj4McHAeX1/zfHWR3Sept+Tp6ILbipKVpTbe+XoV04RjWkkty9TJoXt+xcj92e43zRuQ7dUeiTzltNW45+x/zHjerPfJsVcerpNfY/5jxvVn+KTYq49XSX3P` INTO TABLE temp9.
    INSERT `jz5vqQo+HHkiT47FfIZnXn2PjsU8hl9eX0fdav8AT1K6vjQ+Z3jXv8eOg2DXv8eOgwF5wsb5V5fUx/SdO/8ANOZjfKvL6mP6Tp3/AJpvve9D9sehRb7Jc31PlyHOyPP+neudHkOdkef9O9cWHjPlL+1i58P5rqj1BN3yUlE3fJSYC889sl81x1sd0nUjyUeqcvZL5rjr` INTO TABLE temp9.
    INSERT `Y7pOpHko9U3VfdKfOXoZ4ePPkvU1zX1DzfkdXV3Gwa+oeb8jq6u4ooeLHmi+p3HyN7Y/5jxvVn+KTonO2P8AmLG9Wf4pOiSu/eKnN9Suj4UeSNW55SrpOJsd4mX10nbueUq6TibHeJl9dJbQ91q/09SFTxofM6N7yhEl3vKEGI1GnpUROyvKcRKsb3/2notrB53SflVl` INTO TABLE temp9.
    INSERT `9R/4HpD0bupOEoaL/THoY6MIyUsre+p86pihOeE89r68c6alv1qfag7+RxY6Tz+qRE63p0TD+FPfBfYXLlV0ZrKw+jKriioxzF41rqdicS5anbWLk+rJmnKqtztci3NM88RvFzk1UUuqNtBdN+xfjayt/kqM0FD/AIZaPk9n/wByNMpyfjR0vNbf/uZx9lNVNej01UVR` INTO TABLE temp9.
    INSERT `MbrTwdEnc0jMycTTrEWLs24qtUNcu8cHZTi0WtMi5Q4d2ImOTgk6unV1zjWqJtzFEW6Zoq54W8eq6klbwjUWtt7Na3GF04upKVN6klt1M63jfUPtVfZA8b6h9qr7INVBFeERyza8b6h9qr7INW7crv3arlyqaq6uGZ5QgjuEgQgi0EAQgi0EAQgi0EAbNGqZ1u3TRRk1` INTO TABLE temp9.
    INSERT `RTTEREb29BnxvqH2qvsg1UEcwhk2vG+ofaq+yDFeqZ1y3VRXk1TTVExMb2/BrIIYQyQgi0EdBCCLQQBCCLQQAtXK7F2m5bqmmungmOQ2vG+ofaq+yDVQQwmDa8b6h9qr7IHjfUPtVfZBqoI5hDLPPVXrmRs8v3LtU111UQ5n1IO7KiHMxEc8nnnVTs0yKqI21UW4Uc/w` INTO TABLE temp9.
    INSERT `aTtRiXb07bIuf7aSd5ValGEI5eivJfUlb0ouLnOWFl+b+hivMpe1tUzcq9HAcLWd28b6fN6IjbVKIjkcxB6WKLVinepimPRynA1qqm7rmmwt6Kn+cFNr43+rLOp6ls2MtrSShilHGta3t2nboxrNmHtYcctRivKtUcE7afQfG/VNVuXLNY872lRWjSjhGnsXN6VSWWaO` INTO TABLE temp9.
    INSERT `yXIm7psU7WIjdI7pPR2Y3PHot0b1EUx8GODgPLa/5vjrI7pPVW/J09EFtxUlK0ptvfL0K6cIxrSSW5epk5Op+bMnqqu46xydS82ZPVVdxjoeLHmupfU7j5Hy0TzPj9E98n1q49XSfLRPM+P0T3yfWrj1dJO694qc31OUPCjyRJ8divkMzrz7Hx2KeQy+vLqPutX+nqQq` INTO TABLE temp9.
    INSERT `+ND5neNe/wAeOg2DXv8AHjoMBecLG+VeX1Mf0nTv/NOZjfKvL6mP6Tp3/mm+970P2x6FFvslzfU+XIc7I8/6d650eQ52R5/071xYeM+Uv7WLnw/muqPUE3fJSUTd8lJgLzz2yXzXHWx3SdSPJR6py9kvmuOtjuk6keSj1TdV90p85ehRDx58l6mua+oeb8jq6u42DX1D` INTO TABLE temp9.
    INSERT `zfkdXV3FFDxY80XVO4+RvbH/ADHjerP8UnROdsf8xY3qz/FJ0SV37xU5vqV0fCjyRq3PKVdJxNjvEy+uk7dzylXScTY7xMvrpLaHutX+nqQqeND5nRveU/AiS73lPwIMRqNPSoidleU4iVY3v/tPRbWDzuk/KrL6j/wPSHo3dScJQ0X+mPQx0YRkpZW99T51TFCc8J57` INTO TABLE temp9.
    INSERT `X14501LfrU+1B38jix0nn9UiJ1vTomH8Ke+C+wuXKrozWVh9GVXFFRjmLxrXU7E4ly1O2sXJ9WTNOVVbna5FuaZ54jeLnJqopdUbaC6b9i/G1lb/ACVGaCh/wy0fJ7P/ALkaZTk/Gjpea2//AHM4+ymqmvR6aqKomN1p4OiTuaRmZOJp1iLF2bcVWqGuXeODspxaLWmR` INTO TABLE temp9.
    INSERT `cocO7ETHJwSdXTq65xrVE25iiLdM0Vc8LePVdSSt4RqLW29mtbjA6cXUlKm9SS26mdbxvqH2qvsgeN9Q+1V9kGqgivCOZZteN9Q+1V9kGrduV37tVy5VNVdXDM8oQR3CQIQRaCAIQRaCAIQRaCAIQRaCALQRSCAJQRSCAJQRSCAJQRSCAJQRSCAJQRSCAPNWaJq2cZFU` INTO TABLE temp9.
    INSERT `cFFqJn2aY/megmTh4/y2zuojuoO4ZfxOtNVIwT1aK6Gi0pxcXJrez45HFjpOBqnnzTumTv5HFjpOBqnnzTumTLYeM+Uv7WXXPh/NdUdW75OTXNi75OTXMSNRzNf83x1kd0nqbfk6eiDy2v8Am+Osjuk9FGZYot0/DcqOCDbWaVpTzxl6GenGUq88LcvU2DSnfiYM16jR` INTO TABLE temp9.
    INSERT `HFoqnp3jW8IuVb1FP8zze1ijcrao9xrbH/MeN6s/xSbFXHq6TQ2PzdvaXbt2J2823FUUr4O/PCdSNPyquGmI6ajXc9o689GDet7vMqo04KlFymlqR8DW2MXrdqzlxXXFLvHTp0m7865RHQ5OPsaxYybmdbmqadzuRvxHC37jVb0bh2tVaOH+XqUVpW6rU/z5Wvod6c7H` INTO TABLE temp9.
    INSERT `j58z0RJ8LuZaqqiYirg5jYjSrPLXXP4wXGmY8fNqn8TGrO6fBGjt7NcWeasXojZPlVqVNqI/hOncvxWvgpGlZx7cbNr1ja/q9zjef7sSejjCx4/0qT0LyzrylBqS7senIyW91bRUsxb/ADPrzOLt97gOdmXdprOBXEcWpo9Z4Hj/AFNHYed2Q2qLet6XFFEUxVXDUcPw` INTO TABLE temp9.
    result = result && concat_lines_of( temp9 ).

    CLEAR temp11.
    INSERT `oO2FlWjW1yWyXRi6u6EqeIwe1dUdLxlP1UdpirUZqpmncuH946Pglj6mj2R4Jj/U0dhh9gr/ABo0+2W3wP6nltkN/dNNinar9ZHL6JOnTk0zbiNrPAfHZbj2rWkRVRbimd1phx0SdPDwrF3Bx667bqqtUzMud+VBtq2dd2lOKkspy++PIzQurbt5txeGl6+ZztvB8M+q` INTO TABLE temp11.
    INSERT `J0/I6uruO7Om40/NmOio0tV02zb0rKrpmt02qp4fQZaNpcxqxbxtRfUuLWUHjK1Hy0DItU6LjU1XIiYiXE9MnTi7bq4tdM9EnF2P4MZWjWrm6bWYmqOB8pvzpNyOLdpnphC8oXCuJvQysvf5nLeVs6UU54eFuLueUq6TibHeJl9dJ1Z07Ko4qnoqOLoMXv8AF02oqqmm` INTO TABLE temp11.
    INSERT `78KIhr/9UkqKqRta2lBru9TlSFN16ahNPb0Ote8oRJi5Vcir4dMxPphE7eOY85VY7GbHbVN2s1tJ+VWX1H/gekPM6Zdot7KMqqupRNhP2T0lNyivi1xV0SejetOUP2R6Hn0IySllfqfU+eRxY6Tgap5807pk7+RxY6Tgap5807pk7YeM+Uv7WRufD+a6o6t3ycmubF3y` INTO TABLE temp11.
    INSERT `cmuYkajnbILlc6ZFE1TNO6RvfhJ6bFoi3i2rTe0oil86g8vr/m+Osjuk9XY4lPqwexTqSVvSjnU3L0POqQi6s35L1LQRSCNJQSgikEASgikEASgikEASgikEASgikEASgikEASgikEASgikEASgikEASgikEASgikEAeas0TVs4yKo4KLUTPs0x/M9BMnDx/ltndRHdQ` INTO TABLE temp11.
    INSERT `dwy/idaaqRgnq0V0NFpTi4uTW9nxyOLHScDVPPmndMnfyOLHScDVPPmndMmWw8Z8pf2suufD+a6o6t3ycmubF3ycmuYkajl6/wCb46yO6T1VvydPRB5bX/N8dZHdJ6KMyxRbp+G5UcEG2s0rSnnjL0M9OMpV54W5epsHJ1LzZk9VV3G1XqNEcWiqeneOdqGRXXp+REUw` INTO TABLE temp11.
    INSERT `tzqfYYqFWPbRWd66mqpb1Ozk2tzK0TzPj9E98n1q49XSami0ZN3SrO5U1TTETDiPTJ0I0/Kq4aYjpqL7rtHc1NGDf5n1I0KcFRi5TS1LofA1tjF63as5cV1xS7x06dJu/OuUR0OTj7GsWMm5nW5qmnc7kb8Rwt+4029G4drVWjh/l6lNaVuq1P8APla+h35zsePnzPRE` INTO TABLE temp11.
    INSERT `mvdzLVVUTEVcHMbEaVZ5a65/GC40zHj5tU/iY1Z3T4Iv7ezXFnmrF6I2T5ValTaiP4Tp3L8Vr4KRpWce3Gza9Y2v6vc43n+7Eno4wseP9Kk9C8s68pQaku7HpyMtvdW0VLMW/wAz68zi7fe4DnZl3aazgVxHFqaPWeB4/wBTR2HndkNqi3relxRRFMVVw1HD8KDthZVo` INTO TABLE temp11.
    INSERT `1tclsl0YuruhKniMHtXVHS8ZT9VHaYq1GaqZp3Lh/eOj4JY+po9keCY/1NHYYfYK/wAaNPtlt8D+p5bZDf3TTYp2q/WRy+iTp05NM24jazwHx2W49q1o8VUW4pndaYcdEnTw8Kxdwceuu26qrVMzLnflQbatnXdpTipLKcvvjyM0Lq27ebcXhpevmc7bwfDPqidPyOrq` INTO TABLE temp11.
    INSERT `7juzpuNPzZjoqNLVdNs29Kyq6ZrdNqqeH0GWjaXMasW8bUX1Li1lB4ytR8tAyLVOi41NVyImIlxPTJ04u26uLXTPRJxdj+DGVo1q5um1mJqjgfKb86Tcji3aZ6YQvKFwrib0MrL3+Zy3lbOlFOeHhbi7nlKuk4mx3iZfXSdWdOyqOKp6Kji6DF7/ABdNqKqppu/CiIa/` INTO TABLE temp11.
    INSERT `/VJKiqkbWtpQa7vU5UhTdemoTT29DrXvKfgRJi5Vcip10zE+mETt45jzlVjsZsdtU2pZNbSflVl9R/4HpDzOmXaLeyjKqrqUTYT9k9JTcor4tcVdEno3rTlD9keh59CMkpZX6n1PnkcWOk4GqefNO6ZO/kcWOk4GqefNO6ZO2HjPlL+1kbnw/muqOrd8nJrmxd8nJrmJ` INTO TABLE temp11.
    INSERT `Go52yC5XOmRRNUzTukb34SemxaIt4tq03tKIpfOoPLa/5vjrI7pPWWOJT6sHsU6klb0o51Ny9DzqkIurN+S9S0EUgjSUEoIpBAEoIpBAEoIpBAEoIpBAEoIpBAHVq0vGpomY1K1MxDW9v/mc1FoI4kwQgi0EdBCCLQQBCCLQQBCPrjWKL9+m3XdptUy/h1cEEoIA6Hin` INTO TABLE temp11.
    INSERT `F+87P5e8+GZg2ca3TVby7d6ZlbWlb3p4TWQRFJ8QeZsfLfO6iO6g7ZwKrldrZrm7Sjb1VWaYiI6KDqxY1G/wq1HSv7mL8SUnXSim/wAsehusorsm5SSWXtLyaoiiHMR0nntUu0+OtPqiXtZlo9FRo8Tv3r1VU+g4ev41rG1vSqbdKiq5Dct/Cg7+H21Z1syWFh9GLqrQ` INTO TABLE temp11.
    INSERT `VPCbbyuW03Zu13vg27cz0b5VGBl3P9Pax+9KO7taaI5KYIqv2aeG5T+EsoVhFeJP0Lfbn/x011PKbJcCvG0qLlddMzusQo6JO1hadYuYli7Xtpmu3TVMPe34NDZfkW7mjxTRMzO60zweiTdx9R3HDs2otOaLdNLmeaDfKnawtYJ61l438MmVVrmdaTTw8Ly4nawdGwb1` INTO TABLE temp11.
    INSERT `uaq71mzMSoiuImZ9O/JuxpGJTCjUrMR6Ij3nmZ1O/M71NFP4G7NyueUy+0UodxfRIk6VWXef3PNbBoUajTwq7T/M9XKjhOHsetW7WlUVUUU01VzVt6ohTUqp4ec2K+PV0l9zfLtZYiV0rZ6CyzpTctxw109p5jYrdt2cjUqrlW1iq5ERPOpq98HUOBonBlddJKldydvV` INTO TABLE temp11.
    INSERT `aXw9Tk7dKrBZ4nq5z8aPnzPRTJdvJt3aZqoaiVwHFN/B8jV638jA7yp5Gn2aByrEbbZ1k1xwUWomfZpj+Z37mTTbTpmWcDE+Web1Ed1B18j5v4mu8uqicMP9MehRQowalniz6+G0/QntPP6/dpva3pkxExtanL9ExJ1Tiav540/pnvOWNzVdbW90ujO3FGChs3rqei8Z` INTO TABLE temp11.
    INSERT `2/q6jNrUablyKNzmH6TmH1xf2mjpMftVXiaewp8D47L64q0aIX+tT3SdfFqizhWbdW/NFumJmPRBxdlvmeOtp7pOxHkY9X+RtqXVRWtN52uXoZY0YOtJeS9T6eF2uarsNXVsm1Vo+ZETLmzWt70EGrqfmzJ6qruKKF3UdSKfFFlS3goNmdi9+1a0O1TcrimZqqlT0nai` INTO TABLE temp11.
    INSERT `/Yq4LtHtQeW0jzXZ6J75N0vubySrzWN76kKVtF04vO5HfhTDiYnoPP7B7NF/UdSt13abVM3IddXBHHOpj+Qo6Dj7Ft6nOmN6ZvzvwXUbzNvVbXDqVVLfFWCzxPceKcWf/mdnsj3mnnaRhWrcVU3rN+ZlTFNMOOyTl3b92i4qa5MRm3Y4drPTBk9ppS7y+yL1RqR1xZwq` INTO TABLE temp11.
    INSERT `Ma3OzXIx4iaaJtxwT+7TJ2a9H5bd7tg4trIWzTIyKqXtbUb0erTB6KnVLE8amun8GarynaVHDSX6Y+W4jbVrqmpaL3vzNOrCzrcKJ28RzVPvOJqc3aNZwJu25pmJnemEz11rKsXuJciZ9MI87slU67pKl/rI/igjZWdNVs05bn57UyVzeTlDFSC2ry3mxVforoW/Enzj` INTO TABLE temp11.
    INSERT `fO9cwse7xrNL54hGrc0e1O/brqon078Hmys68dmH9jYri2lxj9zzOv8Am+Osjuk9ZjcWPVg81snwLuLpsV1VU1UbpEb3DwSd/TL129Ebe1NMTRFVNS3pg3RUo0aKksfml6GSaTnUcWmsL1Ozh4NnJtzVcy7dmYlbWpb/AKeE+/inF+87P5e856CNTT4mMrJsUWL9Vui7` INTO TABLE temp11.
    INSERT `TdphfDp4JPki0ESBCCLQQBCCLQQBCCLQQBCOlTpeNVREzqVqJmGt7e/M0EEcaYN+rS8amiZjUrUzENb2/wDmc1FoIJMEIItBHQQgi0EAQgi0EAQj641ii/fpt13abVMv4dXBBKCAOh4pxfvOz+XvPhmYNnGt01W8u3emZW1pW96eE1kERSfEHmbHy3zuojuoO2cCq5Xa` INTO TABLE temp11.
    INSERT `2a5u0o29VVmmIiOig6sWNRv8KtR0r+5i/ElJ10opv8sehusorsm5SSWXtLyaoiiHMR0nntUu0+OtPqiXtZlo9FRo8Tv3r1VU+g4ev41rG1vSqbdKiq5Dct/Cg7+H21Z1syWFh9GLqrQVPCbbyuW03Zu13vg27cz0b5VGBl3P9Pax+9KO7taaI5KYIqv2aeG5T+EsoVhF` INTO TABLE temp11.
    INSERT `eJP0Lfbn/wAdNdTymyXArxtKi5XXTM7rEKOiTtYWnWLmJYu17aZrt01TD3t+DQ2X5Fu5o8U0TMzutM8Hok3cfUdxw7NqLTmi3TS5nmg3yp2sLWCetZeN/DJlVa5nWk08PC8uODtYOjYN63NVd6zZmJURXETM+nfkjXdLxrOgZ9dGfZqmnHrmKaYjf+DO9wnJnU78zvU0` INTO TABLE temp11.
    INSERT `U/gZ1e5VOkZcTP8Ao1dxVRr0o1IqC3rchUp1ZRbm/ua+xOPiG169XedqVHCcXY98HQsZbziZldMn2r49XSSur1KvNKO99SFG2zTi87jpTctxw109p5jYrdt2cjUqrlW1iq5ERPOpq98HUOBonBlddJKldydvVaXw9RO3SqwWeJ6uc/Gj58z0UyXbybd2maqGolcBxDoY` INTO TABLE temp11.
    INSERT `PkavW/kYHeVPI0+zQOVYjbbOsmuOCi1Ez7NMfzO/cyabadMyzgYnyzzeojuoOvkfN/E13l1UThh/pj0KKFGDUs8WfXw2n6E9p5/X7tN7W9MmImNrU5fomJOqcTV/PGn9M95yxuarra3ul0Z24owUNm9dT0XjO39XUZtajTcuRRucw/Scw+uL+00dJj9qq8TT2FPgfHZf` INTO TABLE temp11.
    INSERT `XFWjRC/1qe6Tr4tUWcKzbq35ot0xMx6IOLst8zx1tPdJ2I8jHq/yNtS6qK1pvO1y9DLGjB1pLyXqfTwu1zVdhq6tk2qtHzIiZc2a1vegg1dT82ZPVVdxRQu6jqRT4osqW8FBszsXv2rWh2qblcUzNVUqek7UX7FXBdo9qDy2kea7PRPfJul9zeSVeaxvfUhStounF53I` INTO TABLE temp11.
    INSERT `78KYcTE9B5/YPZov6jqVuu7Tapm5Drq4I451MfyFHQcfYtvU50xvTN+d+C6jeZt6ra4dSqpb4qwWeJ7jxTiz/wDM7PZHvNPO0jCtW4qpvWb8zKmKaYcdknLu37tFxU1yYjNuxw7WemDJ7TSl3l9kXqjUjrizhUY1udmuRjxE00Tbjgn92mTs16Py273bBxbWQtmmRkVU` INTO TABLE temp11.
    INSERT `va2o3o9WmD0VOqWJ41NdP4M1XlO0qOGkv0x8txG2rXVNS0XvfmadWFnW4UTt4jmqfecTU5u0azgTdtzTMTO9MJnrrWVYvcS5Ez6YR53ZKp13SVL/AFkfxQRsrOmq2actz89qZK5vJyhipBbV5bzYqv0V0LfiT5xvneuYWPd41ml88QjVuaPanft11UT6d+DzZWdeOzD+` INTO TABLE temp11.
    INSERT `xsVxbS4x+55jX/N8dZHdJ63G4serB5vZPgXcXTYrqqpqo3SIccPBJ3tMvXb0Rt7U0xNEVU1LemDdFSjRoqSx+aXoZJpOdRxaawvU7OHg2cm3NVzLt2ZiVtalv+nhPv4pxfvOz+XvOegjU0+JjKybFFi/Vbou03aYXw6eCT5ItBEgQgi0EAQgi0EAQgi0EAQgi0EAWgjq` INTO TABLE temp11.
    INSERT `qOaAo5oAOUgjqqOaAo5oAOUgjqqOaAo5oAOUgjqqOaAo5oAOUgjqqOaAo5oAOUgjqqOaAo5oAPz+K6bWz7IuVyqabcOf9lJ269Ws08Siqrp3jiap8us/qqP4aD68hR+IXE4TjGPwroXWtGMouT4s6tjUK79dUbSmmIjpOLrVU3NkOlbff+FPJ6YN/A49fQaGr/KHS/Wn` INTO TABLE temp11.
    INSERT `vM9lWqSrPL3S6MtuKcYw1LeuqOzfmZty5NY2b3k5NblPMNZyNk3muOsjuk2qeJT0Grsm81x1kd0m1TxKeg31PdKfOXoUU/HnyXqVHDB2Djxwwdgws0M5+iQtKtx+9X/HUfSvj1dMk6PC02mP36/46iq+PV0yWV/FlzZXT7i5GDgaJwZXXSd84GicGV10mqh7tV/p6ldT` INTO TABLE temp11.
    INSERT `xofPodQ38HyNXrfyNA38HyM+t/KDCaGcrE+Web1Ed1B18j5v4nJxPlnm9RHdQdbI4KTbe96H7Y9DNb7Jc31PicTV/PGn9M952+Q4mr+eNP6Z7xYeN8pf2s7c9z5rqjoH1xf2mjpPlHCfXF/aaOkxGk1tlvmeOtp7pOxHkY9X+Rx9lvmeOtp7pOzHkY9X+Rtq+6U+cvQy` INTO TABLE temp11.
    INSERT `w8efJepqmrqfmzJ6qruNo1tT82ZPVVdxnoeLHmupbU7j5GhpHmuz0T3ybpp6R5qs9E98m4WXfvFTm+ooeFHkjp4/kKOg4+xfyeb/ANRJ2MfyFHQcfYvxM3/qJLKHutX+nqVVPGh8zqX/ACn4HzPpf8p+B8zCaThU/KjK6qO6k6RzaflRldVHdSdLkN973oftj0M9vslz` INTO TABLE temp11.
    INSERT `fU2sDylfQc/WN/ZDpfrT3wdDA49fQaGr/KHS/WnvFh4z5S/tZy57nzXVHcuXblFDprmCKc+7HGimr8Be8nJrcpkjVqR2MudOL2o0dluXF7Roo2m1ndaZ4fRJ3NLvW68Kxapqddu1TFULgURB5rZN5rjrI7pPR7GIeTc6qO+D2IV5u3pp73L0MEqUVUm1uS9TfQR1VHNA` INTO TABLE temp11.
    INSERT `Uc0FxUcpBHVUc0BRzQAcpBHVUc0BRzQAcpBHVUc0BRzQAcpBHVUc0BRzQAcpBHVUc0BRzQAcpBHVUc0BRzQAcpBHVUc0BRzQAcpBHVUc0BRzQAcpBHVUc0BRzQAcpBHVUc0BRzQAcpBHVUc0BRzQAfn8V02tn2RcrlU024c/7KTt16tZp4lFVXTvHE1T5dZ/VUfw0H15` INTO TABLE temp11.
    INSERT `Cj8QuJwnGMfhXQutaMZRcnxZ1bGoV366o2lNMRHScXWqpubIdK2+/wDCnk9MG/gcevoNDV/lDpfrT3meyrVJVnl7pdGW3FOMYalvXVHZvzM25cmsbN7ycmtynmGs5GybzXHWR3SbVPEp6DV2Tea46yO6Tap4lPQb6nulPnL0KIePPkvUqOGDc1bzRl9TV3GnHDBuat5o` INTO TABLE temp11.
    INSERT `y+pq7pM1HxY80W1e4+R8dj/mLG9Wf4pPtXx6umT47H/MWN6s98n2r49XTJO794qc31IUPCjyRg4GicGV10nfOBonBlddJdQ92q/09SNTxofPodM6GD5Gr1v5HPOhg+Rn1v5QYTQzlYnyzzeojuoOvkfN/E5OJ8s83qI7qDrZHBSbb3vQ/bHoZrfZLm+p8Tiav540/pnv` INTO TABLE temp11.
    INSERT `O3yHE1fzxp/TPeLDxvlL+1nbnufNdUdA+uL+00dJ8o4T64v7TR0mI0mtst8zx1tPdJ2I8jHq/wAjj7LfM8dbT3SdmPIx6v8AI21fdKfOXoZYePPkvU1TV1PzZk9VV3G0a2p+bMnqqu4z0PFjzXUtqdx8jQ0jzXZ6J75N009I81Weie+TcLLv3ipzfUUPCjyR08fyFHQc` INTO TABLE temp11.
    INSERT `fYv5PN/6iTsY/kKOg4+xfiZv/USWUPdav9PUqqeND5nUv+U/A+Z9L/lPwPmYTScKn5UZXVR3UnSObT8qMrqo7qTpchvve9D9sehnt9kub6m1geUr6Dn6xv7IdL9ae+DoYHHr6DQ1f5Q6X6094sPGfKX9rOXPc+a6o7ly7coodNcwRTn3Y40U1fgL3k5NblMkatSOxlzp` INTO TABLE temp11.
    INSERT `xe1Gjsty4vaNFG02s7rTPD6JO5pd63XhWLVNTrt2qYqhcCiIPNbJvNcdZHdJ6PYxDybnVR3wexCvN29NPe5ehglSiqk2tyXqb6COqo5oCjmguKjlII6qjmgKOaADlII6qjmgKOaADlII6qjmgKOaADlII6qjmgKOaADlII6qjmgKOaADxsbMNRmmJ3HG34oni1cs7/zh` INTO TABLE temp11.
    INSERT `OzDUYpmdxxt6K54tXJO9844NPEp9W13iriVerd7zpw95h6pfyJsxXTbjdL9NuVE8E2N05+f8jqnndN42L/1dH/4kHojgAAOHQAAAAAAAAD8+1X5dZ/U0fw0H15D5ar8us/qqP4aD67y4Y7TD+JtKsv2robrKLdN4W9m1gcevoNDV/lDpfrT3m7h3KLdVU1V0xExyyc7V` INTO TABLE temp11.
    result = result && concat_lines_of( temp11 ).

    CLEAR temp13.
    INSERT `r1urX9MqiuJimqXMTwb5TYSXbPX+mX9rJ3UJaGzeuqO7e8nPSa3KfS7k2ZomIuUyfDdrb48GDSjxNPZz4M5eybzXHWR3SbVPEp6DT2SXKKtMiKaomd0juk3KZjaU78cBvqSXsdPXvl6GenCXbzWNy9S44YOucdw4347TpeF2PrIMLlHiaHTnwZ8NKhYER/6lz+OozXx6` INTO TABLE temp13.
    INSERT `umT5adlWKcWaZuKYu3OSfp1FVX7U1TMVxwk6s49pLXvZGnTnorUyoOBonBlddJ3IvW/pHC0SYWTv/wCtJroSj7LV1/D1KalOfbQWHv6HVN/B8jPrfyg581Rzm3i5Nm1bmmutTtnwSYNOPE09lU+F/Q0MT5Z5vUR3UHXyOCk4eNkWqdl+Zdmr4E2IiJU/uHWvZVmuKdrW` INTO TABLE temp13.
    INSERT `16JN19KOlDX+iPQy21ObUsJ959THIcTV/PGn9M95193tLjflJxtVuU16vgTTLUz3j8PlHttv6Zf2s7dU5qnrT2rqjpRwn1xf2mjpPjFUPhPpj3aKL9NVVSiJ5jFpx4mrsqnwv6Hw2W+Z462nuk7MeRj1f5HC2U5Nq7pUU0Vud1pngnmk60ZmPuURum/teaeY21ZR9jp6` INTO TABLE temp13.
    INSERT `98vQyQpz7eaw9i9SDW1PzZk9VV3H13e19L8pNbUb1udNyYirfm1Vyegz0Jx7WOveupdVpT0H+V7DV0jzVZ6J75NyDS0mY8V2d/knvk3ImOcsu5x9oqa976nKFObpR1PYuh1MfyFHQcfYvxM3/qJOnYyrFNqmmbkRMRv7xyNjV+1bozNvXEO/MwW0JR9lra/h6lVWnPto` INTO TABLE temp13.
    INSERT `LD39DsX/ACn4HzF2/aqrcVwiN2t/TgwaUeJp7OfBnFp+VGV1Ud1J0uQ5lFUTsnypid6bUd1J0nC4YPQvZLShr/THoZ7aEmpav1PqbeBx6+g0NX+UOl+tPebmHdt26qprqiImDn6tetVa/plVNcTFNUuebfOWEl2z1/pl/azl1CShrW9dUd295Oek1uU+t3Is1UKLlMz0` INTO TABLE temp13.
    INSERT `nw3Sh8entMGkuJo0JcDlbJvNcdZHdJ6PYx+03Oqjvg83slrpq0yIiqJndI4J9EnpNjH7Tc348lHfB69NrsKPOXoYZxanU1bl6npQAbDIAAAAAAAAAAAAADzusa9q+BqNePiaHdy7NMRMXaaapiXHog5KSisstpUZVZaMeuOp6IHndH17V8/UaMfL0O7iWaomZu1U1REK` INTO TABLE temp13.
    INSERT `PTB6IRkpLKFWjKlLRl1z0AAOlQAAAAAAAAAAAB+far8us/qaP4aD68h8tV+XWf1VH8NB9d5cMdph/E2lWX7V0N1lFum8LezawOPX0Ghq/wAodL9ae83cO5RbqqmqumImOWTnatet1a/plUVxMU1S5ieDfKbCS7Z6/wBMv7WTuoS0Nm9dUd295Oek1uU+l3JszRMRcpk+` INTO TABLE temp13.
    INSERT `G7W3x4MGlHiaeznwZy9k3muOsjuk2qeJT0GnskuUVaZEU1RM7pHdJuUzG0p344DfUkvY6evfL0M9OEu3msbl6lxwwbereaMvqau6TTcON+O0++q5NmrSsqmLkTM2qojsM1CUe1jr3rqW1ac9B6nsZjY/5ixvVnvk+1fHq6ZNTQcmzRomPTVXETES4Xpk2Kr9qapmK44S` INTO TABLE temp13.
    INSERT `d3KPtFTX+p9SNCnN0o6nsRUHA0Tgyuuk7kXrf0jhaJMLJ3/9aS6hKPstXX8PUhUpz7aCw9/Q6pv4PkZ9b+UHP20c5t4uTZtW5prrU7Z8EmDTjxNPZVPhf0NDE+Web1Ed1B18jgpOHjZFqnZfmXZq+BNiIiVP7h1r2VZrina1teiTdfSjpQ1/oj0MttTm1LCfefUxyHE1` INTO TABLE temp13.
    INSERT `fzxp/TPedfd7S435ScbVblNer4E0y1M94/D5R7bb+mX9rO3VOap609q6o6UcJ9cX9po6T4xVD4T6Y92ii/TVVUoieYxaceJq7Kp8L+h8NlvmeOtp7pOzHkY9X+RwtlOTau6VFNFbndaZ4J5pOtGZj7lEbpv7XmnmNtWUfY6evfL0MkKc+3msPYvUg1tT82ZPVVdx9d3t` INTO TABLE temp13.
    INSERT `fS/KTW1G9bnTcmIq35tVcnoM9Cce1jr3rqXVaU9B/lew1dI81Weie+Tcg0tJmPFdnf5J75NyJjnLLucfaKmve+pyhTm6UdT2LodTH8hR0HH2L8TN/wCok6djKsU2qaZuRExG/vHI2NX7VujM29cQ78zBbQlH2Wtr+HqVVac+2gsPf0Oxf8p+B8xdv2qq3FcIjdrf04MG` INTO TABLE temp13.
    INSERT `lHiaeznwZxaflRldVHdSdLkOZRVE7J8qYnem1HdSdJwuGD0L2S0oa/0x6Ge2hJqWr9T6m3gcevoNDV/lDpfrT3m5h3bduqqa6oiJg5+rXrVWv6ZVTXExTVLnm3zlhJds9f6Zf2s5dQkoa1vXVHdveTnpNblPrdyLNVCi5TM9J8N0ofHp7TBpLiaNCXA5WybzXHWR3Sej` INTO TABLE temp13.
    INSERT `2MftNzqo74PN7Ja6atMiIqif1kcE+iT0mxj9pub8eSjvg9em12FHnL0MM4tTqaty9T0oANhkAAAAAAAAABrahkV4mnZORbiJrtWqq6Yq4HEM2TR1rzJnf9PX3SAec/S7UNvtdxxlt9rxavovnJjZhqMxE7jjb8UTxauWd/5xxP8AV/8Aqf0kU8Wn1bfeSOCniU+ra7xV` INTO TABLE temp13.
    INSERT `xKvVu9519rR9GOw+1mu1R8G5Zorplt0w9/hKKlWUY5jHPkSjFN62dLTeNi/9XR/+JB6I8lXaq2sXca5VNMS1E78Sl3bx8PCsj6+57ckKNzCssx+m9cyUoOO09oDxfhWR9fc9uR4VkfX3Pbku0iOD2gPF+FZH19z25HhWR9fc9uRpDB7QHi/Csj6+57cjwrI+vue3I0hg` INTO TABLE temp13.
    INSERT `9oDxfhWR9fc9uR4VkfX3PbkaQwfOvHt5f/xLyrF2Jmiq1DUrgt0yejnY7p/0bkf7zxWJXXVssybk11TXFmFU5fBTB3N2vfXXPbkrv50O0jpwy9FdC61ddQehLCyzsfo3gf8Aqx/u/seX2S6ZYwtkGkWrU17W9ciKttL4aoje7Tcu5N+iImL9z25OFq1y5f1fT9vcqmaa` INTO TABLE temp13.
    INSERT `nEzLW/EnLF2zrao41PoyVxK50Ncs611Pb/ozhfWX/aj3GP0Yw+S9f7Y9xxrORkXbkUeEXI9O2k2JoyeTKue1PvMejZv9KL+1u1+pmhsz0WxgaLTet3LlU7tTSqlzSdfC2O2MnAx79V+5FVy1TXMQlEzESed2U0340mN0vVV07rG9NUzySb2NVlWsW1b3ev4FERvVyt6D` INTO TABLE temp13.
    INSERT `dOnau1gmljLx9smeNe5VaTTecL1O1Oxex9oudkGP0Xs/aa/Zg5W7ZX19z25I8Mv/AGi57UmPsLR7l9TR7Vd8X9DV0HFjP1rUtLqrminDu17WuIc1fDmOA9B+i1H2ur2P7njtIpyrGt5+TO6UUXaqlXE8b4R34u5kxExcvTE/vSX17Wz09SX1/wAldO8u1HvP6f4Ol+i1` INTO TABLE temp13.
    INSERT `P2uf+P8Aueb2J6VGoXtRtbtue4XY39q29t6f3To7tl/WXu2ThbHbl23fzporrp21cOYmYe/UX0ba39nqpR1at74lVS7uHVhJy1rO5cD1/wCisfbP+3/cx+iv/vf+1/c5vhOR9fd9qTHhWR9fc9uTH7FbfD93/Jo9uuvi+y/g0LOlf55yNO3b/Sj9Ztf3aauBnov0Vn7Z` INTO TABLE temp13.
    INSERT `/wBr+55Ci9c/S65c3Srb7TjOXxYO54VkfX3Pbk2XdpQk4Nx/St74Gehe3EVLEt73I6f6Kyv2yP8Aj/uec1/SpwNd0qzu26btXtXtUnVEc/pOh4VkfX3Pbk4et3rleq6fVVcqqmmuFMzMr4UCys6Ea2qO573wYuL24lDEpb1uXE9f+is/bI/4/wC4/RWftkf8f9zmeFZH` INTO TABLE temp13.
    INSERT `19z25HhWR9fc9uTH7DbfD92aPb7n4vsv4NXZdok6fo8X/CN0/W00raLkn0nXw9jfhOFYv+F7XdbdNe13Npw+c85skv3bmmRTXdrqjdI3pqmeSToYeTfjCsRF65ERbp3ttPMbJ2dB2sE46k3vfkZ43twq0pKWtpbl5nZ/RX/3v/a/uamr7G4x9HzL3he23OzVUtzTUT6T` INTO TABLE temp13.
    INSERT `4eE5H1932pNbUr+RVpmTFV25MTaqcTVPMZ6VnbqpFqO9b3/JbO+uXBpy+y/g+uxfRI1HQbN+cibe/VSto+Cek7EbFqftk/8AH/c8xsfvX7ek26aLlymNtUoiZiOE6fhGT9dd9qSd1a2zrzbjve9kaN5cqnFKWrC3L+DqRsWo+11ex/c85sS0qnUL2o2qrs0RYuwpiG3N` INTO TABLE temp13.
    INSERT `X/ib05V+OG/c9uTibHrt21dzaqbldMVVxvxMw+H3llG3tlb1VjVq3+ZGpdXLqwbetZ3eR7L9FrP2mv2YM/ovY+03OyDlUXMu5Ttqbt2Y9eS48Nn/AFbn/IYuwtFuX1L/AGq74v6HMs6Xb/T3I0/dKtpuUfC5eJTJ6b9GMX6+7+XuPHW4v/pffq3SqK6bcTNW2lra0xw/` INTO TABLE temp13.
    INSERT `idvdcn7Rc9uTZeU7XMNJLux6FFCtcpS0W9rOvGxjD5b17tj3Hmtkml2MHX9ItWq7lVN65EVbaYe/VEb296TcryMiiHu9yf8AfJw9WuXL+r6ft7lczTU4mamt+JOWMbVVfyrc+jO3FS6lD8z3rqe4jY1gx8+97Ue4zGxvAjluz/u/scOxkX7t2KKr92I9Fcm2q4jy96f9` INTO TABLE temp13.
    INSERT `8mH/AGi/T9jR2l18ZobNdIxcHQ6btmK9tu1Mb9T3lJ6LQ8CxYwcfJt0zFy9YomuZnniJPJ7LNt4nh111fraeNVM8km7Teu2rFuii7cppppiIiKp3oR6ClQ7Cnox3yx5bDI3WdSelLcs/c9mDxfhWR9fc9uR4VkfX3PbklpFWD2gPF+FZH19z25HhWR9fc9uRpDB7QHi/` INTO TABLE temp13.
    INSERT `Csj6+57cjwrI+vue3I0hg9oDxfhWR9fc9uR4VkfX3PbkaQwe0B4vwrI+vue3JtWt3pp3XIyLlFPNt5clNa5hRWZfTe+RKMHJ6j0t2/bszEV1KZ5D6nkL+dcuSqKppiOV78ny8KyPr7ntyco1KssyqLHBb/mJRitSPaHytX7d6ZiipzHIeQ8KyPr7ntyfWxnXLcquqaon` INTO TABLE temp13.
    INSERT `le/ArVKscSprPFb/AJCMYvUz14PK3d3qp3THyLldHNt5cGr4VkfX3Pbk7RuYVlmP03rmJQcXrPaA8X4VkfX3PbkeFZH19z25LtIjg9oDxfhWR9fc9uR4VkfX3PbkaQwe0B4vwrI+vue3I8KyPr7ntyNIYPaA8X4VkfX3PbkeFZH19z25GkMHzrx7eX/8S8qxdiZoqtQ1` INTO TABLE temp13.
    INSERT `K4LdMno52O6f9G5H+88ViV11bLMm5NdU1xZhVOXwUwdzdr311z25K7+dDtI6cMvRXQutXXUHoSwss7H6N4H/AKsf7v7Hl9kumWMLZBpFq1Ne1vXIirbS+GqI3u03LuTfoiJi/c9uThatcuX9X0/b3KpmmpxMy1vxJyxds62qONT6MlcSudDXLOtdT2/6M4X1l/2o9xj9` INTO TABLE temp13.
    INSERT `GMPkvX+2PccazkZF25FHhFyPTtpNiaMnkyrntT7zHo2b/Si/tbtfqZobM9FsYGi03rdy5VO7U0qpc0nXwtjtjJwMe/VfuRVctU1zEJRMxEnndlNN+NJjdL1VdO6xvTVM8km9jVZVrFtW93r+BREb1creg3Tp2rtYJpYy8fbJnjWuVWk03nC9TtTsXsfaLnZBpaxsctY+` INTO TABLE temp13.
    INSERT `jZl6MiuZt2K6lNMb6iTW3bK+vue3Jp6llXqtNyaZv3JibVUTE1Tv7xRRo2naRaS2reW1Lm60Gm39DY2LaLRqOg2b9V+qidtVSopfBJ1/0Wo+11ex/c8xoF69a0m3TF2uiJmqYiKpjlOrF3MmImLl6Yn96Sy6trV15tpZy9/mQo3dzGnFJ6sLcdL9Fqftc/8AH/c83sT0` INTO TABLE temp13.
    INSERT `qNQvaja3bc9wuxv7Vt7b0/unR3bL+svdsnC2O3Ltu/nTRXXTtq4cxMw9+oto21v7PVSjq1b3xIVLu4dWEnLWs7lwPX/orH2z/t/3Mfor/wC9/wC1/c5vhOR9fd9qTHhWR9fc9uTH7FbfD93/ACaPbrr4vsv4NCzpX+ecjTt2/wBKP1m1/dpq4Gei/RWftn/a/ueQovXP` INTO TABLE temp13.
    INSERT `0uuXN0q2+04zl8WDueFZH19z25Nl3aUJODcf0re+BnoXtxFSxLe9yOn+isr9sj/j/uec1/SpwNd0qzu26btXtXtUnVEc/pOh4VkfX3Pbk4et3rleq6fVVcqqmmuFMzMr4UCys6Ea2qO573wYuL24lDEpb1uXE9f+is/bI/4/7j9FZ+2R/wAf9zmeFZH19z25HhWR9fc9` INTO TABLE temp13.
    INSERT `uTH7DbfD92aPb7n4vsv4NXZfok6fo1N/wjdP1tNK2i5J9J18PY34ThWL/he13W3TXtdzacPnPObJL925pkU13a6o3SN6apnkk6GHk34wrEReuREW6d7bTzGydnQdrBOOpN735GeN7cKtKSlraW5eZ2f0V/8Ae/8Aa/uamr7G4x9HzL3he23OzVUtzTUT6T4eE5H1932p` INTO TABLE temp13.
    INSERT `NbUr+RVpmTFV25MTaqcTVPMZ6VnbqpFqO9b3/JbO+uXBpy+y/g+uxfRI1HQbN+cibe/VSto+Cek7EbFqftk/8f8Ac8xsfvX7ek26aLlymNtUoiZiOE6fhGT9dd9qSd1a2zrzbjve9kaN5cqnFKWrC3L+DqRsWo+11ex/c85sS0qnUL2o2qrs0RYuwpiG3NX/AIm9OVfj` INTO TABLE temp13.
    INSERT `hv3Pbk4mx67dtXc2qm5XTFVcb8TMPh95ZRt7ZW9VY1at/mRqXVy6sG3rWd3key/Raz9pr9mDP6L2PtNzsg5VFzLuU7am7dmPXkuPDZ/1bn/IYuwtFuX1L/arvi/ocyzpdv8AT3I0/dKtpuUfC5eJTJ6b9GMX6+7+XuPHW4v/AKX36t0qium3EzVtpa2tMcP4nb3XJ+0X` INTO TABLE temp13.
    INSERT `Pbk2XlO1zDSS7sehRQrXKUtFvazrxsYw+W9e7Y9x5rZJpdjB1/SLVqu5VTeuRFW2mHv1RG9vek3K8jIoh7vcn/fJw9WuXL+r6ft7lczTU4mamt+JOWMbVVfyrc+jO3FS6lD8z3rqe4jY1gx8+97Ue4zGxvAjluz/ALv7HDsZF+7diiq/diPRXJtquI8ven/fJh/2i/T9` INTO TABLE temp13.
    INSERT `jR2l18ZobNdIxcHQqbtmK9tu1Mb9T3lJ6LQ8CxYwcfJt0zFy9YomuZnniJPJ7LNt4nh111fraeNVM8km7Teu2rFuii7cppppiIiKp3oR6ClQ7Cnox3yx5bDI3WdSelLcs/c9mDxfhWR9fc9uR4VkfX3PbklpFWD2gPF+FZH19z25HhWR9fc9uRpDB7QHi/Csj6+57cjw` INTO TABLE temp13.
    INSERT `rI+vue3I0hg9oDxfhWR9fc9uR4VkfX3PbkaQwe0NHWvMmd/09fdJ5nwrI+vue3Js0U3ZtTVlX64tzCmiap+EU1rmFFZl9N75EowcnqPOf6v/ANT+kini0+rb7zu37lq5Kt2aKKYnh2sOT47Sj6MdhOnVlKOZRx5EXFJ6mGGYYZ06fS1ers1baipejnNpWc2HCt3ubkk0` INTO TABLE temp13.
    INSERT `WGpcSZa1spvTi9GXH+eKJxnjU9aPpct12qtrXCnvIZs28umuncsmNtTyVcsE3sSqindLU7pbnljkIQuXGSp11h8dz5fwyThlZifBhmGGbSoywzDDAMsMwwwDnYXyoyupj+k7ZxMH5T5XUx/SdsyfiXix/bHoarTw3zZ8r/Fg4moed8Hpk7d/iwcTUPO+D0yQ/D/F+Uuj` INTO TABLE temp13.
    INSERT `J3Ph/NdUdvD/AGiOiTo8hzsP9ojok6PIYDQzibLPM8dbT3SbtHEp6DS2WeZ462nuk3aOJT0G6r7pT5y9DNDx58l6mTUNs1DEjUj52N6ifXr/AIpO1a8jR6sHGtb1M+tV3ydm15Gj1YJT7zIrYipPN7H+DM6+T0knm9j/AAZnXya6HutX+nqZ6njQ+Z2DXv8AHjoNg17/` INTO TABLE temp13.
    INSERT `AB46DCjSjj2PlJk9VH9J6DA4a/w/mefsfKPJ6qP6T0GBw1/h/M333eh+2PQz2/dlzfU3FHMcDXIjx7pm9yz3wd84GuefdM6Z7xYeM+Uv7Wcue5811R0ibvk5LIu+TkwGk4ev+b46yO6TqWONb/A5ev8Am+Osjuk6ljjW/wADfV90p85ehnh48+S9Tr8pqat5oy+pq7jb` INTO TABLE temp13.
    result = result && concat_lines_of( temp13 ).

    CLEAR temp15.
    INSERT `5TU1bzRl9TV3Gah4sea6llTuPkc/RPM+P0T3yb5oaJ5nx+ie+TfJ3fvFTm+pyh4UeSNW55SrpOTofFyetk61zylXScnQ+Lk9bJdQ91q/09SFTxofPoelwv2eOmT7wfDC/Z46ZPvBgLzz1HywzOpjuoOqcqj5YZnUx3UHVN193oftj0M9vslzfU+V/iwcTUPO+D0ydu/x` INTO TABLE temp15.
    INSERT `YOJqHnfB6ZO/h/i/KXRnbnw/muqO3h/tEdEnR5DnYf7RHRJ0eQwGhnE2WeZ462nuk2avJU9BrbLPM8dbT3SbNfkqD1I+BR5y9DFLxKnJepDDMMM0mcywzDDAMsMwwwDLLt267tW1ohz3H0sYlVdO6XZ3O3HLPKVcy6aKdyxo2tPLVyyYp3LlJ06Cy+O5c/4RaoYWZH0V` INTO TABLE temp15.
    INSERT `nCjfVy9zckGrdvV3qttXU/RzHzblzIZOjbKD05PSlx/jgiMp51LUjLDMMM1EDLDMMMA+lq9XZq21FS9HObSs5sOFbvc3JJosNS4ky1rZTenF6MuP88UTjPGp60fS5brtVbWuFPeQzZt5dNdO5ZMbankq5YJvYlVFO6Wp3S3PLHIQhcuMlTrrD47ny/hknDKzE+DDMMM2` INTO TABLE temp15.
    INSERT `lRlhmGGAZYZhhgHOwvlRldTH9J2ziYPynyupj+k7Zk/EvFj+2PQ1Wnhvmz5X+LBxNQ874PTJ27/Fg4moed8Hpkh+H+L8pdGTufD+a6o7eH+0R0SdHkOdh/tEdEnR5DAaGcTZZ5njrae6Tdo4lPQaWyzzPHW090m7RxKeg3VfdKfOXoZoePPkvUyc3P8AN+R1dXcdI5uf` INTO TABLE temp15.
    INSERT `5vyOrq7jPb+LHmi6p3HyPlpHmux0T3yeiteRo9WDzukea7PRPfJ6K15Gj1YJ3fvFTm+pGj4UeS6FSeb2P8GZ18npJPN7H+DM6+S2h7rV/p6ldTxofM7Br3+PHQbBr3+PHQYUaUcex8pMnqo/pPQYHDX+H8zz9j5R5PVR/SegwOGv8P5m++70P2x6Ge37sub6m4o5jga5` INTO TABLE temp15.
    INSERT `EePdM3uWe+DvnA1zz7pnTPeLDxnyl/azlz3PmuqOkTd8nJZF3ycmA0nD1/zfHWR3SdSxxrf4HL1/zfHWR3SdSxxrf4G+r7pT5y9DPDx58l6nX5TU1bzRl9TV3G3ympq3mjL6mruM1DxY811LKncfI5+ieZ8fonvk3zQ0TzPj9E98m+Tu/eKnN9TlDwo8katzylXScnQ+` INTO TABLE temp15.
    INSERT `Lk9bJ1rnlKuk5Oh8XJ62S6h7rV/p6kKnjQ+fQ9Lhfs8dMn3g+GF+zx0yfeDAXnnqPlhmdTHdQdU5VHywzOpjuoOqbr7vQ/bHoZ7fZLm+p8r/ABYOJqHnfB6ZO3f4sHE1Dzvg9Mnfw/xflLoztz4fzXVHbw/2iOiTo8hzsP8AaI6JOjyGA0M4myzzPHW090mzV5KnoNbZ` INTO TABLE temp15.
    INSERT `Z5njrae6TZr8lQepHwKPOXoYpeJU5L1IYZhhmkzmWGYYYBlhmGGAZZdu3Xdq2tEOe4+ljEqrp3S7O5245Z5SrmXTRTuWNG1p5auWTFO5cpOnQWXx3Ln/AAi1QwsyPorOFG+rl7m5INW7ervVbaup+jmPm3LmQydG2UHpyelLj/HBEZTzqWpGWGYYZqIEsMwwwDLDMMMA` INTO TABLE temp15.
    INSERT `yz62Mm5YqdE73LTPBJ8WGQnCNSOjJZR1Np5RvzRYzYdqYt3eWmeCTUuW67VW1rpmJPnEzEuN6Tct5tNdG5ZVO3p+lywYtCtb9z80eG9cnv5MszGe3UzUYZtXcKdrumPVutHo4YNQ1Uq0KqzB/wCOZCUXHaZYZhhlxE1LWLdtatdzKa6drXRtYjl5Pcb8ZNUcal9B82GZ` INTO TABLE temp15.
    INSERT `rmg68tLSw8Y+hpoV1SjouKa+59Ll6iumE46Tkahv6vg9MnSUTyGrkYW75di/Fza7lPAuEha0qlGq3LDWH0eC2tUo1IYjlPK6nTw/2iOiTo8hxrdy5aq21M78GzTqNcQq6Ino3jzJSce+mjaqOn3Gn8zU2WeZ462nuk3aOJT0HL2S5dF/SYoimqKt1id/ok6Vu7RNFKqj` INTO TABLE temp15.
    INSERT `gN1SSdnTw98vQxxpzjXmmty9SzUNvkNQyIvJt8E9M952LXkaPVg49PB+M9517XkaPVg7Lac3Fyeb2P8ABmdfJ6STzex/gzOvk2UPdav9PUzVPGh8zsGvf48dBsGvf48dBhRpRx7Hyjyeqj+k9BgcNf4fzPP2PlHk9VH9J6DA4a/w/mb77vQ/bHoZ7fuy5vqbhwNc8+6Z` INTO TABLE temp15.
    INSERT `0z3nfOBrnn3TOme85YeM+Uv7Wcue5811R0yLvk5LIu+Tkwmk4ev+b46yO6TqWONb/A5ev+b46yO6TqWONb/A31fdKfOXoZ4ePPkvU6/Kamreacvqa+42+U1NW805fU19xmoeLHmupZU7j5HP0TzPj9E98m+aGieZ8fonvk3yd37xU5vqcoeFHkjVueUq6Tk6HxcnrZOt` INTO TABLE temp15.
    INSERT `c8pV0nJ0Pi5PWyXUPdav9PUhU8aHz6HpcL9njpk+8Hwwv2eOmT7wYC889R8sMzqY7qDqnIprpp2XZkzVC3GN/wDCg6M5NuOBz0QbL+SUoZf6Y9Cq1pzkpYW99TN/iwcTUPO+D0ydW5f28KKUc7Lxr17Pxr1MRNNufhb6I2FWPa/KXRlt1QlGn+bVrXVHWxZim/EzMRCn` INTO TABLE temp15.
    INSERT `fk2682xRHH20/u75y1zyZUFUbevPdjmSlVt4bZN8j47ILtzOwIs2LNVU7pFXp5T70111Uxtp5OABnowpNQhGTzotv64/gwzrJyk4xxnC47DLDMMMvM5lhmOE27WFO13TIq3Kj08MlNWtCkszf8vkSjFy2Hwt267tW1opmZNuKLGFDuzFy7yUxwQRczaaKNyxadpT9Llk` INTO TABLE temp15.
    INSERT `05mZlzvyZdCtcd/8seG983u5InmMNmtn2v5Ny/U653uSmOCD5MwwzbCEacdGKwittt5ZlhmGGTOGWGYYYBlhmGGAZYZhhgGWfWxk3LFTone5aZ4JPiwyE4RqR0ZLKOptPKN+aLGbDtTFu7y0zwSaly3Xaq2tdMxJ84mYlxvSblvNpro3LKp29P0uWDFoVrfufmjw3rk9` INTO TABLE temp15.
    INSERT `/JlmYz26majDNq7hTtd0x6t1o9HDBqGqlWhVWYP/ABzISi47TLDMMMuImpaxbtrVruZTXTta6NrEcvJ7jfjJqjjUvoPmwzNc0HXlpaWHjH0NNCuqUdFxTX3PpcvUV0wnHScjUN/V8Hpk6SieQ1cjC3fLsX4ubXcp4FwkLWlUo1W5Yaw+jwW1qlGpDEcp5XU6eH+0R0Sd` INTO TABLE temp15.
    INSERT `HkONbuXLVW2pnfg2adRriFXRE9G8eZKTj300bVR0+40/mamyzzPHW090m7RxKeg5eyXLov6TFEU1RO6xO/0SdK3domilVRwG6pJOzp4e+XoY405xrzTW5epZzc/zfkdXV3HS5DmZ/m/I6uruKbfxY811J1O5LkfPSPNdnonvk9Fa8jR6sHndI812eie+T0NryNHqwTu/` INTO TABLE temp15.
    INSERT `eKnN9SNHwo8l0Lk83sf4Mzr5PSSeb2P8GZ18ltD3Wr/T1K6njQ+Z2DXv8eOg2DXv8eOgwo0nHsfKPJ6qP6T0GBw1/h/M8/Y+UeT1Uf0noMDhr/D+Zvvu9D9sehnt+7Lm+puHA1zz7pnTPed84GuefdM6Z7zlh4z5S/tZy57nzXVHTIu+Tksi75OTCaTh6/5vjrI7pOpY` INTO TABLE temp15.
    INSERT `41v8Dl6/5vjrI7pOpY41v8DfV90p85ehnh48+S9Tr8pqat5py+pr7jb5TU1bzTl9TX3Gah4sea6llTuPkc/RPM+P0T3yb5oaJ5nx+ie+TfJ3fvFTm+pyh4UeSNW55SrpOTofFyetk61zylXScnQ+Lk9bJdQ91q/09SFTxofPoelwv2eOmT7wfDC/Z46ZPvBgLzz1Hywz` INTO TABLE temp15.
    INSERT `OpjuoOqcimumnZdmTNULcY3/AMKDozk244HPRBsv5JShl/pj0KrWnOSlhb31M3+LBxNQ874PTJ1bl/bwopRzsvGvXs/GvUxE025+FvojYVY9r8pdGW3VCUaf5tWtdUdbFmKb8TMxEKd+TbrzbFEcfbT+7vnLXPJlQVRt6892OZKVW3htk3yPjsgu3M7AizYs1VTukT6e` INTO TABLE temp15.
    INSERT `U+9NddVMbaeTgAZ6MKTUIRk86Lb+uP4MM6ycpOMcZwuOwywzDDLzOZYZjhNu1hTtd0yKtyo9PDJTVrQpLM3/AC+RKMXLYfC3bru1bWimZk24osYUO7MXLvJTHBBFzNpoo3LFp2lP0uWTTmZmXO/Jl0K1x3/yx4b3ze7kieYw2a2fa/k3L9Trne5KY4IPkzDDNsIRpx0Y` INTO TABLE temp15.
    INSERT `rCK223lmWGYYZM4ZYZhhgEsMwwwDLDMMMAywzDDAMsMwwwD62b9yxVtrdUxzxySbe642bCuxuV36UcEnPYZlq20Kj01qlxW3/PzJxm1q3GxfxLuPvzG2p+lHAfBn3x827Y+DE7aj6NR99zxMzyVW43Z+bPBJV29WjqrLK+Jeq3EtGMu79DRYZ9L+Ndx5VymVzxwSfJmy` INTO TABLE temp15.
    INSERT `E4zWlF5RW008MywzDDJnDLDMMM4D55ONayrW53YmaW96UfRREKAwyupRp1IqMlqRdTr1actKL1iHHBKMurnMMMyOwp/pbRrX4hU/Wk/kKapj8zct6jtaaaZt8ERDiTTYKpWNT9M/sWK9ovvU/ozoxqNqeGmqPwOHoF2imnLcp3pmDaPjjYtvFiuLc1Tt6ttO2kup0q0K` INTO TABLE temp15.
    INSERT `FSDw28Y+T1lU6lvOrCSyks5OpF23Pz4PjeqpmqFMTvc5rgxdlcLbD7mtStXsn9jQsfKPJ6qP6T0Gn8Nz8DhW8W5Rqt3KmadpXRtYh7/J7jdiZjglGu9dSUoaMW/yx+uDPbQpYlmaX5n1O4cDXPPumdM959NvX9KrtNHMs372oYt2mJqotz8KZq4Dli5xrNyi1ql0Yuqd` INTO TABLE temp15.
    INSERT `Ps/yzT1rqjukXfJyaW2q+lPaNtPPJh/1fgf0NXZ0v+xfU0Nf83x1kd0nUs8a3+BztUxrmXixbtRE1baJ35Rt071MRzQb6jqO1ppR15lq+hlhCkq88zWMLX9Tt7rbjhrpj8TS1W/anSsqmLlMzNqpKfQaJF63F6zXamVFdMwyijCuqkW4asosqezaDWnrxwM6Neop0ixE` INTO TABLE temp15.
    INSERT `zvxE8npk3ZyaOaZOfjWIxseizFU1RTyyfUtuKFepXnKOMNvH1K6VW2hSipZbwj6V3NtVMxHCcrRapinJ62TpGIiI4IiC6lQqRozpyl3sfLBXUuKLqRnGOzO3fk+tORepp2tNcxHoJqrrr41cz0ySwytfh8P1Nsk/xCa7kUjXow4oz7mXt5ma6drNK4OD3GzvGGGbHShJ` INTO TABLE temp15.
    INSERT `ptZwkvkthk7errSljLz9TIZhhliWNhU23tMsMwwzpwywzDPrYxruRKt0yueeCCE5xgtKTwjqTbwj5s+9jDu39+I2tP0p4D77niYflat2ux82OCD4ZGbdv70ztaPo0mPt6tbVRWF8T9FvLNGMe99DY3XGwt61G63fpTwQal2/cv1ba5VM80ckHyYZbStoU3pvXLi9v+CM` INTO TABLE temp15.
    INSERT `pt6txlhmGGaiBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAfWzfuWKttbqmOeOSTb3XGzYV2Nyu/Sjgk57DMtW2hUemtUuK2/5+ZOM2tW42L+Jdx9+Y21P0o4D4M++Pm3bHwYnbUfRqPvueJmeSq3G7PzZ4JKu3q0dVZZXxL1W4loxl3foaLDPpfxruPKu` INTO TABLE temp15.
    INSERT `UyueOCT5M2QnGa0ovKK2mnhmWGYYZM4ZYZhhnAfPJxrWVa3O7EzS3vSj6KIhQGGV1KNOpFRktSLqderTlpResQ44JR8c3bTg34hzM253vwPswzPGypwmpxbWDS7+pKLjNJ58jV0uaqNOs01RMTETvTHpk61vUdrTTTNvgiIcSabBCva1KlSVSMtrb+pKldUYwUJQ2LG0` INTO TABLE temp15.
    INSERT `6Majanhpqj8Dh6Bdoppy3Kd6Zg2j442LbxYri3NU7erbTtpO06VaFCpB4beMfJ6zk6lvOrCSyks5OpF23Pz4PjeqpmqFMTvc5rgxdlcLbD7mtStXsn9jQsfKPJ6qP6T0Gn8Nz8DhW8W5Rqt3KmadpXRtYh7/ACe43YmY4JRrvXUlKGjFv8sfrgz20KWJZml+Z9TuHA1z` INTO TABLE temp15.
    INSERT `z7pnTPefTb1/Sq7TRzLN+9qGLdpiaqLc/CmauA5YucazcotapdGLqnT7P8s09a6o7pF3ycmltqvpT2jbTzyYf9X4H9DV2dL/ALF9TQ1/zfHWR3SdSzxrf4HO1TGuZeLFu1ETVtonflG3TvUxHNBvqOo7WmlHXmWr6GWEKSrzzNYwtf1O3utuOGumPxNLVb9qdKyqYuUz` INTO TABLE temp15.
    INSERT `M2qkp9BokXrcXrNdqZUV0zDKKMK6qRbhqyiyp7NoNaevHAzo16inSLETO/ETyemTdnJo5pk5+NYjGx6LMVTVFPLJ9S24oV6leco4w28fUrpVbaFKKllvCPpXc21UzEcJytFqmKcnrZOkYiIjgiILqVCpGjOnKXex8sFdS4oupGcY7M7d+T605F6mna01zEegmquuvjVz` INTO TABLE temp15.
    INSERT `PTJLDK1+Hw/U2yT/ABCa7kUjXow4oz7mXt5ma6drNK4OD3GzvGGGbHShJptZwkvkthk7errSljLz9TIZhhliWNhU23tMsMwwzpwywzDPrYxruRKt0yueeCCE5xgtKTwjqTbwj5s+9jDu39+I2tP0p4D77niYflat2ux82OCD4ZGbdv70ztaPo0mPt6tbVRWF8T9FvLNG` INTO TABLE temp15.
    INSERT `Me99DY3XGwt61G63fpTwQal2/cv1ba5VM80ckHyYZbStoU3pvXLi9v8AgjKbercZYZhhmogZYZhhgGWGYYYBlhmGGASwzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMA27GoXbUbWtXKPo1H23LDy9+zXuNyfmzwSc5hmOdpHS06b0X5eq2MsVR4xLWjYv4l/H49Hwfp` INTO TABLE temp15.
    INSERT `RvwfBmxY1C/Y3ttt6fo1b59tvgZfHpnHuc8cBHtq1LxY5XGPqtv0yd0Yy7r+posM27um3qI21qYu08k08JqVRVTKqiYmOSYNFKvTqrMJZISjKO1BhmGGXETLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMM` INTO TABLE temp15.
    INSERT `AywxTE1SqYmZnkiDbtaberjbXZi1TyzVwlNWvTpLM5YJRjKWxGoz72MS/kb9FCp+lO9BsbpgYnEpm/cjlngPhf1C/f3tttKfo07xn7avV8KOFxl6Lb9cE9GMe8/obG5YeHv3q92uR82OCD439Qu3Y2tCt0fRpNRhkoWkc6dR6UvP0WxHHUeMR1IywzDDNhWZYZhhgGWG` INTO TABLE temp15.
    INSERT `YYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBt2NQu2o2tauUfRqPtuWHl79mvcbk/Nngk5zDMc7SOlp03ovy9VsZYqjxiWtGxfxL+Px6Pg/Sjfg+DNixqF+xvbbb0/Rq3z7bfAy+PTOPc544CPbVqXixyuMfVbfpk7oxl3X9TRYZt3d` INTO TABLE temp15.
    INSERT `NvURtrUxdp5Jp4TUqiqmVVExMckwaKVenVWYSyQlGUdqDDMMMuImWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhimJqlUxMzPJEG3a029XG2uzFqnlmrhKatenSWZywSjGUtiNRn3sYl/I36KFT9Kd6` INTO TABLE temp15.
    INSERT `DY3TAxOJTN+5HLPAfC/qF+/vbbaU/Rp3jP21er4UcLjL0W364J6MY95/Q2Nyw8PfvV7tcj5scEHxv6hduxtaFbo+jSajDJQtI506j0pefotiOOo8YjqRlhmGGbCsywzDDAMsMwwwDLDMMMAywzDDAMsMwwwCWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYB` INTO TABLE temp15.
    INSERT `lhmGGAfW1kXbEu3cmn0RwG5TqdNyNrlWKbkc8cJzmGZqttSqvMlr47H9ScZyjsZ0fBsHI8hf3Kqfm1nyu6blWt+KIrjnplmmz62sq/Z8ndqiOZ73YVdjcU/DnlcJfytZLSg9q+hFUVUyqomJ5pMM3qdVqrja5Fi3djoMvTL/AAxXYq/L+Y9oqw8Sm/lr/wA/YaEXsZoM` INTO TABLE temp15.
    result = result && concat_lines_of( temp15 ).

    CLEAR temp17.
    INSERT `M3/FdNzfx8q3c9Enxr03Lt/6W2jnplk43tvJ40sPz1dTjpzW41mGZrt125VdFVPTCJZqTTWUVmWGYYZ0GWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhlUW67kqiiqrohnG0llgwwzZt6bl3P9Laxz1Sj7eK6be/kZVu36IMsry3i8aWX5a+hYqc3uNBmaYqqlUxMzzQ` INTO TABLE temp17.
    INSERT `bz0yxwRXfq/L+RidVqoja49i3ajoI+0VZ+HTfz1f5+x3QitrItabk3N+aIojnrlH18Hwcfy9/dao+bQad3Kv3vKXapjme92HyZzsbip4k8LhH+Xr6DSgti+p0atTpt0zTi2Kbcc88Jp3ci7el3Lk1dPAfJhltK2pUnmK18dr+pGU5S2sywzDDNJAywzDDAMsMwwwDLDM` INTO TABLE temp17.
    INSERT `MMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMA+trIu2Jdu5NPojgNynU6bkbXKsU3I544TnMMzVbalVeZLXx2P6k4zlHYzo+DYOR5C/uVU/NrPld03Ktb8URXHPTLNNn1tZV+z5O7VEcz3uwq7G4p+HPK4S/la` INTO TABLE temp17.
    INSERT `yWlB7V9CKoqplVRMTzSYZvU6rVXG1yLFu7HQZemX+GK7FX5fzHtFWHiU38tf+fsNCL2M0GGb/ium5v4+VbueiT416bl2/wDS20c9MsnG9t5PGlh+erqcdOa3GswzNduu3Kroqp6YRLNSaayisywzDDOgywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMqi3XclUUVVdE` INTO TABLE temp17.
    INSERT `M42kssGGGbNvTcu5/pbWOeqUfbxXTb38jKt2/RBlleW8XjSy/LX0LFTm9xoMzTFVUqmJmeaDeemWOCK79X5fyMTqtVEbXHsW7UdBH2irPw6b+er/AD9juhFbWRa03Jub80RRHPXKPr4Pg4/l7+61R82g07uVfveUu1THM97sPkznY3FTxJ4XCP8AL19BpQWxfU6NWp02` INTO TABLE temp17.
    INSERT `6ZpxbFNuOeeE07uRdvS7lyaungPkwy2lbUqTzFa+O1/UjKcpbWZYZhhmkgZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgEsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMApo+tvMybfFvVx6JlnwYZCUIzWJLJ` INTO TABLE temp17.
    INSERT `1NrYb9Gr5VO9VtK49NPuL8ZY9flcKiZ54XuOawzM7G3etRxyyuhPtZ8To7rpdzhs3Lc+if7mdx0uvi5NdPomP7HNYZz2THdqSXzz1yd7TikdLwDDq4mfRHSvePFdM8XMtSc1hjsK62VX9ENOHwnS8UXJ4t+1P4jxNkcly1P4z7jmsMdjc/8Ab/6/5GlD4fudLxNkRw3L` INTO TABLE temp17.
    INSERT `UfjPuHii5HGv2o/E5rDHY3P/AG/+v+RpQ+H7nS8V0xxsy1A8Aw6ePn0T0L3nNYY7Cu9tV/RDTh8J0tx0ujjZNyr0RH9jG66Xb4LNy5Ppn+5zmGPZM96pJ/PHTA7TgkdLxlj0eSwqInnle4ivV8qrep2lEfu0+80GGdVjbrW4555fU52s+J968zJuca9XPoiUfJslhmmM` INTO TABLE temp17.
    INSERT `IwWIrBBtvaZYZhhkzhlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBTR9beZk2+Lerj0TLPgwyEoRmsSWTqbWw36NXyqd6raVx6afcX` INTO TABLE temp17.
    INSERT `4yx6/K4VEzzwvcc1hmZ2Nu9ajjlldCfaz4nR3XS7nDZuW59E/wBzO46XXxcmun0TH9jmsM57Jju1JL5565O9pxSOl4Bh1cTPojpXvHiumeLmWpOawx2FdbKr+iGnD4TpeKLk8W/an8R4myOS5an8Z9xzWGOxuf8At/8AX/I0ofD9zpeJsiOG5aj8Z9w8UXI41+1H4nNY` INTO TABLE temp17.
    INSERT `Y7G5/wC3/wBf8jSh8P3Ol4rpjjZlqB4Bh08fPonoXvOawx2Fd7ar+iGnD4TpbjpdHGyblXoiP7GN10u3wWblyfTP9znMMeyZ71ST+eOmB2nBI6XjLHo8lhURPPK9xFer5VW9TtKI/dp95oMM6rG3Wtxzzy+pztZ8T715mTc416ufREo+TZLDNMYRgsRWCDbe0ywzDDJn` INTO TABLE temp17.
    INSERT `DLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhm` INTO TABLE temp17.
    INSERT `GGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgG` INTO TABLE temp17.
    INSERT `WGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGASwzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMM` INTO TABLE temp17.
    INSERT `MAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMs` INTO TABLE temp17.
    INSERT `MwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAJYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYY` INTO TABLE temp17.
    INSERT `BlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZ` INTO TABLE temp17.
    INSERT `hhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgGWGYYYBlhmGGAZYZhhgEsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwD` INTO TABLE temp17.
    INSERT `LDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzD` INTO TABLE temp17.
    INSERT `DAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDLDMMMAywzDDAMsMwwwDDDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJAB` INTO TABLE temp17.
    INSERT `TDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJABTDJAB` INTO TABLE temp17.
    INSERT `TDJABhhksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphk` INTO TABLE temp17.
    INSERT `sMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAphksMAwwyWGAUwyWG` INTO TABLE temp17.
    INSERT `AUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAU` INTO TABLE temp17.
    INSERT `wyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAUwyWGAYYZLDAKYZLDAKYZLDAKYZLDAKYZ` INTO TABLE temp17.
    INSERT `LDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLD` INTO TABLE temp17.
    INSERT `AKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAKYZLDAMMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgF` INTO TABLE temp17.
    INSERT `MMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMM` INTO TABLE temp17.
    INSERT `lhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgFMMlhgH//2Q==` INTO TABLE temp17.
    result = result && concat_lines_of( temp17 ).

  ENDMETHOD.

ENDCLASS.
