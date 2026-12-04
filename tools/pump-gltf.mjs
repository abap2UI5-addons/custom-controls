// The model of the ModelViewer demo (z2ui5_cl_cci_sample_44): a small
// centrifugal pump as glTF 2.0 - a base frame, a motor with its feet, a
// coupling, the bracket, the impeller and its housing, a suction and a discharge pipe
// with their flanges - each a node of its own with a name, so that the parts
// table can colour, hide and pick them.
//
// Two meshes carry all of it, a box and a cylinder of size 1, placed and
// stretched by the nodes; their buffer travels inside the JSON as a data URI.
// About 5 KB of text, which the demo holds as string literals:
//
//   node tools/pump-gltf.mjs          prints the ABAP statements to paste
//
// tools/model-viewer.test.mjs holds the demo's literals to what pumpGltf( )
// returns, and the browser check loads it with GLTFLoader.
import { fileURLToPath } from "node:url";

const SEGMENTS = 16;

// a box of size 1 around the origin: four corners per face, face normals
function box() {
  const faces = [
    [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
    [[-1, 0, 0], [0, 0, 1], [0, 1, 0]],
    [[0, 1, 0], [0, 0, 1], [1, 0, 0]],
    [[0, -1, 0], [1, 0, 0], [0, 0, 1]],
    [[0, 0, 1], [1, 0, 0], [0, 1, 0]],
    [[0, 0, -1], [0, 1, 0], [1, 0, 0]],
  ];
  const position = [];
  const normal = [];
  const index = [];
  faces.forEach(([n, u, v]) => {
    const first = position.length / 3;
    [
      [-1, -1],
      [1, -1],
      [1, 1],
      [-1, 1],
    ].forEach(([a, b]) => {
      for (let k = 0; k < 3; k += 1) position.push((n[k] + a * u[k] + b * v[k]) / 2);
      normal.push(...n);
    });
    index.push(first, first + 1, first + 2, first, first + 2, first + 3);
  });
  return { position, normal, index };
}

// a cylinder of radius 1 and height 1 around the origin, its axis Y: a
// smooth side and two flat caps, counter-clockwise seen from outside
function cylinder() {
  const position = [];
  const normal = [];
  const index = [];
  const angle = (i) => (2 * Math.PI * i) / SEGMENTS;
  for (let i = 0; i < SEGMENTS; i += 1) {
    const c = Math.cos(angle(i));
    const s = Math.sin(angle(i));
    position.push(c, -0.5, s, c, 0.5, s);
    normal.push(c, 0, s, c, 0, s);
  }
  for (let i = 0; i < SEGMENTS; i += 1) {
    const j = (i + 1) % SEGMENTS;
    index.push(2 * i, 2 * i + 1, 2 * j, 2 * i + 1, 2 * j + 1, 2 * j);
  }
  [0.5, -0.5].forEach((y) => {
    const centre = position.length / 3;
    position.push(0, y, 0);
    normal.push(0, Math.sign(y), 0);
    for (let i = 0; i < SEGMENTS; i += 1) {
      position.push(Math.cos(angle(i)), y, Math.sin(angle(i)));
      normal.push(0, Math.sign(y), 0);
    }
    for (let i = 0; i < SEGMENTS; i += 1) {
      const a = centre + 1 + i;
      const b = centre + 1 + ((i + 1) % SEGMENTS);
      index.push(...(y > 0 ? [centre, b, a] : [centre, a, b]));
    }
  });
  return { position, normal, index };
}

const round = (value) => Math.round(value * 1e4) / 1e4;

// the axis of a cylinder along X: turned about Z by -90 degrees
const ALONG_X = [0, 0, -0.7071068, 0.7071068];

/** The pump as the text of a .gltf. */
export function pumpGltf() {
  const shapes = [box(), cylinder()];
  const chunks = [];
  const bufferViews = [];
  const accessors = [];
  let offset = 0;
  const add = (bytes, target) => {
    chunks.push(bytes);
    bufferViews.push({ buffer: 0, byteOffset: offset, byteLength: bytes.length, target });
    offset += bytes.length;
    // every view starts on a multiple of 4
    const pad = (4 - (offset % 4)) % 4;
    if (pad) {
      chunks.push(Buffer.alloc(pad));
      offset += pad;
    }
    return bufferViews.length - 1;
  };
  const shapeAccessors = shapes.map((shape) => {
    const vec3 = (values, withBounds) => {
      const bytes = Buffer.from(new Float32Array(values).buffer);
      const accessor = { bufferView: add(bytes, 34962), componentType: 5126, count: values.length / 3, type: "VEC3" };
      if (withBounds) {
        accessor.min = [0, 1, 2].map((k) => Math.min(...values.filter((_, i) => i % 3 === k)));
        accessor.max = [0, 1, 2].map((k) => Math.max(...values.filter((_, i) => i % 3 === k)));
      }
      accessors.push(accessor);
      return accessors.length - 1;
    };
    const POSITION = vec3(shape.position, true);
    const NORMAL = vec3(shape.normal, false);
    accessors.push({
      bufferView: add(Buffer.from(new Uint16Array(shape.index).buffer), 34963),
      componentType: 5123,
      count: shape.index.length,
      type: "SCALAR",
    });
    return { attributes: { POSITION, NORMAL }, indices: accessors.length - 1 };
  });

  const material = (name, rgb, metallicFactor, roughnessFactor) => ({
    name,
    pbrMetallicRoughness: { baseColorFactor: [...rgb, 1], metallicFactor, roughnessFactor },
  });
  const materials = [
    material("Frame", [0.16, 0.17, 0.19], 0.4, 0.6),
    material("Motor", [0.04, 0.22, 0.55], 0.3, 0.45),
    material("Cast", [0.5, 0.52, 0.55], 0.6, 0.5),
    material("Steel", [0.72, 0.73, 0.75], 0.9, 0.3),
    material("Guard", [0.95, 0.55, 0.04], 0.1, 0.5),
    material("Bronze", [0.7, 0.45, 0.2], 0.8, 0.35),
  ];
  // a mesh per shape and material - the same accessors, another colour
  const meshes = [
    ["Box_Frame", 0, 0],
    ["Box_Cast", 0, 2],
    ["Cylinder_Motor", 1, 1],
    ["Cylinder_Cast", 1, 2],
    ["Cylinder_Steel", 1, 3],
    ["Cylinder_Guard", 1, 4],
    ["Cylinder_Bronze", 1, 5],
  ].map(([name, shape, materialIndex]) => ({ name, primitives: [{ ...shapeAccessors[shape], material: materialIndex }] }));
  const mesh = (name) => meshes.findIndex((entry) => entry.name === name);

  const nodes = [];
  const node = (name, extra) => {
    nodes.push({ name, ...extra });
    return nodes.length - 1;
  };
  // a part: a mesh at a place, stretched (and a cylinder turned along X)
  const part = (name, meshName, translation, scale, alongX) =>
    node(name, {
      mesh: mesh(meshName),
      ...(alongX ? { rotation: ALONG_X } : {}),
      scale: scale.map(round),
      translation: translation.map(round),
    });

  // metres: the motor on the left, the pump on the right, the shaft along X
  // at a height of 0.33
  const base = part("Base", "Box_Frame", [0, 0.04, 0], [1.2, 0.08, 0.5]);
  const motor = part("Motor", "Cylinder_Motor", [-0.25, 0.33, 0], [0.18, 0.5, 0.18], true);
  const feet = part("Motor_Feet", "Box_Frame", [-0.25, 0.115, 0], [0.4, 0.07, 0.3]);
  const coupling = part("Coupling", "Cylinder_Guard", [0.105, 0.33, 0], [0.075, 0.21, 0.075], true);
  const bracket = part("Pump_Bracket", "Box_Cast", [0.3, 0.145, 0], [0.2, 0.13, 0.25]);
  // inside the housing: seen when the housing is see-through or hidden
  const impeller = part("Impeller", "Cylinder_Bronze", [0.3, 0.33, 0], [0.15, 0.05, 0.15], true);
  const housing = part("Impeller_Housing", "Cylinder_Cast", [0.3, 0.33, 0], [0.2, 0.18, 0.2], true);
  const suction = part("Suction_Pipe", "Cylinder_Steel", [0.455, 0.33, 0], [0.06, 0.13, 0.06], true);
  const suctionFlange = part("Suction_Flange", "Cylinder_Steel", [0.535, 0.33, 0], [0.11, 0.03, 0.11], true);
  const discharge = part("Discharge_Pipe", "Cylinder_Steel", [0.3, 0.595, 0], [0.055, 0.13, 0.055]);
  const dischargeFlange = part("Discharge_Flange", "Cylinder_Steel", [0.3, 0.675, 0], [0.1, 0.03, 0.1]);
  const motorUnit = node("Motor_Unit", { children: [motor, feet] });
  const pumpUnit = node("Pump_Unit", { children: [bracket, impeller, housing, suction, suctionFlange, discharge, dischargeFlange] });
  const root = node("Pump", { children: [base, motorUnit, coupling, pumpUnit] });

  const buffer = Buffer.concat(chunks);
  const gltf = {
    asset: { version: "2.0", generator: "custom-controls tools/pump-gltf.mjs" },
    scene: 0,
    scenes: [{ nodes: [root] }],
    nodes,
    meshes,
    materials,
    accessors,
    bufferViews,
    buffers: [{ byteLength: buffer.length, uri: `data:application/octet-stream;base64,${buffer.toString("base64")}` }],
  };
  return JSON.stringify(gltf);
}

/**
 * The text as ABAP statements that append it to `variable`: literals of
 * `width` characters, `per` of them in a statement - a method of the demo
 * keeps to 50 statements (abaplint), a literal to 200 characters.
 */
export function abapStatements(text, variable = "result", width = 100, per = 3) {
  const pieces = [];
  for (let i = 0; i < text.length; i += width) pieces.push(`\`${text.slice(i, i + width).replace(/`/g, "``")}\``);
  const lines = [];
  const lead = `    ${variable} = ${variable} && `;
  for (let i = 0; i < pieces.length; i += per) {
    const group = pieces.slice(i, i + per);
    group.forEach((piece, k) => {
      const end = k === group.length - 1 ? "." : "";
      lines.push(k === 0 ? `${lead}${piece}${end}` : `${" ".repeat(lead.length - 3)}&& ${piece}${end}`);
    });
  }
  return lines.join("\n");
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  console.log(abapStatements(pumpGltf()));
}
