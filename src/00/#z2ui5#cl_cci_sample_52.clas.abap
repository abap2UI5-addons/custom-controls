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

    IF client->check_on_init( ) IS NOT INITIAL.
      form_build( ).
      answers      = `{"company":"Kranich Verpackungen GmbH","employees":"50-249"}`.
      mode         = /z2ui5/cl_cci_survey=>cs_mode-edit.
      verdict      = `Supplier 300815 - self-assessment sent, not yet completed.`.
      verdict_type = `Information`.
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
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

    DATA temp1 TYPE string.
    DATA temp2 TYPE /z2ui5/cl_cci_survey=>ty_s_answer.
    CLEAR temp1.
    READ TABLE t_answer INTO temp2 WITH KEY name = name.
    IF sy-subrc = 0.
      temp1 = temp2-value.
    ENDIF.
    result = temp1.

  ENDMETHOD.

  METHOD score.

    " 100 points: certified 30, the rating 40, the defect rate 20, no recall 10
    DATA lv_points TYPE i.
    DATA temp3 TYPE i.
    DATA lv_rating LIKE temp3.
    DATA temp4 TYPE i.
    DATA lv_ppm LIKE temp4.
    lv_points = 0.
    CASE answer( `iso` ).
      WHEN `yes`.
        lv_points = lv_points + 30.
      WHEN `progress`.
        lv_points = lv_points + 15.
    ENDCASE.
    temp3 = answer( `reliability` ).
    lv_rating = temp3.
    lv_points = lv_points + lv_rating * 8.
    temp4 = answer( `ppm` ).
    lv_ppm = temp4.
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

    DATA temp5 TYPE string_table.
    CLEAR temp5.
    INSERT `{"title":"Supplier self-assessment","description":"Please answer for the plant that will deliver to us.",` INTO TABLE temp5.
    INSERT `"showProgressBar":true,"progressBarLocation":"top","completeText":"Send","completedHtml":"<h3>Thank you.</h3><p>Purchasing will contact you.</p>",` INTO TABLE temp5.
    INSERT `"pages":[` INTO TABLE temp5.
    INSERT `{"name":"company","title":"Company","elements":[` INTO TABLE temp5.
    INSERT `{"type":"text","name":"company","title":"Company name","isRequired":true},` INTO TABLE temp5.
    INSERT `{"type":"dropdown","name":"employees","title":"Employees","choices":["1-49","50-249","250-999","1000 or more"]},` INTO TABLE temp5.
    INSERT `{"type":"radiogroup","name":"iso","title":"Is the plant certified to ISO 9001?","isRequired":true,` INTO TABLE temp5.
    INSERT `"choices":[{"value":"yes","text":"Yes"},{"value":"progress","text":"Certification in progress"},{"value":"no","text":"No"}]},` INTO TABLE temp5.
    INSERT `{"type":"checkbox","name":"certificates","title":"Further certificates","visibleIf":"{iso} = 'yes'","colCount":2,` INTO TABLE temp5.
    INSERT `"choices":[{"value":"14001","text":"ISO 14001 (environment)"},{"value":"45001","text":"ISO 45001 (safety)"},` INTO TABLE temp5.
    INSERT `{"value":"50001","text":"ISO 50001 (energy)"},{"value":"fsc","text":"FSC chain of custody"}]}]},` INTO TABLE temp5.
    INSERT `{"name":"quality","title":"Quality","elements":[` INTO TABLE temp5.
    INSERT `{"type":"rating","name":"reliability","title":"How do you rate your on-time delivery in the last 12 months?",` INTO TABLE temp5.
    INSERT `"isRequired":true,"rateMin":1,"rateMax":5,"minRateDescription":"often late","maxRateDescription":"always on time"},` INTO TABLE temp5.
    INSERT `{"type":"text","name":"ppm","title":"Defect rate at your customers (ppm)","inputType":"number","isRequired":true,` INTO TABLE temp5.
    INSERT `"validators":[{"type":"numeric","minValue":0,"maxValue":1000000}]},` INTO TABLE temp5.
    INSERT `{"type":"boolean","name":"recall","title":"Has a delivery of yours led to a recall in the last 3 years?"},` INTO TABLE temp5.
    INSERT `{"type":"comment","name":"recall_note","title":"What happened, and what did you change?","visibleIf":"{recall} = true","isRequired":true}]},` INTO TABLE temp5.
    INSERT `{"name":"sustainability","title":"Sustainability","elements":[` INTO TABLE temp5.
    INSERT `{"type":"matrix","name":"measures","title":"Where do you stand?","columns":[{"value":"none","text":"Nothing yet"},` INTO TABLE temp5.
    INSERT `{"value":"planned","text":"Planned"},{"value":"done","text":"In place"}],"rows":[{"value":"energy","text":"Renewable energy"},` INTO TABLE temp5.
    INSERT `{"value":"waste","text":"Waste separation"},{"value":"packaging","text":"Reusable packaging"}]},` INTO TABLE temp5.
    INSERT `{"type":"text","name":"contact","title":"Contact for questions (e-mail)","inputType":"email","isRequired":true,` INTO TABLE temp5.
    INSERT `"validators":[{"type":"email"}]}]}]}` INTO TABLE temp5.
    definition = concat_lines_of( temp5 ).

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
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
                  v = `abap2UI5 - Survey`
            )->ele( `content` ).

    box = page->ele( `VBox`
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
