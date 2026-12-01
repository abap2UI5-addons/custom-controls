// z2ui5_cci.cc.Speech - the browser reads a text aloud, and listens.
//
// Two directions, and they are not equally good:
//
//   speaking    window.speechSynthesis. Every current browser has it, the
//               voices come with the device and it needs no network. ABAP
//               binds `text` and raises `trigger`; the control says the text.
//               A picker hears "bin 12-04-03, six pieces" without looking at
//               the screen.
//   listening   SpeechRecognition (webkitSpeechRecognition in Chrome and
//               Safari; Firefox has none). ABAP sets `listen`, the control
//               writes what it understood into `heard` and fires `result`.
//               Chrome sends the audio to a service of its vendor to
//               recognise it, so it needs a network and the sound leaves the
//               building - and a noisy hall is not an office. It is good for
//               a few words ("next", "six"), not a replacement for an
//               industrial voice system.
//
// The control shows nothing. `status` is written by it - bind it and the
// backend sees it on the next roundtrip:
//
//   idle | speaking | listening | unsupported (no speechSynthesis at all)
//
// `canListen` says whether this browser can recognise speech; an app shows
// its microphone button only then.
//
// Speaking needs a click first: browsers refuse a sound from a page the user
// has not touched yet. A text raised by the first roundtrip of a session may
// therefore stay silent; the next one, after a tap or a scan, is heard.
//
// The parts that decide are plain functions (pickVoice, clampOption,
// bestResult), so that tools/speech.test.mjs can check them without a browser.
sap.ui.define(["sap/ui/core/Control", "z2ui5_cci/cc/Util"], (Control, Util) => {
  "use strict";

  const base = (tag) => String(tag || "").toLowerCase().split(/[-_]/)[0];

  /**
   * The voice for a language: one of exactly that tag, else one of the same
   * language in another region (de-AT for de-DE), else none - the browser
   * then takes its default. Among equals a voice that works offline wins.
   */
  function pickVoice(voices, lang) {
    const wanted = String(lang || "").toLowerCase().replace("_", "-");
    if (!wanted) return null;
    const list = Array.from(voices || []);
    const rank = (voice) => (voice.localService ? 0 : 1);
    const exact = list.filter((voice) => String(voice.lang || "").toLowerCase().replace("_", "-") === wanted);
    const same = list.filter((voice) => base(voice.lang) === base(wanted));
    const pool = exact.length ? exact : same;
    if (!pool.length) return null;
    return pool.slice().sort((a, b) => rank(a) - rank(b))[0];
  }

  /**
   * rate, pitch and volume travel as text, so that 0 and fractions survive:
   * empty or not a number -> the default, else cut to what the API takes.
   */
  function clampOption(value, low, high, fallback) {
    if (value === undefined || value === null || String(value).trim() === "") return fallback;
    const n = Number(value);
    if (!Number.isFinite(n)) return fallback;
    return Math.min(Math.max(n, low), high);
  }

  /**
   * The best alternative of a recognition result list: the text and the
   * confidence of the last final result, trimmed.
   */
  function bestResult(results) {
    const list = Array.from(results || []);
    for (let i = list.length - 1; i >= 0; i -= 1) {
      const result = list[i];
      if (!result || !result.isFinal || !result[0]) continue;
      return {
        text: String(result[0].transcript || "").trim(),
        confidence: Number(result[0].confidence) || 0,
      };
    }
    return null;
  }

  const recognitionClass = () =>
    typeof window !== "undefined" ? window.SpeechRecognition || window.webkitSpeechRecognition || null : null;

  const Speech = Control.extend("z2ui5_cci.cc.Speech", {
    metadata: {
      properties: {
        // what to say
        text: { type: "string", defaultValue: "" },
        // raise it to speak; 0 never does (Util.triggerFired)
        trigger: { type: "int", defaultValue: 0 },
        // BCP 47 tag such as de-DE; empty: the UI5 language
        lang: { type: "string", defaultValue: "" },
        // 0.1 to 10, default 1 - as text, see clampOption
        rate: { type: "string", defaultValue: "" },
        // 0 to 2, default 1
        pitch: { type: "string", defaultValue: "" },
        // 0 to 1, default 1
        volume: { type: "string", defaultValue: "" },
        // false: says nothing and stops what it is saying
        enabled: { type: "boolean", defaultValue: true },
        // true starts listening; the control sets it back to false when the
        // recognition ended. Bind two-way
        listen: { type: "boolean", defaultValue: false },
        // written back: what was understood last
        heard: { type: "string", defaultValue: "" },
        // written back: idle | speaking | listening | unsupported
        status: { type: "string", defaultValue: "idle" },
        // written back: this browser can recognise speech
        canListen: { type: "boolean", defaultValue: false },
      },
      events: {
        // something was understood - `result`, not `heard`: a property and
        // an event cannot share a name
        result: {
          parameters: {
            text: { type: "string" },
            confidence: { type: "float" },
          },
        },
        // speaking or listening failed; `reason` is the browser's error code
        error: {
          parameters: {
            reason: { type: "string" },
          },
        },
      },
    },

    _language() {
      if (this.getLang()) return this.getLang();
      try {
        const core = sap.ui.getCore && sap.ui.getCore();
        return core ? core.getConfiguration().getLanguageTag() : "";
      } catch (e) {
        return "";
      }
    },

    _setStatus(status) {
      if (this.getStatus() !== status) this.setProperty("status", status, true);
    },

    // ------------------------------------------------------------------
    // speaking
    // ------------------------------------------------------------------

    speak() {
      const synth = typeof window !== "undefined" ? window.speechSynthesis : null;
      const text = String(this.getText() || "").trim();
      if (!synth || typeof window.SpeechSynthesisUtterance === "undefined") {
        this._setStatus("unsupported");
        return;
      }
      if (!this.getEnabled() || !text) return;

      // one instruction at a time: the new text replaces what is being said
      synth.cancel();

      const utterance = new window.SpeechSynthesisUtterance(text);
      const lang = this._language();
      if (lang) utterance.lang = lang;
      const voice = pickVoice(synth.getVoices ? synth.getVoices() : [], lang);
      if (voice) utterance.voice = voice;
      utterance.rate = clampOption(this.getRate(), 0.1, 10, 1);
      utterance.pitch = clampOption(this.getPitch(), 0, 2, 1);
      utterance.volume = clampOption(this.getVolume(), 0, 1, 1);

      utterance.onstart = () => {
        if (!Util.isDestroyed(this)) this._setStatus("speaking");
      };
      utterance.onend = () => {
        if (!Util.isDestroyed(this) && this.getStatus() === "speaking") this._setStatus("idle");
      };
      utterance.onerror = (event) => {
        if (Util.isDestroyed(this)) return;
        this._setStatus("idle");
        // `canceled` and `interrupted` are this control replacing the text
        const reason = String((event && event.error) || "");
        if (reason === "canceled" || reason === "interrupted") return;
        Util.logError(`Speech: could not speak (${reason})`);
        this.fireError({ reason });
      };

      synth.speak(utterance);
    },

    // ------------------------------------------------------------------
    // listening
    // ------------------------------------------------------------------

    _startListening() {
      const Recognition = recognitionClass();
      if (!Recognition) {
        this.setProperty("listen", false, true);
        this.fireError({ reason: "not-supported" });
        return;
      }
      if (this._recognition) return;

      const recognition = new Recognition();
      const lang = this._language();
      if (lang) recognition.lang = lang;
      recognition.interimResults = false;
      recognition.maxAlternatives = 1;

      recognition.onresult = (event) => {
        if (Util.isDestroyed(this)) return;
        const best = bestResult(event.results);
        if (!best || !best.text) return;
        this.setProperty("heard", best.text, true);
        this.fireResult(best);
      };
      recognition.onerror = (event) => {
        if (Util.isDestroyed(this)) return;
        const reason = String((event && event.error) || "");
        // silence is not a failure worth a message
        if (reason === "no-speech" || reason === "aborted") return;
        Util.logError(`Speech: could not listen (${reason})`);
        this.fireError({ reason });
      };
      recognition.onend = () => {
        this._recognition = null;
        if (Util.isDestroyed(this)) return;
        this.setProperty("listen", false, true);
        if (this.getStatus() === "listening") this._setStatus("idle");
      };

      this._recognition = recognition;
      try {
        recognition.start();
        this._setStatus("listening");
      } catch (e) {
        this._recognition = null;
        this.setProperty("listen", false, true);
        Util.logError("Speech: could not start listening", e);
        this.fireError({ reason: "start-failed" });
      }
    },

    _stopListening() {
      const recognition = this._recognition;
      if (!recognition) return;
      try {
        recognition.stop();
      } catch (e) {
        // already stopped
      }
    },

    // ------------------------------------------------------------------
    // properties
    // ------------------------------------------------------------------

    setTrigger(value) {
      const previous = this.getTrigger();
      this.setProperty("trigger", value, true);
      if (Util.triggerFired(this, value, previous)) {
        // the text of the same model update may be set after the trigger
        Promise.resolve().then(() => {
          if (!Util.isDestroyed(this)) this.speak();
        });
      }
      return this;
    },

    setText(value) {
      this.setProperty("text", value, true);
      return this;
    },

    setEnabled(value) {
      this.setProperty("enabled", value, true);
      if (!value && typeof window !== "undefined" && window.speechSynthesis) {
        window.speechSynthesis.cancel();
      }
      return this;
    },

    setListen(value) {
      this.setProperty("listen", value, true);
      if (!this.getDomRef()) return this;
      if (value) this._startListening();
      else this._stopListening();
      return this;
    },

    onAfterRendering() {
      const can = !!recognitionClass();
      if (this.getCanListen() !== can) this.setProperty("canListen", can, true);
      if (typeof window === "undefined" || !window.speechSynthesis) this._setStatus("unsupported");
      // a bound field that is still empty gets the state it stands for
      else if (!this.getStatus()) this._setStatus("idle");
      if (this.getListen()) this._startListening();
    },

    exit() {
      if (this._recognition) {
        this._recognition.onend = null;
        try {
          this._recognition.abort();
        } catch (e) {
          // already stopped
        }
      }
      this._recognition = null;
    },

    renderer: {
      apiVersion: 2,
      render(rm, control) {
        rm.openStart("span", control);
        rm.style("display", "none");
        rm.openEnd();
        rm.close("span");
      },
    },
  });

  Speech.pickVoice = pickVoice;
  Speech.clampOption = clampOption;
  Speech.bestResult = bestResult;
  return Speech;
});
