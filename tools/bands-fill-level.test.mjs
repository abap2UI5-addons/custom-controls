// Tests for z2ui5_cci.cc.Bands - the rules of z2ui5_cl_cci_band in the
// browser - and for the FillLevel that is coloured by them.
//
// The band cases are the ones of the ABAP Unit tests of z2ui5_cl_cci_band
// (src/z2ui5_cl_cci_band.clas.testclasses.abap): a FillLevel coloured in the
// browser has to agree with an ObjectStatus coloured in ABAP next to it.
import assert from "node:assert/strict";
import test from "node:test";
import { loadModule } from "./cc-module.mjs";

const Bands = loadModule("Bands");
const FillLevelMath = loadModule("FillLevelMath");
const FillLevel = loadModule("FillLevel");

test("Bands: state( ) - a value equal to a threshold is on the good side", () => {
  assert.equal(Bands.state(50, 70, 90), "Success");
  assert.equal(Bands.state(70, 70, 90), "Success");
  assert.equal(Bands.state(71, 70, 90), "Warning");
  assert.equal(Bands.state(90, 70, 90), "Warning");
  assert.equal(Bands.state(91, 70, 90), "Error");
});

test("Bands: state( ) with lowIsBad - below the thresholds", () => {
  assert.equal(Bands.state(5, 20, 10, true), "Error");
  assert.equal(Bands.state(10, 20, 10, true), "Warning");
  assert.equal(Bands.state(20, 20, 10, true), "Success");
});

test("Bands: stateByBands( ) - the first band, ascending, above the last `above`", () => {
  const bands = [
    { UPTO: "100", STATE: "Success" },
    { UPTO: 10, STATE: "Warning" },
  ];
  assert.equal(Bands.stateByBands(0, bands), "Warning");
  assert.equal(Bands.stateByBands(10, bands), "Warning");
  assert.equal(Bands.stateByBands(10.5, bands), "Success");
  assert.equal(Bands.stateByBands(100, bands), "Success");
  assert.equal(Bands.stateByBands(101, bands), "Error");
  assert.equal(Bands.stateByBands(101, bands, "Information"), "Information");
  assert.equal(Bands.stateByBands(5, []), "Error");
});

test("Bands: resolve( ) - a state wins, then the bands, then both thresholds", () => {
  const bands = [{ UPTO: 50, STATE: "Success" }];
  assert.equal(Bands.resolve(80, { state: "Information", bands }), "Information");
  assert.equal(Bands.resolve(40, { bands, warning: "10", error: "20" }), "Success");
  assert.equal(Bands.resolve(15, { warning: "10", error: "20" }), "Warning");
  assert.equal(Bands.resolve(0, { warning: "0", error: "" }), "");
  assert.equal(Bands.resolve(0, { warning: "10", error: "0", lowIsBad: true }), "Warning");
});

test("FillLevelMath: the share is clamped, the percentage is not", () => {
  assert.deepEqual(FillLevelMath.share(30, 60), { share: 0.5, percent: 50 });
  assert.deepEqual(FillLevelMath.share(120, 100), { share: 1, percent: 120 });
  assert.deepEqual(FillLevelMath.share(-5, 100), { share: 0, percent: -5 });
  assert.equal(FillLevelMath.share(50, 0).percent, 50, "a max of 0 counts as 100");
});

test("FillLevelMath: a rack of four at 60 % is two full shelves and one at 40 %", () => {
  const rack = FillLevelMath.shape("rack", 4);
  assert.equal(rack.shelves.length, 4);
  assert.ok(rack.shelves[0].floor > rack.shelves[1].floor, "bottom first");
  assert.deepEqual(FillLevelMath.rackFill(0.6, rack.shelves).map((level) => level.part), [1, 1, 0.4, 0]);
  assert.equal(FillLevelMath.shape("rack", 99).shelves.length, 12);
  assert.equal(FillLevelMath.shape("unknown").kind, "silo");
  assert.equal(FillLevelMath.contentHeight(0.5, FillLevelMath.shape("tank")), 65);
});

test("FillLevel: the state follows the band rules on the percentage", () => {
  const props = {
    value: 45,
    max: 50,
    state: "",
    bands: [{ UPTO: 10, STATE: "Warning" }, { UPTO: 85, STATE: "Success" }],
    above: "Error",
    warning: "",
    error: "",
    lowIsBad: false,
  };
  const control = {
    ...FillLevel,
    ...Object.fromEntries(
      Object.keys(props).map((key) => [`get${key[0].toUpperCase()}${key.slice(1)}`, () => props[key]]),
    ),
  };
  // 45 of 50 is 90 % - above the last band
  assert.equal(control._state(), "Error");
  props.value = 20;
  assert.equal(control._state(), "Success");
  props.bands = [];
  props.warning = "50";
  props.error = "25";
  props.lowIsBad = true;
  assert.equal(control._state(), "Warning");
});
