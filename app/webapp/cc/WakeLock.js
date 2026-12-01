// z2ui5_cci.cc.WakeLock - keeps the screen on while the view is shown.
//
// A wall screen nobody touches, a terminal on a forklift, a hand-held scanner
// between two scans: the device dims its screen and then locks it, and the
// next worker starts by waking it up. This control asks the browser for a
// screen wake lock (navigator.wakeLock, the Screen Wake Lock API) for as long
// as it is on the page and `active` is true. It shows nothing.
//
// What the browser decides, not the control:
//
//   - the API exists in a secure context only, so https:// (or localhost)
//   - the browser releases the lock by itself whenever the page is hidden - a
//     tab in the background, the device locked by hand. The control asks again
//     when the page comes back, which is what "while the view is shown" means
//   - a device in battery saving mode, or a browser without the API, refuses.
//     `status` says so, and nothing else happens: an app that needs the screen
//     on has to be told, it cannot be forced
//
// `status` is written by the control - bind it and the backend sees the state
// on the next roundtrip; `change` fires when it changes:
//
//   active       the lock is held
//   released     not held: switched off, or the page is hidden
//   unsupported  the browser has no Screen Wake Lock API (or no https)
//   denied       the browser refused the request
//
// The decision what to do next is `next( )` below, a pure function, so that
// tools/wake-lock.test.mjs can check it without a browser.
sap.ui.define(["sap/ui/core/Control", "z2ui5_cci/cc/Util"], (Control, Util) => {
  "use strict";

  /**
   * What the control has to do, given what it knows.
   *
   * @param {object}  state
   * @param {boolean} state.supported  the browser has navigator.wakeLock
   * @param {boolean} state.active     the property `active`
   * @param {boolean} state.visible    the page is visible
   * @param {boolean} state.held       a lock is held right now
   * @param {boolean} state.pending    a request is on its way
   * @returns {"request"|"release"|"none"}
   */
  function next({ supported, active, visible, held, pending }) {
    if (!supported) return "none";
    if (!active) return held ? "release" : "none";
    // a hidden page cannot hold a lock - the browser took it, or will refuse
    if (!visible) return "none";
    return held || pending ? "none" : "request";
  }

  const WakeLock = Control.extend("z2ui5_cci.cc.WakeLock", {
    metadata: {
      properties: {
        // false releases the lock and asks for none
        active: { type: "boolean", defaultValue: true },
        // written back: active | released | unsupported | denied
        status: { type: "string", defaultValue: "released" },
      },
      events: {
        change: {
          parameters: {
            status: { type: "string" },
          },
        },
      },
    },

    _supported() {
      return typeof navigator !== "undefined" && !!navigator.wakeLock && !!navigator.wakeLock.request;
    },

    _setStatus(status) {
      if (this.getStatus() === status) return;
      // suppressInvalidate: the control renders nothing that depends on it
      this.setProperty("status", status, true);
      this.fireChange({ status });
    },

    // One place decides, every trigger calls it: the first rendering, a
    // change of `active`, the page coming back into view, a lock the browser
    // released on its own.
    _sync() {
      if (Util.isDestroyed(this)) return;
      if (!this._supported()) {
        this._setStatus("unsupported");
        return;
      }

      // switched off is `released`, whatever the browser said before
      if (!this.getActive()) {
        this._release();
        this._setStatus("released");
        return;
      }

      const action = next({
        supported: true,
        active: this.getActive(),
        visible: document.visibilityState === "visible",
        held: !!this._sentinel,
        pending: !!this._pending,
      });

      if (action === "request") {
        this._request();
      } else if (!this._sentinel && !this._pending && this.getStatus() !== "denied") {
        // the page is hidden: the browser took the lock
        this._setStatus("released");
      }
    },

    _request() {
      this._pending = true;
      navigator.wakeLock
        .request("screen")
        .then((sentinel) => {
          this._pending = false;
          // switched off or destroyed while the browser was thinking
          if (Util.isDestroyed(this) || !this.getActive()) {
            sentinel.release().catch(() => {});
            return;
          }
          this._sentinel = sentinel;
          // the browser releases it whenever the page is hidden
          sentinel.addEventListener("release", () => {
            if (this._sentinel === sentinel) this._sentinel = null;
            if (!Util.isDestroyed(this)) this._setStatus("released");
          });
          this._setStatus("active");
        })
        .catch((error) => {
          this._pending = false;
          if (Util.isDestroyed(this)) return;
          // NotAllowedError: battery saver, a policy, a page that is hidden
          Util.logError("WakeLock: the browser refused the screen wake lock", error);
          this._setStatus("denied");
        });
    },

    _release() {
      const sentinel = this._sentinel;
      this._sentinel = null;
      if (sentinel) sentinel.release().catch(() => {});
    },

    setActive(value) {
      this.setProperty("active", value, true);
      if (this.getDomRef()) this._sync();
      return this;
    },

    onAfterRendering() {
      if (!this._onVisibility) {
        this._onVisibility = () => this._sync();
        document.addEventListener("visibilitychange", this._onVisibility);
      }
      this._sync();
    },

    exit() {
      if (this._onVisibility) {
        document.removeEventListener("visibilitychange", this._onVisibility);
      }
      this._onVisibility = null;
      this._release();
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

  WakeLock.next = next;
  return WakeLock;
});
