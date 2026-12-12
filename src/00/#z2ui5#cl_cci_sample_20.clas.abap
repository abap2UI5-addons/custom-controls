"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - WakeLock demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_20</em>
"!
"! The screen of the device stays on while this page is shown: leave it alone
"! for longer than the device's display timeout and it does not dim. The
"! switch releases the lock and takes it again, and the text below says what
"! the browser answered - <em>active</em>, <em>released</em>, or why not.
"!
"! The control shows nothing itself. It needs https; a desktop browser
"! grants the lock as well, there is just no display timeout to see it by.
CLASS /z2ui5/cl_cci_sample_20 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA keep_awake TYPE abap_bool.
    DATA status     TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_20 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
        DATA lv_status TYPE string.
        DATA temp1 TYPE string.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      keep_awake = abap_true.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      IF client->get( )-event = `STATUS`.
        lv_status = client->get_event_arg( ).
        CASE lv_status.
          WHEN /z2ui5/cl_cci_wake_lock=>cs_status-active.
            temp1 = `The screen stays on.`.
          WHEN /z2ui5/cl_cci_wake_lock=>cs_status-released.
            temp1 = `The screen may dim again.`.
          WHEN /z2ui5/cl_cci_wake_lock=>cs_status-unsupported.
            temp1 = `This browser cannot keep the screen on (no Screen Wake Lock API, or no https).`.
          WHEN /z2ui5/cl_cci_wake_lock=>cs_status-denied.
            temp1 = `The browser refused - battery saving mode?`.
          WHEN OTHERS.
            temp1 = lv_status.
        ENDCASE.
        client->message_toast_display( temp1 ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA row TYPE REF TO /z2ui5/cl_ui5_view_builder.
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
                  v = `abap2UI5 - WakeLock` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    box->tag( `Text`
        )->a( n = `text`
              v = `While the switch is on, this device does not dim or lock its screen as long as the page is shown.` ).

    row = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `class`
              v = `sapUiSmallMarginTop` ).

    row->tag( `Switch`
        )->a( n = `state`
              v = client->_bind( keep_awake ) ).
    row->tag( `ObjectStatus`
        )->a( n = `title`
              v = `Status`
        )->a( n = `text`
              v = client->_bind( status )
        )->a( n = `class`
              v = `sapUiSmallMarginBegin` ).

    " the status binding is two-way: the control writes, the backend reads it
    " on the next roundtrip - the event is only there to show it at once
    /z2ui5/cl_cci_wake_lock=>render( view   = box
                                    active = client->_bind( keep_awake )
                                    status = client->_bind( status )
                                    change = client->_event( val = `STATUS`
                                                             arg = `${$parameters>/status}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
