"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Survey demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_52</em>
"!
"! A supplier qualification. Purchasing sends a new supplier a
"! self-assessment: certificates, quality figures, sustainability. The form
"! is SurveyJS JSON written in ABAP - three pages, required questions,
"! questions shown only when they apply (the certificates only when the
"! supplier is certified), a rating, a matrix. When the supplier completes
"! it, ABAP reads the answers as rows, scores them and shows the result;
"! the form is then shown read-only until it is opened again.
"!
"! The supplier and its answers are made up.
CLASS /z2ui5/cl_cci_sample_52 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    DATA definition   TYPE string.
    DATA answers      TYPE string.
    DATA t_answer     TYPE /z2ui5/cl_cci_survey=>ty_t_answer.
    DATA mode         TYPE string.
    DATA completed    TYPE abap_bool.
    DATA verdict      TYPE string.
    DATA verdict_type TYPE string.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    METHODS form_build.
    METHODS score.
    "! the value of an answer, empty when not answered
    METHODS answer
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_52 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.

    me->client = client.

    IF client->check_on_init( ).
      form_build( ).
      answers      = `{"company":"Kranich Verpackungen GmbH","employees":"50-249"}`.
      mode         = /z2ui5/cl_cci_survey=>cs_mode-edit.
      verdict      = `Supplier 300815 - self-assessment sent, not yet completed.`.
      verdict_type = `Information`.
      view_display( ).
    ELSEIF client->check_on_navigated( ).
      view_display( ).
    ELSEIF client->check_on_event( ).
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.
      WHEN `COMPLETE`.
        score( ).
        mode = /z2ui5/cl_cci_survey=>cs_mode-display.
      WHEN `REOPEN`.
        completed    = abap_false.
        mode         = /z2ui5/cl_cci_survey=>cs_mode-edit.
        verdict      = `Self-assessment opened again.`.
        verdict_type = `Information`.
    ENDCASE.

  ENDMETHOD.

  METHOD answer.

    result = VALUE #( t_answer[ name = name ]-value OPTIONAL ).

  ENDMETHOD.

  METHOD score.

    " 100 points: certified 30, the rating 40, the defect rate 20, no recall 10
    DATA(lv_points) = 0.
    CASE answer( `iso` ).
      WHEN `yes`.
        lv_points = lv_points + 30.
      WHEN `progress`.
        lv_points = lv_points + 15.
    ENDCASE.
    DATA(lv_rating) = CONV i( answer( `reliability` ) ).
    lv_points = lv_points + lv_rating * 8.
    DATA(lv_ppm) = CONV i( answer( `ppm` ) ).
    IF lv_ppm <= 100.
      lv_points = lv_points + 20.
    ELSEIF lv_ppm <= 1000.
      lv_points = lv_points + 10.
    ENDIF.
    IF answer( `recall` ) <> `true`.
      lv_points = lv_points + 10.
    ENDIF.

    IF lv_points >= 75.
      verdict      = |{ lv_points } of 100 points - approved as an A supplier.|.
      verdict_type = `Success`.
    ELSEIF lv_points >= 50.
      verdict      = |{ lv_points } of 100 points - approved with conditions, audit within 6 months.|.
      verdict_type = `Warning`.
    ELSE.
      verdict      = |{ lv_points } of 100 points - not approved.|.
      verdict_type = `Error`.
    ENDIF.
    verdict = |{ verdict } { lines( t_answer ) } answers received.|.

  ENDMETHOD.

  METHOD form_build.

    definition = concat_lines_of( VALUE string_table(
      ( `{"title":"Supplier self-assessment","description":"Please answer for the plant that will deliver to us.",` )
      ( `"showProgressBar":true,"progressBarLocation":"top","completeText":"Send","completedHtml":"<h3>Thank you.</h3><p>Purchasing will contact you.</p>",` )
      ( `"pages":[` )
      ( `{"name":"company","title":"Company","elements":[` )
      ( `{"type":"text","name":"company","title":"Company name","isRequired":true},` )
      ( `{"type":"dropdown","name":"employees","title":"Employees","choices":["1-49","50-249","250-999","1000 or more"]},` )
      ( `{"type":"radiogroup","name":"iso","title":"Is the plant certified to ISO 9001?","isRequired":true,` )
      ( `"choices":[{"value":"yes","text":"Yes"},{"value":"progress","text":"Certification in progress"},{"value":"no","text":"No"}]},` )
      ( `{"type":"checkbox","name":"certificates","title":"Further certificates","visibleIf":"{iso} = 'yes'","colCount":2,` )
      ( `"choices":[{"value":"14001","text":"ISO 14001 (environment)"},{"value":"45001","text":"ISO 45001 (safety)"},` )
      ( `{"value":"50001","text":"ISO 50001 (energy)"},{"value":"fsc","text":"FSC chain of custody"}]}]},` )
      ( `{"name":"quality","title":"Quality","elements":[` )
      ( `{"type":"rating","name":"reliability","title":"How do you rate your on-time delivery in the last 12 months?",` )
      ( `"isRequired":true,"rateMin":1,"rateMax":5,"minRateDescription":"often late","maxRateDescription":"always on time"},` )
      ( `{"type":"text","name":"ppm","title":"Defect rate at your customers (ppm)","inputType":"number","isRequired":true,` )
      ( `"validators":[{"type":"numeric","minValue":0,"maxValue":1000000}]},` )
      ( `{"type":"boolean","name":"recall","title":"Has a delivery of yours led to a recall in the last 3 years?"},` )
      ( `{"type":"comment","name":"recall_note","title":"What happened, and what did you change?","visibleIf":"{recall} = true","isRequired":true}]},` )
      ( `{"name":"sustainability","title":"Sustainability","elements":[` )
      ( `{"type":"matrix","name":"measures","title":"Where do you stand?","columns":[{"value":"none","text":"Nothing yet"},` )
      ( `{"value":"planned","text":"Planned"},{"value":"done","text":"In place"}],"rows":[{"value":"energy","text":"Renewable energy"},` )
      ( `{"value":"waste","text":"Waste separation"},{"value":"packaging","text":"Reusable packaging"}]},` )
      ( `{"type":"text","name":"contact","title":"Contact for questions (e-mail)","inputType":"email","isRequired":true,` )
      ( `"validators":[{"type":"email"}]}]}]}` ) ) ).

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
                  v = `abap2UI5 - Survey`
            )->ele( `content` ).

    DATA(box) = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    box->tag( `MessageStrip`
        )->a( n = `text`
              v = client->_bind( verdict )
        )->a( n = `type`
              v = client->_bind( verdict_type )
        )->a( n = `showIcon`
              v = `true`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    /z2ui5/cl_cci_survey=>render( view       = box
                                 definition = client->_bind( definition )
                                 data       = client->_bind( answers )
                                 answers    = client->_bind( t_answer )
                                 mode       = client->_bind( mode )
                                 completed  = client->_bind( completed )
                                 complete   = client->_event( `COMPLETE` ) ).

    box->ele( `Table`
        )->a( n = `headerText`
              v = `The answers as ABAP reads them`
        )->a( n = `items`
              v = client->_bind( t_answer )
        )->a( n = `class`
              v = `sapUiSmallMarginTop`
        )->ele( `columns`
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `Question`
                )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `Answer`
                )->end(
            )->ele( `Column`
                )->tag( `Text`
                    )->a( n = `text`
                          v = `Value`
                )->end(
        )->end(
        )->ele( `items`
            )->ele( `ColumnListItem`
                )->ele( `cells`
                    )->tag( `Text`
                        )->a( n = `text`
                              v = `{TITLE}`
                    )->tag( `Text`
                        )->a( n = `text`
                              v = `{TEXT}`
                    )->tag( `Text`
                        )->a( n = `text`
                              v = `{VALUE}` ).

    page->end( )->ele( `footer`
        )->ele( `OverflowToolbar`
            )->tag( `ToolbarSpacer`
            )->tag( `Button`
                )->a( n = `text`
                      v = `Open again`
                )->a( n = `enabled`
                      v = client->_bind( completed )
                )->a( n = `press`
                      v = client->_event( `REOPEN` ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
