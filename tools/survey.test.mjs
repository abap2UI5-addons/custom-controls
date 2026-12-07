// Tests for the Survey control: app/webapp/cc/SurveyMath.js - the form ABAP
// sends made safe (nothing in it asks another host), the answers as JSON
// and as rows.
//
// What this cannot cover: the SurveyJS Form Library itself -
// tools/overlay-check fills a form in Chromium under a policy that allows
// no request.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const M = loadModule("SurveyMath");
const ORIGIN = "https://erp.example.com";

test("Survey: a form is read and kept as it is", () => {
  const json = { title: "Supplier", pages: [{ name: "p1", elements: [{ type: "text", name: "company", isRequired: true }] }] };
  assert.deepEqual(M.form(JSON.stringify(json), ORIGIN), { json, dropped: [], error: "" });
  assert.deepEqual(M.form("", ORIGIN), { json: {}, dropped: [], error: "" });
  assert.match(M.form("{nope", ORIGIN).error, /no JSON/);
  assert.match(M.form("[1]", ORIGIN).error, /no JSON object/);
});

test("Survey: what would ask another host is dropped", () => {
  const { json, dropped } = M.form(
    JSON.stringify({
      surveyId: "abc",
      surveyPostId: "def",
      navigateToUrl: "https://evil.example/",
      navigateToUrlOnCondition: [{ expression: "true", url: "https://evil.example/" }],
      logo: "https://cdn.example/logo.png",
      backgroundImage: "https://cdn.example/bg.jpg",
      pages: [
        {
          elements: [
            { type: "dropdown", name: "country", choicesByUrl: { url: "https://restcountries.example/v2/all" } },
            { type: "image", name: "a", imageLink: "https://cdn.example/a.jpg" },
            { type: "image", name: "v", imageLink: "https://www.youtube.com/embed/x", contentMode: "youtube" },
            { type: "image", name: "b", imageLink: "/sap/public/b.png" },
            { type: "image", name: "c", imageLink: "data:image/png;base64,iVBORw0KGgo=" },
            { type: "image", name: "e", imageLink: { default: "/a.png", de: "https://cdn.example/a.png" } },
            { type: "image", name: "f", imageLink: { default: "/a.png", de: "/a-de.png" } },
            { type: "imagepicker", name: "d", choices: [{ value: "x", imageLink: "javascript:alert(1)" }, { value: "y", imageLink: "data:image/svg+xml,<svg/>" }] },
          ],
        },
      ],
    }),
    ORIGIN,
  );
  assert.deepEqual(dropped.sort(), [
    "logo", "navigateToUrl", "navigateToUrlOnCondition",
    "pages[0].elements[0].choicesByUrl", "pages[0].elements[1].imageLink",
    "pages[0].elements[2].contentMode", "pages[0].elements[2].imageLink",
    "pages[0].elements[5].imageLink",
    "pages[0].elements[7].choices[0].imageLink", "pages[0].elements[7].choices[1].imageLink", "backgroundImage",
    "surveyId", "surveyPostId",
  ].sort());
  const elements = json.pages[0].elements;
  assert.equal(elements[0].name, "country");
  assert.equal(elements[3].imageLink, "/sap/public/b.png");
  assert.equal(elements[4].imageLink, "data:image/png;base64,iVBORw0KGgo=");
  assert.deepEqual(elements[6].imageLink, { default: "/a.png", de: "/a-de.png" });
  assert.ok(!("logo" in json));
});

test("Survey: a picture of the same server or a data URL", () => {
  assert.equal(M.pictureAllowed("", ORIGIN), true);
  assert.equal(M.pictureAllowed("img/a.png", ORIGIN), true);
  assert.equal(M.pictureAllowed("https://erp.example.com/a.png", ORIGIN), true);
  assert.equal(M.pictureAllowed("//cdn.example/a.png", ORIGIN), false);
  assert.equal(M.pictureAllowed("http://erp.example.com/a.png", ORIGIN), false);
  assert.equal(M.pictureAllowed("data:image/jpeg;base64,/9j/", ORIGIN), true);
  assert.equal(M.pictureAllowed("data:text/html;base64,PGI+", ORIGIN), false);
});

test("Survey: the answers as JSON", () => {
  assert.deepEqual(M.data('{"a":1,"b":["x"]}'), { a: 1, b: ["x"] });
  assert.deepEqual(M.data(""), {});
  assert.deepEqual(M.data("[1]"), {});
  assert.deepEqual(M.data("{bad"), {});
  assert.deepEqual(M.data({ a: 1 }), { a: 1 });
  assert.equal(M.dataText({ a: 1 }), '{"a":1}');
  assert.equal(M.dataText(null), "{}");
});

test("Survey: the answers as rows ABAP reads", () => {
  assert.deepEqual(
    M.rowsOf([
      { name: "company", title: "Company", value: "Kranich GmbH", displayValue: "Kranich GmbH" },
      { name: "certs", title: "Certificates", value: ["iso9001", "iso14001"], displayValue: ["ISO 9001", "ISO 14001"] },
      { name: "rating", title: "Rating", value: 4, displayValue: 4 },
      { name: "staff", value: { a: 1 }, displayValue: { Production: 120 } },
      { name: "none" },
    ]),
    [
      { NAME: "company", TITLE: "Company", VALUE: "Kranich GmbH", TEXT: "Kranich GmbH" },
      { NAME: "certs", TITLE: "Certificates", VALUE: '["iso9001","iso14001"]', TEXT: "ISO 9001, ISO 14001" },
      { NAME: "rating", TITLE: "Rating", VALUE: "4", TEXT: "4" },
      { NAME: "staff", TITLE: "staff", VALUE: '{"a":1}', TEXT: "Production: 120" },
      { NAME: "none", TITLE: "none", VALUE: "", TEXT: "" },
    ],
  );
  assert.deepEqual(M.rowsOf(null), []);
});
