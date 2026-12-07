// Spike: the worker script of an OCR control. Started as
//   new Worker(<endpoint URL of this file> + "#" + encodeURIComponent(JSON.stringify(cfg)))
// cfg = { worker, core, langs: { eng: url, deu: url } } - every URL of the real
// shape ?z2ui5-bundle=cci&z2ui5-name=lib/<file>&z2ui5-version=<hash>.
// The fragment never reaches the server; the worker reads it from its own location.
(function () {
  "use strict";
  var cfg = JSON.parse(decodeURIComponent(self.location.hash.slice(1)));
  // the data scripts (tools/embed-wasm.mjs) register on window.z2ui5_cci_wasm
  self.window = self;
  // 1. the core: defines TesseractCore, so tesseract's getCore never builds a URL
  importScripts(cfg.core);
  // 2. language data: tesseract asks for <langPath>/<lang>.traineddata.gz -
  //    answer that from the embedded base64, loaded on first use
  var PREFIX = "z2ui5-cci-lang:/";
  var realFetch = self.fetch;
  self.fetch = function (input, init) {
    var url = typeof input === "string" ? input : input.url;
    if (url.indexOf(PREFIX) !== 0) return realFetch.call(self, input, init);
    var m = /\/([a-z_]+)\.traineddata\.gz$/.exec(url);
    var lang = m && m[1];
    if (!lang || !cfg.langs[lang]) return Promise.resolve(new Response(null, { status: 404 }));
    var key = lang + ".traineddata.gz";
    if (!(self.z2ui5_cci_wasm && self.z2ui5_cci_wasm[key])) importScripts(cfg.langs[lang]);
    var b64 = self.z2ui5_cci_wasm[key];
    var bin = atob(b64), bytes = new Uint8Array(bin.length);
    for (var i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
    delete self.z2ui5_cci_wasm[key]; // the string is no longer needed
    return Promise.resolve(new Response(bytes, { status: 200 }));
  };
  // 3. tesseract's own worker script
  importScripts(cfg.worker);
})();
