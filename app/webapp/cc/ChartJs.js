// z2ui5_cci.cc.ChartJs - a Chart.js canvas driven by a bound ABAP structure.
//
// `config` is the Chart.js configuration verbatim - {type, data, options} -
// so anything the Chart.js documentation describes can be expressed from
// ABAP without this control knowing about it. Changing the bound structure
// updates the chart in place - the framework pushes the changed model on its
// own; only a changed chart type rebuilds it.
//
// Ported from abap2UI5-addons/js-libraries-obsolet (z2ui5_cl_cc_chartjs). Changes of
// substance:
//
//   1. the canvas id was a property the app had to invent and keep unique
//      ("bar", "pie", ...), and the Chart instance was parked on
//      window[canvas_id + "_chartjs"]. Two charts with the same id on one page
//      silently fought over one canvas. The canvas is now the control's own
//      DOM child and the instance lives on the control.
//   2. the chart was created in the renderer behind a setTimeout(150) and
//      never destroyed - navigating away leaked every chart the session had
//      drawn. It is created in onAfterRendering and destroyed in exit().
//   3. plugins are named, not pasted as URLs: `plugins="datalabels,venn"`
//      loads them in order and hands them to THIS chart (config.plugins).
//      Chart.register would switch a plugin on for every chart on the page -
//      one chart asking for datalabels or autocolors relabelled and recoloured
//      every other chart the page drew afterwards, its neighbours' included.
//   4. the chart types of the plugins sankey, treemap, matrix and geo need
//      functions and GeoJSON an ABAP structure cannot send - ChartTypes fills
//      them in after normalize, see there. So do boxplot, violin and funnel
//      (numbers out of text) and floating bars (their datalabels).
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/ChartTypes"],
  (Control, Util, LibUrls, ChartTypes) => {
    "use strict";

    const CHART_URL = LibUrls.chartJs;

    // The plugins and chart types the original repo shipped, by name. `global`
    // is where the UMD build parks itself; the plugin found there is passed to
    // the one chart that named it, as an inline plugin (config.plugins).
    //
    // Two kinds of entries still touch Chart.js' global registry, and neither
    // can avoid it:
    //
    //   annotation      `register: true`. It is a plugin, but it brings its own
    //                   element types (box, line, label, ...) and an option
    //                   schema, and both are only installed by Chart.register -
    //                   the plugin's afterRegister hook and the registry's
    //                   descriptor handling, neither of which an inline plugin
    //                   gets. Registered globally it is inert on a chart that
    //                   configures no options.plugins.annotation.annotations.
    //   venn, wordcloud, no `global`. These are chart TYPES: their builds add a
    //   sankey, treemap, controller and element classes to the registry on
    //   matrix, geo,    load, which is the only way Chart.js finds a chart
    //   boxplot, funnel type. A controller only acts on a chart of its own
    //                   `type`, so the other charts on the page are not
    //                   affected. geo brings the choropleth and the bubbleMap
    //                   and, as `data`, the world atlas they draw on; boxplot
    //                   the boxplot and the violin.
    const PLUGINS = {
      datalabels: {
        url: LibUrls.chartJsDatalabels,
        global: "ChartDataLabels",
      },
      autocolors: {
        url: LibUrls.chartJsAutocolors,
        global: "chartjs-plugin-autocolors",
      },
      // its UMD build parks itself as ChartDeferred, not under its package name
      deferred: {
        url: LibUrls.chartJsDeferred,
        global: "ChartDeferred",
      },
      annotation: {
        url: LibUrls.chartJsAnnotation,
        global: "chartjs-plugin-annotation",
        register: true,
      },
      venn: {
        url: LibUrls.chartJsVenn,
      },
      wordcloud: {
        url: LibUrls.chartJsWordcloud,
      },
      sankey: {
        url: LibUrls.chartJsSankey,
      },
      treemap: {
        url: LibUrls.chartJsTreemap,
      },
      // the calendar heatmap
      matrix: {
        url: LibUrls.chartJsMatrix,
      },
      geo: {
        url: LibUrls.chartJsGeo,
        // registers itself on window.z2ui5_cci_data, see tools/embed-json.mjs
        data: LibUrls.worldAtlas110m,
      },
      // boxplot and violin - also a tooltip positioner `average`, which its
      // charts name in their defaults
      boxplot: {
        url: LibUrls.chartJsBoxplot,
      },
      funnel: {
        url: LibUrls.chartJsFunnel,
      },
    };

    // Keys an ABAP structure cannot spell the way Chart.js wants them.
    //
    //   dataVenn/dataRadial/ ABAP needs one component per shape of `data`
    //   dataSpan/dataFlow/   (a string table, a set list, x/y/r points,
    //   dataMatrix/          floating bars, the flows of a sankey, the cells
    //   dataLists            of a matrix, the values of each box of a box
    //                        plot) and cannot give them one name. dataGeo is
    //                        turned into data by ChartTypes
    //   backgroundColorT/... an option that takes one colour or one per
    //                        element: the table of colours has a component
    //                        of its own, ending in _t - set one of the two
    //   scaleID/xScaleID/    camelCase from an ABAP field lower-cases its
    //   yAxisID              trailing capitals, so scale_id arrives as
    //                        scaleid and the annotation plugin ignores it,
    //                        y_axis_id as yAxisId and Chart.js ignores it
    const RENAME = {
      dataVenn: "data",
      dataRadial: "data",
      dataSpan: "data",
      dataFlow: "data",
      dataMatrix: "data",
      dataLists: "data",
      backgroundColorT: "backgroundColor",
      borderColorT: "borderColor",
      pointBackgroundColorT: "pointBackgroundColor",
      pointBorderColorT: "pointBorderColor",
      yAxisId: "yAxisID",
      scaleid: "scaleID",
      xScaleid: "xScaleID",
      yScaleid: "yScaleID",
    };

    // The Chart.js options whose default is TRUE (or depends on the chart
    // type). ABAP sends them as a string, because the one value an ABAP
    // boolean cannot send under omit_initial is `false` - it is the initial
    // value and is dropped, and Chart.js falls back to true. So `false` and
    // `true` arrive as text, `X` is what abap_true turns into, and an empty
    // string is "leave the Chart.js default" even without omit_initial. Any
    // other text (`auto` of datalabels.display) is handed on as it is.
    const FLAGS = new Set([
      "autoPadding", "autoSkip", "capBezierPoints", "circular", "clip",
      "display", "displayColors", "drawOnChartArea", "drawTicks", "enabled",
      "fullSize", "includeBounds", "intersect", "maintainAspectRatio", "offset",
      "propagate", "responsive", "showLabelBackdrop", "showLine",
    ]);

    // Numbers ABAP sends as text, so that 0 and fractions survive
    // omit_initial: a tick step of 0.5, a suggested minimum of 0, the tension
    // animation from 0.4 to 0. Chart.js computes with them (an animation
    // picks its interpolator by typeof), so they are turned into numbers.
    // min and max of a scale too - a numeric "100" would otherwise be drawn
    // as the tick label 100.000000000000; a date stays the text it is.
    const NUMBERS = new Set(["stepSize", "suggestedMin", "suggestedMax", "from", "to", "min", "max"]);

    // Lists of numbers ABAP sends as a string table: the range of the size
    // scale of a bubbleMap, in pixels.
    const NUMBER_LISTS = new Set(["range"]);

    // Depth-first rename - the ABAP field names become camelCase, see
    // Util.camelCase. The original did a string replace over the whole
    // serialized config, which renamed the first hit only and happily
    // rewrote a matching data VALUE too.
    function normalize(value) {
      if (Array.isArray(value)) return value.map(normalize);
      if (value === null || typeof value !== "object") return value;
      const out = {};
      for (const [rawKey, entry] of Object.entries(value)) {
        const key = Util.camelCase(rawKey);
        if ((FLAGS.has(key) || NUMBERS.has(key)) && typeof entry === "string") {
          const next = FLAGS.has(key) ? Util.toFlag(entry) : Util.toNumber(entry);
          if (next !== undefined) out[key] = next;
          continue;
        }
        if (NUMBER_LISTS.has(key) && Array.isArray(entry)) {
          out[key] = entry.map((item) => Util.toNumber(item));
          continue;
        }
        out[RENAME[key] || key] = normalize(entry);
      }
      return out;
    }

    // The controls that hold a chart, and the plugins Chart.register took.
    //
    // A plugin that is registered page-wide (annotation) keeps a state per
    // chart, and it creates that state in beforeInit - when the chart is
    // constructed. A chart that was already on the page when the plugin
    // arrived never ran that hook: every later hook of the plugin then reads
    // a state that is not there and throws, on each redraw and each click -
    // and the exception stops the animation frame all charts share, so the
    // page ends with no chart at all. So the first chart that brings such a
    // plugin has every chart that is already there built again.
    const live = new Set();
    const registered = new Set();

    return Control.extend("z2ui5_cci.cc.ChartJs", {
      metadata: {
        properties: {
          // Chart.js configuration: { type, data, options }
          config: { type: "object", defaultValue: null },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "300px" },
          // comma separated plugin names, see PLUGINS above
          plugins: { type: "string", defaultValue: "" },
          libUrl: { type: "string", defaultValue: CHART_URL },
        },
        events: {
          // a click on a bar/slice/point; index/datasetIndex identify it in
          // the config the app sent
          elementPress: {
            parameters: {
              index: { type: "int" },
              datasetIndex: { type: "int" },
              label: { type: "string" },
            },
          },
        },
      },

      // the config as Chart.js reads it - see normalize; on the control for
      // the tests in tools/
      _normalize: normalize,

      _canvas() {
        return document.getElementById(`${this.getId()}-canvas`);
      },

      // Chart.js is global once loaded. Resolves with the plugins this chart
      // takes inline (config.plugins) - see PLUGINS for the two exceptions.
      _load() {
        const names = Util.toList(this.getPlugins());
        const unknown = names.filter((name) => !PLUGINS[name]);
        if (unknown.length) {
          Util.logError(`ChartJs: unknown plugin(s) ${unknown.join(", ")}`);
        }
        const known = names.filter((name) => PLUGINS[name]);

        return Util
          .loadScript(this.getLibUrl(), () => typeof window.Chart !== "undefined")
          .then(() =>
            Util.loadScripts(
              known.flatMap((name) => [PLUGINS[name].url, PLUGINS[name].data].filter(Boolean)),
            ),
          )
          .then(() => {
            const inline = [];
            known.forEach((name) => {
              const entry = PLUGINS[name];
              if (!entry.global) return; // a chart type, registered on load
              const plugin = window[entry.global];
              if (!plugin) {
                Util.logError(`ChartJs: plugin '${name}' did not expose ${entry.global}`);
              } else if (entry.register) {
                // idempotent - Chart.js keeps one entry per plugin id
                window.Chart.register(plugin);
                if (!registered.has(name)) {
                  registered.add(name);
                  // see `live`: the charts that were there before the plugin
                  live.forEach((other) => {
                    if (other !== this) other._rebuild();
                  });
                }
              } else {
                inline.push(plugin);
              }
            });
            return inline;
          });
      },

      // Throws the chart away and draws it again from the config - for a
      // chart a page-wide plugin arrived after, see `live`.
      _rebuild() {
        if (!this._chart) return;
        this._chart.destroy();
        this._chart = null;
        live.delete(this);
        this._render();
      },

      _draw(plugins) {
        const canvas = this._canvas();
        const config = this.getConfig();
        if (!canvas || !config) return;

        // the functions and countries the chart types of plugins need
        const next = ChartTypes.prepare(normalize(config), {
          atlas: window.z2ui5_cci_data && window.z2ui5_cci_data[ChartTypes.ATLAS],
          topojson: window.ChartGeo && window.ChartGeo.topojson,
        });
        // per chart, never Chart.register - see PLUGINS. A function cannot
        // come from ABAP, so nothing the app sent is overwritten here.
        next.plugins = plugins || [];
        // Route clicks out as a UI5 event. Done here rather than in the
        // config so an app never has to send a function from ABAP.
        next.options = next.options || {};
        next.options.onClick = (event, elements, chart) => {
          if (!elements || !elements.length) return;
          const nodeOf = (element) => {
            const meta = chart && chart.getDatasetMeta ? chart.getDatasetMeta(element.datasetIndex) : null;
            return meta && meta._parsed ? meta._parsed[element.index] : null;
          };
          // a treemap reports the hall and the bin in it: the bin is meant
          const hit = elements.find((element) => (nodeOf(element) || {}).isLeaf) || elements[0];
          const data = (chart && chart.data) || next.data || {};
          const labels = data.labels || [];
          // a country code, a day, a node - see ChartTypes.keyOf. The data
          // of the chart, not the config - and a treemap builds its rectangles
          // into its meta, not into the data
          const node = nodeOf(hit);
          const raw = node && node._data ? node : (((data.datasets || [])[hit.datasetIndex] || {}).data || [])[hit.index];
          this.fireElementPress({
            index: hit.index,
            datasetIndex: hit.datasetIndex,
            label: ChartTypes.keyOf(raw, labels[hit.index]),
          });
        };

        // A changed chart type cannot be applied in place - Chart.js keeps
        // the controller of the type it was constructed with, and the inline
        // plugins it was constructed with.
        const pluginKey = this.getPlugins();
        if (
          this._chart &&
          (this._chart.config.type !== next.type || this._pluginKey !== pluginKey)
        ) {
          this._chart.destroy();
          this._chart = null;
        }

        if (this._chart) {
          this._chart.data = next.data;
          this._chart.options = next.options;
          this._chart.update();
          return;
        }

        try {
          this._chart = new window.Chart(canvas, next);
          this._pluginKey = pluginKey;
          live.add(this);
        } catch (e) {
          Util.logError("ChartJs: could not create the chart", e);
        }
      },

      _render() {
        this._load()
          .then((plugins) => {
            if (Util.isDestroyed(this)) return;
            this._draw(plugins);
          })
          .catch((e) => Util.logError("ChartJs: library not available", e));
      },

      setConfig(value) {
        this.setProperty("config", value, true);
        // Suppress invalidation: a re-render would throw the canvas away and
        // rebuild the chart from scratch, losing its animation state. Update
        // the live chart instead - or draw it for the first time, which is
        // the case when the app had no data yet on the initial render.
        if (this.getDomRef()) this._render();
        return this;
      },

      onAfterRendering() {
        // a re-render replaced the canvas element - the old instance points
        // at a detached node
        if (this._chart) {
          this._chart.destroy();
          this._chart = null;
        }
        this._render();
      },

      exit() {
        live.delete(this);
        if (this._chart) {
          this._chart.destroy();
          this._chart = null;
        }
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.style("position", "relative");
          rm.openEnd();

          rm.openStart("canvas", `${control.getId()}-canvas`);
          rm.openEnd();
          rm.close("canvas");

          rm.close("div");
        },
      },
    });
  },
);
