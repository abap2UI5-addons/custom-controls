// Runs in the page. Builds library URLs the way Util.libUrl does.
window.SPIKE = async function (opts) {
  const ENDPOINT = location.origin + "/sap/bc/z2ui5?sap-client=100";
  const H = await (await fetch("/hashes.json")).json(); // stands in for LibUrls hashes
  const libUrl = (file) => {
    const u = new URL(ENDPOINT);
    u.searchParams.set("z2ui5-bundle", "cci");
    u.searchParams.set("z2ui5-name", "lib/" + file);
    u.searchParams.set("z2ui5-version", H[file]);
    return u.toString();
  };
  const loadScript = (src) => new Promise((ok, ko) => {
    const s = document.createElement("script"); s.src = src; s.onload = ok;
    s.onerror = () => ko(new Error("script failed " + src)); document.head.appendChild(s);
  });
  const violations = [];
  document.addEventListener("securitypolicyviolation", (e) =>
    violations.push(e.violatedDirective + " " + e.blockedURI));
  const res = { violations, timings: {}, texts: {} };
  const t0 = performance.now();
  try {
    const chain = opts.mode === "chain";
    await loadScript(libUrl(chain ? "tesseract.js" : "tesseract.min.js"));
    const T = chain ? window.z2ui5CciTesseract : window.Tesseract;
    res.timings.mainScript = performance.now() - t0;
    const langs = {};
    for (const l of opts.langs) langs[l] = libUrl((chain ? "tesseract_" : "tess_") + l + ".js");
    const cfg = chain ? { core: libUrl("tesseract_core.js"), langs } : { worker: libUrl("tess_tworker.js"), core: libUrl(opts.core), langs };
    let options;
    if (opts.mode === "defaults") options = {};               // control: tesseract's own CDN defaults
    else options = {
      workerPath: libUrl(chain ? "tesseract_worker.js" : "tess_worker.js") + "#" + encodeURIComponent(JSON.stringify(cfg)),
      workerBlobURL: false, langPath: opts.mode === "nolang" ? undefined : "z2ui5-cci-lang:/", cacheMethod: "none", gzip: true, logger: (m) => console.log("progress", m.status, m.progress), errorHandler: (e) => console.error("tess error", e),
    };
    const worker = await T.createWorker(opts.langs.join("+"), 1, options);
    res.timings.createWorker = performance.now() - t0;
    for (const [i, img] of opts.images.entries()) {
      const t1 = performance.now();
      const { data } = await worker.recognize(location.origin + "/img/" + img);
      const dt = performance.now() - t1;
      if (i === 0) res.timings.firstResult = performance.now() - t0;
      res.timings["recognize:" + img] = dt;
      res.texts[img] = data.text; res["conf:" + img] = data.confidence;
    }
    await worker.terminate();
  } catch (e) { res.error = String(e && e.message || e); }
  return res;
};
