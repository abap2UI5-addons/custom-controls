// Node's `zlib` for the bundle - the four synchronous calls open-abap's
// cl_abap_gzip makes (the PDF writer compresses every content stream through
// it), answered by pako. Each returns a Buffer, as Node does.
import {Buffer} from "buffer";
import * as pako from "pako";

export const constants = {Z_SYNC_FLUSH: 2};

const level = (options) => {
  const value = Number(options?.level);
  return Number.isInteger(value) && value >= 0 && value <= 9 ? value : 6;
};

export const deflateRawSync = (data, options) => Buffer.from(pako.deflateRaw(data, {level: level(options)}));
export const inflateRawSync = (data) => Buffer.from(pako.inflateRaw(data));
export const gzipSync = (data, options) => Buffer.from(pako.gzip(data, {level: level(options)}));
export const gunzipSync = (data) => Buffer.from(pako.ungzip(data));
