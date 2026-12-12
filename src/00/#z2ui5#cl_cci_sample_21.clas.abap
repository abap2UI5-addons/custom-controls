"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Speech demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_21</em>
"!
"! <em>Speak</em> has the browser read the text aloud - with a voice of the
"! device, without a network. <em>Next task</em> does what a picking screen
"! would: ABAP works the next instruction out and the device says it.
"!
"! <em>Listen</em> is there when the browser can recognise speech (Chrome,
"! Safari): say a few words and they arrive in ABAP. Chrome sends the audio
"! to a service of its vendor for that.
CLASS /z2ui5/cl_cci_sample_21 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA text       TYPE string.
    DATA lang       TYPE string.
    DATA trigger    TYPE i.
    DATA listen     TYPE abap_bool.
    DATA heard      TYPE string.
    DATA status     TYPE string.
    DATA can_listen TYPE abap_bool.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.
    DATA task   TYPE i.

    METHODS view_display.
    METHODS on_event.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_21 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      text = `Bin 12-04-03, six pieces.`.
      lang = `en-US`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `SPEAK`.
        IF status = /z2ui5/cl_cci_speech=>cs_status-unsupported.
          client->message_toast_display( `This browser cannot speak.` ).
          RETURN.
        ENDIF.
        trigger = trigger + 1.

      WHEN `NEXT`.
        task = task + 1.
        text = |Task { task }: bin { 10 + task }-0{ task MOD 9 + 1 }-0{ task MOD 4 + 1 }, { task MOD 7 + 1 } pieces.|.
        trigger = trigger + 1.

      WHEN `LISTEN`.
        listen = abap_true.

      WHEN `HEARD`.
        client->message_toast_display( |Understood: { heard }| ).

      WHEN `ERROR`.
        client->message_toast_display( |Speech failed: { client->get_event_arg( ) }| ).

    ENDCASE.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA form TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA bar TYPE REF TO /z2ui5/cl_ui5_view_builder.
    view = /z2ui5/cl_ui5_view_builder=>factory( ).

    root = view->ele( n  = `View`
                            ns = `mvc`
        )->a( n = `xmlns`
              v = `sap.m`
        )->a( n = `xmlns:mvc`
              v = `sap.ui.core.mvc`
        )->a( n = `xmlns:form`
              v = `sap.ui.layout.form` ).

    /z2ui5/cl_cci=>xmlns( root ).

    page = root->a( n = `displayBlock`
                          v = `true`
        )->a( n = `height`
              v = `100%`

        )->ele( `Page`
            )->a( n = `title`
                  v = `abap2UI5 - Speech` ).

    form = page->ele( n  = `SimpleForm`
                            ns = `form`
        )->a( n = `editable`
              v = `true`
        )->ele( n  = `content`
                ns = `form` ).

    form->tag( `Label`
        )->a( n = `text`
              v = `Text` ).
    form->tag( `Input`
        )->a( n = `value`
              v = client->_bind( text ) ).

    form->tag( `Label`
        )->a( n = `text`
              v = `Language` ).
    form->tag( `Input`
        )->a( n = `value`
              v = client->_bind( lang )
        )->a( n = `placeholder`
              v = `de-DE, en-US ... - empty: the UI5 language` ).

    form->tag( `Label`
        )->a( n = `text`
              v = `Status` ).
    form->tag( `Text`
        )->a( n = `text`
              v = client->_bind( status ) ).

    form->tag( `Label`
        )->a( n = `text`
              v = `Understood` ).
    form->tag( `Text`
        )->a( n = `text`
              v = client->_bind( heard ) ).

    bar = page->ele( `footer`
        )->ele( `OverflowToolbar` ).

    bar->tag( `ToolbarSpacer` ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Listen`
        )->a( n = `icon`
              v = `sap-icon://microphone`
        )->a( n = `visible`
              v = client->_bind( can_listen )
        )->a( n = `press`
              v = client->_event( `LISTEN` ) ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Next task`
        )->a( n = `press`
              v = client->_event( `NEXT` ) ).
    bar->tag( `Button`
        )->a( n = `text`
              v = `Speak`
        )->a( n = `type`
              v = `Emphasized`
        )->a( n = `icon`
              v = `sap-icon://sound-loud`
        )->a( n = `press`
              v = client->_event( `SPEAK` ) ).

    /z2ui5/cl_cci_speech=>render( view      = page
                                 text      = client->_bind( text )
                                 trigger   = client->_bind( trigger )
                                 lang      = client->_bind( lang )
                                 listen    = client->_bind( listen )
                                 heard     = client->_bind( heard )
                                 status    = client->_bind( status )
                                 canlisten = client->_bind( can_listen )
                                 onresult  = client->_event( `HEARD` )
                                 onerror   = client->_event( val = `ERROR`
                                                             arg = `${$parameters>/reason}` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
