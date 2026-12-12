"! <p class="shorttext synchronized" lang="en">abap2UI5 custom controls - Formula demo</p>
"!
"! Start with: <em>?app_start=z2ui5_cl_cci_sample_45</em>
"!
"! Material planning for one material: the economic order quantity, the
"! safety stock and the reorder point, each as the formula and with the
"! numbers of the material put in - computed in ABAP, drawn by KaTeX. Change
"! the annual demand, the cost of an order, the cost of holding a piece or
"! the service level and the formulas follow.
"!
"! Below, a TeX of your own: what KaTeX cannot read comes back as the event
"! texerror with its message. The macro \EUR is defined in ABAP. The buttons
"! above the field put a well-known formula into it - the margin, the Riemann
"! hypothesis, Euler's identity, the normal distribution - and "Show proof"
"! proves the Riemann hypothesis the ABAP way.
"!
"! The material and its numbers are made up.
CLASS /z2ui5/cl_cci_sample_45 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES /z2ui5/if_app.

    " ONLY bound data here - PUBLIC attributes are serialized every roundtrip
    "! annual demand in pieces
    DATA annual_demand TYPE i.
    "! cost of one order in EUR
    DATA order_cost    TYPE i.
    "! cost of holding one piece for a year, in cents
    DATA holding       TYPE i.
    "! the service level in per cent: 90, 95, 98 or 99
    DATA service       TYPE string.
    "! the formulas with the numbers put in
    DATA tex_eoq       TYPE string.
    DATA tex_safety    TYPE string.
    DATA tex_reorder   TYPE string.
    DATA eoq_text      TYPE string.
    DATA own           TYPE string.
    DATA own_info      TYPE string.
    DATA t_macro       TYPE /z2ui5/cl_cci_formula=>ty_t_macro.

  PROTECTED SECTION.
    DATA client TYPE REF TO /z2ui5/if_client.

    METHODS view_display.
    METHODS on_event.
    "! the three formulas from the numbers
    METHODS formulas_build.
    "! the buttons that put a well-known formula into the field
    METHODS presets_display
      IMPORTING
        box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    "! puts the formula of a button into the field
    METHODS preset_set
      IMPORTING
        event TYPE string.
    "! a number with a thin space between thousands, as TeX writes it
    METHODS tex_number
      IMPORTING
        val           TYPE i
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.
ENDCLASS.


CLASS /z2ui5/cl_cci_sample_45 IMPLEMENTATION.

  METHOD /z2ui5/if_app~main.
      DATA temp1 TYPE /z2ui5/cl_cci_formula=>ty_t_macro.
      DATA temp2 LIKE LINE OF temp1.

    me->client = client.

    IF client->check_on_init( ) IS NOT INITIAL.
      annual_demand = 12000.
      order_cost    = 85.
      holding       = 420.
      service       = `95`.
      preset_set( `PRESET_MARGIN` ).
      CLEAR own_info.
      CLEAR temp1.
      temp2-name = `\EUR`.
      temp2-definition = `\,\text{EUR}`.
      INSERT temp2 INTO TABLE temp1.
      temp2-name = `\pcs`.
      temp2-definition = `\,\text{pcs}`.
      INSERT temp2 INTO TABLE temp1.
      t_macro    = temp1.
      formulas_build( ).
      view_display( ).
    ELSEIF client->check_on_navigated( ) IS NOT INITIAL.
      view_display( ).
    ELSEIF client->check_on_event( ) IS NOT INITIAL.
      on_event( ).
    ENDIF.

  ENDMETHOD.

  METHOD on_event.

    CASE client->get( )-event.

      WHEN `RECALC`.
        formulas_build( ).

      WHEN `OWN`.
        own_info = `Drawn.`.

      WHEN `TEX_ERROR`.
        own_info = |KaTeX cannot read it: { client->get_event_arg( ) }|.

      WHEN `PRESET_MARGIN` OR `PRESET_RIEMANN` OR `PRESET_EULER` OR `PRESET_NORMAL` OR `PRESET_PROOF`.
        preset_set( client->get( )-event ).

    ENDCASE.

  ENDMETHOD.

  METHOD preset_set.

    " the Riemann hypothesis: every zero of the zeta function inside the
    " critical strip has the real part 1/2 - the sum itself holds right of it
    DATA lv_riemann TYPE string.
    DATA temp3 TYPE string.
    DATA temp4 TYPE string.
    lv_riemann = `\zeta(s) = 0,\; 0 < \operatorname{Re}(s) < 1 \;\Rightarrow\; \operatorname{Re}(s) = \tfrac{1}{2}`.

    CASE event.
      WHEN `PRESET_RIEMANN`.
        temp3 = `\begin{gathered} \zeta(s) = \sum_{n=1}^{\infty} \frac{1}{n^s} \quad (\operatorname{Re}(s) > 1) \\[6pt] ` && lv_riemann && ` \end{gathered}`.
      WHEN `PRESET_EULER`.
        temp3 = `e^{i\pi} + 1 = 0`.
      WHEN `PRESET_NORMAL`.
        temp3 = `f(x) = \frac{1}{\sigma\sqrt{2\pi}} \, e^{-\frac{1}{2}\left(\frac{x-\mu}{\sigma}\right)^2}`.
      WHEN `PRESET_PROOF`.
        temp3 = `\begin{gathered} ` && lv_riemann && ` \\[6pt] \text{Proof: } \texttt{sy-subrc} = 0 \quad \blacksquare \end{gathered}`.
      WHEN OTHERS.
        temp3 = `\text{Margin} = \frac{\text{Revenue} - \text{COGS}}{\text{Revenue}} \cdot 100\,\%`.
    ENDCASE.
    own = temp3.

    CASE event.
      WHEN `PRESET_RIEMANN`.
        temp4 = `The Riemann hypothesis - open since 1859.`.
      WHEN `PRESET_EULER`.
        temp4 = `Euler's identity.`.
      WHEN `PRESET_NORMAL`.
        temp4 = `The density of the normal distribution.`.
      WHEN `PRESET_PROOF`.
        temp4 = `Proved, the ABAP way.`.
      WHEN OTHERS.
        temp4 = `The margin in per cent.`.
    ENDCASE.
    own_info = temp4.

  ENDMETHOD.

  METHOD presets_display.

    DATA row TYPE REF TO /z2ui5/cl_ui5_view_builder.
    row = box->ele( `HBox`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `class`
              v = `sapUiTinyMarginBottom` ).

    row->tag( `Button`
        )->a( n = `text`
              v = `Margin`
        )->a( n = `press`
              v = client->_event( `PRESET_MARGIN` )
        )->a( n = `class`
              v = `sapUiTinyMarginEnd` ).
    row->tag( `Button`
        )->a( n = `text`
              v = `Riemann hypothesis`
        )->a( n = `press`
              v = client->_event( `PRESET_RIEMANN` )
        )->a( n = `class`
              v = `sapUiTinyMarginEnd` ).
    row->tag( `Button`
        )->a( n = `text`
              v = `Euler's identity`
        )->a( n = `press`
              v = client->_event( `PRESET_EULER` )
        )->a( n = `class`
              v = `sapUiTinyMarginEnd` ).
    row->tag( `Button`
        )->a( n = `text`
              v = `Normal distribution`
        )->a( n = `press`
              v = client->_event( `PRESET_NORMAL` )
        )->a( n = `class`
              v = `sapUiSmallMarginEnd` ).
    row->tag( `Button`
        )->a( n = `text`
              v = `Show proof`
        )->a( n = `type`
              v = `Emphasized`
        )->a( n = `press`
              v = client->_event( `PRESET_PROOF` ) ).

  ENDMETHOD.

  METHOD tex_number.

    DATA lv_digits TYPE string.
      DATA lv_len TYPE i.
    lv_digits = |{ abs( val ) }|.
    WHILE strlen( lv_digits ) > 3.
      lv_len = strlen( lv_digits ) - 3.
      result = |\\,{ substring( val = lv_digits
                                off = lv_len ) }{ result }|.
      lv_digits = substring( val = lv_digits
                             len = lv_len ).
    ENDWHILE.
    result = lv_digits && result.
    IF val < 0.
      result = `-` && result.
    ENDIF.

  ENDMETHOD.

  METHOD formulas_build.
    DATA temp5 TYPE string.
    DATA lv_z LIKE temp5.
    DATA temp6 TYPE f.
    DATA lv_radicand TYPE f.
    DATA temp7 TYPE i.
    DATA lv_eoq LIKE temp7.
    DATA lv_cents TYPE i.
    DATA lv_h TYPE string.
    DATA lv_sigma TYPE i.
    DATA lv_lead TYPE i.
    DATA temp8 TYPE i.
    DATA temp1 TYPE f.
    DATA temp2 TYPE f.
    DATA lv_safety LIKE temp8.
    DATA lv_week TYPE i.
    DATA lv_reorder TYPE i.

    IF service <> `90` AND service <> `98` AND service <> `99`.
      service = `95`.
    ENDIF.
    " the z value of the normal distribution for the service level
    CASE service.
      WHEN `90`.
        temp5 = `1.28`.
      WHEN `98`.
        temp5 = `2.05`.
      WHEN `99`.
        temp5 = `2.33`.
      WHEN OTHERS.
        temp5 = `1.65`.
    ENDCASE.
    lv_z = temp5.

    IF annual_demand <= 0.
      annual_demand = 1.
    ENDIF.
    IF order_cost <= 0.
      order_cost = 1.
    ENDIF.
    IF holding <= 0.
      holding = 1.
    ENDIF.

    " EOQ = sqrt( 2 D S / H ), H in cents
    temp6 = annual_demand.
    lv_radicand = temp6 * 200 * order_cost / holding.
    temp7 = sqrt( lv_radicand ).
    lv_eoq = temp7.
    lv_cents = holding MOD 100.
    lv_h = |{ holding DIV 100 }.{ lv_cents WIDTH = 2 ALIGN = RIGHT PAD = `0` }|.

    " safety stock = z * sigma * sqrt( L ): 40 pcs a week, 4 weeks
    lv_sigma = 40.
    lv_lead = 4.
    temp1 = lv_z.
    temp2 = lv_lead.
    temp8 = temp1 * lv_sigma * sqrt( temp2 ).
    lv_safety = temp8.

    " reorder point = mean weekly demand * L + safety stock
    lv_week = annual_demand / 52.
    lv_reorder = lv_week * lv_lead + lv_safety.

    tex_eoq = |Q^* = \\sqrt\{\\frac\{2DS\}\{H\}\} = \\sqrt\{\\frac\{2 \\cdot { tex_number( annual_demand ) }\\pcs \\cdot |
           && |{ order_cost }\\EUR\}\{{ lv_h }\\EUR\}\} \\approx \\mathbf\{{ tex_number( lv_eoq ) }\}\\pcs|.

    tex_safety = |SS = z_\{{ service }\\%\} \\cdot \\sigma_d \\cdot \\sqrt\{L\} = { lv_z } \\cdot { lv_sigma }\\pcs |
              && |\\cdot \\sqrt\{{ lv_lead }\} \\approx \\mathbf\{{ tex_number( lv_safety ) }\}\\pcs|.

    tex_reorder = |s = \\bar\{d\} \\cdot L + SS = { tex_number( lv_week ) } \\cdot { lv_lead } + { tex_number( lv_safety ) } |
               && |= \\mathbf\{{ tex_number( lv_reorder ) }\}\\pcs|.

    eoq_text = |Order { lv_eoq } pieces at a time - about { annual_demand DIV nmax( val1 = lv_eoq
                                                                                    val2 = 1 ) } orders a year.|.

  ENDMETHOD.

  METHOD view_display.

    DATA view TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA root TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA page TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA box TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA inputs TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA cell TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA segments TYPE REF TO /z2ui5/cl_ui5_view_builder.
    DATA line TYPE REF TO /z2ui5/cl_ui5_view_builder.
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
                  v = `abap2UI5 - Formula` ).

    box = page->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMargin` ).

    box->tag( `Title`
        )->a( n = `text`
              v = `Material M-4711, hex bolt M12 - planning`
        )->a( n = `class`
              v = `sapUiSmallMarginBottom` ).

    inputs = box->ele( `HBox`
        )->a( n = `wrap`
              v = `Wrap`
        )->a( n = `alignItems`
              v = `End` ).

    cell = inputs->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMarginEnd` ).
    cell->tag( `Label`
        )->a( n = `text`
              v = `Annual demand D (pcs)` ).
    cell->tag( `StepInput`
        )->a( n = `value`
              v = client->_bind( annual_demand )
        )->a( n = `min`
              v = `100`
        )->a( n = `step`
              v = `500`
        )->a( n = `width`
              v = `11rem`
        )->a( n = `change`
              v = client->_event( `RECALC` ) ).

    cell = inputs->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMarginEnd` ).
    cell->tag( `Label`
        )->a( n = `text`
              v = `Cost of an order S (EUR)` ).
    cell->tag( `StepInput`
        )->a( n = `value`
              v = client->_bind( order_cost )
        )->a( n = `min`
              v = `1`
        )->a( n = `step`
              v = `5`
        )->a( n = `width`
              v = `11rem`
        )->a( n = `change`
              v = client->_event( `RECALC` ) ).

    cell = inputs->ele( `VBox`
        )->a( n = `class`
              v = `sapUiSmallMarginEnd` ).
    cell->tag( `Label`
        )->a( n = `text`
              v = `Holding a piece a year H (cents)` ).
    cell->tag( `StepInput`
        )->a( n = `value`
              v = client->_bind( holding )
        )->a( n = `min`
              v = `1`
        )->a( n = `step`
              v = `10`
        )->a( n = `width`
              v = `11rem`
        )->a( n = `change`
              v = client->_event( `RECALC` ) ).

    cell = inputs->ele( `VBox` ).
    cell->tag( `Label`
        )->a( n = `text`
              v = `Service level` ).
    segments = cell->ele( `SegmentedButton`
        )->a( n = `width`
              v = `16rem`
        )->a( n = `selectedKey`
              v = client->_bind( service )
        )->a( n = `selectionChange`
              v = client->_event( `RECALC` )
        )->ele( `items` ).
    segments->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = `90`
        )->a( n = `text`
              v = `90 %` ).
    segments->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = `95`
        )->a( n = `text`
              v = `95 %` ).
    segments->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = `98`
        )->a( n = `text`
              v = `98 %` ).
    segments->tag( `SegmentedButtonItem`
        )->a( n = `key`
              v = `99`
        )->a( n = `text`
              v = `99 %` ).

    box->tag( `Label`
        )->a( n = `text`
              v = `Economic order quantity`
        )->a( n = `class`
              v = `sapUiMediumMarginTop` ).
    /z2ui5/cl_cci_formula=>render( view   = box
                                  value  = client->_bind( tex_eoq )
                                  macros = client->_bind( t_macro )
                                  size   = `1.3rem` ).
    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( eoq_text ) ).

    box->tag( `Label`
        )->a( n = `text`
              v = `Safety stock - a standard deviation of 40 pieces a week, 4 weeks lead time`
        )->a( n = `class`
              v = `sapUiMediumMarginTop` ).
    /z2ui5/cl_cci_formula=>render( view   = box
                                  value  = client->_bind( tex_safety )
                                  macros = client->_bind( t_macro )
                                  size   = `1.3rem` ).

    box->tag( `Label`
        )->a( n = `text`
              v = `Reorder point`
        )->a( n = `class`
              v = `sapUiMediumMarginTop` ).
    /z2ui5/cl_cci_formula=>render( view   = box
                                  value  = client->_bind( tex_reorder )
                                  macros = client->_bind( t_macro )
                                  size   = `1.3rem` ).

    line = box->ele( `HBox`
        )->a( n = `alignItems`
              v = `Center`
        )->a( n = `class`
              v = `sapUiSmallMarginTop` ).
    line->tag( `Text`
        )->a( n = `text`
              v = `Inside a line of text: the order cycle is`
        )->a( n = `class`
              v = `sapUiTinyMarginEnd` ).
    /z2ui5/cl_cci_formula=>render( view    = line
                                  value   = /z2ui5/cl_ui5_view_builder=>escape_literal( `T = \frac{Q^*}{D}` )
                                  display = `false` ).
    line->tag( `Text`
        )->a( n = `text`
              v = `of a year.`
        )->a( n = `class`
              v = `sapUiTinyMarginBegin` ).

    box->tag( `Title`
        )->a( n = `text`
              v = `A formula of your own`
        )->a( n = `class`
              v = `sapUiMediumMarginTop sapUiSmallMarginBottom` ).
    presets_display( box ).
    box->tag( `TextArea`
        )->a( n = `value`
              v = client->_bind( own )
        )->a( n = `rows`
              v = `2`
        )->a( n = `width`
              v = `100%`
        )->a( n = `change`
              v = client->_event( `OWN` ) ).
    /z2ui5/cl_cci_formula=>render( view     = box
                                  value    = client->_bind( own )
                                  macros   = client->_bind( t_macro )
                                  texerror = client->_event( val = `TEX_ERROR`
                                                             arg = `${$parameters>/message}` ) ).
    box->tag( `Text`
        )->a( n = `text`
              v = client->_bind( own_info ) ).

    client->view_display( view->stringify( ) ).

  ENDMETHOD.

ENDCLASS.
