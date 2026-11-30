// z2ui5_cci.cc.FontAwesome - makes Font Awesome icons usable from ABAP.
//
// Two independent things, both switched on by default:
//
//   the IconPool  registers the Font Awesome webfonts as UI5 icon
//                 collections, so `sap-icon://fa-solid/heart` works anywhere
//                 UI5 takes an icon - a Button, a ListItem, a Tile.
//   the CSS       loads Font Awesome's own stylesheet, so its class names
//                 (`fa-brands fa-github`, the `fa-bounce` animation) work on
//                 any control that takes a `class`.
//
// The IconPool needs more than a font: it has to know which icons a
// collection has and the code point of each. Both ship with this repository,
// for the collections of the free package (fa-solid, fa-regular, fa-brands):
//
//   the icons   z2ui5_cci/cc/FontAwesomeIcons, generated from the package's own
//               metadata (tools/vendor.mjs) - every icon is put into the pool
//               with IconPool.addIcon, under its name and its aliases;
//   the fonts   inside the stylesheet, as data URIs, once more under a family
//               per collection (fa-solid-900, ...): UI5 draws an icon by
//               font-family alone, and Font Awesome's own families keep solid
//               and regular apart by weight.
//
// So the stylesheet is loaded for the IconPool half too, whatever `cssUrl`
// says. Nothing is fetched from a font directory: the core serves text, and a
// directory of binary files is nothing an ABAP class can hold.
//
// An app that has fonts of its own - Font Awesome Pro, another version -
// passes their directory as `fonturi`: `<family>.woff2` and the metadata JSON
// `<family>.json` next to it. Then the collections are registered with
// IconPool.registerFont from there, as they always were, and nothing built in
// is put into the pool.
//
// Ported from abap2UI5-addons/js-libraries-obsolet (z2ui5_cl_cc_font_awesome). Changes
// of substance:
//
//   1. the registration snippet needed jQuery ($.extend) and the deprecated
//      global sap.ui.core.IconPool. It uses the sap/ui/core/IconPool module
//      and plain object spread now.
//   2. registering twice threw; the collections registered so far are tracked
//      so a re-render, or a second control on the page, is harmless.
//   3. the sample loaded Font Awesome's `all.min.js`, which rewrites every
//      matching element in the DOM into inline SVG - inside a UI5 view that
//      fights the renderer. The stylesheet does the same job without touching
//      anything UI5 owns.
sap.ui.define(
  [
    "sap/ui/core/Control",
    "sap/ui/core/IconPool",
    "z2ui5_cci/cc/Util",
    "z2ui5_cci/cc/LibUrls",
    "z2ui5_cci/cc/FontAwesomeIcons",
  ],
  (Control, IconPool, Util, LibUrls, Icons) => {
    "use strict";

    const CSS_URL = LibUrls.fontAwesomeCss;

    // collection name -> font family, i.e. the file names under an app's own
    // fontUri. The first three are also what this repository fills itself.
    const COLLECTIONS = {
      "fa-regular": "fa-regular-400",
      "fa-solid": "fa-solid-900",
      "fa-light": "fa-light-300",
      "fa-thin": "fa-thin-100",
      "fa-duotone": "fa-duotone-900",
      "fa-brands": "fa-brands-400",
      "fa-sharp-solid": "fa-sharp-solid-900",
      "fa-sharp-regular": "fa-sharp-regular-400",
      "fa-sharp-light": "fa-sharp-light-300",
    };

    // IconPool.registerFont throws on a collection it already knows, and the
    // registration is global - so remember what was done, per font directory
    // ("" for the icons built in).
    const registered = new Set();

    // Puts the icons of a built-in collection into the pool. False for a
    // collection this repository has no font for.
    function addBuiltIn(name) {
      const collection = Icons[name];
      if (!collection) return false;
      for (const pair of collection.icons.split(",")) {
        const [icon, content] = pair.split(":");
        IconPool.addIcon(icon, name, {
          fontFamily: collection.family,
          content,
          overWrite: true,
          suppressMirroring: true,
        });
      }
      return true;
    }

    return Control.extend("z2ui5_cci.cc.FontAwesome", {
      metadata: {
        properties: {
          // directory holding <family>.woff2 and <family>.json of an app's
          // own fonts; empty means the icons that ship with this repository
          fontUri: { type: "string", defaultValue: "" },
          // comma separated collection names; empty means all of them
          collections: { type: "string", defaultValue: "" },
          // Font Awesome's own stylesheet, for its class names; empty skips it
          cssUrl: { type: "string", defaultValue: CSS_URL },
        },
      },

      _register() {
        const uri = String(this.getFontUri() || "").trim();
        const wanted = Util.toList(this.getCollections());
        if (!uri) {
          this._registerBuiltIn(wanted);
          return;
        }
        const names = wanted.length ? wanted : Object.keys(COLLECTIONS);

        names.forEach((name) => {
          const family = COLLECTIONS[name];
          if (!family) {
            Util.logError(`FontAwesome: unknown collection '${name}'`);
            return;
          }
          const key = `${uri}|${name}`;
          if (registered.has(key)) return;
          try {
            IconPool.registerFont({
              fontFamily: family,
              collectionName: name,
              fontURI: uri,
              // the metadata is fetched on the first icon of the collection,
              // so an app using one collection does not pay for nine
              lazy: true,
            });
            registered.add(key);
          } catch (e) {
            Util.logError(`FontAwesome: could not register '${name}'`, e);
          }
        });
      },

      // The icons that ship with this repository. Without `collections` all
      // three; a collection named that has no font here (Font Awesome Pro) is
      // an error only when it is no collection at all. The fonts are in the
      // stylesheet, so that one is asked for here - Util loads a URL once.
      _registerBuiltIn(wanted) {
        const names = wanted.length ? wanted : Object.keys(Icons);
        let added = false;
        names.forEach((name) => {
          if (!COLLECTIONS[name]) {
            Util.logError(`FontAwesome: unknown collection '${name}'`);
            return;
          }
          const key = `|${name}`;
          if (registered.has(key)) return;
          try {
            if (!addBuiltIn(name)) {
              Util.logError(
                `FontAwesome: the collection '${name}' does not ship with the controls - pass the directory of its font as fonturi`,
              );
              return;
            }
            registered.add(key);
            added = true;
          } catch (e) {
            Util.logError(`FontAwesome: could not add the icons of '${name}'`, e);
          }
        });
        if (added && CSS_URL) {
          Util.loadStyle(CSS_URL).catch((e) =>
            Util.logError("FontAwesome: the fonts of the icons are not available", e),
          );
        }
      },

      // Registering right after the settings rather than in onAfterRendering:
      // an icon elsewhere in the same view may render before this control
      // does. Not in init( ) either - init runs BEFORE the settings, so it saw
      // the default fontUri and collections, and the IconPool keeps the first
      // registration of a collection: an app's own fontUri was never used.
      applySettings(...args) {
        Control.prototype.applySettings.apply(this, args);
        this._settingsApplied = true;
        this._register();
        return this;
      },

      setFontUri(value) {
        this.setProperty("fontUri", value, true);
        // during the constructor applySettings( ) registers, once every
        // setting - collections too - is in place
        if (this._settingsApplied) this._register();
        return this;
      },

      onAfterRendering() {
        this._register();
        // trimmed: the builder documents a space as the way to skip it, and
        // " " is a URL the browser would resolve to the page itself
        const cssUrl = String(this.getCssUrl() || "").trim();
        if (cssUrl) {
          Util.loadStyle(cssUrl).catch((e) =>
            Util.logError("FontAwesome: stylesheet not available", e),
          );
        }
      },

      // Nothing visible - the control installs fonts, it does not draw.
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
  },
);
