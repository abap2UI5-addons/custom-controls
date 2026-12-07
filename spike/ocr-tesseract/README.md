# Spike: tesseract.js through the abap2UI5 endpoint

Throwaway. Not a control, no sample, no builder class. Branch
`claude/spike-tesseract-ocr`, 2026-12-07.

The question: can tesseract.js 7.0.0 (OCR in the browser) ship as
`z2ui5_cl_cci_lib_*` classes and run with no request to any host other than
the page's own? **Yes.** Measured in Chromium with Playwright, against URLs of
the real shape and against the texts read back from the generated ABAP.

## How it is loaded

```
page:   <script src="…?z2ui5-bundle=cci&z2ui5-name=lib/tesseract.js&z2ui5-version=<h>">
        z2ui5CciTesseract.createWorker("eng+deu", 1, {
          workerPath: <URL of lib/tesseract_worker.js> + "#" + encodeURIComponent(JSON.stringify(
                        { core: <URL of lib/tesseract_core.js>, langs: { eng: <URL>, deu: <URL> } })),
          workerBlobURL: false, langPath: "z2ui5-cci-lang:/", cacheMethod: "none" })
worker: reads its cfg from its own location.hash (the fragment never reaches the server)
        importScripts(core)        -> defines TesseractCore, so tesseract never builds a core URL
        fetch("z2ui5-cci-lang://eng.traineddata.gz") is answered in the worker:
          importScripts(<URL of lib/tesseract_eng.js>) on first use, base64 -> bytes
```

`tools/tesseract-worker-entry.mjs` is that worker: tesseract.js's own worker
script, bundled by esbuild, plus about 30 lines. No blob: URL and no data: URL
is used.

## Files

| Path | What |
| --- | --- |
| `server.mjs` | stand-in for the endpoint: `/sap/bc/z2ui5?z2ui5-bundle=cci&z2ui5-name=lib/<file>`, Content-Type by the name (`.css` or JavaScript), optional CSP on its responses (`ENDPOINT_CSP`); `LIBDIR`/`LIBURLS` serve the files of `web/build/cci/lib` (read back from `src/01`) with the hashes of `LibUrls.js` |
| `run.mjs` | Playwright: Chromium with `--host-resolver-rules=MAP * ~NOTFOUND , EXCLUDE 127.0.0.1`, every request off the origin recorded and aborted, exit 1 on any |
| `www/` | the test page; `tess_worker.js` is the first version of the worker (raw npm files) |
| `mkimg.py`, `img/` | the test images: rendered delivery notes (EN, DE) and a type plate, warped in perspective, uneven light, noise, blur, JPEG |

```sh
cd spike/ocr-tesseract
node run.mjs local tess_core_simd.js eng "" delivery_en.jpg,typeplate_en.jpg       # raw npm files
node run.mjs defaults x eng "" delivery_en.jpg   # control: tesseract's CDN defaults - must fail
W="default-src 'self'; script-src 'self' 'wasm-unsafe-eval'"
LIBDIR=../../web/build/cci/lib LIBURLS=../../app/webapp/cc/LibUrls.js ENDPOINT_CSP="$W" \
  node run.mjs chain - eng+deu "$W" delivery_de.jpg,delivery_en.jpg,typeplate_en.jpg
```

## Open ends found

- `embed-wasm.test.mjs` fails: the language data use kind `wasm`, which embeds
  any bytes, but the test asserts the `\0asm` magic. A control needs a kind
  for plain bytes (or the test narrowed to real modules).
- `notice` of the two data entries is a placeholder. The core compiles in
  Tesseract and Leptonica (and image libraries); its LICENSE is the Apache
  template, so the "copyright lines" vendor extracts are template text.
- `web/app/web.mjs` maps `<script>`/`<link>` loads of `?z2ui5-bundle=cci` to
  `cci/lib/<file>`, not a `new Worker(…)`: a demo on GitHub Pages needs a
  Worker override there (worker URL and the URLs in its fragment).
- tesseract.js hangs instead of rejecting when the worker cannot fetch the
  data or compile the WebAssembly (CSP): a control needs its own timeout.
- tesseract.js 7.0.0 cannot take language data as `{ code, data }` objects:
  `initialize` passes `l.data` where it means `l.code`
  (`src/worker-script/index.js`), hence the fetch answered in the worker.
