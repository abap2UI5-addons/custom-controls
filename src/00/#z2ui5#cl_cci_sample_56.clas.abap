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

    IF client->check_on_init( ).
      scene_build( ).
      paths_build( ).
      info = `Hover a station for its state, click it to select it.`.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get_event( ).

      WHEN `PART` OR `LABEL`.
        selected = client->get_event_arg( ).
        DATA(ls_part) = VALUE #( t_part[ group = selected ] OPTIONAL ).
        LOOP AT t_part INTO DATA(ls_titled) WHERE group = selected AND title IS NOT INITIAL.
          ls_part = ls_titled.
          EXIT.
        ENDLOOP.
        info = |{ ls_part-title }: { ls_part-text }|.

      WHEN `EXPLODE`.
        " the button is bound: exploded already says what the user chose
        scene_build( ).
        info = COND #( WHEN exploded = abap_true THEN `The pump taken apart: motor, coupling, seal, casing.`
                       ELSE `The pump assembled.` ).

      WHEN `STOP`.
        scene_build( ).
        paths_build( ).
        info = COND #( WHEN stopped = abap_true THEN `Line stopped - the filler reports a fault.`
                       ELSE `Line running.` ).

    ENDCASE.

  ENDMETHOD.

  METHOD scene_build.

    DATA(lv_filler) = COND string( WHEN stopped = abap_true THEN /z2ui5/cl_cci_scene_3d=>cs_state-error
                                   ELSE /z2ui5/cl_cci_scene_3d=>cs_state-success ).
    " how far the parts of the pump stand apart
    DATA(lv_gap) = COND /z2ui5/cl_cci_scene_3d=>ty_number( WHEN exploded = abap_true THEN '1.2' ELSE 0 ).

    t_part = VALUE #(
        " the tank on four legs, and the pipe from it to the filler
        ( key = `TANK` group = `TANK` shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder
          x = 2 y = 3 elevation = 1 width = 4 depth = 4 height = 5
          color = `#5b738b` title = `Tank T1` text = `18 400 l of 25 000 l` )
        ( key = `TANK-L1` group = `TANK` x = '2.3' y = '3.3' width = '0.3' depth = '0.3' height = 1 color = `#354a5f` )
        ( key = `TANK-L2` group = `TANK` x = '5.4' y = '3.3' width = '0.3' depth = '0.3' height = 1 color = `#354a5f` )
        ( key = `TANK-L3` group = `TANK` x = '2.3' y = '6.4' width = '0.3' depth = '0.3' height = 1 color = `#354a5f` )
        ( key = `TANK-L4` group = `TANK` x = '5.4' y = '6.4' width = '0.3' depth = '0.3' height = 1 color = `#354a5f` )
        ( key = `PIPE` group = `TANK` shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder
          axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x
          x = 6 y = '4.8' elevation = '3.2' width = 4 depth = '0.4' height = '0.4' color = `#89919a` )

        " the filler: a housing one looks into, and the nozzle above the belt
        ( key = `FILLER` group = `FILLER` x = 10 y = 3 width = 3 depth = 4 height = 4
          state = lv_filler opacity = '0.45' title = `Filler F2`
          text = COND #( WHEN stopped = abap_true THEN `fault - nozzle blocked` ELSE `running - 42 cartons a minute` ) )
        ( key = `NOZZLE` group = `FILLER` shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder
          x = '11.2' y = '4.7' elevation = '1.8' width = '0.6' depth = '0.6' height = '1.6' state = lv_filler )

        " the conveyor on its legs
        ( key = `BELT` group = `BELT` x = 8 y = '4.4' elevation = '0.8' width = 16 depth = '1.2' height = '0.2'
          color = `#32363a` title = `Conveyor C1` text = `16 m, 0.5 m/s` )
        ( key = `BELT-L1` group = `BELT` x = '8.2' y = '4.6' width = '0.2' depth = '0.8' height = '0.8' color = `#6a6d70` )
        ( key = `BELT-L2` group = `BELT` x = '15.9' y = '4.6' width = '0.2' depth = '0.8' height = '0.8' color = `#6a6d70` )
        ( key = `BELT-L3` group = `BELT` x = '23.6' y = '4.6' width = '0.2' depth = '0.8' height = '0.8' color = `#6a6d70` )

        " three cartons - where the paths take them from
        ( key = `CARTON-1` x = '8.2' y = '4.6' elevation = 1 width = '0.8' depth = '0.8' height = '0.7'
          color = `#c98b4f` title = `Carton` text = `on the belt` )
        ( key = `CARTON-2` x = '8.2' y = '4.6' elevation = 1 width = '0.8' depth = '0.8' height = '0.7'
          color = `#c98b4f` title = `Carton` text = `on the belt` )
        ( key = `CARTON-3` x = '8.2' y = '4.6' elevation = 1 width = '0.8' depth = '0.8' height = '0.7'
          color = `#c98b4f` title = `Carton` text = `on the belt` )

        " the palletiser at the end of the belt, with a pallet in front of it
        ( key = `PAL` group = `PAL` x = 24 y = 3 width = 3 depth = 4 height = 3
          state = /z2ui5/cl_cci_scene_3d=>cs_state-information title = `Palletiser P1` text = `pallet 7 of 12` )
        ( key = `PAL-ARM` group = `PAL` x = 25 y = '4.5' elevation = 3 width = '0.5' depth = '0.5' height = '2.5'
          state = /z2ui5/cl_cci_scene_3d=>cs_state-information )
        ( key = `PALLET` group = `PAL` x = '24.5' y = 8 width = 2 depth = '1.6' height = '0.2' color = `#ad7a45` )
        ( key = `STACK` group = `PAL` x = '24.6' y = '8.1' elevation = '0.2' width = '1.8' depth = '1.4' height = '1.4'
          color = `#c98b4f` )

        " the pump on its base, along the plan's x: motor, coupling, seal and
        " casing - moved apart for the exploded view
        ( key = `BASE` group = `BASE` x = 3 y = 11 width = 8 depth = 2 height = '0.3'
          color = `#6a6d70` title = `Pump base` text = `steel` )
        ( key = `MOTOR` group = `MOTOR` shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder
          axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x
          x = '3.4' - lv_gap y = '11.3' elevation = '0.5' + lv_gap / 2 width = '2.6' depth = '1.4' height = '1.4'
          color = `#0a6ed1` title = `Motor` text = `5.5 kW, material M-205` )
        ( key = `COUPLING` group = `COUPLING` shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder
          axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x
          x = 6 y = '11.7' elevation = '0.9' + lv_gap width = '0.7' depth = '0.6' height = '0.6'
          color = `#89919a` title = `Coupling` text = `material K-014` )
        ( key = `SEAL` group = `SEAL` shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder
          axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x
          x = '6.7' + lv_gap / 2 y = '11.5' elevation = '0.7' + lv_gap * 2 width = '0.3' depth = 1 height = 1
          color = `#e9730c` title = `Seal` text = `material D-330 - replace after 8 000 h` )
        ( key = `CASING` group = `CASING` shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder
          axis = /z2ui5/cl_cci_scene_3d=>cs_axis-x
          x = 7 + lv_gap y = '11.1' elevation = '0.3' + lv_gap / 2 width = '1.6' depth = '1.8' height = '1.8'
          color = `#107e3e` title = `Casing` text = `cast iron, material G-100` )
        ( key = `OUTLET` group = `CASING` shape = /z2ui5/cl_cci_scene_3d=>cs_shape-cylinder
          x = '7.5' + lv_gap y = '11.7' elevation = '1.9' + lv_gap / 2 width = '0.6' depth = '0.6' height = 1
          color = `#107e3e` ) ).

    t_label = VALUE #( ( key = `TANK`   x = 4      y = 5   elevation = '6.3' title = `Tank` )
                       ( key = `FILLER` x = '11.5' y = 5   elevation = '4.3' title = `Filler` state = lv_filler )
                       ( key = `PAL`    x = '25.5' y = 5   elevation = '5.8' title = `Palletiser` )
                       ( key = `CASING` x = 7      y = 12  elevation = '3.2' title = `Pump` ) ).

  ENDMETHOD.

  METHOD paths_build.

    CLEAR t_path.
    IF stopped = abap_true.
      RETURN.
    ENDIF.

    " along the belt, one carton four seconds behind the other
    DATA(lt_way) = VALUE /z2ui5/cl_cci_scene_3d=>ty_t_point( ( x = '8.6'  y = 5 elevation = 1 )
                                                           ( x = '23.4' y = 5 elevation = 1 ) ).
    t_path = VALUE #( duration = 12
                      loop     = abap_true
                      points   = lt_way
                      ( key = `CARTON-1` )
                      ( key = `CARTON-2` delay = 4 )
                      ( key = `CARTON-3` delay = 8 ) ).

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
                  v = `abap2UI5 - Scene3D` ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    DATA(bar) = box->ele( `HBox`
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
