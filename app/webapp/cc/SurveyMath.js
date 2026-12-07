// z2ui5_cci.cc.SurveyMath - what the Survey control decides around the
// SurveyJS Form Library: the form ABAP sends (a SurveyJS JSON) made safe -
// nothing in it may make the browser ask another host -, the answers as
// JSON both ways, and the answers as rows ABAP can read without parsing
// JSON.
//
// Pure: no DOM, no library. tools/survey.test.mjs checks it in Node.
sap.ui.define([], () => {
  "use strict";

  // what would make SurveyJS request or open something by itself: choices
  // from a web service, a page to go to when done, the service of
  // surveyjs.io - dropped from the form
  const DROPPED = ["choicesByUrl", "navigateToUrl", "navigateToUrlOnCondition", "surveyId", "surveyPostId", "surveyShowDataSaving"];
  // a picture (a property of type "file" in SurveyJS): kept as a data URL
  // or a path of the same server only
  const PICTURES = ["imageLink", "logo", "backgroundImage"];
  const DATA_PICTURE = /^data:image\/(?:png|jpeg|gif|webp);base64,[A-Za-z0-9+/]*={0,2}$/;

  /** Whether a picture may be shown: a data URL, or a URL of the page's own origin. */
  function pictureAllowed(value, origin) {
    const text = String(value ?? "").trim();
    if (!text) return true;
    if (DATA_PICTURE.test(text)) return true;
    if (/^data:/i.test(text)) return false;
    try {
      const url = new URL(text, `${origin}/`);
      return /^https?:$/.test(url.protocol) && url.origin === origin;
    } catch (e) {
      return false;
    }
  }

  /**
   * The form of a SurveyJS JSON text made safe: { json, dropped, error }.
   * json: the form as an object ({} when the text is no JSON object);
   * dropped: the paths of what was taken out; error: why the text was not
   * read.
   */
  function form(text, origin) {
    let json;
    try {
      json = typeof text === "string" ? (text.trim() ? JSON.parse(text) : {}) : text ?? {};
    } catch (e) {
      return { json: {}, dropped: [], error: `the form is no JSON: ${e.message}` };
    }
    if (!json || typeof json !== "object" || Array.isArray(json)) return { json: {}, dropped: [], error: "the form is no JSON object" };
    const dropped = [];
    const walk = (node, path) => {
      if (Array.isArray(node)) return node.map((item, i) => walk(item, `${path}[${i}]`));
      if (!node || typeof node !== "object") return node;
      const out = {};
      Object.keys(node).forEach((key) => {
        const at = path ? `${path}.${key}` : key;
        if (DROPPED.includes(key)) {
          dropped.push(at);
          return;
        }
        // a text, or a text per language ({ "default": ..., "de": ... })
        const pictures = (value) => (value && typeof value === "object" ? Object.values(value) : [value]);
        if (PICTURES.includes(key) && pictures(node[key]).some((v) => typeof v !== "string" || !pictureAllowed(v, origin))) {
          dropped.push(at);
          return;
        }
        // a video of another host, in an image question
        if (key === "contentMode" && (node[key] === "youtube" || node[key] === "video")) {
          dropped.push(at);
          return;
        }
        out[key] = walk(node[key], at);
      });
      return out;
    };
    return { json: walk(json, ""), dropped, error: "" };
  }

  /** The answers ABAP sends: a JSON object, {} when empty or not an object. */
  function data(text) {
    if (text && typeof text === "object" && !Array.isArray(text)) return text;
    try {
      const value = JSON.parse(String(text ?? "").trim() || "{}");
      return value && typeof value === "object" && !Array.isArray(value) ? value : {};
    } catch (e) {
      return {};
    }
  }

  /** The answers as the JSON text written back. */
  function dataText(value) {
    return JSON.stringify(value && typeof value === "object" ? value : {});
  }

  // an answer as text: a list, an object (a matrix, a panel) as JSON
  const valueText = (value) => {
    if (value === undefined || value === null) return "";
    if (typeof value === "object") return JSON.stringify(value);
    return String(value);
  };
  const displayText = (value) => {
    if (value === undefined || value === null) return "";
    if (Array.isArray(value)) return value.map(displayText).join(", ");
    if (typeof value === "object") return Object.entries(value).map(([k, v]) => `${k}: ${displayText(v)}`).join("; ");
    return String(value);
  };

  /**
   * The answers as rows [{ NAME, TITLE, VALUE, TEXT }] from what SurveyJS
   * calls its plain data ([{ name, title, value, displayValue }]): VALUE as
   * stored (a list as JSON), TEXT as shown (the texts of the choices).
   */
  function rowsOf(plain) {
    return (Array.isArray(plain) ? plain : []).map((item) => ({
      NAME: String(item?.name ?? ""),
      TITLE: String(item?.title ?? item?.name ?? ""),
      VALUE: valueText(item?.value),
      TEXT: displayText(item?.displayValue ?? item?.value),
    }));
  }

  return { DROPPED, data, dataText, form, pictureAllowed, rowsOf };
});
