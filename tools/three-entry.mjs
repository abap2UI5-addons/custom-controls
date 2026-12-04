// What the controls z2ui5_cci.cc.Hall3D and z2ui5_cci.cc.ModelViewer need of
// three.js (https://threejs.org, MIT): a renderer, a camera, a few geometries
// and materials, the picking, the orbit camera from three's examples - and,
// for ModelViewer, the loaders of glTF 2.0, STL and OBJ and the room that
// lights a metallic material.
//
// three is published as ES modules, and its one-file builds are ES modules
// too, not a file a script tag can load. tools/vendor.mjs bundles this entry
// with esbuild into lib/three.js (tools/libs.json, kind "bundle"), which sets
// the global the entry is named after there. Named imports only, so esbuild
// leaves out what neither control draws - the other loaders, the
// post-processing, the node materials and the WebGPU renderer.
//
// One bundle for both controls, not one each: the loaders add about 86 KB to
// the 580 KB of the hall's three.js, a second bundle would carry three's core
// a second time (660 KB) - see the _comment of the entry in tools/libs.json.
// No DRACOLoader, KTX2Loader or MeshoptDecoder: they decode in a worker or in
// WebAssembly fetched from elsewhere; ModelViewer reports a model that needs
// them as an error.
export {
  AmbientLight,
  Box3,
  BoxGeometry,
  BufferGeometry,
  CanvasTexture,
  Color,
  CylinderGeometry,
  DirectionalLight,
  DynamicDrawUsage,
  EdgesGeometry,
  Float32BufferAttribute,
  GridHelper,
  Group,
  HemisphereLight,
  InstancedMesh,
  LineBasicMaterial,
  LineSegments,
  Matrix4,
  Mesh,
  MeshBasicMaterial,
  MeshLambertMaterial,
  MeshStandardMaterial,
  Object3D,
  PerspectiveCamera,
  PlaneGeometry,
  PMREMGenerator,
  Raycaster,
  Scene,
  ShadowMaterial,
  SRGBColorSpace,
  Sprite,
  SpriteMaterial,
  Texture,
  Vector2,
  Vector3,
  WebGLRenderer,
} from "three";
export { OrbitControls } from "three/examples/jsm/controls/OrbitControls.js";
export { RoomEnvironment } from "three/examples/jsm/environments/RoomEnvironment.js";
export { GLTFLoader } from "three/examples/jsm/loaders/GLTFLoader.js";
export { OBJLoader } from "three/examples/jsm/loaders/OBJLoader.js";
export { STLLoader } from "three/examples/jsm/loaders/STLLoader.js";
