// GENERATED FILE - do not edit.
//
// Written by tools/vendor.mjs from tools/libs.json and the packages in
// node_modules. Every third-party library ships with this repository as an
// ABAP class and is served by the abap2UI5 core, so an entry is not a URL
// but the NAME the core serves the file under. Util.loadScript/loadStyle
// turn a name into the URL: the address this library's own script was
// loaded from (z2ui5_cci/cc/Origin) with z2ui5-bundle=cci, z2ui5-name=<name>
// and z2ui5-version=<hash>. Anything that is not a name listed in `hashes`
// - a liburl/cssurl an app overrides from ABAP - is loaded as the URL it is.
sap.ui.define([], () => {
  "use strict";

  return {
    chartJs: "lib/chart.umd.js",
    chartJsDatalabels: "lib/chartjs_plugin_datalabels.js",
    chartJsAutocolors: "lib/chartjs_plugin_autocolors.js",
    chartJsDeferred: "lib/chartjs_plugin_deferred.js",
    chartJsAnnotation: "lib/chartjs_plugin_annotation.js",
    chartJsVenn: "lib/chartjs_chart_venn.js",
    chartJsWordcloud: "lib/chartjs_chart_wordcloud.js",
    bwipJs: "lib/bwip_js.js",
    zxingWasm: "lib/zxing_reader.js",
    zxingWasmBinary: "lib/zxing_reader_wasm.js",
    driverJs: "lib/driver.js",
    driverJsCss: "lib/driver.css",
    animateCss: "lib/animate.css",
    marked: "lib/marked.js",
    domPurify: "lib/purify.js",
    sunEditor: "lib/suneditor.js",
    sunEditorCss: "lib/suneditor.css",
    sunEditorLang_ckb: "lib/suneditor_lang_ckb.js",
    sunEditorLang_cs: "lib/suneditor_lang_cs.js",
    sunEditorLang_da: "lib/suneditor_lang_da.js",
    sunEditorLang_de: "lib/suneditor_lang_de.js",
    sunEditorLang_es: "lib/suneditor_lang_es.js",
    sunEditorLang_fa: "lib/suneditor_lang_fa.js",
    sunEditorLang_fr: "lib/suneditor_lang_fr.js",
    sunEditorLang_he: "lib/suneditor_lang_he.js",
    sunEditorLang_hu: "lib/suneditor_lang_hu.js",
    sunEditorLang_it: "lib/suneditor_lang_it.js",
    sunEditorLang_ja: "lib/suneditor_lang_ja.js",
    sunEditorLang_km: "lib/suneditor_lang_km.js",
    sunEditorLang_ko: "lib/suneditor_lang_ko.js",
    sunEditorLang_lv: "lib/suneditor_lang_lv.js",
    sunEditorLang_nl: "lib/suneditor_lang_nl.js",
    sunEditorLang_pl: "lib/suneditor_lang_pl.js",
    sunEditorLang_pt_br: "lib/suneditor_lang_pt_br.js",
    sunEditorLang_ro: "lib/suneditor_lang_ro.js",
    sunEditorLang_ru: "lib/suneditor_lang_ru.js",
    sunEditorLang_se: "lib/suneditor_lang_se.js",
    sunEditorLang_tr: "lib/suneditor_lang_tr.js",
    sunEditorLang_uk: "lib/suneditor_lang_uk.js",
    sunEditorLang_ur: "lib/suneditor_lang_ur.js",
    sunEditorLang_zh_cn: "lib/suneditor_lang_zh_cn.js",
    canvasGauges: "lib/canvas_gauges.js",
    gridStack: "lib/gridstack_all.js",
    gridStackCss: "lib/gridstack.css",
    fontAwesomeCss: "lib/fontawesome.css",

    // Directory holding <family>.woff2 and the metadata JSON the UI5
    // IconPool needs. Empty: the IconPool registration is off until an app
    // passes its own - see the fontAwesome comment in tools/libs.json.
    fontAwesomeFontUri: "",

    // name -> the hash of the text the system serves under it. It travels
    // as z2ui5-version, which lets the core answer with
    // Cache-Control: immutable - a new version of a library is a new URL.
    hashes: {
      "lib/chart.umd.js": "6f68f215fd87b8f2",
      "lib/chartjs_plugin_datalabels.js": "dfe73b3dd211a632",
      "lib/chartjs_plugin_autocolors.js": "f369b36b84a0a1c7",
      "lib/chartjs_plugin_deferred.js": "8a7abafb8ee631aa",
      "lib/chartjs_plugin_annotation.js": "3d2eb6a0af90fb0c",
      "lib/chartjs_chart_venn.js": "5817427a47940ae9",
      "lib/chartjs_chart_wordcloud.js": "490adfa433bfc893",
      "lib/bwip_js.js": "670ef7c85122af1c",
      "lib/zxing_reader.js": "17435e4881279a29",
      "lib/zxing_reader_wasm.js": "fef71f3a23caf95e",
      "lib/driver.js": "8dc9f485accaef7d",
      "lib/driver.css": "ff1934a5a7ef3f50",
      "lib/animate.css": "5fbaeb9f8e25d7e0",
      "lib/marked.js": "a4a652b07ba841bc",
      "lib/purify.js": "5746bc47026d0870",
      "lib/suneditor.js": "b093f0270c91d6c4",
      "lib/suneditor.css": "f0837e39db50e946",
      "lib/suneditor_lang_ckb.js": "b1ac0a2fcd833231",
      "lib/suneditor_lang_cs.js": "d4d7116ac1646a5e",
      "lib/suneditor_lang_da.js": "e29a961be6e78167",
      "lib/suneditor_lang_de.js": "d9d6209609e25455",
      "lib/suneditor_lang_es.js": "559dd1ef754caaac",
      "lib/suneditor_lang_fa.js": "d922b9b49ea34a81",
      "lib/suneditor_lang_fr.js": "a2c9be57004f6305",
      "lib/suneditor_lang_he.js": "cdf1672861662b52",
      "lib/suneditor_lang_hu.js": "3315ec1a902fe56c",
      "lib/suneditor_lang_it.js": "4417f68968f40f09",
      "lib/suneditor_lang_ja.js": "b8929eb0f5720ea8",
      "lib/suneditor_lang_km.js": "4622529e5c20fdd2",
      "lib/suneditor_lang_ko.js": "cb274dd963a2ceb3",
      "lib/suneditor_lang_lv.js": "0cacca5577818912",
      "lib/suneditor_lang_nl.js": "8e47d7974910f896",
      "lib/suneditor_lang_pl.js": "7e874003b538c6b6",
      "lib/suneditor_lang_pt_br.js": "7c36e233f9a08282",
      "lib/suneditor_lang_ro.js": "dfb2d3750b7a4c80",
      "lib/suneditor_lang_ru.js": "f3245c3e7228f510",
      "lib/suneditor_lang_se.js": "d3bb9f96312e6cd0",
      "lib/suneditor_lang_tr.js": "3afb9d1f553f99f8",
      "lib/suneditor_lang_uk.js": "3364ee1aa69d6d54",
      "lib/suneditor_lang_ur.js": "2fa1372447f1e0dc",
      "lib/suneditor_lang_zh_cn.js": "3a5fbcd75d0e1426",
      "lib/canvas_gauges.js": "fe53e88c0e39a27d",
      "lib/gridstack_all.js": "93f03ec59c65a011",
      "lib/gridstack.css": "74efc82159c5e8d2",
      "lib/fontawesome.css": "4dfde9a3129b8c7b",
    },
  };
});
