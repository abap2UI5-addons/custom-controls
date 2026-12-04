// z2ui5_cci.cc.WorldMap - a map of the world with markers, lines between
// them and countries coloured by a value, on jsvectormap.
//
// The plants and warehouses of a company, the routes between them, the
// sales or the open deliveries per country: `markers` are points by latitude
// and longitude (a colour or a state of the theme, a size, a tooltip),
// `lines` join two markers by their KEY (a route, coloured, dashed or moving),
// `regions` colour the countries by a value - equal bands from the smallest
// to the largest value, with a legend - or by a colour of their own. Zoom
// with the buttons or the mouse wheel, pan by dragging; `focus` zooms onto a
// list of countries (Europe, a sales region) when the map is drawn.
//
// A click on a marker raises `markerPress` with its KEY, a click on a country
// `regionPress` with its ISO 3166-1 alpha-2 code (DE), its name and value.
//
// Everything is offline: jsvectormap, its stylesheet and the map ship with
// this repository (tools/libs.json) and are served by the abap2UI5 endpoint.
// jsvectormap 1.7.0 has two maps, the world in the Miller projection
// (`world`, default) and in Mercator (`world_merc`); there is no map of
// Europe - `focus` zooms the world onto it instead.
//
// Two things about jsvectormap this control works around:
//
//   1. Map.destroy( ) removes the event listeners of EVERY map on the page,
//      not only its own (one registry for all). The control never calls it:
//      it drops the tooltip and the DOM node the map was drawn into, and the
//      listeners go with the node.
//   2. A map does not follow a change of its container's size. A
//      ResizeObserver calls updateSize( ).
//
// A change of a bound table draws the map again; the zoom and the position
// the user had are kept.
//
// The arithmetic sits in WorldMapMath, where it is tested without a browser.
sap.ui.define(
  [
    "sap/ui/core/Control",
    "z2ui5_cci/cc/Util",
    "z2ui5_cci/cc/LibUrls",
    "z2ui5_cci/cc/WorldMapMath",
  ],
  (Control, Util, LibUrls, WorldMapMath) => {
    "use strict";

    // map name -> the library file that adds it
    const MAPS = {
      world: LibUrls.jsVectorMapWorld,
      world_merc: LibUrls.jsVectorMapWorldMerc,
    };

    const COLOURS = {
      region: "#dee2e8",
      regionHover: "#9aa5b1",
    };

    return Control.extend("z2ui5_cci.cc.WorldMap", {
      metadata: {
        properties: {
          // world (Miller) or world_merc (Mercator)
          map: { type: "string", defaultValue: "world" },
          // [{ KEY, NAME, LAT, LON, COLOR, STATE, SIZE, TOOLTIP }]
          markers: { type: "object[]", defaultValue: [] },
          // [{ FROM, TO, COLOR, STATE, WIDTH, DASH, ANIMATE }] - FROM/TO a marker KEY
          lines: { type: "object[]", defaultValue: [] },
          // [{ CODE, VALUE, COLOR, STATE, TOOLTIP }] - CODE ISO 3166-1 alpha-2
          regions: { type: "object[]", defaultValue: [] },
          // the title of the legend; empty: no legend
          legendTitle: { type: "string", defaultValue: "" },
          // the number of bands of the choropleth, 1 to 12
          steps: { type: "int", defaultValue: 5 },
          // the ends of the scale, as text so that 0 survives; empty: from the data
          min: { type: "string", defaultValue: "" },
          max: { type: "string", defaultValue: "" },
          // the colours of the lowest and the highest band (hex)
          colorLow: { type: "string", defaultValue: WorldMapMath.DEFAULTS.low },
          colorHigh: { type: "string", defaultValue: WorldMapMath.DEFAULTS.high },
          // the fill of a country without a value
          regionColor: { type: "string", defaultValue: COLOURS.region },
          // comma separated country codes to zoom onto: DE,FR,PL,ES,IT
          focus: { type: "string", defaultValue: "" },
          // how far a line bends, 0 for a straight line
          curvature: { type: "float", defaultValue: 0.2 },
          zoomButtons: { type: "boolean", defaultValue: true },
          zoomOnScroll: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "400px" },
          libUrl: { type: "string", defaultValue: LibUrls.jsVectorMap },
          cssUrl: { type: "string", defaultValue: LibUrls.jsVectorMapCss },
        },
        events: {
          markerPress: {
            parameters: {
              key: { type: "string" },
              name: { type: "string" },
            },
          },
          regionPress: {
            parameters: {
              code: { type: "string" },
              name: { type: "string" },
              value: { type: "string" },
            },
          },
        },
      },

      // the options of jsvectormap, for the tests in tools/
      _options() {
        const marks = WorldMapMath.markers(this.getMarkers());
        const regions = WorldMapMath.regions(this.getRegions(), {
          steps: this.getSteps(),
          min: this.getMin(),
          max: this.getMax(),
          low: this.getColorLow(),
          high: this.getColorHigh(),
        });
        const lines = WorldMapMath.lines(this.getLines(), marks.rows.map((row) => row.key));
        const options = {
          map: MAPS[this.getMap()] ? this.getMap() : "world",
          zoomButtons: this.getZoomButtons(),
          zoomOnScroll: this.getZoomOnScroll(),
          zoomAnimate: false,
          markers: marks.config,
          lines,
          lineStyle: { curvature: this.getCurvature() },
          regionStyle: {
            initial: { fill: this.getRegionColor() || COLOURS.region, stroke: "#ffffff", strokeWidth: 0.4 },
            hover: { fill: COLOURS.regionHover, cursor: "pointer" },
          },
          markerStyle: { hover: { cursor: "pointer", strokeWidth: 3 } },
        };
        const focus = Util.toList(this.getFocus()).map((code) => code.toUpperCase());
        if (focus.length) options.focusOn = { regions: focus, animate: false };
        const fills = Object.keys(regions.fills).length;
        if (fills) {
          const scale = {};
          regions.legend.forEach((band) => {
            scale[band.label] = band.color;
          });
          const series = { attribute: "fill", attributes: regions.fills, values: {}, scale };
          if (this.getLegendTitle() && regions.legend.length) {
            series.legend = { title: this.getLegendTitle(), vertical: true };
          }
          options.series = { regions: [series] };
        }
        return { options, markers: marks.rows, regions: regions.info };
      },

      _build() {
        const host = document.getElementById(`${this.getId()}-map`);
        if (!host || !window.jsVectorMap) return;

        const viewport = this._map
          ? { scale: this._map.scale, transX: this._map.transX, transY: this._map.transY }
          : null;
        this._teardown();

        const { options, markers, regions } = this._options();
        // a node of its own per drawing: the listeners jsvectormap adds to it
        // go away with it - see 2. above
        const node = document.createElement("div");
        node.style.width = "100%";
        node.style.height = "100%";
        host.appendChild(node);

        options.selector = node;
        options.onMarkerClick = (event, index) => {
          const row = markers[Number(index)];
          if (row) this.fireMarkerPress({ key: row.key, name: row.name });
        };
        options.onRegionClick = (event, code) => {
          const entry = regions[code];
          this.fireRegionPress({
            code: String(code),
            name: this._regionName(code),
            value: entry && entry.hasValue ? WorldMapMath.format(entry.value) : "",
          });
        };
        options.onMarkerTooltipShow = (event, tooltip, index) => {
          const row = markers[Number(index)];
          if (row) tooltip.text(row.tooltip || row.name);
        };
        options.onRegionTooltipShow = (event, tooltip, code) => {
          tooltip.text(WorldMapMath.regionTooltip(this._regionName(code), regions[code]));
        };

        try {
          this._map = new window.jsVectorMap(options);
          this._node = node;
        } catch (e) {
          node.remove();
          Util.logError("WorldMap: could not draw the map", e);
          return;
        }

        // the zoom and the position the user had, unless focus asks for one
        if (viewport && !options.focusOn) {
          this._map.scale = viewport.scale;
          this._map.transX = viewport.transX;
          this._map.transY = viewport.transY;
          this._map._applyTransform();
        }

        if (typeof ResizeObserver === "function" && this._observed !== host) {
          if (!this._resize) {
            this._resize = new ResizeObserver(() => {
              if (this._map && this._node && this._node.offsetWidth) this._map.updateSize();
            });
          }
          // a rendering of the control may have replaced the node
          this._resize.disconnect();
          this._resize.observe(host);
          this._observed = host;
        }
      },

      _regionName(code) {
        const paths = this._map && this._map._mapData && this._map._mapData.paths;
        return (paths && paths[code] && paths[code].name) || String(code);
      },

      _teardown() {
        if (this._map) {
          try {
            if (this._map._tooltip) this._map._tooltip.dispose();
          } catch (e) {
            // a tooltip that is gone already
          }
        }
        if (this._node) this._node.remove();
        this._map = null;
        this._node = null;
      },

      _render() {
        const mapUrl = MAPS[this.getMap()] || MAPS.world;
        Promise.all([
          Util.loadStyle(this.getCssUrl()),
          Util.loadScript(this.getLibUrl(), () => typeof window.jsVectorMap !== "undefined").then(() =>
            Util.loadScript(mapUrl),
          ),
        ])
          .then(() => {
            if (Util.isDestroyed(this)) return;
            this._build();
          })
          .catch((e) => Util.logError("WorldMap: library not available", e));
      },

      // a changed table draws the map again in place, without a rendering of
      // the control - see the header
      _setData(name, value) {
        this.setProperty(name, value, true);
        if (this.getDomRef()) this._render();
        return this;
      },
      setMarkers(value) {
        return this._setData("markers", value);
      },
      setLines(value) {
        return this._setData("lines", value);
      },
      setRegions(value) {
        return this._setData("regions", value);
      },

      onBeforeRendering() {
        this._teardown();
      },

      onAfterRendering() {
        this._render();
      },

      exit() {
        this._teardown();
        if (this._resize) {
          this._resize.disconnect();
          this._resize = null;
          this._observed = null;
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
          rm.openStart("div", `${control.getId()}-map`);
          rm.style("width", "100%");
          rm.style("height", "100%");
          rm.openEnd();
          rm.close("div");
          rm.close("div");
        },
      },
    });
  },
);
