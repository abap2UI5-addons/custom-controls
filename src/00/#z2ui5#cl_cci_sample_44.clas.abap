"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - ModelViewer demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_44</em>
"!
"! A small centrifugal pump in 3D - base frame, motor, coupling, bracket,
"! impeller, impeller housing, pipes and flanges, each a part of its own.
"! The model is a glTF of 7 KB held in this class as text, its buffer a data
"! URI inside it (tools/pump-gltf.mjs wrote it): nothing is fetched.
"!
"! Sales: the colour of the motor is the variant the customer chose. Service:
"! the coupling was flagged at the last inspection and shows in the colour
"! of an error. Hover a part for its label, click it and its material number
"! arrives in ABAP. <em>Housing</em> makes the housing see-through and then
"! takes it away, so that the impeller shows; <em>Reset view</em> brings the
"! camera back. Once the model is loaded, the control writes the names of its
"! parts into t_part_name, which the text above the model lists.
CLASS /z2ui5/cl_cci_sample_44 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA model       TYPE string.
    DATA t_part      TYPE /z2ui5/cl_cci_model_viewer=>ty_t_part.
    DATA t_part_name TYPE /z2ui5/cl_cci_model_viewer=>ty_t_part_name.
    DATA selected    TYPE string.
    DATA reset       TYPE i.
    DATA variant     TYPE string.
    DATA info        TYPE string.

  PROTECTED SECTION.
    TYPES:
      BEGIN OF ty_s_material,
        part     TYPE string,
        material TYPE string,
      END OF ty_s_material.
    TYPES ty_t_material TYPE STANDARD TABLE OF ty_s_material WITH DEFAULT KEY.

    DATA client     TYPE REF TO /z2ui5/if_client.
    " the material number per part - not bound, so not PUBLIC
    DATA t_material TYPE ty_t_material.
    " solid, ghost or hidden - how the housing is shown
    DATA housing    TYPE string.

    METHODS view_display.
    METHODS on_event.
    "! labels, states and material numbers of the parts
    METHODS parts_build.
    "! the colour of the motor and how the housing is shown, into t_part
    METHODS parts_style.
    "! the pump as the text of a .gltf, written by tools/pump-gltf.mjs
    METHODS pump
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_44 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      model   = pump( ).
      variant = `blue`.
      housing = `solid`.
      parts_build( ).
      parts_style( ).
      info = `Loading the pump ...`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.
        DATA lv_part TYPE string.
        DATA temp1 TYPE /z2ui5/cl_cci_model_viewer=>ty_s_part.
        DATA temp2 TYPE /z2ui5/cl_cci_model_viewer=>ty_s_part.
        DATA ls_part LIKE temp1.
        DATA temp3 TYPE /z2ui5/cl_cci_sample_44=>ty_s_material.
        DATA temp4 TYPE /z2ui5/cl_cci_sample_44=>ty_s_material.
        DATA ls_material LIKE temp3.
        DATA lv_error TYPE string.
          DATA temp5 TYPE string_table.
          DATA ls_name LIKE LINE OF t_part_name.
          DATA lt_names LIKE temp5.
        DATA temp7 TYPE string.
        DATA temp8 TYPE string.

    CASE client->get( )-event.

      WHEN `PART`.
        lv_part = client->get_event_arg( ).
        CLEAR temp1.
        READ TABLE t_part INTO temp2 WITH KEY name = lv_part.
        IF sy-subrc = 0.
          temp1 = temp2.
        ENDIF.
        ls_part = temp1.
        CLEAR temp3.
        READ TABLE t_material INTO temp4 WITH KEY part = lv_part.
        IF sy-subrc = 0.
          temp3 = temp4.
        ENDIF.
        ls_material = temp3.
        IF ls_material IS INITIAL.
          info = |{ lv_part } - no spare part of its own.|.
        ELSE.
          info = |{ ls_part-label } - material { ls_material-material }.|.
        ENDIF.

      WHEN `LOADED`.
        lv_error = client->get_event_arg( ).
        IF lv_error IS NOT INITIAL.
          info = |The model cannot be shown: { lv_error }|.
        ELSE.
          CLEAR temp5.
          LOOP AT t_part_name INTO ls_name.
            INSERT ls_name-name INTO TABLE temp5.
          ENDLOOP.
          lt_names = temp5.
          info = |{ lines( t_part_name ) } parts in the model: { concat_lines_of( table = lt_names
                                                                                sep   = `, ` ) }. Click one.|.
        ENDIF.

      WHEN `VARIANT`.
        parts_style( ).
        info = |Motor in { variant }.|.

      WHEN `HOUSING`.
        CASE housing.
          WHEN `solid`.
            temp7 = `ghost`.
          WHEN `ghost`.
            temp7 = `hidden`.
          WHEN OTHERS.
            temp7 = `solid`.
        ENDCASE.
        housing = temp7.
        parts_style( ).
        CASE housing.
          WHEN `ghost`.
            temp8 = `The housing is see-through - a click goes through it to the impeller.`.
          WHEN `hidden`.
            temp8 = `The housing is hidden.`.
          WHEN OTHERS.
            temp8 = `The housing is back.`.
        ENDCASE.
        info = temp8.

      WHEN `RESET`.
        reset = reset + 1.

    ENDCASE.

  ENDMETHOD.

  METHOD parts_build.

    DATA temp9 TYPE /z2ui5/cl_cci_model_viewer=>ty_t_part.
    DATA temp10 LIKE LINE OF temp9.
    DATA temp11 TYPE /z2ui5/cl_cci_sample_44=>ty_t_material.
    DATA temp12 LIKE LINE OF temp11.
    CLEAR temp9.
    CLEAR temp10.
    temp10-name = `Base`.
    temp10-label = `Base frame, welded steel`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Motor`.
    temp10-label = `Motor 5.5 kW, 1450 rpm`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Motor_Feet`.
    temp10-label = `Motor feet`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Coupling`.
    temp10-label = `Coupling with guard - worn, replace at next stop`.
    temp10-state = /z2ui5/cl_cci_model_viewer=>cs_state-error.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Pump_Bracket`.
    temp10-label = `Bearing bracket`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Impeller`.
    temp10-label = `Impeller, bronze, 250 mm`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Impeller_Housing`.
    temp10-label = `Volute casing, cast iron`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Suction_Pipe`.
    temp10-label = `Suction nozzle DN 100`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Suction_Flange`.
    temp10-label = `Suction flange DN 100 PN 16`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Discharge_Pipe`.
    temp10-label = `Discharge nozzle DN 80`.
    INSERT temp10 INTO TABLE temp9.
    CLEAR temp10.
    temp10-name = `Discharge_Flange`.
    temp10-label = `Discharge flange DN 80 PN 16`.
    INSERT temp10 INTO TABLE temp9.
    t_part = temp9.

    CLEAR temp11.
    temp12-part = `Base`.
    temp12-material = `PUMP-100-01`.
    INSERT temp12 INTO TABLE temp11.
    temp12-part = `Motor`.
    temp12-material = `MOT-5500-4P`.
    INSERT temp12 INTO TABLE temp11.
    temp12-part = `Coupling`.
    temp12-material = `CPL-42-G`.
    INSERT temp12 INTO TABLE temp11.
    temp12-part = `Pump_Bracket`.
    temp12-material = `PUMP-100-12`.
    INSERT temp12 INTO TABLE temp11.
    temp12-part = `Impeller`.
    temp12-material = `IMP-250-BZ`.
    INSERT temp12 INTO TABLE temp11.
    temp12-part = `Impeller_Housing`.
    temp12-material = `PUMP-100-20`.
    INSERT temp12 INTO TABLE temp11.
    temp12-part = `Suction_Flange`.
    temp12-material = `FLG-DN100-16`.
    INSERT temp12 INTO TABLE temp11.
    temp12-part = `Discharge_Flange`.
    temp12-material = `FLG-DN80-16`.
    INSERT temp12 INTO TABLE temp11.
    t_material = temp11.

  ENDMETHOD.

  METHOD parts_style.

    FIELD-SYMBOLS <ls_motor> TYPE /z2ui5/cl_cci_model_viewer=>ty_s_part.
      DATA temp13 TYPE /z2ui5/cl_cci_model_viewer=>ty_s_part-color.
    FIELD-SYMBOLS <ls_housing> TYPE /z2ui5/cl_cci_model_viewer=>ty_s_part.
      DATA temp14 TYPE /z2ui5/cl_cci_model_viewer=>ty_opacity.
      DATA temp1 TYPE xsdboolean.
    READ TABLE t_part WITH KEY name = `Motor` ASSIGNING <ls_motor>.
    IF <ls_motor> IS ASSIGNED.
      " blue is the colour of the model itself
      CASE variant.
        WHEN `green`.
          temp13 = `#2e7d32`.
        WHEN `red`.
          temp13 = `#b71c1c`.
        WHEN OTHERS.
          temp13 = ``.
      ENDCASE.
      <ls_motor>-color = temp13.
    ENDIF.

    READ TABLE t_part WITH KEY name = `Impeller_Housing` ASSIGNING <ls_housing>.
    IF <ls_housing> IS ASSIGNED.
      IF housing = `ghost`.
        temp14 = '0.25'.
      ELSE.
        temp14 = 0.
      ENDIF.
      <ls_housing>-opacity = temp14.
      temp1 = boolc( housing = `hidden` ).
      <ls_housing>-hidden  = temp1.
    ENDIF.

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
                  v = `abap2UI5 - ModelViewer` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    bar = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    bar->ele( `SegmentedButton`
        )->a( n = `selectedKey`
              v = client->_bind( variant )
        )->a( n = `selectionChange`
              v = client->_event( `VARIANT` )
        " a width of its own: measured inside the HBox, the items come out
        " too narrow for their texts
        )->a( n = `width`
              v = `14rem`
        )->ele( `items`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = `blue`
                )->a( n = `text`
                      v = `Blue`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = `green`
                )->a( n = `text`
                      v = `Green`
            )->tag( `SegmentedButtonItem`
                )->a( n = `key`
                      v = `red`
                )->a( n = `text`
                      v = `Red` ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Housing`
        )->a( n = `icon`
              v = `sap-icon://hide`
        )->a( n = `press`
              v = client->_event( `HOUSING` )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Reset view`
        )->a( n = `icon`
              v = `sap-icon://home`
        )->a( n = `press`
              v = client->_event( `RESET` )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( info )
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    /z2ui5/cl_cci_model_viewer=>render(
        view         = box
        value        = client->_bind( model )
        format       = /z2ui5/cl_cci_model_viewer=>cs_format-gltf
        parts        = client->_bind( t_part )
        selectedpart = client->_bind( selected )
        partnames    = client->_bind( t_part_name )
        resettrigger = client->_bind( reset )
        height       = `520px`
        partpress    = client->_event( val = `PART`
                                       arg = `${$parameters>/name}` )
        load         = client->_event( val = `LOADED`
                                       arg = `${$parameters>/error}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

  METHOD pump.

    " tools/pump-gltf.mjs - run it again rather than edit this by hand
    result = result && `{"asset":{"version":"2.0","generator":"custom-controls tools/pump-gltf.mjs"},"scene":0,"scenes":[{"n`
                    && `odes":[13]}],"nodes":[{"name":"Base","mesh":0,"scale":[1.2,0.08,0.5],"translation":[0,0.04,0]},{"nam`
                    && `e":"Motor","mesh":2,"rotation":[0,0,-0.7071068,0.7071068],"scale":[0.18,0.5,0.18],"translation":[-0.`.
    result = result && `25,0.33,0]},{"name":"Motor_Feet","mesh":0,"scale":[0.4,0.07,0.3],"translation":[-0.25,0.115,0]},{"na`
                    && `me":"Coupling","mesh":5,"rotation":[0,0,-0.7071068,0.7071068],"scale":[0.075,0.21,0.075],"translatio`
                    && `n":[0.105,0.33,0]},{"name":"Pump_Bracket","mesh":1,"scale":[0.2,0.13,0.25],"translation":[0.3,0.145,`.
    result = result && `0]},{"name":"Impeller","mesh":6,"rotation":[0,0,-0.7071068,0.7071068],"scale":[0.15,0.05,0.15],"tran`
                    && `slation":[0.3,0.33,0]},{"name":"Impeller_Housing","mesh":3,"rotation":[0,0,-0.7071068,0.7071068],"sc`
                    && `ale":[0.2,0.18,0.2],"translation":[0.3,0.33,0]},{"name":"Suction_Pipe","mesh":4,"rotation":[0,0,-0.7`.
    result = result && `071068,0.7071068],"scale":[0.06,0.13,0.06],"translation":[0.455,0.33,0]},{"name":"Suction_Flange","m`
                    && `esh":4,"rotation":[0,0,-0.7071068,0.7071068],"scale":[0.11,0.03,0.11],"translation":[0.535,0.33,0]},`
                    && `{"name":"Discharge_Pipe","mesh":4,"scale":[0.055,0.13,0.055],"translation":[0.3,0.595,0]},{"name":"D`.
    result = result && `ischarge_Flange","mesh":4,"scale":[0.1,0.03,0.1],"translation":[0.3,0.675,0]},{"name":"Motor_Unit","`
                    && `children":[1,2]},{"name":"Pump_Unit","children":[4,5,6,7,8,9,10]},{"name":"Pump","children":[0,11,3,`
                    && `12]}],"meshes":[{"name":"Box_Frame","primitives":[{"attributes":{"POSITION":0,"NORMAL":1},"indices":`.
    result = result && `2,"material":0}]},{"name":"Box_Cast","primitives":[{"attributes":{"POSITION":0,"NORMAL":1},"indices"`
                    && `:2,"material":2}]},{"name":"Cylinder_Motor","primitives":[{"attributes":{"POSITION":3,"NORMAL":4},"i`
                    && `ndices":5,"material":1}]},{"name":"Cylinder_Cast","primitives":[{"attributes":{"POSITION":3,"NORMAL"`.
    result = result && `:4},"indices":5,"material":2}]},{"name":"Cylinder_Steel","primitives":[{"attributes":{"POSITION":3,"`
                    && `NORMAL":4},"indices":5,"material":3}]},{"name":"Cylinder_Guard","primitives":[{"attributes":{"POSITI`
                    && `ON":3,"NORMAL":4},"indices":5,"material":4}]},{"name":"Cylinder_Bronze","primitives":[{"attributes":`.
    result = result && `{"POSITION":3,"NORMAL":4},"indices":5,"material":5}]}],"materials":[{"name":"Frame","pbrMetallicRoug`
                    && `hness":{"baseColorFactor":[0.16,0.17,0.19,1],"metallicFactor":0.4,"roughnessFactor":0.6}},{"name":"M`
                    && `otor","pbrMetallicRoughness":{"baseColorFactor":[0.04,0.22,0.55,1],"metallicFactor":0.3,"roughnessFa`.
    result = result && `ctor":0.45}},{"name":"Cast","pbrMetallicRoughness":{"baseColorFactor":[0.5,0.52,0.55,1],"metallicFac`
                    && `tor":0.6,"roughnessFactor":0.5}},{"name":"Steel","pbrMetallicRoughness":{"baseColorFactor":[0.72,0.7`
                    && `3,0.75,1],"metallicFactor":0.9,"roughnessFactor":0.3}},{"name":"Guard","pbrMetallicRoughness":{"base`.
    result = result && `ColorFactor":[0.95,0.55,0.04,1],"metallicFactor":0.1,"roughnessFactor":0.5}},{"name":"Bronze","pbrMe`
                    && `tallicRoughness":{"baseColorFactor":[0.7,0.45,0.2,1],"metallicFactor":0.8,"roughnessFactor":0.35}}],`
                    && `"accessors":[{"bufferView":0,"componentType":5126,"count":24,"type":"VEC3","min":[-0.5,-0.5,-0.5],"m`.
    result = result && `ax":[0.5,0.5,0.5]},{"bufferView":1,"componentType":5126,"count":24,"type":"VEC3"},{"bufferView":2,"c`
                    && `omponentType":5123,"count":36,"type":"SCALAR"},{"bufferView":3,"componentType":5126,"count":66,"type`
                    && `":"VEC3","min":[-1,-0.5,-1],"max":[1,0.5,1]},{"bufferView":4,"componentType":5126,"count":66,"type":`.
    result = result && `"VEC3"},{"bufferView":5,"componentType":5123,"count":192,"type":"SCALAR"}],"bufferViews":[{"buffer":`
                    && `0,"byteOffset":0,"byteLength":288,"target":34962},{"buffer":0,"byteOffset":288,"byteLength":288,"tar`
                    && `get":34962},{"buffer":0,"byteOffset":576,"byteLength":72,"target":34963},{"buffer":0,"byteOffset":64`.
    result = result && `8,"byteLength":792,"target":34962},{"buffer":0,"byteOffset":1440,"byteLength":792,"target":34962},{"`
                    && `buffer":0,"byteOffset":2232,"byteLength":384,"target":34963}],"buffers":[{"byteLength":2616,"uri":"d`
                    && `ata:application/octet-stream;base64,AAAAPwAAAL8AAAC/AAAAPwAAAD8AAAC/AAAAPwAAAD8AAAA/AAAAPwAAAL8AAAA/`.
    result = result && `AAAAvwAAAL8AAAC/AAAAvwAAAL8AAAA/AAAAvwAAAD8AAAA/AAAAvwAAAD8AAAC/AAAAvwAAAD8AAAC/AAAAvwAAAD8AAAA/AAAA`
                    && `PwAAAD8AAAA/AAAAPwAAAD8AAAC/AAAAvwAAAL8AAAC/AAAAPwAAAL8AAAC/AAAAPwAAAL8AAAA/AAAAvwAAAL8AAAA/AAAAvwAA`
                    && `AL8AAAA/AAAAPwAAAL8AAAA/AAAAPwAAAD8AAAA/AAAAvwAAAD8AAAA/AAAAvwAAAL8AAAC/AAAAvwAAAD8AAAC/AAAAPwAAAD8A`.
    result = result && `AAC/AAAAPwAAAL8AAAC/AACAPwAAAAAAAAAAAACAPwAAAAAAAAAAAACAPwAAAAAAAAAAAACAPwAAAAAAAAAAAACAvwAAAAAAAAAA`
                    && `AACAvwAAAAAAAAAAAACAvwAAAAAAAAAAAACAvwAAAAAAAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAA`
                    && `AAAAgD8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAAAAAAIA/AAAAAAAA`.
    result = result && `AAAAAIA/AAAAAAAAAAAAAIA/AAAAAAAAAAAAAIA/AAAAAAAAAAAAAIC/AAAAAAAAAAAAAIC/AAAAAAAAAAAAAIC/AAAAAAAAAAAA`
                    && `AIC/AAABAAIAAAACAAMABAAFAAYABAAGAAcACAAJAAoACAAKAAsADAANAA4ADAAOAA8AEAARABIAEAASABMAFAAVABYAFAAWABcA`
                    && `AACAPwAAAL8AAAAAAACAPwAAAD8AAAAAXoNsPwAAAL8V78M+XoNsPwAAAD8V78M+8wQ1PwAAAL/zBDU/8wQ1PwAAAD/zBDU/Fe/D`.
    result = result && `PgAAAL9eg2w/Fe/DPgAAAD9eg2w/MjGNJAAAAL8AAIA/MjGNJAAAAD8AAIA/Fe/DvgAAAL9eg2w/Fe/DvgAAAD9eg2w/8wQ1vwAA`
                    && `AL/zBDU/8wQ1vwAAAD/zBDU/XoNsvwAAAL8V78M+XoNsvwAAAD8V78M+AACAvwAAAL8yMQ0lAACAvwAAAD8yMQ0lXoNsvwAAAL8V`
                    && `78O+XoNsvwAAAD8V78O+8wQ1vwAAAL/zBDW/8wQ1vwAAAD/zBDW/Fe/DvgAAAL9eg2y/Fe/DvgAAAD9eg2y/yslTpQAAAL8AAIC/`.
    result = result && `yslTpQAAAD8AAIC/Fe/DPgAAAL9eg2y/Fe/DPgAAAD9eg2y/8wQ1PwAAAL/zBDW/8wQ1PwAAAD/zBDW/XoNsPwAAAL8V78O+XoNs`
                    && `PwAAAD8V78O+AAAAAAAAAD8AAAAAAACAPwAAAD8AAAAAXoNsPwAAAD8V78M+8wQ1PwAAAD/zBDU/Fe/DPgAAAD9eg2w/MjGNJAAA`
                    && `AD8AAIA/Fe/DvgAAAD9eg2w/8wQ1vwAAAD/zBDU/XoNsvwAAAD8V78M+AACAvwAAAD8yMQ0lXoNsvwAAAD8V78O+8wQ1vwAAAD/z`.
    result = result && `BDW/Fe/DvgAAAD9eg2y/yslTpQAAAD8AAIC/Fe/DPgAAAD9eg2y/8wQ1PwAAAD/zBDW/XoNsPwAAAD8V78O+AAAAAAAAAL8AAAAA`
                    && `AACAPwAAAL8AAAAAXoNsPwAAAL8V78M+8wQ1PwAAAL/zBDU/Fe/DPgAAAL9eg2w/MjGNJAAAAL8AAIA/Fe/DvgAAAL9eg2w/8wQ1`
                    && `vwAAAL/zBDU/XoNsvwAAAL8V78M+AACAvwAAAL8yMQ0lXoNsvwAAAL8V78O+8wQ1vwAAAL/zBDW/Fe/DvgAAAL9eg2y/yslTpQAA`.
    result = result && `AL8AAIC/Fe/DPgAAAL9eg2y/8wQ1PwAAAL/zBDW/XoNsPwAAAL8V78O+AACAPwAAAAAAAAAAAACAPwAAAAAAAAAAXoNsPwAAAAAV`
                    && `78M+XoNsPwAAAAAV78M+8wQ1PwAAAADzBDU/8wQ1PwAAAADzBDU/Fe/DPgAAAABeg2w/Fe/DPgAAAABeg2w/MjGNJAAAAAAAAIA/`
                    && `MjGNJAAAAAAAAIA/Fe/DvgAAAABeg2w/Fe/DvgAAAABeg2w/8wQ1vwAAAADzBDU/8wQ1vwAAAADzBDU/XoNsvwAAAAAV78M+XoNs`.
    result = result && `vwAAAAAV78M+AACAvwAAAAAyMQ0lAACAvwAAAAAyMQ0lXoNsvwAAAAAV78O+XoNsvwAAAAAV78O+8wQ1vwAAAADzBDW/8wQ1vwAA`
                    && `AADzBDW/Fe/DvgAAAABeg2y/Fe/DvgAAAABeg2y/yslTpQAAAAAAAIC/yslTpQAAAAAAAIC/Fe/DPgAAAABeg2y/Fe/DPgAAAABe`
                    && `g2y/8wQ1PwAAAADzBDW/8wQ1PwAAAADzBDW/XoNsPwAAAAAV78O+XoNsPwAAAAAV78O+AAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAA`.
    result = result && `AAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAA`
                    && `AAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAA`
                    && `gD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgD8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8A`.
    result = result && `AAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAA`
                    && `AAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAAAAAAgL8AAAAAAAAA`
                    && `AAAAgL8AAAAAAAABAAIAAQADAAIAAgADAAQAAwAFAAQABAAFAAYABQAHAAYABgAHAAgABwAJAAgACAAJAAoACQALAAoACgALAAwA`.
    result = result && `CwANAAwADAANAA4ADQAPAA4ADgAPABAADwARABAAEAARABIAEQATABIAEgATABQAEwAVABQAFAAVABYAFQAXABYAFgAXABgAFwAZ`
                    && `ABgAGAAZABoAGQAbABoAGgAbABwAGwAdABwAHAAdAB4AHQAfAB4AHgAfAAAAHwABAAAAIAAiACEAIAAjACIAIAAkACMAIAAlACQA`
                    && `IAAmACUAIAAnACYAIAAoACcAIAApACgAIAAqACkAIAArACoAIAAsACsAIAAtACwAIAAuAC0AIAAvAC4AIAAwAC8AIAAhADAAMQAy`.
    result = result && `ADMAMQAzADQAMQA0ADUAMQA1ADYAMQA2ADcAMQA3ADgAMQA4ADkAMQA5ADoAMQA6ADsAMQA7ADwAMQA8AD0AMQA9AD4AMQA+AD8A`
                    && `MQA/AEAAMQBAAEEAMQBBADIA"}]}`.

  ENDMETHOD.

ENDCLASS.
