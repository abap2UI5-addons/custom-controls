"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Speech</p>
"!
"! The ABAP half of the z2ui5_cci.cc.Speech custom control: the view builder
"! that emits its XML element.
"!
"! The browser reads a text aloud, and listens. The control shows nothing.
"!
"! <ul><li>speaking - bind <em>text</em> and raise <em>trigger</em>; the
"! browser says the text with a voice of the device, without a network. A new
"! text replaces the one being said</li>
"! <li>listening - set <em>listen</em>; the control writes what it understood
"! into <em>heard</em>, fires <em>result</em> and sets <em>listen</em> back.
"! Chrome and Safari can, Firefox cannot (<em>canlisten</em> says which).
"! Chrome sends the audio to a service of its vendor - it needs a network, and
"! the sound leaves the building. Good for a few words, not a replacement for
"! an industrial voice system</li></ul>
"!
"! Browsers stay silent until the user touched the page once: a text raised by
"! the very first roundtrip may not be heard.
"!
"! The JavaScript ships with this repository as an ABAP class (src/01); see
"! z2ui5_cl_cci for how the abap2UI5 frontend finds it.
CLASS /z2ui5/cl_cci_speech DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CONSTANTS:
      "! Values the control writes into status
      BEGIN OF cs_status,
        idle        TYPE string VALUE `idle`,
        speaking    TYPE string VALUE `speaking`,
        listening   TYPE string VALUE `listening`,
        "! the browser cannot speak at all
        unsupported TYPE string VALUE `unsupported`,
      END OF cs_status.

    "! Emit &lt;z2ui5_cci:Speech/&gt; into an existing view.
    "!
    "! Mirrors z2ui5_cl_ui5_view_builder=>tag: the element is added as a child and the
    "! cursor stays on the current node, so the caller can keep chaining.
    "!
    "! @parameter view      | the builder positioned at the parent element
    "! @parameter text      | bind; what to say
    "! @parameter trigger   | bind of an integer; raise it to speak, 0 never
    "!                        does. A rebuilt view does not repeat the last text
    "! @parameter lang      | BCP 47 tag such as de-DE; default: the UI5 language
    "! @parameter rate      | 0.1 to 10 as text, default 1
    "! @parameter pitch     | 0 to 2 as text, default 1
    "! @parameter volume    | 0 to 1 as text, default 1
    "! @parameter enabled   | `true` / `false` or a binding - `false` says
    "!                        nothing and stops what is being said
    "! @parameter listen    | bind two-way; true starts listening, the control
    "!                        sets it back when the recognition ended
    "! @parameter heard     | bind; the control writes what it understood
    "! @parameter status    | bind; the control writes a value of cs_status
    "! @parameter canlisten | bind; the control writes whether this browser
    "!                        can recognise speech
    "! @parameter onresult  | client->_event( ... ) fired when something was
    "!                        understood; parameters text, confidence
    "! @parameter onerror   | client->_event( ... ) fired when speaking or
    "!                        listening failed; parameter reason
    "! @parameter result    | the unchanged view builder, for chaining
    CLASS-METHODS render
      IMPORTING
        view          TYPE REF TO /z2ui5/cl_ui5_view_builder
        text          TYPE string OPTIONAL
        trigger       TYPE string OPTIONAL
        lang          TYPE string OPTIONAL
        rate          TYPE string OPTIONAL
        pitch         TYPE string OPTIONAL
        volume        TYPE string OPTIONAL
        enabled       TYPE string OPTIONAL
        listen        TYPE string OPTIONAL
        heard         TYPE string OPTIONAL
        status        TYPE string OPTIONAL
        canlisten     TYPE string OPTIONAL
        onresult      TYPE string OPTIONAL
        onerror       TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO /z2ui5/cl_ui5_view_builder.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_speech IMPLEMENTATION.

  METHOD render.

    " text before trigger: the control speaks the text it holds when the
    " trigger arrives
    result = /z2ui5/cl_cci=>tag( view = view
                                name = `Speech`
                                a    = VALUE #( ( |text={ text }| )
                                                ( |lang={ lang }| )
                                                ( |rate={ rate }| )
                                                ( |pitch={ pitch }| )
                                                ( |volume={ volume }| )
                                                ( |enabled={ enabled }| )
                                                ( |trigger={ trigger }| )
                                                ( |listen={ listen }| )
                                                ( |heard={ heard }| )
                                                ( |status={ status }| )
                                                ( |canListen={ canlisten }| )
                                                ( |result={ onresult }| )
                                                ( |error={ onerror }| ) ) ).

  ENDMETHOD.

ENDCLASS.
