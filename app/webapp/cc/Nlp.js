// z2ui5_cci.cc.Nlp - what is in an English text: people, places,
// organisations, dates, amounts, e-mail addresses, phone numbers and the
// patterns of the app - found by compromise in the browser, marked in the
// text and written back as rows ABAP reads.
//
// An order that comes in as an e-mail, a note on a service order, the
// description of a complaint: bind the text, and `entities` comes back as a
// table - KIND, TEXT, NORMAL, OFFSET, LENGTH, NUMBER (the value of an amount,
// a percentage, a number), START and END (a date as ISO 8601, "next Friday"
// worked out from `today`), INDEX (the first, second ... of its kind).
// `patterns` adds the app's own matches in the syntax of compromise:
// NAME `Item`, MATCH `[<qty>#Value] #Plural of [<material>#Noun+]` gives
// rows of KIND Item and, for each named group, Item.qty and Item.material.
// `terms` - bound only where it is wanted - is every word with its normal
// form, its root (pallets: pallet, shipped: ship) and its tags.
//
// compromise works by rules on English text, without a model and without a
// network: it is quick and gives the same answer every time, and it is not
// a language model. A text in another language gives little.
//
// When what it found differs from what `entities` (and `terms`) hold, the
// control writes it there and fires `analyzed` - once the roundtrip in
// flight has landed - so the next roundtrip brings the rows to ABAP. The
// rows ABAP sends back unchanged fire nothing, so an app that draws its
// view again on `analyzed` does not go round in circles.
//
// The text is drawn as text nodes and spans, never as HTML; a mark is
// pressed with the mouse, Enter or Space when `entityPress` is attached.
// highlight=false draws nothing: the control only analyses.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/NlpMath"],
  (Control, Util, LibUrls, NlpMath) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-nlp-style";
    // what a theme without legend colours gets: the hues of Horizon's
    const LINES = ["#c35500", "#d23a0a", "#df1278", "#840606", "#cc00dc", "#0057d2", "#07838f", "#188918", "#5b738b", "#7800a4"];
    const FILLS = ["#ffef9f", "#feeae1", "#fbe4ef", "#fbebeb", "#ffe5fe", "#d1efff", "#c2fcee", "#e5f5d5", "#eceff2", "#f3e5fa"];
    // the colour of a mark: slot n of the theme's legend colours, the same
    // for a kind on every page
    const slots = Array.from({ length: 20 }, (_, i) => i + 1)
      .map(
        (n) =>
          `.z2ui5CciNlp .z2ui5CciNlpSlot${n}{--z2ui5CciNlpLine:var(--sapLegendColor${n},${LINES[(n - 1) % LINES.length]});` +
          `--z2ui5CciNlpFill:var(--sapLegendBackgroundColor${n},${FILLS[(n - 1) % FILLS.length]})}`,
      )
      .join("\n");
    const CSS = () => `
.z2ui5CciNlp{color:var(--sapTextColor,#32363a);font-family:var(--sapFontFamily,Arial,Helvetica,sans-serif);
font-size:var(--sapFontSize,.875rem);max-width:100%;box-sizing:border-box}
.z2ui5CciNlpText{white-space:pre-wrap;overflow-wrap:anywhere;line-height:1.9}
.z2ui5CciNlpMark{background:var(--z2ui5CciNlpFill);border-bottom:2px solid var(--z2ui5CciNlpLine);border-radius:.25rem;
padding:.05rem .25rem;margin:0 .05rem;-webkit-box-decoration-break:clone;box-decoration-break:clone}
.z2ui5CciNlpMark.z2ui5CciNlpPress{cursor:pointer}
.z2ui5CciNlpMark:focus{outline:var(--sapContent_FocusWidth,.0625rem) var(--sapContent_FocusStyle,dotted)
var(--sapContent_FocusColor,#000);outline-offset:1px}
.z2ui5CciNlpLabel{font-size:var(--sapFontSmallSize,.75rem);font-weight:bold;color:var(--sapContent_LabelColor,#6a6d70);
margin-left:.3rem;text-transform:uppercase;letter-spacing:.02em;user-select:none}
.z2ui5CciNlpLegend{display:flex;flex-wrap:wrap;gap:.25rem .75rem;margin-top:.5rem;font-size:var(--sapFontSmallSize,.75rem);
color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciNlpChip{display:inline-flex;align-items:center;gap:.3rem}
.z2ui5CciNlpSwatch{width:.75rem;height:.75rem;border-radius:.15rem;background:var(--z2ui5CciNlpLine)}
.z2ui5CciNlpError{color:var(--sapNegativeTextColor,#bb0000);font-size:var(--sapFontSmallSize,.75rem);margin-top:.25rem}
${slots}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS();
      document.head.appendChild(tag);
    }

    // the dates plugin is added to a compromise once
    const plugged = new WeakSet();

    function browserTimezone() {
      try {
        return Intl.DateTimeFormat().resolvedOptions().timeZone || "";
      } catch (e) {
        return "";
      }
    }

    return Control.extend("z2ui5_cci.cc.Nlp", {
      metadata: {
        properties: {
          // the English text to analyse
          value: { type: "string", defaultValue: "" },
          // the kinds to look for, comma separated - Date, Money, Percent,
          // Email, Url, Phone, Person, Organization, Place, Number; empty:
          // all of them
          kinds: { type: "string", defaultValue: "" },
          // [{ NAME, MATCH }]: the app's own patterns in the match syntax of
          // compromise; a hit is a row of KIND NAME, a named group
          // [<qty>...] a row of KIND NAME.qty
          patterns: { type: "object", defaultValue: [] },
          // the day "tomorrow" and "next Friday" are counted from,
          // YYYY-MM-DD; empty: today in the browser
          today: { type: "string", defaultValue: "" },
          // what was found - written back: [{ KIND, TEXT, NORMAL, OFFSET,
          // LENGTH, NUMBER, START, END, INDEX }]
          entities: { type: "object[]", defaultValue: [] },
          // every word - written back where bound: [{ TEXT, NORMAL, ROOT,
          // TAGS, SENTENCE, OFFSET, LENGTH }]
          terms: { type: "object[]", defaultValue: [] },
          // draw the text with its marks (true), or nothing at all
          highlight: { type: "boolean", defaultValue: true },
          // the kind as a small label behind each mark
          labels: { type: "boolean", defaultValue: true },
          // a legend of the kinds found below the text
          legend: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "" },
          libUrl: { type: "string", defaultValue: LibUrls.compromise },
          datesUrl: { type: "string", defaultValue: LibUrls.compromiseDates },
        },
        events: {
          // entities (and terms) were written with what is new: the next
          // roundtrip takes them to ABAP. count: the number of entities
          analyzed: { parameters: { count: { type: "int" } } },
          // a mark was pressed: its row
          entityPress: {
            parameters: {
              kind: { type: "string" },
              text: { type: "string" },
              normal: { type: "string" },
              offset: { type: "int" },
              index: { type: "int" },
            },
          },
          // a pattern, a kind or the text could not be used: the message.
          // Once per message.
          error: { parameters: { message: { type: "string" } } },
        },
      },

      init() {
        this._reported = new Set();
      },

      exit() {
        clearTimeout(this._timer);
        if (this._cancelFire) this._cancelFire();
      },

      _host() {
        return document.getElementById(`${this.getId()}-host`);
      },

      // one analysis for every property the model sets in one update
      _schedule() {
        if (!this._ready) return;
        clearTimeout(this._timer);
        this._timer = setTimeout(() => {
          if (!Util.isDestroyed(this)) this._run();
        });
      },

      _needsDates() {
        return NlpMath.kinds(this.getKinds()).includes("Date");
      },

      _load() {
        return Util.loadScript(this.getLibUrl(), () => typeof window.nlp === "function").then(() => {
          if (!this._needsDates()) return null;
          return Util.loadScript(this.getDatesUrl(), () => typeof window.compromiseDates !== "undefined").then(() => {
            if (!plugged.has(window.nlp)) {
              window.nlp.plugin(window.compromiseDates);
              plugged.add(window.nlp);
            }
          });
        });
      },

      _run() {
        const { patterns, errors: patternErrors } = NlpMath.patterns(this.getPatterns());
        const kinds = NlpMath.kinds(this.getKinds());
        if (kinds.includes("Date") && !plugged.has(window.nlp)) {
          // Date asked for after the first analysis: load the plugin first
          this._load()
            .then(() => {
              if (!Util.isDestroyed(this)) this._run();
            })
            .catch((e) => Util.logError("Nlp: the dates plugin is not available", e));
          return;
        }
        let result;
        try {
          result = NlpMath.analyze(window.nlp, this.getValue(), {
            kinds,
            patterns,
            today: this.getToday(),
            timezone: browserTimezone(),
            terms: this.isBound("terms"),
          });
        } catch (e) {
          result = { entities: [], terms: [], errors: [`compromise failed: ${e && e.message ? e.message : e}`] };
        }
        this._entities = result.entities;
        this._draw();
        this._report([...patternErrors, ...result.errors]);

        let changed = false;
        if (NlpMath.canonical(result.entities, NlpMath.ENTITY_KEYS) !== NlpMath.canonical(this.getEntities(), NlpMath.ENTITY_KEYS)) {
          this.setProperty("entities", result.entities, true);
          changed = true;
        }
        if (this.isBound("terms") && NlpMath.canonical(result.terms, NlpMath.TERM_KEYS) !== NlpMath.canonical(this.getTerms(), NlpMath.TERM_KEYS)) {
          this.setProperty("terms", result.terms, true);
          changed = true;
        }
        if (!changed) return;
        if (this._cancelFire) this._cancelFire();
        const count = result.entities.length;
        this._cancelFire = Util.fireWhenIdle(this, () => this.fireAnalyzed({ count }));
      },

      _report(messages) {
        messages.forEach((message) => {
          if (this._reported.has(message)) return;
          this._reported.add(message);
          Util.logError(`Nlp: ${message}`);
          setTimeout(() => {
            if (!Util.isDestroyed(this)) this.fireError({ message });
          });
        });
      },

      _press(entity) {
        this.fireEntityPress({
          kind: entity.KIND,
          text: entity.TEXT,
          normal: entity.NORMAL,
          offset: entity.OFFSET,
          index: entity.INDEX,
        });
      },

      // the text as text nodes and spans - nothing of it is read as HTML
      _draw() {
        const host = this._host();
        if (!host || !this.getHighlight()) return;
        const names = NlpMath.patterns(this.getPatterns()).patterns.map((p) => p.name);
        const pressable = this.hasListeners("entityPress");
        const text = document.createElement("div");
        text.className = "z2ui5CciNlpText";
        const found = new Map();
        NlpMath.pieces(this.getValue(), this._entities || []).forEach(({ text: piece, entity }) => {
          if (!entity) {
            text.appendChild(document.createTextNode(piece));
            return;
          }
          const slot = NlpMath.slot(entity.KIND, names);
          found.set(entity.KIND, { slot, count: (found.get(entity.KIND)?.count || 0) + 1 });
          const mark = document.createElement("mark");
          mark.className = `z2ui5CciNlpMark z2ui5CciNlpSlot${slot}`;
          mark.title = entity.NUMBER ? `${entity.KIND}: ${entity.NUMBER}` : entity.START ? `${entity.KIND}: ${entity.START.slice(0, 10)}` : entity.KIND;
          mark.appendChild(document.createTextNode(piece));
          if (this.getLabels()) {
            const label = document.createElement("span");
            label.className = "z2ui5CciNlpLabel";
            label.setAttribute("aria-hidden", "true");
            label.textContent = entity.KIND;
            mark.appendChild(label);
          }
          if (pressable) {
            mark.classList.add("z2ui5CciNlpPress");
            mark.tabIndex = 0;
            mark.setAttribute("role", "button");
            mark.setAttribute("aria-label", `${entity.KIND}: ${entity.TEXT}`);
            mark.addEventListener("click", () => this._press(entity));
            mark.addEventListener("keydown", (e) => {
              if (e.key !== "Enter" && e.key !== " ") return;
              e.preventDefault();
              this._press(entity);
            });
          }
          text.appendChild(mark);
        });
        const nodes = [text];
        if (this.getLegend() && found.size) {
          const legend = document.createElement("div");
          legend.className = "z2ui5CciNlpLegend";
          found.forEach(({ slot, count }, kind) => {
            const chip = document.createElement("span");
            chip.className = `z2ui5CciNlpChip z2ui5CciNlpSlot${slot}`;
            const swatch = document.createElement("span");
            swatch.className = "z2ui5CciNlpSwatch";
            chip.append(swatch, document.createTextNode(`${kind} ${count}`));
            legend.appendChild(chip);
          });
          nodes.push(legend);
        }
        host.replaceChildren(...nodes);
      },

      setValue(value) {
        this.setProperty("value", value, true);
        this._schedule();
        return this;
      },

      setKinds(value) {
        this.setProperty("kinds", value, true);
        this._schedule();
        return this;
      },

      setPatterns(value) {
        this.setProperty("patterns", value, true);
        this._schedule();
        return this;
      },

      setToday(value) {
        this.setProperty("today", value, true);
        this._schedule();
        return this;
      },

      // written back by the control, sent back by ABAP: nothing to analyse
      setEntities(value) {
        this.setProperty("entities", value, true);
        return this;
      },

      setTerms(value) {
        this.setProperty("terms", value, true);
        return this;
      },

      onAfterRendering() {
        ensureStyle();
        if (this._ready) {
          this._draw();
          return;
        }
        // the text as it is until compromise is there
        const host = this._host();
        if (host && !host.firstChild && this.getValue()) host.textContent = this.getValue();
        if (this._loading) return;
        this._loading = true;
        this._load()
          .then(() => {
            if (Util.isDestroyed(this)) return;
            this._ready = true;
            this._run();
          })
          .catch((e) => {
            this._loading = false;
            Util.logError("Nlp: library not available", e);
          });
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          if (!control.getHighlight()) {
            Util.renderInvisibleSpan(rm, control);
            return;
          }
          ensureStyle();
          rm.openStart("div", control);
          rm.class("z2ui5CciNlp");
          if (control.getWidth()) rm.style("width", Util.toCssSize(control.getWidth()));
          rm.openEnd();
          rm.openStart("div", `${control.getId()}-host`);
          rm.openEnd();
          rm.close("div");
          rm.close("div");
        },
      },
    });
  },
);
