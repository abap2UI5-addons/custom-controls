// z2ui5_cci.cc.Survey - a questionnaire drawn and checked by the SurveyJS
// Form Library: the form as SurveyJS JSON from ABAP, the answers back.
//
// A supplier self-assessment, a customer satisfaction survey after a
// service order, a safety checklist, an onboarding questionnaire: ABAP
// sends the form - pages, questions of every kind (text, choices, ratings,
// matrices, dynamic panels), validation, conditions ("visibleIf") - as the
// JSON SurveyJS reads. The user fills it in page by page, SurveyJS checks
// it, and when it is done `complete` is raised. The answers come back as
// JSON (`data`, two-way) and as rows ABAP reads without parsing JSON
// (`answers`: name, title, value, the text shown).
//
// Nothing in a form may make the browser ask another host: choices loaded
// from a web service, a page to go to when done, a picture or a video of
// another host are dropped from the form (and logged). HTML in a form - an
// html question, the text shown when done - is cleaned by DOMPurify, without
// pictures, styles or forms. The colours come from the UI5 theme.
//
// Only the Form Library: no Survey Creator, no commercial add-on.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/SurveyMath"],
  (Control, Util, LibUrls, SurveyMath) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-survey-style";
    const CSS = `
.z2ui5CciSurvey{position:relative;box-sizing:border-box;overflow:auto;border-radius:var(--sapElement_BorderCornerRadius,.25rem)}
.z2ui5CciSurveyNote{padding:1rem;color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciSurveyError{color:var(--sapNegativeTextColor,#bb0000)}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    // SurveyJS's theme as CSS variables of the UI5 theme - SurveyJS sets
    // them on its root, where var( ) works
    const THEME = {
      "--sjs-font-family": "var(--sapFontFamily,Arial,Helvetica,sans-serif)",
      "--sjs-general-backcolor": "var(--sapField_Background,#fff)",
      "--sjs-general-backcolor-dark": "var(--sapField_Hover_Background,#f5f6f7)",
      "--sjs-general-backcolor-dim": "var(--sapBackgroundColor,#f7f7f7)",
      "--sjs-general-backcolor-dim-light": "var(--sapGroup_ContentBackground,#fff)",
      "--sjs-general-backcolor-dim-dark": "var(--sapList_Hover_Background,#f5f5f5)",
      "--sjs-general-forecolor": "var(--sapTextColor,#32363a)",
      "--sjs-general-forecolor-light": "var(--sapContent_LabelColor,#6a6d70)",
      "--sjs-general-dim-forecolor": "var(--sapTextColor,#32363a)",
      "--sjs-general-dim-forecolor-light": "var(--sapContent_LabelColor,#6a6d70)",
      "--sjs-primary-backcolor": "var(--sapButton_Emphasized_Background,#0a6ed1)",
      "--sjs-primary-backcolor-light": "var(--sapList_SelectionBackgroundColor,#e5f0fa)",
      "--sjs-primary-backcolor-dark": "var(--sapButton_Emphasized_Hover_Background,#085caf)",
      "--sjs-primary-forecolor": "var(--sapButton_Emphasized_TextColor,#fff)",
      "--sjs-primary-forecolor-light": "var(--sapButton_Emphasized_TextColor,#fff)",
      "--sjs-secondary-backcolor": "var(--sapCriticalColor,#e9730c)",
      "--sjs-secondary-forecolor": "var(--sapButton_Emphasized_TextColor,#fff)",
      "--sjs-border-light": "var(--sapGroup_ContentBorderColor,#d9d9d9)",
      "--sjs-border-default": "var(--sapField_BorderColor,#89919a)",
      "--sjs-border-inside": "var(--sapList_BorderColor,#e5e5e5)",
      "--sjs-special-red": "var(--sapNegativeColor,#bb0000)",
      "--sjs-special-red-light": "var(--sapErrorBackground,#ffebeb)",
      "--sjs-special-red-forecolor": "var(--sapButton_Emphasized_TextColor,#fff)",
      "--sjs-special-green": "var(--sapPositiveColor,#107e3e)",
      "--sjs-special-green-light": "var(--sapSuccessBackground,#f1fdf6)",
      "--sjs-special-blue": "var(--sapInformativeColor,#0a6ed1)",
      "--sjs-special-blue-light": "var(--sapInformationBackground,#f5faff)",
      "--sjs-special-yellow": "var(--sapCriticalColor,#e9730c)",
      "--sjs-special-yellow-light": "var(--sapWarningBackground,#fef7f1)",
      "--sjs-corner-radius": "var(--sapElement_BorderCornerRadius,4px)",
      "--sjs-base-unit": "8px",
    };

    // HTML of a form: no pictures, videos, styles or forms - nothing that
    // asks another host or changes the page around the survey
    const PURIFY = {
      FORBID_TAGS: ["style", "form", "button", "select", "option", "textarea", "img", "image", "picture", "source", "video", "audio", "track", "svg", "math"],
      FORBID_ATTR: ["action", "formaction", "form", "style", "background", "srcset", "poster"],
    };

    return Control.extend("z2ui5_cci.cc.Survey", {
      metadata: {
        properties: {
          // the form: SurveyJS JSON (pages, elements, ...)
          definition: { type: "string", defaultValue: "" },
          // the answers as a JSON object - bind two-way: written back on
          // every change
          data: { type: "string", defaultValue: "" },
          // the answers as rows [{ NAME, TITLE, VALUE, TEXT }] - written back
          answers: { type: "object[]", defaultValue: [] },
          // Edit, or Display: the answers shown, nothing changed
          mode: { type: "string", defaultValue: "Edit" },
          // the form was completed - written back; set it to false to fill
          // the form in again
          completed: { type: "boolean", defaultValue: false },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "" },
          libUrl: { type: "string", defaultValue: LibUrls.surveyCore },
          uiUrl: { type: "string", defaultValue: LibUrls.surveyJsUi },
          cssUrl: { type: "string", defaultValue: LibUrls.surveyCss },
          purifyUrl: { type: "string", defaultValue: LibUrls.domPurify },
        },
        events: {
          // the user completed the form: data and answers hold it
          complete: {},
          // an answer changed: name is the question's
          change: { parameters: { name: { type: "string" } } },
          // the form ABAP sent cannot be read
          error: { parameters: { message: { type: "string" } } },
        },
      },

      init() {
        this._survey = null;
        this._host = null;
        this._shownForm = undefined;
        this._written = undefined;
      },

      _el(suffix) {
        return document.getElementById(`${this.getId()}-${suffix}`);
      },

      setDefinition(value) {
        const before = this.getDefinition();
        this.setProperty("definition", value, true);
        if (value !== before && this._survey) this._build();
        return this;
      },

      setData(value) {
        this.setProperty("data", value, true);
        // the answers written back come back unchanged: nothing to do
        if (this._survey && value !== this._written) {
          this._survey.data = SurveyMath.data(value);
          this._takeAnswers();
        }
        return this;
      },

      setMode(value) {
        this.setProperty("mode", value, true);
        if (this._survey) this._survey.mode = this._displayOnly() ? "display" : "edit";
        return this;
      },

      setCompleted(value) {
        this.setProperty("completed", value, true);
        // set back to false by ABAP: the form again, with its answers
        if (this._survey && !value && this._survey.state === "completed") {
          const answers = this._survey.data;
          this._survey.clear(false, true);
          this._survey.data = answers;
        }
        return this;
      },

      _displayOnly() {
        return String(this.getMode()).toLowerCase() === "display";
      },

      // the answers of the survey into data and answers, without the event
      _takeAnswers() {
        const survey = this._survey;
        const text = SurveyMath.dataText(survey.data);
        this._written = text;
        this.setProperty("data", text, true);
        this.setProperty("answers", SurveyMath.rowsOf(survey.getPlainData({ includeEmpty: false })), true);
      },

      _fail(message) {
        Util.logError(`Survey (${this.getId()}): ${message}`);
        const host = this._el("host");
        if (host) {
          const note = document.createElement("div");
          note.className = "z2ui5CciSurveyNote z2ui5CciSurveyError";
          note.setAttribute("role", "alert");
          note.textContent = message;
          host.replaceChildren(note);
        }
        setTimeout(() => {
          if (!Util.isDestroyed(this)) this.fireError({ message });
        });
      },

      _unmount() {
        const ui = window.SurveyUI;
        if (this._host && ui && typeof ui.unmountComponentAtNode === "function") ui.unmountComponentAtNode(this._host);
        if (this._survey) this._survey.dispose();
        this._survey = null;
      },

      // a new survey of the form, with the answers ABAP holds
      _build() {
        const host = this._el("host");
        if (!host) return;
        this._unmount();
        const form = SurveyMath.form(this.getDefinition(), window.location.origin);
        this._shownForm = this.getDefinition();
        if (form.error) {
          this._fail(`The form cannot be shown: ${form.error}`);
          return;
        }
        if (form.dropped.length) Util.logError(`Survey (${this.getId()}): left out of the form, as it would ask another host: ${form.dropped.join(", ")}`);
        const { Model } = window.Survey;
        const survey = new Model(form.json);
        survey.applyTheme({ cssVariables: THEME, isPanelless: false });
        survey.mode = this._displayOnly() ? "display" : "edit";
        survey.data = SurveyMath.data(this.getData());
        // HTML of the form, cleaned
        survey.onProcessHtml.add((sender, options) => {
          options.html = window.DOMPurify.sanitize(String(options.html ?? ""), PURIFY);
        });
        // never away from the page
        survey.onNavigateToUrl.add((sender, options) => {
          options.allow = false;
        });
        survey.onValueChanged.add((sender, options) => {
          this._takeAnswers();
          const name = String(options.name ?? "");
          setTimeout(() => {
            if (!Util.isDestroyed(this) && this._survey === survey) this.fireChange({ name });
          });
        });
        survey.onComplete.add(() => {
          this._takeAnswers();
          this.setProperty("completed", true, true);
          setTimeout(() => {
            if (!Util.isDestroyed(this) && this._survey === survey) this.fireComplete();
          });
        });
        if (this.getCompleted()) survey.doComplete(false);
        this._survey = survey;
        this._host = host;
        host.replaceChildren();
        window.SurveyUI.renderSurvey(survey, host);
        this._takeAnswers();
      },

      onBeforeRendering() {
        this._unmount();
      },

      onAfterRendering() {
        ensureStyle();
        const host = this._el("host");
        if (!host) return;
        Util.loadScript(this.getLibUrl(), () => typeof window.Survey?.Model === "function")
          .then(() =>
            Promise.all([
              Util.loadScript(this.getUiUrl(), () => typeof window.SurveyUI?.renderSurvey === "function"),
              Util.loadScript(this.getPurifyUrl(), () => typeof window.DOMPurify !== "undefined"),
              Util.loadStyle(this.getCssUrl()),
            ]),
          )
          .then(() => {
            if (Util.isDestroyed(this) || this._el("host") !== host) return;
            this._build();
          })
          .catch((e) => {
            Util.logError("Survey: library not available", e);
            this._fail("The survey cannot be shown: its library did not load.");
          });
      },

      exit() {
        this._unmount();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          rm.openStart("div", control);
          rm.class("z2ui5CciSurvey");
          rm.style("width", Util.toCssSize(control.getWidth()));
          if (control.getHeight()) rm.style("height", Util.toCssSize(control.getHeight()));
          rm.openEnd();
          rm.openStart("div", `${control.getId()}-host`);
          rm.openEnd();
          rm.openStart("div");
          rm.class("z2ui5CciSurveyNote");
          rm.openEnd();
          rm.text("Loading ...");
          rm.close("div");
          rm.close("div");
          rm.close("div");
        },
      },
    });
  },
);
