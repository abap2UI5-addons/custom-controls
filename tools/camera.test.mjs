// Tests for the camera question of z2ui5_cci.cc.Util - what decides whether
// ScanInput draws its camera icon and BarcodeScanner its button: the answer
// of enumerateDevices, once per page, again when the devices change.
//
// What this cannot cover: what the browser of a real handheld reports.
import assert from "node:assert/strict";
import test from "node:test";
import { loadUtil } from "./util-module.mjs";

const devices = (list) => ({ mediaDevices: { enumerateDevices: () => Promise.resolve(list) } });
const settle = () => new Promise((resolve) => setTimeout(resolve, 0));

function withNavigator(nav, fn) {
  const before = Object.getOwnPropertyDescriptor(globalThis, "navigator");
  Object.defineProperty(globalThis, "navigator", { value: nav, configurable: true, writable: true });
  return Promise.resolve(fn()).finally(() => {
    if (before) Object.defineProperty(globalThis, "navigator", before);
    else delete globalThis.navigator;
  });
}

test("Util: a camera is a videoinput the browser reports", async () => {
  const { cameraProbe } = loadUtil();
  assert.equal(await cameraProbe(devices([{ kind: "videoinput" }])), true);
  assert.equal(await cameraProbe(devices([{ kind: "audioinput" }, { kind: "audiooutput" }])), false);
  assert.equal(await cameraProbe(devices([])), false);
  // no https: no mediaDevices at all
  assert.equal(await cameraProbe({}), false);
  assert.equal(await cameraProbe(null), false);
  // a browser that refuses or throws
  assert.equal(await cameraProbe({ mediaDevices: { enumerateDevices: () => Promise.reject(new Error("x")) } }), false);
  const throwing = {
    mediaDevices: {
      enumerateDevices() {
        throw new Error("x");
      },
    },
  };
  assert.equal(await cameraProbe(throwing), false);
});

test("Util: unknown while asked, then told to every watcher, asked once", async () => {
  let asked = 0;
  const nav = {
    mediaDevices: {
      enumerateDevices: () => {
        asked += 1;
        return Promise.resolve([{ kind: "videoinput" }]);
      },
    },
  };
  await withNavigator(nav, async () => {
    const Util = loadUtil();
    const told = [];
    Util.watchCamera((has) => told.push(["a", has]));
    Util.watchCamera((has) => told.push(["b", has]));
    assert.equal(Util.hasCamera(), null);
    await settle();
    assert.equal(Util.hasCamera(), true);
    assert.deepEqual(told, [["a", true], ["b", true]]);
    assert.equal(asked, 1);
  });
});

test("Util: a camera plugged out is told, an unwatched control is not", async () => {
  let list = [{ kind: "videoinput" }];
  let onChange;
  const nav = {
    mediaDevices: {
      enumerateDevices: () => Promise.resolve(list),
      addEventListener: (type, fn) => {
        if (type === "devicechange") onChange = fn;
      },
    },
  };
  await withNavigator(nav, async () => {
    const Util = loadUtil();
    const told = [];
    const gone = () => told.push("gone");
    Util.watchCamera((has) => told.push(has));
    Util.watchCamera(gone);
    await settle();
    Util.unwatchCamera(gone);
    list = [];
    onChange();
    // the old answer stays until the new one is there
    assert.equal(Util.hasCamera(), true);
    await settle();
    assert.equal(Util.hasCamera(), false);
    assert.deepEqual(told, [true, "gone", false]);
  });
});
