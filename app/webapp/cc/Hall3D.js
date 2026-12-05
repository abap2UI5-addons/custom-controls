// z2ui5_cci.cc.Hall3D - a warehouse hall in 3D from ABAP tables, with
// three.js.
//
// The floor, the lanes and racks on it as boxes - each with a height and a
// share that is full, the full part in the colour of its state - the doors,
// the forklifts as small markers with a label, and routes as lines on the
// floor. The user turns the hall with a drag, zooms with the wheel and pans
// with the right button (two fingers on a touch screen); hovering a box shows
// its title, its text and how full it is, a click raises `boxPress` with its
// key and writes it into `selectedKey`. The button in the corner brings the
// camera back.
//
// The plan is the one of FloorPlan: x to the right, y downwards, in plan
// units; HEIGHT goes up, from the ELEVATION of a box above the floor - the
// shelves of a rack are boxes one above the other (Hall3DMath).
//
// Light on purpose. All boxes are two instanced meshes - the outline of every
// box and its full part, one draw call each - and one set of line segments
// for their edges, so a hall of a few hundred boxes turns smoothly. The scene
// is drawn when something changed - the camera, the hover, the data - and
// not in a loop.
//
// three.js is lib/three.js of this repository: only the classes the hall
// needs and OrbitControls, bundled by esbuild (tools/three-entry.mjs) and
// loaded on first use. It compiles its shaders on the graphics card and needs
// neither 'unsafe-eval' nor a worker. Without WebGL 2 the control says so in
// words instead of drawing.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/Hall3DMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, H, ThemeColor) => {
    "use strict";

    const FOV = 45;
    // a pointer that moved less than this was a click, not a turn
    const CLICK_PX = 5;

    const hasWebGL2 = () => {
      try {
        const canvas = document.createElement("canvas");
        return Boolean(window.WebGL2RenderingContext && canvas.getContext("webgl2"));
      } catch (e) {
        return false;
      }
    };

    return Control.extend("z2ui5_cci.cc.Hall3D", {
      metadata: {
        properties: {
          // [{ KEY, X, Y, WIDTH, DEPTH, HEIGHT, FILL, STATE, COLOR, TITLE,
          //    TEXT, DISABLED, ELEVATION, INFO }] - lanes, racks, places,
          //    shelves of a rack
          boxes: { type: "object[]", defaultValue: [] },
          // [{ KEY, X, Y, WIDTH, DEPTH, HEIGHT, STATE, COLOR, TITLE }]
          doors: { type: "object[]", defaultValue: [] },
          // [{ KEY, X, Y, STATE, COLOR, TITLE }] - forklifts
          markers: { type: "object[]", defaultValue: [] },
          // [{ KEY, POINTS: [{ X, Y }], STATE, COLOR }]
          routes: { type: "object[]", defaultValue: [] },
          // the size of the floor; 0: what holds every box and door
          floorWidth: { type: "float", defaultValue: 0 },
          floorDepth: { type: "float", defaultValue: 0 },
          // the size of a forklift marker in plan units
          markerSize: { type: "float", defaultValue: 1.5 },
          // the key of the selected box; bind two-way
          selectedKey: { type: "string", defaultValue: "" },
          showControls: { type: "boolean", defaultValue: true },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "500px" },
          libUrl: { type: "string", defaultValue: LibUrls.three },
        },
        events: {
          boxPress: { parameters: { key: { type: "string" } } },
          markerPress: { parameters: { key: { type: "string" } } },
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
          Util.logError("Hall3D: WebGL is not available", e);
          this._renderer = null;
          this._fallback(stage);
          return;
        }
        const renderer = this._renderer;
        renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
        renderer.setSize(stage.clientWidth || 1, stage.clientHeight || 1);
        renderer.domElement.style.display = "block";
        renderer.domElement.style.touchAction = "none";
        stage.appendChild(renderer.domElement);

        this._scene = new T.Scene();
        this._scene.background = this._colour(ThemeColor.base("background"));
        this._camera = new T.PerspectiveCamera(FOV, (stage.clientWidth || 1) / (stage.clientHeight || 1), 0.1, 5000);
        this._scene.add(new T.HemisphereLight(0xffffff, 0x8d8d8d, 2.2));
        const sun = new T.DirectionalLight(0xffffff, 1.6);
        sun.position.set(0.6, 1, 0.4);
        this._scene.add(sun);

        this._controls = new T.OrbitControls(this._camera, renderer.domElement);
        this._controls.maxPolarAngle = Math.PI / 2 - 0.05;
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
        canvas.addEventListener("pointerleave", () => this._hover(-1));

        this._build();
        this._resetView();
      },

      _fallback(stage) {
        const note = document.createElement("div");
        note.setAttribute("role", "note");
        note.style.margin = "1rem";
        note.style.padding = "0.75rem 1rem";
        note.style.borderLeft = `0.25rem solid ${ThemeColor.state("Warning")}`;
        note.style.background = ThemeColor.base("surface");
        note.style.color = ThemeColor.base("text");
        note.textContent =
          "The 3D view of the hall needs WebGL 2, which this browser or device does not offer " +
          "(or has switched off). The data is the same - show it in a table or a floor plan instead.";
        stage.appendChild(note);
        // nothing to reset
        const button = this.getDomRef() && this.getDomRef().querySelector("button[data-action]");
        if (button) button.style.display = "none";
        this._noWebGL = true;
      },

      _dispose(object) {
        object.traverse((node) => {
          if (node.geometry) node.geometry.dispose();
          const materials = Array.isArray(node.material) ? node.material : node.material ? [node.material] : [];
          materials.forEach((material) => {
            if (material.map) material.map.dispose();
            material.dispose();
          });
        });
      },

      // everything that comes from the tables, built anew
      _build() {
        if (!this._renderer) return;
        const T = this._T;
        this._content.children.slice().forEach((child) => {
          this._content.remove(child);
          this._dispose(child);
        });
        const hall = H.floor(this.getFloorWidth(), this.getFloorDepth(), this.getBoxes(), this.getDoors());
        this._hall = hall;

        // the floor
        const floor = new T.Mesh(
          new T.PlaneGeometry(hall.w, hall.d),
          new T.MeshLambertMaterial({ color: this._colour(ThemeColor.base("surface")) }),
        );
        floor.rotation.x = -Math.PI / 2;
        this._content.add(floor);
        const rim = new T.BufferGeometry();
        const hw = hall.w / 2;
        const hd = hall.d / 2;
        rim.setAttribute(
          "position",
          new T.Float32BufferAttribute([-hw, 0, -hd, hw, 0, -hd, hw, 0, -hd, hw, 0, hd, hw, 0, hd, -hw, 0, hd, -hw, 0, hd, -hw, 0, -hd], 3),
        );
        this._content.add(new T.LineSegments(rim, new T.LineBasicMaterial({ color: this._colour(ThemeColor.base("border")) })));

        this._buildBoxes(hall);
        this._buildDoors(hall);
        this._buildMarkers(hall);
        this._buildRoutes(hall);
        this._select();
        this._requestRender();
      },

      _buildBoxes(hall) {
        const T = this._T;
        const rows = this.getBoxes();
        const list = H.boxes(rows, hall);
        this._boxes = list;
        this._hovered = -1;
        if (!list.length) {
          this._outer = null;
          return;
        }
        const unit = new T.BoxGeometry(1, 1, 1);
        unit.translate(0, 0.5, 0);
        const outer = new T.InstancedMesh(
          unit,
          new T.MeshLambertMaterial({ transparent: true, opacity: 0.28, depthWrite: false }),
          list.length,
        );
        const full = new T.InstancedMesh(unit.clone(), new T.MeshLambertMaterial(), list.length);
        const m = new T.Matrix4();
        const empty = this._colour(ThemeColor.base("border"));
        const edges = [];
        list.forEach((b, i) => {
          m.makeScale(b.w, b.h, b.d).setPosition(b.x, b.y, b.z);
          outer.setMatrixAt(i, m);
          outer.setColorAt(i, empty);
          // the full part a hair smaller, so that its faces do not fight
          // with the outline's
          const inset = Math.min(b.w, b.d) * 0.02;
          if (b.fillHeight > 0) m.makeScale(b.w - inset, b.fillHeight, b.d - inset).setPosition(b.x, b.y, b.z);
          else m.makeScale(0, 0, 0);
          full.setMatrixAt(i, m);
          full.setColorAt(i, this._colour(ThemeColor.ofRow(rows[b.index])));
          // the twelve edges of the box
          const x0 = b.x - b.w / 2;
          const x1 = b.x + b.w / 2;
          const z0 = b.z - b.d / 2;
          const z1 = b.z + b.d / 2;
          const y0 = b.y;
          const y1 = b.y + b.h;
          const corner = [
            [x0, z0],
            [x1, z0],
            [x1, z1],
            [x0, z1],
          ];
          for (let k = 0; k < 4; k += 1) {
            const [ax, az] = corner[k];
            const [bx, bz] = corner[(k + 1) % 4];
            edges.push(ax, y0, az, bx, y0, bz, ax, y1, az, bx, y1, bz, ax, y0, az, ax, y1, az);
          }
        });
        outer.instanceMatrix.needsUpdate = true;
        full.instanceMatrix.needsUpdate = true;
        outer.computeBoundingSphere();
        full.computeBoundingSphere();
        this._emptyColour = empty;
        this._outer = outer;
        this._content.add(full);
        this._content.add(outer);
        const lines = new T.BufferGeometry();
        lines.setAttribute("position", new T.Float32BufferAttribute(edges, 3));
        this._content.add(
          new T.LineSegments(lines, new T.LineBasicMaterial({ color: this._colour(ThemeColor.base("label")), transparent: true, opacity: 0.6 })),
        );
        this._selection = null;
      },

      // a text on a sprite: always facing the camera and of the same size
      // on the screen, however far away - about 16 pixels in a control of
      // 500. `lift` is where it floats, in plan units above the floor
      _label(value) {
        const T = this._T;
        const canvas = document.createElement("canvas");
        const ctx = canvas.getContext("2d");
        const px = 40;
        ctx.font = `bold ${px}px Arial, sans-serif`;
        const width = Math.ceil(ctx.measureText(value).width) + px;
        canvas.width = width;
        canvas.height = Math.round(px * 1.5);
        ctx.font = `bold ${px}px Arial, sans-serif`;
        ctx.fillStyle = "rgba(255,255,255,0.9)";
        ctx.fillRect(0, 0, canvas.width, canvas.height);
        ctx.strokeStyle = "rgba(0,0,0,0.25)";
        ctx.lineWidth = 2;
        ctx.strokeRect(1, 1, canvas.width - 2, canvas.height - 2);
        ctx.fillStyle = "#32363a";
        ctx.textBaseline = "middle";
        ctx.fillText(value, px / 2, canvas.height / 2);
        const texture = new T.CanvasTexture(canvas);
        texture.colorSpace = T.SRGBColorSpace;
        const sprite = new T.Sprite(new T.SpriteMaterial({ map: texture, depthTest: false, sizeAttenuation: false }));
        const height = 0.028;
        sprite.scale.set((height * canvas.width) / canvas.height, height, 1);
        sprite.center.set(0.5, 0);
        sprite.renderOrder = 10;
        return sprite;
      },

      _buildDoors(hall) {
        const T = this._T;
        const size = Math.max(this.getMarkerSize(), 0.1);
        (this.getDoors() || []).forEach((row) => {
          const w = Math.max(H.num(row?.WIDTH), 0.1);
          const d = Math.max(H.num(row?.DEPTH), 0.1);
          const h = Math.max(H.num(row?.HEIGHT), size * 2);
          const p = H.point(H.num(row?.X) + w / 2, H.num(row?.Y) + d / 2, hall);
          const door = new T.Mesh(
            new T.BoxGeometry(w, h, d),
            new T.MeshLambertMaterial({ color: this._colour(ThemeColor.ofRow({ ...row, STATE: (row && row.STATE) || "Information" })), transparent: true, opacity: 0.75 }),
          );
          door.position.set(p.x, h / 2, p.z);
          this._content.add(door);
          const title = String(row?.TITLE ?? row?.KEY ?? "").trim();
          if (title) {
            const label = this._label(title);
            label.position.set(p.x, h + size * 0.3, p.z);
            this._content.add(label);
          }
        });
      },

      _buildMarkers(hall) {
        const T = this._T;
        const s = Math.max(this.getMarkerSize(), 0.1);
        this._markerMeshes = [];
        (this.getMarkers() || []).forEach((row) => {
          const key = String(row?.KEY ?? "").trim();
          const p = H.point(row?.X, row?.Y, hall);
          const material = new T.MeshLambertMaterial({ color: this._colour(ThemeColor.ofRow({ ...row, STATE: (row && row.STATE) || "Warning" })) });
          const group = new T.Group();
          // a body and a mast: a forklift seen from far enough
          const body = new T.Mesh(new T.BoxGeometry(s, s * 0.5, s * 0.7), material);
          body.position.y = s * 0.25;
          const mast = new T.Mesh(new T.BoxGeometry(s * 0.12, s * 1.1, s * 0.6), material);
          mast.position.set(s * 0.5, s * 0.55, 0);
          group.add(body, mast);
          group.position.set(p.x, 0, p.z);
          group.userData.key = key;
          body.userData.markerKey = key;
          mast.userData.markerKey = key;
          this._markerMeshes.push(body, mast);
          this._content.add(group);
          const title = String(row?.TITLE ?? "").trim();
          if (title) {
            const label = this._label(title);
            label.position.set(p.x, s * 1.3, p.z);
            this._content.add(label);
          }
        });
      },

      _buildRoutes(hall) {
        const T = this._T;
        const width = Math.max(this.getMarkerSize(), 0.1) * 0.35;
        (this.getRoutes() || []).forEach((row) => {
          const material = new T.MeshBasicMaterial({ color: this._colour(ThemeColor.ofRow({ ...row, STATE: (row && row.STATE) || "Information" })) });
          H.segments(row?.POINTS, hall).forEach((piece) => {
            // a flat ribbon a little above the floor: a line of WebGL is one
            // pixel wide whatever it is told
            const ribbon = new T.Mesh(new T.BoxGeometry(piece.length + width, 0.02, width), material);
            ribbon.position.set(piece.x, 0.03, piece.z);
            ribbon.rotation.y = piece.angle;
            this._content.add(ribbon);
          });
        });
      },

      // ------------------------------------------------------------------
      // camera, picking, selection
      // ------------------------------------------------------------------

      _resetView() {
        if (!this._camera || !this._hall) return;
        const stage = this._stage();
        const aspect = stage && stage.clientHeight ? stage.clientWidth / stage.clientHeight : 1.6;
        const tallest = H.top(this._boxes);
        const at = H.home(this._hall, tallest, FOV, aspect);
        this._camera.position.set(at.x, at.y, at.z);
        this._camera.near = Math.max(at.distance / 1000, 0.01);
        this._camera.far = at.distance * 10;
        this._camera.updateProjectionMatrix();
        this._controls.target.set(0, 0, 0);
        this._controls.maxDistance = at.distance * 3;
        this._controls.update();
        this._requestRender();
      },

      _pick(event, objects) {
        const rect = this._renderer.domElement.getBoundingClientRect();
        this._pointer.set(((event.clientX - rect.left) / rect.width) * 2 - 1, -((event.clientY - rect.top) / rect.height) * 2 + 1);
        this._raycaster.setFromCamera(this._pointer, this._camera);
        return this._raycaster.intersectObjects(objects, false);
      },

      _hoverAt(event) {
        if (!this._outer || this._down) return;
        this._lastMove = event;
        if (this._hoverPending) return;
        this._hoverPending = true;
        window.requestAnimationFrame(() => {
          this._hoverPending = false;
          if (!this._renderer || !this._lastMove) return;
          const hit = this._pick(this._lastMove, [this._outer])[0];
          this._hover(hit ? hit.instanceId : -1, this._lastMove);
        });
      },

      _hover(index, event) {
        const tip = document.getElementById(`${this.getId()}-tip`);
        if (index !== this._hovered && this._outer) {
          if (this._hovered >= 0) this._outer.setColorAt(this._hovered, this._emptyColour);
          if (index >= 0) this._outer.setColorAt(index, this._colour(ThemeColor.base("selected")));
          this._outer.instanceColor.needsUpdate = true;
          this._hovered = index;
          this._requestRender();
        }
        if (!tip) return;
        const b = index >= 0 ? this._boxes[index] : null;
        if (!b || !event) {
          tip.style.display = "none";
          return;
        }
        const row = this.getBoxes()[b.index];
        tip.textContent = "";
        H.tooltip(row).forEach((line, i) => {
          const div = document.createElement("div");
          div.textContent = line;
          if (i === 0) div.style.fontWeight = "bold";
          tip.appendChild(div);
        });
        const rect = this.getDomRef().getBoundingClientRect();
        tip.style.left = `${event.clientX - rect.left + 14}px`;
        tip.style.top = `${event.clientY - rect.top + 14}px`;
        tip.style.display = "block";
        this._renderer.domElement.style.cursor = b.disabled ? "default" : "pointer";
      },

      _click(event) {
        const markers = this._markerMeshes || [];
        const targets = this._outer ? [this._outer, ...markers] : markers;
        const hit = this._pick(event, targets)[0];
        if (!hit) return;
        if (hit.object.userData.markerKey !== undefined) {
          this.fireMarkerPress({ key: hit.object.userData.markerKey });
          return;
        }
        const b = this._boxes[hit.instanceId];
        if (!b || b.disabled) return;
        this.setProperty("selectedKey", b.key, true);
        this._select();
        this.fireBoxPress({ key: b.key });
      },

      // a frame in the colour of the selection around the selected box
      _select() {
        if (!this._renderer) return;
        const T = this._T;
        if (this._selection) {
          this._content.remove(this._selection);
          this._dispose(this._selection);
          this._selection = null;
        }
        const key = this.getSelectedKey();
        const b = key && (this._boxes || []).find((entry) => entry.key === key);
        if (b) {
          const edges = new T.EdgesGeometry(new T.BoxGeometry(b.w * 1.04, b.h * 1.04, b.d * 1.04));
          const frame = new T.LineSegments(edges, new T.LineBasicMaterial({ color: this._colour(ThemeColor.base("selected")), depthTest: false }));
          frame.position.set(b.x, b.y + b.h / 2, b.z);
          frame.renderOrder = 5;
          this._selection = frame;
          this._content.add(frame);
        }
        this._requestRender();
      },

      _requestRender() {
        if (!this._renderer || this._renderPending) return;
        this._renderPending = true;
        window.requestAnimationFrame(() => {
          this._renderPending = false;
          if (this._renderer) this._renderer.render(this._scene, this._camera);
        });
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

      _rebuild() {
        if (!this._renderer) return;
        const before = this._hall;
        this._build();
        // a hall of another size is a new hall: show it whole
        if (!before || before.w !== this._hall.w || before.d !== this._hall.d) this._resetView();
      },

      setBoxes(value) {
        this.setProperty("boxes", value, true);
        this._rebuild();
        return this;
      },

      setDoors(value) {
        this.setProperty("doors", value, true);
        this._rebuild();
        return this;
      },

      setMarkers(value) {
        this.setProperty("markers", value, true);
        this._rebuild();
        return this;
      },

      setRoutes(value) {
        this.setProperty("routes", value, true);
        this._rebuild();
        return this;
      },

      setSelectedKey(value) {
        this.setProperty("selectedKey", value, true);
        this._select();
        return this;
      },

      // ------------------------------------------------------------------
      // lifecycle
      // ------------------------------------------------------------------

      _destroyScene() {
        if (this._resizeObserver) {
          this._resizeObserver.disconnect();
          this._resizeObserver = null;
        }
        if (this._controls) {
          this._controls.dispose();
          this._controls = null;
        }
        if (this._scene) {
          this._dispose(this._scene);
          this._scene = null;
        }
        if (this._renderer) {
          this._renderer.dispose();
          // a page has a handful of WebGL contexts; give this one back now
          this._renderer.forceContextLoss();
          this._renderer = null;
        }
        this._outer = null;
        this._noWebGL = false;
      },

      onBeforeRendering() {
        this._destroyScene();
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
        Util.loadScript(this.getLibUrl(), () => Boolean(window.z2ui5CciThree))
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
          .catch((e) => Util.logError("Hall3D: library not available", e));
      },

      exit() {
        this._destroyScene();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.attr("role", "img");
          rm.attr("aria-label", "Warehouse hall in 3D");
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
