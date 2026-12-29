"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Scene3D demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_56</em>
"!
"! A filling line in 3D, built of boxes and cylinders in ABAP: a tank, the
"! pipe to the filler, a conveyor with cartons that travel along it, a
"! palletiser and a pump on a base. Every station is a group - hover it for
"! its state, click it or its label and its key arrives in ABAP.
"!
"! <em>Exploded view</em> moves the parts of the pump apart: the rows change,
"! the parts glide. <em>Stop line</em> takes the paths away, so the cartons
"! stand still, and turns the filler red. The line is made up.
CLASS /z2ui5/cl_cci_sample_56 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA t_part   TYPE /z2ui5/cl_cci_scene_3d=>ty_t_part.
    DATA t_label  TYPE /z2ui5/cl_cci_scene_3d=>ty_t_label.
    DATA t_path   TYPE /z2ui5/cl_cci_scene_3d=>ty_t_path.
    DATA selected TYPE string.
    DATA info     TYPE string.
    DATA exploded TYPE abap_bool.
    DATA stopped  TYPE abap_bool.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    "! the parts and the labels, as the line stands now
    METHODS scene_build.
    "! the way of the cartons along the conveyor - none while the line stands
    METHODS paths_build.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_56 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      scene_build( ).
      paths_build( ).
      info = `Hover a station for its state, click it to select it.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA temp1 TYPE /z2ui5/cl_cci_scene_3d=>ty_s_part.
        DATA temp2 TYPE /z2ui5/cl_cci_scene_3d=>ty_s_part.
        DATA ls_part LIKE temp1.
        DATA ls_titled LIKE LINE OF t_part.
        DATA temp3 TYPE string.
        DATA temp4 TYPE string.

    CASE client->get_event( ).

      WHEN `PART` OR `LABEL`.
        selected = client->get_event_arg( ).
        CLEAR temp1.
        READ TABLE t_part INTO temp2 WITH KEY group = selected.
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_part = temp1.
        LOOP AT t_part INTO ls_titled WHERE group = selected AND title IS NOT INITIAL.
          ls_part = ls_titled.
          EXIT.
        ENDLOOP.
        info = |{ ls_part-title }: { ls_part-text }|.

      WHEN `EXPLODE`.
        " the button is bound: exploded already says what the user chose
        scene_build( ).
        IF exploded = abap_true.
          temp3 = `The pump taken apart: motor, coupling, seal, casing.`.
        ELSE.
          temp3 = `The pump assembled.`.
        ENDIF.
        info = temp3.

      WHEN `STOP`.
        scene_build( ).
        paths_build( ).
        IF stopped = abap_true.
          temp4 = `Line stopped - the filler reports a fault.`.
        ELSE.
          temp4 = `Line running.`.
        ENDIF.
        info = temp4.

    ENDCASE.

  ENDMETHOD.

  METHOD scene_build.

    DATA temp5 TYPE string.
    DATA lv_filler LIKE temp5.
    DATA temp6 TYPE /z2ui5/cl_cci_scene_3d=>ty_number.
    DATA lv_gap LIKE temp6.
    DATA temp7 TYPE /z2ui5/cl_cci_scene_3d=>ty_t_part.
    DATA temp8 LIKE LINE OF temp7.
    DATA temp1 TYPE /z2ui5/cl_cci_scene_3d=>ty_s_part-text.
    DATA temp9 TYPE /z2ui5/cl_cci_scene_3d=>ty_t_label.
    DATA temp10 LIKE LINE OF temp9.
    IF stopped = abap_true.
      temp5 = /z2ui5/cl_cci_scene_3d=>cs_state-error.
    ELSE.
      temp5 = /z2ui5/cl_cci_scene_3d=>cs_state-success.
    ENDIF.
    lv_filler = temp5.
    " how far the parts of the pump stand apart
    IF exploded = abap_true.
      temp6 = '1.2'.
    ELSE.
      temp6 = 0.
    ENDIF.
    lv_gap = temp6.

    CLEAR temp7.
    CLEAR temp8.
    temp8-key = `TANK`.
    temp8-group = `TANK`.
    temp8-shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder.
    temp8-x = 2.
    temp8-y = 3.
    temp8-elevation = 1.
    temp8-width = 4.
    temp8-depth = 4.
    temp8-height = 5.
    temp8-color = `#5b738b`.
    temp8-title = `Tank T1`.
    temp8-text = `18 400 l of 25 000 l`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `TANK-L1`.
    temp8-group = `TANK`.
    temp8-x = '2.3'.
    temp8-y = '3.3'.
    temp8-width = '0.3'.
    temp8-depth = '0.3'.
    temp8-height = 1.
    temp8-color = `#354a5f`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `TANK-L2`.
    temp8-group = `TANK`.
    temp8-x = '5.4'.
    temp8-y = '3.3'.
    temp8-width = '0.3'.
    temp8-depth = '0.3'.
    temp8-height = 1.
    temp8-color = `#354a5f`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `TANK-L3`.
    temp8-group = `TANK`.
    temp8-x = '2.3'.
    temp8-y = '6.4'.
    temp8-width = '0.3'.
    temp8-depth = '0.3'.
    temp8-height = 1.
    temp8-color = `#354a5f`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `TANK-L4`.
    temp8-group = `TANK`.
    temp8-x = '5.4'.
    temp8-y = '6.4'.
    temp8-width = '0.3'.
    temp8-depth = '0.3'.
    temp8-height = 1.
    temp8-color = `#354a5f`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `PIPE`.
    temp8-group = `TANK`.
    temp8-shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder.
    temp8-axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x.
    temp8-x = 6.
    temp8-y = '4.8'.
    temp8-elevation = '3.2'.
    temp8-width = 4.
    temp8-depth = '0.4'.
    temp8-height = '0.4'.
    temp8-color = `#89919a`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `FILLER`.
    temp8-group = `FILLER`.
    temp8-x = 10.
    temp8-y = 3.
    temp8-width = 3.
    temp8-depth = 4.
    temp8-height = 4.
    temp8-state = lv_filler.
    temp8-opacity = '0.45'.
    temp8-title = `Filler F2`.
    IF stopped = abap_true.
      temp1 = `fault - nozzle blocked`.
    ELSE.
      temp1 = `running - 42 cartons a minute`.
    ENDIF.
    temp8-text = temp1.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `NOZZLE`.
    temp8-group = `FILLER`.
    temp8-shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder.
    temp8-x = '11.2'.
    temp8-y = '4.7'.
    temp8-elevation = '1.8'.
    temp8-width = '0.6'.
    temp8-depth = '0.6'.
    temp8-height = '1.6'.
    temp8-state = lv_filler.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `BELT`.
    temp8-group = `BELT`.
    temp8-x = 8.
    temp8-y = '4.4'.
    temp8-elevation = '0.8'.
    temp8-width = 16.
    temp8-depth = '1.2'.
    temp8-height = '0.2'.
    temp8-color = `#32363a`.
    temp8-title = `Conveyor C1`.
    temp8-text = `16 m, 0.5 m/s`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `BELT-L1`.
    temp8-group = `BELT`.
    temp8-x = '8.2'.
    temp8-y = '4.6'.
    temp8-width = '0.2'.
    temp8-depth = '0.8'.
    temp8-height = '0.8'.
    temp8-color = `#6a6d70`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `BELT-L2`.
    temp8-group = `BELT`.
    temp8-x = '15.9'.
    temp8-y = '4.6'.
    temp8-width = '0.2'.
    temp8-depth = '0.8'.
    temp8-height = '0.8'.
    temp8-color = `#6a6d70`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `BELT-L3`.
    temp8-group = `BELT`.
    temp8-x = '23.6'.
    temp8-y = '4.6'.
    temp8-width = '0.2'.
    temp8-depth = '0.8'.
    temp8-height = '0.8'.
    temp8-color = `#6a6d70`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `CARTON-1`.
    temp8-x = '8.2'.
    temp8-y = '4.6'.
    temp8-elevation = 1.
    temp8-width = '0.8'.
    temp8-depth = '0.8'.
    temp8-height = '0.7'.
    temp8-color = `#c98b4f`.
    temp8-title = `Carton`.
    temp8-text = `on the belt`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `CARTON-2`.
    temp8-x = '8.2'.
    temp8-y = '4.6'.
    temp8-elevation = 1.
    temp8-width = '0.8'.
    temp8-depth = '0.8'.
    temp8-height = '0.7'.
    temp8-color = `#c98b4f`.
    temp8-title = `Carton`.
    temp8-text = `on the belt`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `CARTON-3`.
    temp8-x = '8.2'.
    temp8-y = '4.6'.
    temp8-elevation = 1.
    temp8-width = '0.8'.
    temp8-depth = '0.8'.
    temp8-height = '0.7'.
    temp8-color = `#c98b4f`.
    temp8-title = `Carton`.
    temp8-text = `on the belt`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `PAL`.
    temp8-group = `PAL`.
    temp8-x = 24.
    temp8-y = 3.
    temp8-width = 3.
    temp8-depth = 4.
    temp8-height = 3.
    temp8-state = /z2ui5/cl_cci_scene_3d=>cs_state-information.
    temp8-title = `Palletiser P1`.
    temp8-text = `pallet 7 of 12`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `PAL-ARM`.
    temp8-group = `PAL`.
    temp8-x = 25.
    temp8-y = '4.5'.
    temp8-elevation = 3.
    temp8-width = '0.5'.
    temp8-depth = '0.5'.
    temp8-height = '2.5'.
    temp8-state = /z2ui5/cl_cci_scene_3d=>cs_state-information.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `PALLET`.
    temp8-group = `PAL`.
    temp8-x = '24.5'.
    temp8-y = 8.
    temp8-width = 2.
    temp8-depth = '1.6'.
    temp8-height = '0.2'.
    temp8-color = `#ad7a45`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `STACK`.
    temp8-group = `PAL`.
    temp8-x = '24.6'.
    temp8-y = '8.1'.
    temp8-elevation = '0.2'.
    temp8-width = '1.8'.
    temp8-depth = '1.4'.
    temp8-height = '1.4'.
    temp8-color = `#c98b4f`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `BASE`.
    temp8-group = `BASE`.
    temp8-x = 3.
    temp8-y = 11.
    temp8-width = 8.
    temp8-depth = 2.
    temp8-height = '0.3'.
    temp8-color = `#6a6d70`.
    temp8-title = `Pump base`.
    temp8-text = `steel`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `MOTOR`.
    temp8-group = `MOTOR`.
    temp8-shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder.
    temp8-axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x.
    temp8-x = '3.4' - lv_gap.
    temp8-y = '11.3'.
    temp8-elevation = '0.5' + lv_gap / 2.
    temp8-width = '2.6'.
    temp8-depth = '1.4'.
    temp8-height = '1.4'.
    temp8-color = `#0a6ed1`.
    temp8-title = `Motor`.
    temp8-text = `5.5 kW, material M-205`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `COUPLING`.
    temp8-group = `COUPLING`.
    temp8-shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder.
    temp8-axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x.
    temp8-x = 6.
    temp8-y = '11.7'.
    temp8-elevation = '0.9' + lv_gap.
    temp8-width = '0.7'.
    temp8-depth = '0.6'.
    temp8-height = '0.6'.
    temp8-color = `#89919a`.
    temp8-title = `Coupling`.
    temp8-text = `material K-014`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `SEAL`.
    temp8-group = `SEAL`.
    temp8-shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder.
    temp8-axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x.
    temp8-x = '6.7' + lv_gap / 2.
    temp8-y = '11.5'.
    temp8-elevation = '0.7' + lv_gap * 2.
    temp8-width = '0.3'.
    temp8-depth = 1.
    temp8-height = 1.
    temp8-color = `#e9730c`.
    temp8-title = `Seal`.
    temp8-text = `material D-330 - replace after 8 000 h`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `CASING`.
    temp8-group = `CASING`.
    temp8-shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder.
    temp8-axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x.
    temp8-x = 7 + lv_gap.
    temp8-y = '11.1'.
    temp8-elevation = '0.3' + lv_gap / 2.
    temp8-width = '1.6'.
    temp8-depth = '1.8'.
    temp8-height = '1.8'.
    temp8-color = `#107e3e`.
    temp8-title = `Casing`.
    temp8-text = `cast iron, material G-100`.
    INSERT temp8 INTO TABLE temp7.
    CLEAR temp8.
    temp8-key = `OUTLET`.
    temp8-group = `CASING`.
    temp8-shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder.
    temp8-x = '7.5' + lv_gap.
    temp8-y = '11.7'.
    temp8-elevation = '1.9' + lv_gap / 2.
    temp8-width = '0.6'.
    temp8-depth = '0.6'.
    temp8-height = 1.
    temp8-color = `#107e3e`.
    INSERT temp8 INTO TABLE temp7.
    t_part = temp7.

    CLEAR temp9.
    CLEAR temp10.
    temp10-key = `TANK`.
    temp10-x = 4.
    temp10-y = 5.
    temp10-elevation = '6.3'.
    temp10-title = `Tank`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-key = `FILLER`.
    temp10-x = '11.5'.
    temp10-y = 5.
    temp10-elevation = '4.3'.
    temp10-title = `Filler`.
    temp10-state = lv_filler.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-key = `PAL`.
    temp10-x = '25.5'.
    temp10-y = 5.
    temp10-elevation = '5.8'.
    temp10-title = `Palletiser`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-key = `CASING`.
    temp10-x = 7.
    temp10-y = 12.
    temp10-elevation = '3.2'.
    temp10-title = `Pump`.
    INSERT temp10 INTO TABLE temp9.
    t_label = temp9.

  ENDMETHOD.

  METHOD paths_build.
    DATA temp11 TYPE /z2ui5/cl_cci_scene_3d=>ty_t_point.
    DATA temp12 LIKE LINE OF temp11.
    DATA lt_way LIKE temp11.
    DATA temp13 TYPE /z2ui5/cl_cci_scene_3d=>ty_t_path.
    DATA temp14 LIKE LINE OF temp13.

    CLEAR t_path.
    IF stopped = abap_true.
      RETURN.
    ENDIF.

    " along the belt, one carton four seconds behind the other
    CLEAR temp11.
    temp12-x = '8.6'.
    temp12-y = 5.
    temp12-elevation = 1.
    INSERT temp12 INTO TABLE temp11.
    temp12-x = '23.4'.
    temp12-y = 5.
    temp12-elevation = 1.
    INSERT temp12 INTO TABLE temp11.
    lt_way = temp11.
    CLEAR temp13.
    CLEAR temp14.
    temp14-duration = 12.
    temp14-loop = abap_true.
    temp14-points = lt_way.
    temp14-key = `CARTON-1`.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-duration = 12.
    temp14-loop = abap_true.
    temp14-points = lt_way.
    temp14-key = `CARTON-2`.
    temp14-delay = 4.
    INSERT temp14 INTO TABLE temp13.
    CLEAR temp14.
    temp14-duration = 12.
    temp14-loop = abap_true.
    temp14-points = lt_way.
    temp14-key = `CARTON-3`.
    temp14-delay = 8.
    INSERT temp14 INTO TABLE temp13.
    t_path = temp13.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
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
                  v = `abap2UI5 - Scene3D` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->tag( `ToggleButton`
        )->a( n = `text`
              v = `Exploded view`
        )->a( n = `icon`
              v = `sap-icon://split`
        )->a( n = `pressed`
              v = client->_bind( exploded )
        )->a( n = `press`
              v = client->_event( `EXPLODE` ) ).
    bar->tag( `ToggleButton`
        )->a( n = `text`
              v = `Stop line`
        )->a( n = `icon`
              v = `sap-icon://stop`
        )->a( n = `pressed`
              v = client->_bind( stopped )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin`
        )->a( n = `press`
              v = client->_event( `STOP` ) ).
    bar->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    /z2ui5/cl_cci_scene_3d=>render(
        view        = box
        parts       = client->_bind( t_part )
        labels      = client->_bind( t_label )
        paths       = client->_bind( t_path )
        floorwidth  = `30`
        floordepth  = `16`
        shadows     = `true`
        selectedkey = client->_bind( selected )
        title       = `Filling line in 3D`
        height      = `560px`
        partpress   = client->_event( val = `PART`
                                      arg = `${$parameters>/key}` )
        labelpress  = client->_event( val = `LABEL`
                                      arg = `${$parameters>/key}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
