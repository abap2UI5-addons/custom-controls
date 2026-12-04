// z2ui5_cci.cc.ModelViewer - a 3D model of a product or a spare part, turned,
// zoomed and clicked in the browser, with three.js.
//
// The model is a glTF 2.0 (a .glb, or a .gltf with its buffers and images as
// data URIs), an STL (binary or ASCII) or an OBJ, handed over as a data URL,
// as base64 or the text of the file with `format`, or as a URL of the same
// origin (ModelViewerMath.source). The camera shows the whole model, the user
// turns it with a drag, zooms with the wheel and pans with the right button
// (two fingers on a touch screen); the button in the corner brings the
// camera back, and so does a raised `resetTrigger`.
//
// The parts of the model are its named nodes - in a glTF the nodes, in an
// OBJ its objects and groups, in an ASCII STL its solids. `partNames` is
// written with their names once the model is loaded, so that ABAP knows
// them, and `parts` names them back: a row colours a part by COLOR or STATE,
// hides it (HIDDEN) or makes it see-through (OPACITY), and LABEL is what the
// tooltip says. A row of a node styles every mesh below it. A click on a part
// writes its name into `selectedPart`, outlines it in the colour of the
// selection and raises `partPress` with name and label.
//
// Offline and inside a strict Content-Security-Policy: nothing here fetches
// what is in the value. A data URL is decoded in JavaScript, the buffers and
// images of a glTF that come as data URIs or inside a GLB too - three's
// GLTFLoader would fetch a data: URI (connect-src data:) and an image of a
// GLB from a blob: URL it creates (connect-src blob:, img-src blob: in older
// browsers). The plugin below hands the loader the bytes instead, and an
// image becomes a texture with createImageBitmap( ) of the bytes, which
// requests nothing. Only a URL value - and what a .gltf from a URL refers
// to - is fetched, from the origin of the page (connect-src 'self').
//
// three.js is lib/three.js of this repository, the bundle Hall3D loads too:
// the classes both controls need, OrbitControls and the loaders of glTF, STL
// and OBJ, bundled by esbuild (tools/three-entry.mjs) and loaded on first
// use. No Draco, meshopt or KTX2 decoder: a model that needs one is reported
// as an error. Without WebGL 2 the control says so in words instead of
// drawing. The scene is drawn when something changed and not in a loop -
// except while it turns by itself (`autoRotate`).
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/ModelViewerMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, M, ThemeColor) => {
    "use strict";

    const FOV = 40;
    // a pointer that moved less than this was a click, not a turn
    const CLICK_PX = 5;
    // what an STL is painted with, which has no colour of its own
    const PLAIN = "#b8bec6";

    const hasWebGL2 = () => {
      try {
        const canvas = document.createElement("canvas");
        return Boolean(window.WebGL2RenderingContext && canvas.getContext("webgl2"));
      } catch (e) {
        return false;
      }
    };

    const materialsOf = (mesh) => (Array.isArray(mesh.material) ? mesh.material : mesh.material ? [mesh.material] : []);

    // an ArrayBuffer of exactly these bytes
    const bufferOf = (bytes) => bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);

    return Control.extend("z2ui5_cci.cc.ModelViewer", {
      metadata: {
        properties: {
          // the model: a data URL, base64 or the text of the file, or a URL
          // of the same origin
          value: { type: "string", defaultValue: "" },
          // glb, gltf, stl or obj; empty: from the data URL, the URL or the
          // bytes
          format: { type: "string", defaultValue: "" },
          // [{ NAME, COLOR, STATE, HIDDEN, OPACITY, LABEL }]
          parts: { type: "object[]", defaultValue: [] },
          // the name of the selected part; bind two-way
          selectedPart: { type: "string", defaultValue: "" },
          // [{ NAME, PARENT }] - written by the control once the model is
          // loaded; bind it to read the names, never to set them
          partNames: { type: "object[]", defaultValue: [] },
          // Y or Z: the axis that is up in the file; empty: Z for an STL,
          // Y otherwise
          upAxis: { type: "string", defaultValue: "" },
          autoRotate: { type: "boolean", defaultValue: false },
          showGrid: { type: "boolean", defaultValue: false },
          showShadow: { type: "boolean", defaultValue: true },
          showControls: { type: "boolean", defaultValue: true },
          // raise it to bring the camera back; 0 never does
          // (Util.triggerFired)
          resetTrigger: { type: "int", defaultValue: 0 },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "500px" },
          libUrl: { type: "string", defaultValue: LibUrls.three },
        },
        events: {
          partPress: { parameters: { name: { type: "string" }, label: { type: "string" } } },
          // after a model was loaded (parts: how many names partNames has)
          // or could not be (error: why)
          load: { parameters: { parts: { type: "int" }, error: { type: "string" } } },
        },
      },

      _stage() {
        return document.getElementById(`${this.getId()}-stage`);
      },

      _colour(value) {
        return new this._T.Color(ThemeColor.resolve(value, this.getDomRef()) || "#888888");
      },

      // ------------------------------------------------------------------
      // the scene
      // ------------------------------------------------------------------

      _create(stage) {
        stage.textContent = "";
        const T = window.z2ui5CciThree;
        this._T = T;
        if (!hasWebGL2()) {
          this._fallback(stage);
          return;
        }
        try {
          this._renderer = new T.WebGLRenderer({ antialias: true });
        } catch (e) {
          Util.logError("ModelViewer: WebGL is not available", e);
          this._renderer = null;
          this._fallback(stage);
          return;
        }
        const renderer = this._renderer;
        renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
        renderer.setSize(stage.clientWidth || 1, stage.clientHeight || 1);
        renderer.shadowMap.enabled = true;
        renderer.domElement.style.display = "block";
        renderer.domElement.style.touchAction = "none";
        stage.appendChild(renderer.domElement);

        this._scene = new T.Scene();
        this._scene.background = this._colour(ThemeColor.base("background"));
        // a room around the model that a metallic surface reflects - a glTF
        // material is metallic unless it says otherwise, and black without
        // anything to reflect
        const pmrem = new T.PMREMGenerator(renderer);
        const room = new T.RoomEnvironment();
        this._environment = pmrem.fromScene(room, 0.04).texture;
        room.dispose();
        pmrem.dispose();
        this._scene.environment = this._environment;
        this._scene.environmentIntensity = 0.6;
        this._camera = new T.PerspectiveCamera(FOV, (stage.clientWidth || 1) / (stage.clientHeight || 1), 0.01, 1000);
        this._scene.add(new T.AmbientLight(0xffffff, 0.6));
        this._sun = new T.DirectionalLight(0xffffff, 1.8);
        this._sun.castShadow = true;
        this._sun.shadow.mapSize.set(1024, 1024);
        this._sun.shadow.bias = -0.0005;
        this._scene.add(this._sun, this._sun.target);

        this._controls = new T.OrbitControls(this._camera, renderer.domElement);
        this._controls.autoRotate = this.getAutoRotate();
        this._controls.addEventListener("change", () => this._requestRender());

        this._content = new T.Group();
        this._scene.add(this._content);
        this._raycaster = new T.Raycaster();
        this._pointer = new T.Vector2();

        const canvas = renderer.domElement;
        canvas.addEventListener("pointerdown", (e) => {
          this._down = { x: e.clientX, y: e.clientY };
        });
        canvas.addEventListener("pointerup", (e) => {
          const down = this._down;
          this._down = null;
          if (!down || Math.hypot(e.clientX - down.x, e.clientY - down.y) > CLICK_PX) return;
          this._click(e);
        });
        canvas.addEventListener("pointermove", (e) => this._hoverAt(e));
        canvas.addEventListener("pointerleave", () => this._hover("", null));

        // a re-rendering of the control keeps the model it had: three's
        // objects outlive the renderer, the new one uploads them again
        if (this._model && this._loadedKey === this._key()) this._show(this._model);
        else this._load();
        this._loop();
      },

      _fallback(stage) {
        this._note(
          stage,
          "The 3D view of the model needs WebGL 2, which this browser or device does not offer " +
            "(or has switched off). Show a picture or a parts list instead.",
          "Warning",
        );
        // nothing to reset
        const button = this.getDomRef() && this.getDomRef().querySelector("button[data-action]");
        if (button) button.style.display = "none";
        this._noWebGL = true;
      },

      // a note on top of the stage - no WebGL, or why the model is not there
      _note(stage, message, state) {
        const note = document.createElement("div");
        note.setAttribute("role", state === "Error" ? "alert" : "note");
        note.setAttribute("data-note", state);
        note.style.position = "absolute";
        note.style.left = "1rem";
        note.style.right = "1rem";
        note.style.top = "1rem";
        note.style.padding = "0.75rem 1rem";
        note.style.borderLeft = `0.25rem solid ${ThemeColor.state(state)}`;
        note.style.background = ThemeColor.base("surface");
        note.style.color = ThemeColor.base("text");
        note.textContent = message;
        stage.appendChild(note);
        return note;
      },

      _clearNote() {
        const stage = this._stage();
        const note = stage && stage.querySelector("[data-note='Error']");
        if (note) note.remove();
      },

      // ------------------------------------------------------------------
      // loading
      // ------------------------------------------------------------------

      // what the loaded model was made of; another key is another model
      _key() {
        return `${this.getFormat()}|${this.getUpAxis()}|${this.getValue()}`;
      },

      _load() {
        if (!this._renderer) return;
        this._token = (this._token || 0) + 1;
        const token = this._token;
        this._clearNote();
        this._remove();
        const key = this._key();
        const src = M.source(this.getValue(), this.getFormat());
        if (src.kind === "none") {
          this._loadedKey = key;
          this.setProperty("partNames", [], true);
          this._requestRender();
          return;
        }
        let pending;
        if (src.kind === "error") pending = Promise.reject(new Error(src.message));
        else if (src.kind === "url") pending = this._fetch(src);
        else pending = this._parse(src.bytes, src.format, "");
        pending
          .then((model) => {
            if (Util.isDestroyed(this) || token !== this._token || !this._renderer) {
              this._disposeModel(model);
              return;
            }
            this._loadedKey = key;
            this._model = model;
            this._show(model);
            const names = this.getPartNames();
            this.fireLoad({ parts: names.length, error: "" });
          })
          .catch((e) => {
            if (Util.isDestroyed(this) || token !== this._token) return;
            const message = (e && e.message) || String(e);
            Util.logError("ModelViewer: the model cannot be shown", e);
            const stage = this._stage();
            if (stage) this._note(stage, `The model cannot be shown: ${message}`, "Error");
            this._loadedKey = key;
            this.setProperty("partNames", [], true);
            this.fireLoad({ parts: 0, error: message });
          });
      },

      // a URL of the page's origin, fetched here; a .gltf there may refer to
      // more files next to it, which GLTFLoader fetches from the same place
      _fetch(src) {
        if (!M.sameOrigin(src.url, window.location.href)) {
          return Promise.reject(new Error(`${src.url} is not of the origin of this page - pass the model as data instead`));
        }
        const url = new URL(src.url, window.location.href).href;
        return window
          .fetch(url, { credentials: "same-origin" })
          .then((response) => {
            if (!response.ok) throw new Error(`${src.url} answered ${response.status}`);
            return response.arrayBuffer();
          })
          .then((buffer) => {
            const bytes = new Uint8Array(buffer);
            const format = M.formatOf(this.getFormat()) || src.format || M.sniff(bytes);
            if (!format) throw new Error("the format of the model is not known - set format to glb, gltf, stl or obj");
            return this._parse(bytes, format, url.replace(/[^/]*([?#].*)?$/, ""));
          });
      },

      // the bytes as a three.js object whose children are the model's parts,
      // marked with its format
      _parse(bytes, format, path) {
        return this._parseFormat(bytes, format, path).then((model) => {
          model.userData.z2ui5Format = format;
          return model;
        });
      },

      _parseFormat(bytes, format, path) {
        const T = this._T;
        if (format === "glb" || format === "gltf") {
          const read = M.gltfJson(bytes);
          if (read.error) return Promise.reject(new Error(read.error));
          const problems = M.gltfProblems(read.json, Boolean(path));
          if (problems.length) return Promise.reject(new Error(problems.join("; ")));
          return new Promise((resolve, reject) => {
            const loader = new T.GLTFLoader();
            loader.register((parser) => this._inlineData(parser));
            const data = M.sniff(bytes) === "glb" ? bufferOf(bytes) : read.json;
            try {
              loader.parse(data, path, (gltf) => resolve(gltf.scene), reject);
            } catch (e) {
              reject(e);
            }
          });
        }
        try {
          if (format === "stl") return Promise.resolve(this._stl(new T.STLLoader().parse(bufferOf(bytes))));
          if (format === "obj") return Promise.resolve(new T.OBJLoader().parse(new TextDecoder().decode(bytes)));
        } catch (e) {
          return Promise.reject(e);
        }
        return Promise.reject(new Error(`unknown format "${format}"`));
      },

      // An STL is one geometry. The solids of an ASCII STL are groups of it,
      // which become meshes of their own here - parts with a name.
      _stl(geometry) {
        const T = this._T;
        const model = new T.Group();
        const material = () =>
          new T.MeshStandardMaterial({
            color: geometry.hasColors ? 0xffffff : PLAIN,
            vertexColors: Boolean(geometry.hasColors),
            metalness: 0.2,
            roughness: 0.6,
          });
        const groups = geometry.groups || [];
        const names = (geometry.userData && geometry.userData.groupNames) || [];
        if (groups.length < 2 || geometry.index) {
          const mesh = new T.Mesh(geometry, material());
          mesh.name = String(names[0] || "").trim() || "model";
          model.add(mesh);
          return model;
        }
        const unique = M.uniqueNames(names.map((name, i) => String(name || "").trim() || `solid_${i + 1}`));
        groups.forEach((group, i) => {
          const part = new T.BufferGeometry();
          ["position", "normal"].forEach((attribute) => {
            const source = geometry.getAttribute(attribute);
            if (!source) return;
            const size = source.itemSize;
            part.setAttribute(attribute, new T.Float32BufferAttribute(source.array.slice(group.start * size, (group.start + group.count) * size), size));
          });
          const mesh = new T.Mesh(part, material());
          mesh.name = unique[group.materialIndex] || unique[i] || `solid_${i + 1}`;
          model.add(mesh);
        });
        geometry.dispose();
        return model;
      },

      // A plugin of GLTFLoader that hands it the bytes of a data: URI and of
      // an image inside a GLB, instead of letting it fetch them: three
      // fetches a data: URI and a blob: URL it makes of the image, which a
      // Content-Security-Policy of 'self' forbids. An image becomes a
      // texture with createImageBitmap( ) of its bytes - what three's own
      // ImageBitmapLoader does after its fetch. Anything else - a file next
      // to a .gltf from a URL, a browser whose image bitmaps three does not
      // trust (before Safari 17, Firefox 98) - takes three's own way, which
      // there is an <img> of a blob: or data: URL (img-src blob: data:).
      _inlineData(parser) {
        const T = this._T;
        const loadBuffer = parser.loadBuffer.bind(parser);
        parser.loadBuffer = (index) => {
          const uri = String(parser.json.buffers?.[index]?.uri ?? "");
          if (!/^data:/i.test(uri)) return loadBuffer(index);
          const parsed = M.dataUrl(uri);
          if (!parsed) return Promise.reject(new Error(`buffer ${index}: the data URI cannot be decoded`));
          return Promise.resolve(bufferOf(parsed.bytes));
        };
        const loadImageSource = parser.loadImageSource.bind(parser);
        parser.loadImageSource = (index, loader) => {
          const def = parser.json.images?.[index] || {};
          const inline = def.bufferView !== undefined || /^data:/i.test(String(def.uri ?? ""));
          if (!inline || (loader && loader.isKTX2Loader) || !M.imageBitmaps(window.navigator.userAgent, typeof window.createImageBitmap === "function")) {
            return loadImageSource(index, loader);
          }
          if (parser.sourceCache[index] !== undefined) return parser.sourceCache[index].then((texture) => texture.clone());
          const bytes =
            def.bufferView !== undefined
              ? parser.getDependency("bufferView", def.bufferView).then((view) => ({ bytes: new Uint8Array(view), mime: def.mimeType }))
              : Promise.resolve(M.dataUrl(def.uri)).then((parsed) => {
                  if (!parsed) throw new Error(`image ${index}: the data URI cannot be decoded`);
                  return { bytes: parsed.bytes, mime: def.mimeType || parsed.mime };
                });
          const promise = bytes
            .then((image) =>
              window.createImageBitmap(new Blob([image.bytes], { type: image.mime || "image/png" }), {
                premultiplyAlpha: "none",
                colorSpaceConversion: "none",
              }),
            )
            .then((bitmap) => {
              const texture = new T.Texture(bitmap);
              texture.needsUpdate = true;
              texture.userData.mimeType = def.mimeType || "";
              return texture;
            });
          parser.sourceCache[index] = promise;
          return promise;
        };
        return { name: "z2ui5_cci_inline_data" };
      },

      // ------------------------------------------------------------------
      // the model in the scene
      // ------------------------------------------------------------------

      // The model on the floor in the middle of the scene, its materials
      // copied per mesh - a glTF shares a material between meshes, and one
      // part's colour must not paint the others.
      _show(model) {
        const T = this._T;
        if (!this._holder) {
          this._holder = new T.Group();
          this._holder.add(model);
          // Z up in the file: turned so that it is Y, three's up
          model.rotation.x = M.upAxis(this.getUpAxis(), model.userData.z2ui5Format) === "Z" ? -Math.PI / 2 : 0;
          this._holder.updateMatrixWorld(true);
          const box = new T.Box3().setFromObject(model);
          if (!box.isEmpty()) {
            // the box is in the holder's frame, and so is the position
            const centre = box.getCenter(new T.Vector3());
            model.position.set(-centre.x, -box.min.y, -centre.z);
          }
          this._holder.updateMatrixWorld(true);
          this._box = new T.Box3().setFromObject(model);
          const meshes = [];
          const entries = [];
          model.traverse((node) => {
            if (node === model) return;
            entries.push({ name: node.name, parent: node.parent === model ? "" : node.parent.name });
            if (!node.isMesh) return;
            const chain = [];
            for (let at = node; at && at !== model; at = at.parent) chain.push(at.name);
            node.userData.z2ui5Chain = chain;
            node.userData.z2ui5Original = node.material;
            node.castShadow = true;
            node.receiveShadow = true;
            meshes.push(node);
          });
          this._meshes = meshes;
          this.setProperty("partNames", M.partNames(entries), true);
        }
        this._content.add(this._holder);
        this._applyParts();
        this._ground();
        this._resetView();
      },

      // takes the model out of the scene and throws it away
      _remove() {
        this._hovered = "";
        const tip = document.getElementById(`${this.getId()}-tip`);
        if (tip) tip.style.display = "none";
        if (this._holder && this._content) this._content.remove(this._holder);
        if (this._model) this._disposeModel(this._model);
        this._model = null;
        this._holder = null;
        this._meshes = [];
        this._box = null;
        this._loadedKey = null;
      },

      _disposeModel(model) {
        if (!model) return;
        model.traverse((node) => {
          if (node.geometry) node.geometry.dispose();
          if (!node.isMesh) return;
          const own = node.userData.z2ui5Original;
          const originals = Array.isArray(own) ? own : own ? [own] : [];
          [...materialsOf(node), ...originals].forEach((material) => {
            Object.values(material).forEach((value) => {
              if (value && value.isTexture) value.dispose();
            });
            material.dispose();
          });
        });
      },

      // the materials of every mesh anew from the model's own, then the row
      // of the parts table that styles it
      _applyParts() {
        if (!this._meshes) return;
        const map = M.parts(this.getParts());
        this._partsMap = map;
        this._meshes.forEach((mesh) => {
          const original = mesh.userData.z2ui5Original;
          const owned = materialsOf(mesh).filter((material) => material !== original && !(Array.isArray(original) && original.includes(material)));
          const row = M.styleOf(mesh.userData.z2ui5Chain, map);
          const style = (material) => {
            const copy = material.clone();
            if (row && (row.color || row.state)) {
              if (copy.color) copy.color.copy(this._colour(row.color || ThemeColor.state(row.state)));
              // a coloured part shows its colour, not the texture's
              copy.map = null;
            }
            if (row && row.opacity < 1) {
              copy.transparent = true;
              copy.opacity = row.opacity;
              copy.depthWrite = false;
            }
            copy.userData.z2ui5Emissive = copy.emissive ? copy.emissive.clone() : null;
            copy.needsUpdate = true;
            return copy;
          };
          mesh.material = Array.isArray(original) ? original.map(style) : style(original);
          owned.forEach((material) => material.dispose());
          mesh.visible = !(row && row.hidden);
          mesh.castShadow = mesh.visible && !(row && row.opacity < 1);
          mesh.userData.z2ui5Ghost = Boolean(row && row.opacity < 1);
        });
        this._highlight();
      },

      // the selected part glows in the colour of the selection, the one under
      // the pointer a little
      _highlight() {
        if (!this._meshes || !this._T) return;
        const selected = this.getSelectedPart();
        const hovered = this._hovered || "";
        const colour = this._colour(ThemeColor.base("selected"));
        this._meshes.forEach((mesh) => {
          const chain = mesh.userData.z2ui5Chain || [];
          const strength = selected && chain.includes(selected) ? 0.55 : hovered && chain.includes(hovered) ? 0.25 : 0;
          materialsOf(mesh).forEach((material) => {
            if (!material.emissive) return;
            if (strength > 0) material.emissive.copy(colour).multiplyScalar(strength);
            else if (material.userData.z2ui5Emissive) material.emissive.copy(material.userData.z2ui5Emissive);
          });
        });
        this._requestRender();
      },

      // the shadow under the model and the grid, on the floor it stands on
      _ground() {
        if (!this._renderer) return;
        const T = this._T;
        if (this._floor) {
          this._scene.remove(this._floor);
          this._floor.traverse((node) => {
            if (node.geometry) node.geometry.dispose();
            if (node.material) node.material.dispose();
          });
          this._floor = null;
        }
        const at = M.fit(this._box ? { min: this._box.min, max: this._box.max } : null, FOV, 1);
        const floor = new T.Group();
        if (this.getShowShadow()) {
          const plane = new T.Mesh(new T.PlaneGeometry(at.groundSize, at.groundSize), new T.ShadowMaterial({ opacity: 0.22 }));
          plane.rotation.x = -Math.PI / 2;
          plane.receiveShadow = true;
          floor.add(plane);
        }
        if (this.getShowGrid()) {
          const grid = new T.GridHelper(at.groundSize, 24, this._colour(ThemeColor.base("border")), this._colour(ThemeColor.base("border")));
          grid.material.transparent = true;
          grid.material.opacity = 0.5;
          grid.position.y = at.radius / 1000;
          floor.add(grid);
        }
        this._floor = floor;
        this._scene.add(floor);
        // the sun above, in front of and to the right of the model; its
        // shadow camera holds the whole model
        const r = at.radius;
        this._sun.position.set(at.center.x + r * 1.5, at.center.y + r * 4, at.center.z + r * 2.5);
        this._sun.target.position.set(at.center.x, at.center.y, at.center.z);
        const shadow = this._sun.shadow.camera;
        shadow.left = -r * 1.5;
        shadow.right = r * 1.5;
        shadow.top = r * 1.5;
        shadow.bottom = -r * 1.5;
        shadow.near = r * 0.5;
        shadow.far = r * 10;
        shadow.updateProjectionMatrix();
        this._requestRender();
      },

      // ------------------------------------------------------------------
      // camera, picking, selection
      // ------------------------------------------------------------------

      _resetView() {
        if (!this._camera) return;
        const stage = this._stage();
        const aspect = stage && stage.clientHeight ? stage.clientWidth / stage.clientHeight : 1.6;
        const at = M.fit(this._box ? { min: this._box.min, max: this._box.max } : null, FOV, aspect);
        this._camera.position.set(at.position.x, at.position.y, at.position.z);
        this._camera.near = at.near;
        this._camera.far = at.far;
        this._camera.updateProjectionMatrix();
        this._controls.target.set(at.center.x, at.center.y, at.center.z);
        this._controls.maxDistance = at.maxDistance;
        this._controls.minDistance = at.radius / 20;
        this._controls.update();
        this._requestRender();
      },

      // the part under the pointer: the first visible mesh hit, one that is
      // see-through only when nothing solid is behind it - so a click
      // through a ghosted housing reaches what is inside
      _partAt(event) {
        if (!this._holder || !this._renderer) return "";
        const rect = this._renderer.domElement.getBoundingClientRect();
        this._pointer.set(((event.clientX - rect.left) / rect.width) * 2 - 1, -((event.clientY - rect.top) / rect.height) * 2 + 1);
        this._raycaster.setFromCamera(this._pointer, this._camera);
        const shown = (node) => {
          for (let at = node; at; at = at.parent) if (!at.visible) return false;
          return true;
        };
        const hits = this._raycaster.intersectObject(this._holder, true).filter((hit) => hit.object.isMesh && shown(hit.object));
        const hit = hits.find((candidate) => !candidate.object.userData.z2ui5Ghost) || hits[0];
        return hit ? M.partOf(hit.object.userData.z2ui5Chain, this._partsMap || new Map()) : "";
      },

      _hoverAt(event) {
        if (!this._holder || this._down) return;
        this._lastMove = event;
        if (this._hoverPending) return;
        this._hoverPending = true;
        window.requestAnimationFrame(() => {
          this._hoverPending = false;
          if (!this._renderer || !this._lastMove) return;
          this._hover(this._partAt(this._lastMove), this._lastMove);
        });
      },

      _hover(name, event) {
        if (name !== this._hovered) {
          this._hovered = name;
          this._highlight();
        }
        const tip = document.getElementById(`${this.getId()}-tip`);
        if (!tip) return;
        if (!name || !event) {
          tip.style.display = "none";
          if (this._renderer) this._renderer.domElement.style.cursor = "";
          return;
        }
        tip.textContent = "";
        M.tooltip(name, (this._partsMap || new Map()).get(name)).forEach((line, i) => {
          const div = document.createElement("div");
          div.textContent = line;
          if (i === 0) div.style.fontWeight = "bold";
          tip.appendChild(div);
        });
        const rect = this.getDomRef().getBoundingClientRect();
        tip.style.left = `${event.clientX - rect.left + 14}px`;
        tip.style.top = `${event.clientY - rect.top + 14}px`;
        tip.style.display = "block";
        this._renderer.domElement.style.cursor = "pointer";
      },

      _click(event) {
        const name = this._partAt(event);
        if (!name) return;
        const row = (this._partsMap || new Map()).get(name);
        this.setProperty("selectedPart", name, true);
        this._highlight();
        this.firePartPress({ name, label: (row && row.label) || "" });
      },

      _requestRender() {
        if (!this._renderer || this._renderPending) return;
        this._renderPending = true;
        window.requestAnimationFrame(() => {
          this._renderPending = false;
          if (this._renderer) this._renderer.render(this._scene, this._camera);
        });
      },

      // turning by itself needs a frame after a frame; nothing else does
      _loop() {
        if (!this._renderer || !this.getAutoRotate() || this._looping) return;
        this._looping = true;
        const step = () => {
          if (!this._renderer || !this.getAutoRotate()) {
            this._looping = false;
            return;
          }
          // fires "change", which draws
          this._controls.update();
          window.requestAnimationFrame(step);
        };
        window.requestAnimationFrame(step);
      },

      _resize() {
        const stage = this._stage();
        if (!stage || !this._renderer) return;
        const w = stage.clientWidth;
        const h = stage.clientHeight;
        if (!w || !h) return;
        this._renderer.setSize(w, h);
        this._camera.aspect = w / h;
        this._camera.updateProjectionMatrix();
        this._requestRender();
      },

      // ------------------------------------------------------------------
      // properties
      // ------------------------------------------------------------------

      setValue(value) {
        this.setProperty("value", value, true);
        if (this._renderer && this._loadedKey !== this._key()) this._load();
        return this;
      },

      setFormat(value) {
        this.setProperty("format", value, true);
        if (this._renderer && this._loadedKey !== this._key()) this._load();
        return this;
      },

      setUpAxis(value) {
        this.setProperty("upAxis", value, true);
        if (this._renderer && this._loadedKey !== this._key()) this._load();
        return this;
      },

      setParts(value) {
        this.setProperty("parts", value, true);
        this._applyParts();
        return this;
      },

      setSelectedPart(value) {
        this.setProperty("selectedPart", value, true);
        this._highlight();
        return this;
      },

      // written by the control; what comes back from the model changes
      // nothing
      setPartNames(value) {
        this.setProperty("partNames", value, true);
        return this;
      },

      setAutoRotate(value) {
        this.setProperty("autoRotate", value, true);
        if (this._controls) this._controls.autoRotate = this.getAutoRotate();
        this._loop();
        return this;
      },

      setShowGrid(value) {
        this.setProperty("showGrid", value, true);
        this._ground();
        return this;
      },

      setShowShadow(value) {
        this.setProperty("showShadow", value, true);
        this._ground();
        return this;
      },

      setResetTrigger(value) {
        const previous = this.getResetTrigger();
        this.setProperty("resetTrigger", value, true);
        if (Util.triggerFired(this, value, previous, "resetTrigger")) this._resetView();
        return this;
      },

      // ------------------------------------------------------------------
      // lifecycle
      // ------------------------------------------------------------------

      // the renderer and what belongs to it; the model stays for the next
      // one unless `all`
      _destroyScene(all) {
        if (this._resizeObserver) {
          this._resizeObserver.disconnect();
          this._resizeObserver = null;
        }
        if (this._controls) {
          this._controls.dispose();
          this._controls = null;
        }
        if (this._holder && this._content) this._content.remove(this._holder);
        if (all) this._remove();
        if (this._scene) {
          this._scene.traverse((node) => {
            if (node.geometry) node.geometry.dispose();
            materialsOf(node).forEach((material) => material.dispose());
          });
          this._scene = null;
        }
        if (this._environment) {
          this._environment.dispose();
          this._environment = null;
        }
        if (this._renderer) {
          this._renderer.dispose();
          // a page has a handful of WebGL contexts; give this one back now
          this._renderer.forceContextLoss();
          this._renderer = null;
        }
        this._floor = null;
        this._content = null;
        this._noWebGL = false;
      },

      onBeforeRendering() {
        this._destroyScene(false);
      },

      onAfterRendering() {
        const root = this.getDomRef();
        if (root && !root._z2ui5CciClick) {
          root._z2ui5CciClick = true;
          root.addEventListener("click", (event) => {
            const button = event.target.closest && event.target.closest("button[data-action]");
            if (button) this._resetView();
          });
        }
        Util.loadScript(this.getLibUrl(), () => Boolean(window.z2ui5CciThree && window.z2ui5CciThree.GLTFLoader))
          .then(() => {
            if (Util.isDestroyed(this) || this._renderer || this._noWebGL) return;
            const stage = this._stage();
            if (!stage) return;
            this._create(stage);
            if (this._renderer && window.ResizeObserver) {
              this._resizeObserver = new window.ResizeObserver(() => this._resize());
              this._resizeObserver.observe(stage);
            }
          })
          .catch((e) => Util.logError("ModelViewer: library not available", e));
      },

      exit() {
        this._token = (this._token || 0) + 1;
        this._destroyScene(true);
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.attr("role", "img");
          rm.attr("aria-label", "3D model");
          rm.style("position", "relative");
          rm.style("box-sizing", "border-box");
          rm.style("overflow", "hidden");
          rm.style("width", Util.toCssSize(control.getWidth()));
          rm.style("height", Util.toCssSize(control.getHeight()));
          rm.style("background", ThemeColor.base("background"));
          rm.style("border", `1px solid ${ThemeColor.base("border")}`);
          rm.style("border-radius", "0.25rem");
          rm.openEnd();

          rm.openStart("div", `${control.getId()}-stage`);
          rm.style("position", "absolute");
          rm.style("left", "0");
          rm.style("top", "0");
          rm.style("right", "0");
          rm.style("bottom", "0");
          rm.openEnd();
          rm.close("div");

          rm.openStart("div", `${control.getId()}-tip`);
          rm.style("position", "absolute");
          rm.style("display", "none");
          rm.style("pointer-events", "none");
          rm.style("padding", "0.25rem 0.5rem");
          rm.style("font-size", "0.8125rem");
          rm.style("border-radius", "0.25rem");
          rm.style("background", ThemeColor.base("surface"));
          rm.style("color", ThemeColor.base("text"));
          rm.style("border", `1px solid ${ThemeColor.base("border")}`);
          rm.style("box-shadow", "0 2px 6px rgba(0,0,0,0.2)");
          rm.style("z-index", "2");
          rm.openEnd();
          rm.close("div");

          if (control.getShowControls()) {
            rm.openStart("button");
            rm.attr("type", "button");
            rm.attr("data-action", "home");
            rm.attr("title", "Reset view");
            rm.attr("aria-label", "Reset view");
            rm.style("position", "absolute");
            rm.style("top", "0.5rem");
            rm.style("right", "0.5rem");
            rm.style("z-index", "1");
            rm.style("height", "2rem");
            rm.style("padding", "0 0.6rem");
            rm.style("cursor", "pointer");
            rm.style("border-radius", "0.25rem");
            rm.style("border", `1px solid ${ThemeColor.base("buttonBorder")}`);
            rm.style("background", ThemeColor.base("button"));
            rm.style("color", ThemeColor.base("buttonText"));
            rm.openEnd();
            rm.text("⌂ Reset view");
            rm.close("button");
          }

          rm.close("div");
        },
      },
    });
  },
);
