// z2ui5_cci.cc.Scene3D - a 3D scene from ABAP tables, with three.js.
//
// Whatever is built of boxes and cylinders: a production line, a machine and
// its parts, a truck at a dock, a tank farm. Every row of `parts` is one
// solid - where it stands on the plan, how high above the floor, its size and
// its colour. Parts with one GROUP are one thing: hovered, pressed and moved
// together. `labels` are buttons that float above a place of the scene.
//
// Two ways to move without a roundtrip per frame:
//
//   glide   a part whose row changed - another place, another size - glides
//           from where it was to where it is, in `glide` milliseconds: the
//           exploded view of an assembly, a pallet set down somewhere else
//   paths   a group travels along the points of a path in DURATION seconds,
//           once or in a loop, turned into the direction of travel when
//           asked: a carton on a conveyor, a forklift on its round
//
// The user turns the scene with a drag, zooms with the wheel and pans with
// the right button (two fingers on a touch screen); hovering a part shows its
// title and text, a click raises `partPress` with its group and writes it into
// `selectedKey`.
//
// The plan is the one of FloorPlan and Hall3D: x to the right, y downwards;
// ELEVATION and HEIGHT go up (Scene3DMath).
//
// All opaque parts are two instanced meshes - the boxes and the cylinders,
// one draw call each - so a scene of a few thousand parts turns smoothly. A
// part with an OPACITY is a mesh of its own. The scene is drawn when
// something changed and in a loop only while something moves.
//
// three.js is lib/three.js of this repository, loaded on first use. It needs
// neither 'unsafe-eval' nor a worker. Without WebGL 2 the control says so in
// words instead of drawing.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/Scene3DMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, S, ThemeColor) => {
    "use strict";

    const FOV = 40;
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

    return Control.extend("z2ui5_cci.cc.Scene3D", {
      metadata: {
        properties: {
          // [{ KEY, GROUP, SHAPE, AXIS, X, Y, ELEVATION, WIDTH, DEPTH, HEIGHT,
          //    ROTATION, STATE, COLOR, OPACITY, TITLE, TEXT, DISABLED }]
          parts: { type: "object[]", defaultValue: [] },
          // [{ KEY, X, Y, ELEVATION, TITLE, STATE, COLOR }] - buttons above a place
          labels: { type: "object[]", defaultValue: [] },
          // [{ KEY, POINTS: [{ X, Y, ELEVATION }], DURATION, DELAY, LOOP, TURN }]
          paths: { type: "object[]", defaultValue: [] },
          // the size of the floor; 0: what holds every part
          floorWidth: { type: "float", defaultValue: 0 },
          floorDepth: { type: "float", defaultValue: 0 },
          showFloor: { type: "boolean", defaultValue: true },
          // any CSS colour; empty: the surface of the theme
          floorColor: { type: "string", defaultValue: "" },
          shadows: { type: "boolean", defaultValue: false },
          // how long a part glides to its new place, in milliseconds; 0: it jumps
          glide: { type: "int", defaultValue: 600 },
          // where the camera stands: degrees around the scene and above the floor
          azimuth: { type: "float", defaultValue: -35 },
          tilt: { type: "float", defaultValue: 35 },
          // the group of the selected part; bind two-way
          selectedKey: { type: "string", defaultValue: "" },
          showControls: { type: "boolean", defaultValue: true },
          // what a screen reader calls the picture
          title: { type: "string", defaultValue: "3D scene" },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "500px" },
          libUrl: { type: "string", defaultValue: LibUrls.three },
        },
        events: {
          partPress: { parameters: { key: { type: "string" }, part: { type: "string" } } },
          labelPress: { parameters: { key: { type: "string" } } },
        },
      },

      _stage() {
        return document.getElementById(`${this.getId()}-stage`);
      },

      _pins() {
        return document.getElementById(`${this.getId()}-pins`);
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
          Util.logError("Scene3D: WebGL is not available", e);
          this._renderer = null;
          this._fallback(stage);
          return;
        }
        const renderer = this._renderer;
        renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
        renderer.setSize(stage.clientWidth || 1, stage.clientHeight || 1);
        renderer.shadowMap.enabled = this.getShadows();
        renderer.domElement.style.display = "block";
        renderer.domElement.style.touchAction = "none";
        stage.appendChild(renderer.domElement);

        this._scene = new T.Scene();
        this._scene.background = this._colour(ThemeColor.base("background"));
        this._camera = new T.PerspectiveCamera(FOV, (stage.clientWidth || 1) / (stage.clientHeight || 1), 0.1, 5000);
        this._scene.add(new T.HemisphereLight(0xffffff, 0x9aa4ae, 2.1));
        this._sun = new T.DirectionalLight(0xffffff, 1.7);
        this._sun.castShadow = this.getShadows();
        this._scene.add(this._sun);

        this._controls = new T.OrbitControls(this._camera, renderer.domElement);
        this._controls.maxPolarAngle = Math.PI / 2 - 0.03;
        this._controls.addEventListener("change", () => this._requestRender());

        this._content = new T.Group();
        this._scene.add(this._content);
        this._raycaster = new T.Raycaster();
        this._pointer = new T.Vector2();
        this._node = new T.Object3D();
        this._vector = new T.Vector3();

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

        this._old = new Map();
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
          "The 3D scene needs WebGL 2, which this browser or device does not offer " +
          "(or has switched off). The data is the same - show it in a table instead.";
        stage.appendChild(note);
        const root = this.getDomRef();
        if (root) root.querySelectorAll("button[data-action]").forEach((button) => (button.style.display = "none"));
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
        const rows = this.getParts() || [];
        const hall = S.floor(this.getFloorWidth(), this.getFloorDepth(), rows);
        this._hall = hall;
        const list = S.parts(rows, hall);

        // where every part was, to glide from: taken from the last build, or
        // from where the glide it was in had brought it
        const now = performance.now();
        const before = this._old;
        const glide = Math.max(this.getGlide(), 0);
        this._old = new Map();
        this._gliding = false;
        list.forEach((p) => {
          const was = before.get(p.key);
          const from = was ? this._placed(was, now) : null;
          const entry = { to: p, from: null, start: 0 };
          if (from && glide > 0 && S.moved(from, p)) {
            entry.from = from;
            entry.start = now;
            this._gliding = true;
          }
          this._old.set(p.key, entry);
        });

        this._list = list;
        this._groups = S.groups(list);
        this._ways = new Map();
        (this.getPaths() || []).forEach((row) => {
          const way = S.path(row, hall);
          if (way && this._groups.has(way.key)) this._ways.set(way.key, way);
        });
        // the clock of the paths runs on over a rebuild: a posting must not
        // send every carton back to the start of the belt
        if (this._pathStart === undefined) this._pathStart = now;

        if (this.getShowFloor()) {
          const floor = new T.Mesh(
            new T.PlaneGeometry(hall.w, hall.d),
            new T.MeshLambertMaterial({ color: this._colour(this.getFloorColor() || ThemeColor.base("surface")) }),
          );
          floor.rotation.x = -Math.PI / 2;
          floor.receiveShadow = true;
          this._content.add(floor);
        }

        // the opaque parts: one instanced mesh per shape; a part with an
        // opacity is a mesh of its own, drawn after them
        const box = new T.BoxGeometry(1, 1, 1);
        const cylinder = new T.CylinderGeometry(0.5, 0.5, 1, 24);
        this._meshes = [];
        this._single = [];
        const dynamic = this._ways.size > 0 || glide > 0;
        [
          ["box", box],
          ["cylinder", cylinder],
        ].forEach(([shape, geometry]) => {
          const members = [];
          list.forEach((p, i) => {
            if (p.shape === shape && p.opacity === 1) members.push(i);
          });
          if (!members.length) return;
          const mesh = new T.InstancedMesh(geometry, new T.MeshLambertMaterial(), members.length);
          mesh.castShadow = true;
          mesh.receiveShadow = true;
          // the parts move; a sphere worked out once would cut them off
          mesh.frustumCulled = false;
          if (dynamic) mesh.instanceMatrix.setUsage(T.DynamicDrawUsage);
          mesh.userData.members = members;
          this._meshes.push(mesh);
          this._content.add(mesh);
        });
        list.forEach((p, i) => {
          if (p.opacity === 1) return;
          const mesh = new T.Mesh(
            p.shape === "cylinder" ? cylinder : box,
            new T.MeshLambertMaterial({ transparent: true, opacity: p.opacity, depthWrite: false }),
          );
          mesh.userData.member = i;
          mesh.renderOrder = 2;
          this._single.push(mesh);
          this._content.add(mesh);
        });

        this._hovered = "";
        this._paint();
        this._place(now);
        this._buildLabels();
        this._light();
        this._loop();
        this._requestRender();
      },

      // a part where it is at `now`: on its way from where it was, or there
      _placed(entry, now) {
        if (!entry.from) return entry.to;
        const span = Math.max(this.getGlide(), 1);
        const k = (now - entry.start) / span;
        if (k >= 1) return entry.to;
        return S.between(entry.from, entry.to, k);
      },

      // the matrices of all parts at `now`; false when nothing moves any more
      _place(now) {
        const T = this._T;
        const node = this._node;
        const list = this._list || [];
        const seconds = (now - (this._pathStart || now)) / 1000;
        // where each group on a path is
        const shift = new Map();
        let moving = false;
        this._ways.forEach((way, key) => {
          const at = S.along(way, seconds);
          if (!at.done) moving = true;
          shift.set(key, at);
        });
        let gliding = false;
        const world = (this._world = this._world && this._world.length === list.length ? this._world : new Array(list.length));
        list.forEach((to, i) => {
          const entry = this._old.get(to.key);
          let p = to;
          if (entry && entry.from) {
            p = this._placed(entry, now);
            if (p === to) entry.from = null;
            else gliding = true;
          }
          let x = p.x;
          let y = p.y;
          let z = p.z;
          let turn = p.turn;
          const at = shift.get(p.group);
          if (at) {
            // the group is carried from its own middle to the point of the
            // path, and turned around that middle
            const anchor = this._groups.get(p.group).anchor;
            const dx = x - anchor.x;
            const dz = z - anchor.z;
            const cos = Math.cos(at.heading);
            const sin = Math.sin(at.heading);
            x = at.x + dx * cos + dz * sin;
            z = at.z - dx * sin + dz * cos;
            y = at.y + (y - anchor.y);
            turn += at.heading;
          }
          const f = S.fit(p);
          node.position.set(x, y, z);
          node.rotation.set(0, 0, 0);
          node.scale.set(f.sx, f.sy, f.sz);
          // a cylinder stands on the y axis: laid along x or along z first,
          // then turned about the vertical
          node.rotation.order = "YXZ";
          node.rotation.y = turn;
          if (f.lay === "x") node.rotation.z = -Math.PI / 2;
          if (f.lay === "z") node.rotation.x = Math.PI / 2;
          node.updateMatrix();
          world[i] = world[i] || new T.Matrix4();
          world[i].copy(node.matrix);
        });
        this._meshes.forEach((mesh) => {
          mesh.userData.members.forEach((member, slot) => mesh.setMatrixAt(slot, world[member]));
          mesh.instanceMatrix.needsUpdate = true;
        });
        this._single.forEach((mesh) => {
          mesh.matrixAutoUpdate = false;
          mesh.matrix.copy(world[mesh.userData.member]);
          mesh.matrixWorldNeedsUpdate = true;
        });
        this._gliding = gliding;
        return moving || gliding;
      },

      // the colours of all parts: their own, lighter where hovered, towards
      // the colour of the selection where selected
      _paint() {
        if (!this._renderer) return;
        const rows = this.getParts() || [];
        const list = this._list || [];
        const selected = S.text(this.getSelectedKey());
        const mark = this._colour(ThemeColor.base("selected"));
        const white = new this._T.Color(0xffffff);
        const colourOf = (p) => {
          const colour = this._colour(ThemeColor.ofRow(rows[p.index]));
          if (selected && p.group === selected) colour.lerp(mark, 0.55);
          if (this._hovered && p.group === this._hovered && !p.disabled) colour.lerp(white, 0.3);
          return colour;
        };
        this._meshes.forEach((mesh) => {
          mesh.userData.members.forEach((member, slot) => mesh.setColorAt(slot, colourOf(list[member])));
          if (mesh.instanceColor) mesh.instanceColor.needsUpdate = true;
        });
        this._single.forEach((mesh) => mesh.material.color.copy(colourOf(list[mesh.userData.member])));
        this._requestRender();
      },

      // the sun stands where its shadow camera holds the whole scene
      _light() {
        const box = S.bounds(this._list, this._hall);
        this._box = box;
        const r = box.radius;
        const sun = this._sun;
        sun.position.set(box.centre[0] - r * 0.6, box.centre[1] + r * 1.4, box.centre[2] + r * 0.7);
        sun.target.position.set(box.centre[0], box.centre[1], box.centre[2]);
        if (!sun.target.parent) this._scene.add(sun.target);
        if (this.getShadows()) {
          Object.assign(sun.shadow.camera, { left: -r, right: r, top: r, bottom: -r, near: 0.1, far: r * 4 });
          sun.shadow.camera.updateProjectionMatrix();
          sun.shadow.mapSize.set(1024, 1024);
          sun.shadow.bias = -0.0005;
          sun.shadow.normalBias = 0.04;
        }
      },

      // ------------------------------------------------------------------
      // labels: buttons of the page above a place of the scene
      // ------------------------------------------------------------------

      _buildLabels() {
        const layer = this._pins();
        if (!layer) return;
        layer.textContent = "";
        this._labelAt = [];
        (this.getLabels() || []).forEach((row) => {
          const key = S.text(row?.KEY);
          const title = S.text(row?.TITLE) || key;
          if (!title) return;
          const button = document.createElement("button");
          button.type = "button";
          button.textContent = title;
          button.dataset.label = key;
          const colour = ThemeColor.ofRow({ ...row, STATE: (row && row.STATE) || "Information" });
          Object.assign(button.style, {
            position: "absolute",
            transform: "translate(-50%, -100%)",
            pointerEvents: "auto",
            whiteSpace: "nowrap",
            padding: "0.15rem 0.6rem",
            font: "inherit",
            fontSize: "0.8125rem",
            cursor: "pointer",
            borderRadius: "1rem",
            border: `1px solid ${colour}`,
            borderBottomWidth: "3px",
            background: ThemeColor.base("surface"),
            color: ThemeColor.base("text"),
            boxShadow: "0 1px 4px rgba(0,0,0,0.2)",
          });
          layer.appendChild(button);
          this._labelAt.push({ button, at: S.point(row?.X, row?.Y, row?.ELEVATION, this._hall) });
        });
      },

      // every label where its place is on the screen; behind the camera, hidden
      _projectLabels() {
        const stage = this._stage();
        if (!stage || !this._labelAt || !this._labelAt.length) return;
        const w = stage.clientWidth;
        const h = stage.clientHeight;
        this._labelAt.forEach(({ button, at }) => {
          const v = this._vector.set(at.x, at.y, at.z).project(this._camera);
          const visible = v.z > -1 && v.z < 1 && Math.abs(v.x) <= 1.05 && Math.abs(v.y) <= 1.05;
          button.style.display = visible ? "" : "none";
          if (!visible) return;
          button.style.left = `${((v.x + 1) / 2) * w}px`;
          button.style.top = `${((1 - v.y) / 2) * h}px`;
        });
      },

      // ------------------------------------------------------------------
      // camera, picking, selection
      // ------------------------------------------------------------------

      _resetView() {
        if (!this._camera || !this._box) return;
        const stage = this._stage();
        const aspect = stage && stage.clientHeight ? stage.clientWidth / stage.clientHeight : 1.6;
        const at = S.home(this._box, FOV, aspect, this.getAzimuth(), this.getTilt());
        this._camera.position.set(at.x, at.y, at.z);
        this._camera.near = Math.max(at.distance / 1000, 0.01);
        this._camera.far = at.distance * 10;
        this._camera.updateProjectionMatrix();
        this._controls.target.set(at.target[0], at.target[1], at.target[2]);
        this._controls.minDistance = at.distance / 8;
        this._controls.maxDistance = at.distance * 3;
        this._controls.update();
        this._requestRender();
      },

      _zoom(factor) {
        if (!this._camera) return;
        const target = this._controls.target;
        const offset = this._vector.copy(this._camera.position).sub(target);
        const length = Math.min(Math.max(offset.length() / factor, this._controls.minDistance), this._controls.maxDistance);
        offset.setLength(length);
        this._camera.position.copy(target).add(offset);
        this._controls.update();
        this._requestRender();
      },

      // the part under the pointer, or null
      _pick(event) {
        const rect = this._renderer.domElement.getBoundingClientRect();
        this._pointer.set(((event.clientX - rect.left) / rect.width) * 2 - 1, -((event.clientY - rect.top) / rect.height) * 2 + 1);
        this._raycaster.setFromCamera(this._pointer, this._camera);
        const hit = this._raycaster.intersectObjects([...this._meshes, ...this._single], false)[0];
        if (!hit) return null;
        const member = hit.object.userData.members ? hit.object.userData.members[hit.instanceId] : hit.object.userData.member;
        return this._list[member] || null;
      },

      _hoverAt(event) {
        if (!this._renderer || this._down) return;
        this._lastMove = event;
        if (this._hoverPending) return;
        this._hoverPending = true;
        window.requestAnimationFrame(() => {
          this._hoverPending = false;
          if (!this._renderer || !this._lastMove) return;
          const p = this._pick(this._lastMove);
          this._hover(p ? p.group : "", p, this._lastMove);
        });
      },

      _hover(group, p, event) {
        const tip = document.getElementById(`${this.getId()}-tip`);
        if (group !== this._hovered) {
          this._hovered = group;
          this._paint();
        }
        if (this._renderer) this._renderer.domElement.style.cursor = p && !p.disabled ? "pointer" : "default";
        if (!tip) return;
        if (!p || !event) {
          tip.style.display = "none";
          return;
        }
        // the tooltip of a group is the one of its first part that has a title
        const rows = this.getParts() || [];
        const members = this._groups.get(p.group).members.map((i) => rows[this._list[i].index]);
        const row = members.find((r) => S.text(r?.TITLE)) || rows[p.index];
        tip.textContent = "";
        S.tooltip(row).forEach((line, i) => {
          const div = document.createElement("div");
          div.textContent = line;
          if (i === 0) div.style.fontWeight = "bold";
          tip.appendChild(div);
        });
        const rect = this.getDomRef().getBoundingClientRect();
        tip.style.left = `${event.clientX - rect.left + 14}px`;
        tip.style.top = `${event.clientY - rect.top + 14}px`;
        tip.style.display = "block";
      },

      _click(event) {
        const p = this._pick(event);
        if (!p || p.disabled) return;
        this.setProperty("selectedKey", p.group, true);
        this._paint();
        Util.fireWhenIdle(this, () => this.firePartPress({ key: p.group, part: p.key }));
      },

      // ------------------------------------------------------------------
      // drawing
      // ------------------------------------------------------------------

      _requestRender() {
        if (!this._renderer || this._renderPending) return;
        this._renderPending = true;
        window.requestAnimationFrame(() => {
          this._renderPending = false;
          if (!this._renderer) return;
          this._renderer.render(this._scene, this._camera);
          this._projectLabels();
        });
      },

      // a frame after the other while a part glides or a group is on a path;
      // not while the page is hidden
      _loop() {
        if (this._looping || !this._renderer) return;
        if (!this._gliding && !this._ways.size) return;
        this._looping = true;
        const step = (now) => {
          if (!this._renderer) {
            this._looping = false;
            return;
          }
          const more = this._place(now);
          this._renderer.render(this._scene, this._camera);
          this._projectLabels();
          if (more) window.requestAnimationFrame(step);
          else this._looping = false;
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

      _rebuild() {
        if (!this._renderer) return;
        const before = this._hall;
        this._build();
        // a floor of another size is a new scene: show it whole
        if (!before || before.w !== this._hall.w || before.d !== this._hall.d) this._resetView();
      },

      setParts(value) {
        this.setProperty("parts", value, true);
        this._rebuild();
        return this;
      },

      setPaths(value) {
        this.setProperty("paths", value, true);
        // new paths set off anew
        this._pathStart = undefined;
        this._rebuild();
        return this;
      },

      setLabels(value) {
        this.setProperty("labels", value, true);
        if (this._renderer) {
          this._buildLabels();
          this._requestRender();
        }
        return this;
      },

      setSelectedKey(value) {
        this.setProperty("selectedKey", value, true);
        this._paint();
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
        this._meshes = [];
        this._single = [];
        this._noWebGL = false;
        this._looping = false;
      },

      onBeforeRendering() {
        this._destroyScene();
      },

      onAfterRendering() {
        const root = this.getDomRef();
        if (root && !root._z2ui5CciClick) {
          root._z2ui5CciClick = true;
          root.addEventListener("click", (event) => {
            const target = event.target.closest ? event.target : null;
            if (!target) return;
            const button = target.closest("button[data-action]");
            if (button) {
              const action = button.dataset.action;
              if (action === "home") this._resetView();
              if (action === "in") this._zoom(1.25);
              if (action === "out") this._zoom(1 / 1.25);
              return;
            }
            const label = target.closest("button[data-label]");
            if (label) Util.fireWhenIdle(this, () => this.fireLabelPress({ key: label.dataset.label }));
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
          .catch((e) => Util.logError("Scene3D: library not available", e));
      },

      exit() {
        this._destroyScene();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
          rm.attr("role", "group");
          rm.attr("aria-label", control.getTitle());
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

          // the labels lie over the picture and let a drag through between them
          rm.openStart("div", `${control.getId()}-pins`);
          rm.style("position", "absolute");
          rm.style("left", "0");
          rm.style("top", "0");
          rm.style("right", "0");
          rm.style("bottom", "0");
          rm.style("pointer-events", "none");
          rm.style("z-index", "1");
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
          rm.style("z-index", "3");
          rm.openEnd();
          rm.close("div");

          if (control.getShowControls()) {
            rm.openStart("div");
            rm.style("position", "absolute");
            rm.style("top", "0.5rem");
            rm.style("right", "0.5rem");
            rm.style("z-index", "2");
            rm.style("display", "flex");
            rm.style("gap", "0.25rem");
            rm.openEnd();
            [
              ["out", "\u2212", "Zoom out"],
              ["in", "+", "Zoom in"],
              ["home", "\u2302", "Reset view"],
            ].forEach(([action, sign, label]) => {
              rm.openStart("button");
              rm.attr("type", "button");
              rm.attr("data-action", action);
              rm.attr("title", label);
              rm.attr("aria-label", label);
              rm.style("min-width", "2rem");
              rm.style("height", "2rem");
              rm.style("cursor", "pointer");
              rm.style("border-radius", "0.25rem");
              rm.style("border", `1px solid ${ThemeColor.base("buttonBorder")}`);
              rm.style("background", ThemeColor.base("button"));
              rm.style("color", ThemeColor.base("buttonText"));
              rm.openEnd();
              rm.text(sign);
              rm.close("button");
            });
            rm.close("div");
          }

          rm.close("div");
        },
      },
    });
  },
);
