// z2ui5_cci.cc.CargoLoad - a load floor in 3D that the user loads with the
// mouse, a finger or the keyboard, with three.js.
//
// The floor of a truck, a container, a pallet or a shelf as a grid of cells,
// and the items of a table on it: each takes WIDTH x DEPTH cells and is
// HEIGHT cells high. An item that is not LOADED waits on the dock beside the
// floor. The user drags an item onto the floor, to another place, onto
// another item or back to the dock; the control writes the new place into the
// bound table and raises `change`. A drop that is not allowed - outside the
// floor, on a taken place, over the payload, on an item that cannot carry it -
// puts the item back and raises `reject` with the reason. A red dot marks the
// centre of mass of the load.
//
// A click selects an item (`selectedKey`, `select`); a click on an item on
// the dock loads it at the first free place. From the keyboard, with the
// picture focused: Tab and Shift+Tab walk the items, the arrow keys move the
// selected one by a cell, T turns it by a quarter, Delete or Backspace takes
// it back to the dock, Enter loads it at the first free place.
//
// The rules live in CargoLoadMath and, the same, in z2ui5_cl_cci_cargo_load
// in ABAP - the control only refuses what the class would refuse.
//
// three.js is lib/three.js of this repository, loaded on first use. Without
// WebGL 2 the control says so in words instead of drawing.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/CargoLoadMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, C, ThemeColor) => {
    "use strict";

    const FOV = 40;
    // a pointer that moved less than this was a click, not a drag
    const CLICK_PX = 5;
    // how thick the floor is drawn, in cells
    const SLAB = 0.3;

    const hasWebGL2 = () => {
      try {
        const canvas = document.createElement("canvas");
        return Boolean(window.WebGL2RenderingContext && canvas.getContext("webgl2"));
      } catch (e) {
        return false;
      }
    };

    return Control.extend("z2ui5_cci.cc.CargoLoad", {
      metadata: {
        properties: {
          // [{ KEY, X, Y, WIDTH, DEPTH, HEIGHT, WEIGHT, ON, LOADED, STATE,
          //    COLOR, TITLE, TEXT }]; bind two-way
          items: { type: "object[]", defaultValue: [] },
          // the cells of the floor, along and across
          floorWidth: { type: "int", defaultValue: 10 },
          floorDepth: { type: "int", defaultValue: 5 },
          // the weight the floor carries; 0: any
          payload: { type: "float", defaultValue: 0 },
          // how many items may stand on one another, the one on the floor counted
          levels: { type: "int", defaultValue: 2 },
          // the truck around the floor: a driver's cab in front of it, frame,
          // axles and underrun bar below
          vehicle: { type: "boolean", defaultValue: true },
          // the red dot at the centre of mass of the load
          showBalance: { type: "boolean", defaultValue: true },
          editable: { type: "boolean", defaultValue: true },
          // the key of the selected item; bind two-way
          selectedKey: { type: "string", defaultValue: "" },
          // where the camera stands: degrees around the floor and above it
          // - by default from the rear, so that a cab hides nothing of the load
          azimuth: { type: "float", defaultValue: 30 },
          tilt: { type: "float", defaultValue: 32 },
          showControls: { type: "boolean", defaultValue: true },
          // what a screen reader calls the picture
          title: { type: "string", defaultValue: "Load floor" },
          width: { type: "string", defaultValue: "100%" },
          height: { type: "string", defaultValue: "460px" },
          libUrl: { type: "string", defaultValue: LibUrls.three },
        },
        events: {
          // an item stands elsewhere: action is move, stack, load, unload or turn
          change: { parameters: { key: { type: "string" }, action: { type: "string" } } },
          // a drop was refused: reason is covered, payload, support, outside or occupied
          reject: { parameters: { key: { type: "string" }, reason: { type: "string" } } },
          select: { parameters: { key: { type: "string" } } },
        },
      },

      _stage() {
        return document.getElementById(`${this.getId()}-stage`);
      },

      _colour(value) {
        return new this._T.Color(ThemeColor.resolve(value, this.getDomRef()) || "#888888");
      },

      _deck() {
        return C.deck(this.getFloorWidth(), this.getFloorDepth(), this.getPayload(), this.getLevels());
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
          Util.logError("CargoLoad: WebGL is not available", e);
          this._renderer = null;
          this._fallback(stage);
          return;
        }
        const renderer = this._renderer;
        renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
        renderer.setSize(stage.clientWidth || 1, stage.clientHeight || 1);
        const canvas = renderer.domElement;
        canvas.style.display = "block";
        canvas.style.touchAction = "none";
        canvas.tabIndex = 0;
        canvas.setAttribute("role", "application");
        canvas.setAttribute("aria-label", this.getTitle());
        stage.appendChild(canvas);

        this._scene = new T.Scene();
        this._scene.background = this._colour(ThemeColor.base("background"));
        this._camera = new T.PerspectiveCamera(FOV, (stage.clientWidth || 1) / (stage.clientHeight || 1), 0.1, 5000);
        this._scene.add(new T.HemisphereLight(0xffffff, 0x9aa4ae, 2.2));
        const sun = new T.DirectionalLight(0xffffff, 1.5);
        sun.position.set(-0.5, 1, 0.6);
        this._scene.add(sun);

        this._controls = new T.OrbitControls(this._camera, canvas);
        this._controls.maxPolarAngle = Math.PI / 2 - 0.03;
        // the arrow keys move an item, not the camera
        this._controls.enableKeys = false;
        this._controls.addEventListener("change", () => this._requestRender());

        this._fixed = new T.Group();
        this._cargo = new T.Group();
        this._scene.add(this._fixed, this._cargo);
        this._raycaster = new T.Raycaster();
        this._pointer = new T.Vector2();
        this._vector = new T.Vector3();

        canvas.addEventListener("pointerdown", (e) => this._onDown(e));
        canvas.addEventListener("pointermove", (e) => this._onMove(e));
        canvas.addEventListener("pointerup", (e) => this._onUp(e));
        canvas.addEventListener("pointercancel", () => this._cancelDrag());
        canvas.addEventListener("pointerleave", () => this._tip(null));
        canvas.addEventListener("keydown", (e) => this._onKey(e));

        this._buildFloor();
        this._buildItems();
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
          "The 3D view of the load floor needs WebGL 2, which this browser or device does not offer " +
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
          materials.forEach((material) => material.dispose());
        });
      },

      _clear(group) {
        group.children.slice().forEach((child) => {
          group.remove(child);
          this._dispose(child);
        });
      },

      // a cell of the floor in the scene: the middle of the floor is the origin
      _at(x, y) {
        const floor = this._floor;
        return { x: x - floor.w / 2, z: y - floor.d / 2 };
      },

      // the floor, its grid, and - for a vehicle - the truck around it
      _buildFloor() {
        const T = this._T;
        this._clear(this._fixed);
        const floor = this._deck();
        this._floor = floor;
        const slab = new T.Mesh(
          new T.BoxGeometry(floor.w, SLAB, floor.d),
          new T.MeshLambertMaterial({ color: this._colour(ThemeColor.base("surface")) }),
        );
        slab.position.y = -SLAB / 2;
        this._fixed.add(slab);
        this._slab = slab;

        // the cells
        const lines = [];
        for (let x = 0; x <= floor.w; x += 1) lines.push(x - floor.w / 2, 0.005, -floor.d / 2, x - floor.w / 2, 0.005, floor.d / 2);
        for (let y = 0; y <= floor.d; y += 1) lines.push(-floor.w / 2, 0.005, y - floor.d / 2, floor.w / 2, 0.005, y - floor.d / 2);
        const grid = new T.BufferGeometry();
        grid.setAttribute("position", new T.Float32BufferAttribute(lines, 3));
        this._fixed.add(new T.LineSegments(grid, new T.LineBasicMaterial({ color: this._colour(ThemeColor.base("border")), transparent: true, opacity: 0.45 })));

        // the ground the dock is on, far larger than the floor: a drop beside
        // the floor lands on it
        const ground = new T.Mesh(new T.PlaneGeometry(floor.w * 6 + 40, floor.d * 6 + 40), new T.MeshBasicMaterial({ visible: false }));
        ground.rotation.x = -Math.PI / 2;
        ground.position.y = -this._drop();
        this._fixed.add(ground);
        this._ground = ground;

        if (this.getVehicle()) this._fixed.add(this._buildVehicle(floor));

        // the centre of mass
        const dot = new T.Mesh(new T.CylinderGeometry(0.28, 0.28, 0.06, 20), new T.MeshBasicMaterial({ color: this._colour(ThemeColor.state("Error")), depthTest: false }));
        dot.renderOrder = 6;
        this._fixed.add(dot);
        this._dot = dot;
      },

      // the truck around the floor, as one group: the cab with its glass, grille,
      // lights, mirrors and roof spoiler in front, the headboard and the exhaust
      // behind it, the frame with its bearers, tank and toolbox below, three
      // axles with rims, the underrun bar with the tail lights at the rear.
      // Drawn only: no part of it takes a pointer, and the sizes follow the
      // floor, so a van's floor gets a small truck and a trailer's a large one.
      _buildVehicle(floor) {
        const T = this._T;
        const truck = new T.Group();
        const drop = this._drop();
        const length = this._cab();
        const half = floor.d / 2;
        const paint = new T.MeshLambertMaterial({ color: this._colour(ThemeColor.state("Information")) });
        const steel = new T.MeshLambertMaterial({ color: this._colour(ThemeColor.base("label")) });
        const dark = new T.MeshLambertMaterial({ color: 0x2b2f33 });
        const glass = new T.MeshLambertMaterial({ color: 0x1b2632 });
        const chrome = new T.MeshLambertMaterial({ color: 0xc4cbd2 });
        const lamp = new T.MeshBasicMaterial({ color: 0xfff3bf });
        const tail = new T.MeshBasicMaterial({ color: 0xd13438 });
        const amber = new T.MeshBasicMaterial({ color: 0xf0a020 });
        const plate = new T.MeshBasicMaterial({ color: 0xf4f4f4 });
        const add = (geometry, material, x, y, z) => {
          const mesh = new T.Mesh(geometry, material);
          mesh.position.set(x, y, z);
          truck.add(mesh);
          return mesh;
        };
        const box = (w, h, d, material, x, y, z) => add(new T.BoxGeometry(w, h, d), material, x, y, z);
        const sides = (draw) => [-1, 1].forEach(draw);

        // the cab stands on the ground in front of the floor
        const front = -floor.w / 2;
        const cabRear = front - 0.3;
        const cabFront = cabRear - length;
        const cabMid = (cabRear + cabFront) / 2;
        const cabHeight = drop + length * 0.75;
        const cabBottom = -drop * 0.6;
        const cabTop = cabBottom + cabHeight;
        const cab = box(length, cabHeight, floor.d, paint, cabMid, cabBottom + cabHeight / 2, 0);
        cab.add(new T.LineSegments(new T.EdgesGeometry(cab.geometry), new T.LineBasicMaterial({ color: this._colour(ThemeColor.base("text")), transparent: true, opacity: 0.35 })));
        // windscreen and side windows
        const glassHeight = cabHeight * 0.32;
        const glassY = cabBottom + cabHeight * 0.7;
        box(0.06, glassHeight, floor.d * 0.86, glass, cabFront - 0.02, glassY, 0);
        sides((side) => {
          box(length * 0.46, glassHeight, 0.06, glass, cabFront + length * 0.3, glassY, side * (half + 0.02));
          // door handle, mirror on its arm
          box(length * 0.1, 0.06, 0.05, dark, cabFront + length * 0.6, glassY - glassHeight / 2 - cabHeight * 0.07, side * (half + 0.02));
          box(0.05, 0.05, 0.24, dark, cabFront + length * 0.07, glassY + glassHeight * 0.25, side * (half + 0.12));
          box(0.07, glassHeight * 0.62, 0.12, dark, cabFront + length * 0.07, glassY, side * (half + 0.28));
          // headlight beside the grille
          box(0.07, cabHeight * 0.09, floor.d * 0.15, lamp, cabFront - 0.02, cabBottom + cabHeight * 0.36, side * floor.d * 0.37);
          // indicator under it, the seam of the door behind the window
          box(0.07, cabHeight * 0.03, floor.d * 0.15, amber, cabFront - 0.02, cabBottom + cabHeight * 0.29, side * floor.d * 0.37);
          box(0.03, cabHeight * 0.68, 0.03, dark, cabFront + length * 0.56, cabBottom + cabHeight * 0.52, side * (half + 0.01));
        });
        box(0.06, cabHeight * 0.2, floor.d * 0.5, dark, cabFront - 0.02, cabBottom + cabHeight * 0.36, 0);
        box(0.3, drop * 0.28, floor.d + 0.1, dark, cabFront - 0.08, cabBottom + drop * 0.14, 0);
        // the deflector on the roof rises towards the load
        truck.add(new T.Mesh(this._wedge(cabRear - length * 0.62, cabRear - 0.05, cabTop, length * 0.17, floor.d * 0.86), paint));

        // between cab and floor: the headboard of the floor and the exhaust
        const headboard = Math.min(Math.max(floor.d * 0.25, 0.6), 1.4);
        box(0.12, headboard + SLAB, floor.d, steel, front - 0.06, (headboard - SLAB) / 2, 0);
        const exhaust = cabTop + 0.35 + drop * 0.5;
        add(new T.CylinderGeometry(0.07, 0.07, exhaust, 12), chrome, front - 0.21, cabTop + 0.35 - exhaust / 2, half - 0.18);

        // under the floor: two rails from the cab to the rear, bearers across
        const rear = floor.w / 2;
        const railHeight = drop * 0.2;
        sides((side) => box(rear - 0.15 - cabMid, railHeight, 0.22, steel, (cabMid + rear - 0.15) / 2, -SLAB - railHeight / 2, side * floor.d * 0.2));
        const bearers = Math.min(Math.max(Math.round(floor.w / 2.5), 3), 8);
        for (let i = 0; i < bearers; i++) {
          box(0.14, 0.12, floor.d * 0.96, steel, front + ((i + 0.5) * floor.w) / bearers, -SLAB - 0.06, 0);
        }

        // an axle under the cab, two at the rear: tyre, rim and hub
        const radius = Math.min(drop * 0.42, (drop - SLAB) / 2 - 0.02);
        const width = Math.min(floor.d * 0.14, 0.9);
        const tyre = new T.CylinderGeometry(radius, radius, width, 28);
        const rim = new T.CylinderGeometry(radius * 0.58, radius * 0.58, width + 0.04, 20);
        const hub = new T.CylinderGeometry(radius * 0.2, radius * 0.2, width + 0.1, 12);
        const axle = new T.CylinderGeometry(drop * 0.07, drop * 0.07, floor.d - width, 10);
        const lastAxle = rear - Math.max(floor.w * 0.1, radius * 1.6);
        const axles = [cabMid, lastAxle, lastAxle - radius * 2.3];
        const wheelY = -drop + radius;
        const wheelZ = half - width / 2 + 0.04;
        axles.forEach((x) => {
          add(axle, dark, x, wheelY, 0).rotation.x = Math.PI / 2;
          sides((side) => {
            [
              [tyre, dark],
              [rim, chrome],
              [hub, dark],
            ].forEach(([geometry, material]) => {
              add(geometry, material, x, wheelY, side * wheelZ).rotation.x = Math.PI / 2;
            });
          });
        });
        // the wheel arch on the cab, a dark half disc over the front wheel
        const arch = new T.CylinderGeometry(radius * 1.18, radius * 1.18, 0.05, 24, 1, false, Math.PI / 2, Math.PI);
        sides((side) => {
          add(arch, dark, cabMid, wheelY, side * (half + 0.005)).rotation.x = Math.PI / 2;
        });
        // mud flaps behind the last axle
        sides((side) => box(0.05, radius * 1.2, width, dark, lastAxle + radius * 1.3, wheelY + radius * 0.2, side * wheelZ));

        // the side guard between the axles: two bars on hangers
        const guardFrom = front + 0.25;
        const guardTo = lastAxle - radius * 3.6;
        if (guardTo - guardFrom > 1.5) {
          sides((side) => {
            [0.42, 0.68].forEach((at) => box(guardTo - guardFrom, 0.07, 0.05, steel, (guardFrom + guardTo) / 2, -drop * at, side * (half - 0.04)));
            [guardFrom + 0.15, (guardFrom + guardTo) / 2, guardTo - 0.15].forEach((x) => {
              box(0.07, drop * 0.72 - SLAB, 0.05, steel, x, (-drop * 0.72 - SLAB) / 2, side * (half - 0.09));
            });
          });
        }

        // tank and toolbox hang on the rails where the wheels leave room
        const tank = Math.min(Math.max(floor.w * 0.14, 1), 4);
        const tankMid = front + Math.max(floor.w * 0.22, tank / 2 + 0.2);
        if (tankMid + tank / 2 + 0.2 < lastAxle - radius * 3.3) {
          const round = drop * 0.2;
          const tankY = -SLAB - 0.14 - round;
          add(new T.CylinderGeometry(round, round, tank, 20), steel, tankMid, tankY, half - round - 0.3).rotation.z = Math.PI / 2;
          [-0.3, 0.3].forEach((at) => {
            add(new T.CylinderGeometry(round * 1.05, round * 1.05, 0.08, 20), chrome, tankMid + at * tank, tankY, half - round - 0.3).rotation.z = Math.PI / 2;
          });
          box(tank * 0.7, drop * 0.3, 0.5, dark, tankMid, -SLAB - 0.14 - drop * 0.15, -half + 0.55);
        }

        // the rear: the underrun bar on its hangers, tail lights, number plate
        const barY = -drop * 0.55;
        box(0.16, 0.16, floor.d * 0.92, steel, rear - 0.1, barY, 0);
        sides((side) => {
          box(0.1, -barY - SLAB, 0.1, steel, rear - 0.1, (barY - SLAB) / 2, side * floor.d * 0.2);
          box(0.06, 0.14, floor.d * 0.12, tail, rear, barY, side * floor.d * 0.36);
        });
        box(0.05, 0.16, floor.d * 0.16, plate, rear, barY, 0);
        return truck;
      },

      // a wedge across the truck: flat at x0, h high at x1, standing on y
      _wedge(x0, x1, y, h, depth) {
        const T = this._T;
        const p = depth / 2;
        const m = -p;
        const corners = [
          // the two ends
          [x0, y, p], [x1, y, p], [x1, y + h, p],
          [x0, y, m], [x1, y + h, m], [x1, y, m],
          // the back
          [x1, y, p], [x1, y, m], [x1, y + h, m],
          [x1, y, p], [x1, y + h, m], [x1, y + h, p],
          // the slope
          [x0, y, p], [x1, y + h, p], [x1, y + h, m],
          [x0, y, p], [x1, y + h, m], [x0, y, m],
        ];
        const geometry = new T.BufferGeometry();
        geometry.setAttribute("position", new T.Float32BufferAttribute(corners.flat(), 3));
        geometry.computeVertexNormals();
        return geometry;
      },

      // how far the dock lies below the floor: a truck's floor is high, a
      // pallet's is on the ground
      _drop() {
        return this.getVehicle() ? Math.min(Math.max(this._floor.d * 0.3, 1), 3) : SLAB;
      },

      // how long the driver's cab is, in cells
      _cab() {
        return Math.min(Math.max(this._floor.d * 0.6, 2), 6);
      },

      // every item as a box with its edges, where its row says - or on the dock
      _buildItems() {
        if (!this._renderer) return;
        const T = this._T;
        this._clear(this._cargo);
        const rows = this.getItems() || [];
        const list = C.items(rows);
        this._list = list;
        const waiting = C.dock(list, this._floor);
        this._meshes = new Map();
        const selected = C.text(this.getSelectedKey());
        list.forEach((p) => {
          const row = rows[p.index];
          const colour = this._colour(ThemeColor.ofRow({ ...row, STATE: (row && row.STATE) || "Information" }));
          const mesh = new T.Mesh(new T.BoxGeometry(1, 1, 1), new T.MeshLambertMaterial({ color: colour }));
          const edges = new T.LineSegments(
            new T.EdgesGeometry(new T.BoxGeometry(1, 1, 1)),
            new T.LineBasicMaterial({ color: this._colour(ThemeColor.base(p.key === selected ? "selected" : "text")) }),
          );
          mesh.add(edges);
          mesh.userData.key = p.key;
          mesh.userData.colour = colour.clone();
          this._meshes.set(p.key, mesh);
          this._cargo.add(mesh);
          this._stand(mesh, p, list, waiting);
        });
        this._balance();
        this._requestRender();
      },

      // a mesh where its item stands: on the floor, on another item, on the dock
      _stand(mesh, p, list, waiting) {
        // a hair smaller than its cells, so that neighbours do not fight
        const inset = 0.06;
        mesh.scale.set(p.w - inset, p.h, p.d - inset);
        if (p.loaded) {
          const at = this._at(p.x + p.w / 2, p.y + p.d / 2);
          mesh.position.set(at.x, C.elevation(list, p) + p.h / 2, at.z);
        } else {
          const slot = waiting.get(p.key) || { x: 0, y: this._floor.d + 2 };
          const at = this._at(slot.x + p.w / 2, slot.y + p.d / 2);
          mesh.position.set(at.x, -this._drop() + p.h / 2, at.z);
        }
      },

      _balance() {
        if (!this._dot) return;
        const b = C.balance(this._list || [], this._floor);
        const at = this._at(b.x, b.y);
        this._dot.position.set(at.x, 0.04, at.z);
        this._dot.visible = this.getShowBalance() && b.count > 0;
      },

      // ------------------------------------------------------------------
      // camera
      // ------------------------------------------------------------------

      _resetView() {
        if (!this._camera || !this._floor) return;
        const floor = this._floor;
        const stage = this._stage();
        const aspect = stage && stage.clientHeight ? stage.clientWidth / stage.clientHeight : 1.6;
        // the floor, the cab in front of it and the dock beside it - at least
        // one row of it, so that the picture stays where it is as the dock empties
        const waiting = C.dock(this._list || [], floor);
        let deepest = floor.d + 5;
        (this._list || []).forEach((p) => {
          const slot = waiting.get(p.key);
          if (slot) deepest = Math.max(deepest, slot.y + p.d);
        });
        // every corner of what stands there against the picture: a long floor
        // fills a wide picture, a square one a high picture
        const T = this._T;
        const edge = deepest - floor.d / 2;
        const points = [
          [-floor.w / 2, 0, edge],
          [floor.w / 2, 0, edge],
        ];
        const box = new T.Box3();
        const take = (object) => {
          box.setFromObject(object);
          if (box.isEmpty()) return;
          [box.min.x, box.max.x].forEach((x) => [box.min.y, box.max.y].forEach((y) => [box.min.z, box.max.z].forEach((z) => points.push([x, y, z]))));
        };
        this._scene.updateMatrixWorld(true);
        this._fixed.children.forEach((child) => {
          if (child !== this._ground && child !== this._dot) take(child);
        });
        this._cargo.children.forEach(take);
        const view = C.fit(points, this.getAzimuth(), this.getTilt(), FOV, aspect);
        const target = view.target;
        const distance = view.distance * 1.05;
        const up = (Math.min(Math.max(this.getTilt(), 5), 89) * Math.PI) / 180;
        const around = (this.getAzimuth() * Math.PI) / 180;
        this._camera.position.set(
          target[0] + distance * Math.cos(up) * Math.sin(around),
          target[1] + distance * Math.sin(up),
          target[2] + distance * Math.cos(up) * Math.cos(around),
        );
        this._camera.near = Math.max(distance / 1000, 0.01);
        this._camera.far = distance * 10;
        this._camera.updateProjectionMatrix();
        this._controls.target.set(target[0], target[1], target[2]);
        this._controls.minDistance = distance / 6;
        this._controls.maxDistance = distance * 3;
        this._controls.update();
        this._requestRender();
      },

      _zoom(factor) {
        if (!this._camera) return;
        const target = this._controls.target;
        const offset = this._vector.copy(this._camera.position).sub(target);
        offset.setLength(Math.min(Math.max(offset.length() / factor, this._controls.minDistance), this._controls.maxDistance));
        this._camera.position.copy(target).add(offset);
        this._controls.update();
        this._requestRender();
      },

      // ------------------------------------------------------------------
      // picking and dragging
      // ------------------------------------------------------------------

      _ray(event) {
        const rect = this._renderer.domElement.getBoundingClientRect();
        this._pointer.set(((event.clientX - rect.left) / rect.width) * 2 - 1, -((event.clientY - rect.top) / rect.height) * 2 + 1);
        this._raycaster.setFromCamera(this._pointer, this._camera);
        return this._raycaster;
      },

      // the item under the pointer, `except` left out
      _itemAt(event, except) {
        const meshes = [...this._meshes.values()].filter((mesh) => mesh.userData.key !== except);
        const hit = this._ray(event).intersectObjects(meshes, false)[0];
        return hit ? hit.object.userData.key : "";
      },

      // the cell of the floor under the pointer: [x, y], also beyond its edges
      _cellAt(event) {
        const hit = this._ray(event).intersectObject(this._slab, false)[0] || this._raycaster.intersectObject(this._ground, false)[0];
        if (!hit) return null;
        return { cell: [hit.point.x + this._floor.w / 2, hit.point.z + this._floor.d / 2], onFloor: hit.object === this._slab };
      },

      _onDown(event) {
        if (!this._renderer || event.button !== 0 || event.isPrimary === false) return;
        const key = this._itemAt(event, "");
        this._down = { x: event.clientX, y: event.clientY, key, moved: false };
        if (key && this.getEditable()) {
          // the picture stays where it is while an item is dragged
          this._controls.enabled = false;
          this._renderer.domElement.setPointerCapture(event.pointerId);
        }
      },

      _onMove(event) {
        const down = this._down;
        if (!down) {
          this._tip(event);
          return;
        }
        if (!down.moved && Math.hypot(event.clientX - down.x, event.clientY - down.y) < CLICK_PX) return;
        down.moved = true;
        if (!down.key || !this.getEditable()) return;
        this._tip(null);
        const target = this._target(event, down.key);
        const result = target ? C.drop(this._list, down.key, target, this._floor) : { ok: false, entry: null };
        down.result = result;
        down.target = target;
        this._preview(down.key, result, event);
      },

      // what the pointer aims at: another item, a cell of the floor, the dock
      _target(event, key) {
        const entry = this._list.find((p) => p.key === key);
        const other = this._itemAt(event, key);
        const base = other && this._list.find((p) => p.key === other);
        if (base && base.loaded) {
          // on an item that itself stands on one: on the lowest of them
          return { on: base.key };
        }
        const at = this._cellAt(event);
        if (!at) return null;
        if (!at.onFloor) return { dock: true };
        return { cell: [Math.min(Math.max(Math.round(at.cell[0] - entry.w / 2), 0), this._floor.w - entry.w), Math.min(Math.max(Math.round(at.cell[1] - entry.d / 2), 0), this._floor.d - entry.d)] };
      },

      // the dragged item where it would stand, green or red
      _preview(key, result, event) {
        const mesh = this._meshes.get(key);
        if (!mesh) return;
        const list = this._list;
        if (result.entry && result.entry.loaded) {
          const others = list.filter((p) => p.key !== key);
          this._stand(mesh, result.entry, [...others, result.entry], new Map());
        } else {
          // over the dock, or nowhere: under the pointer, on the ground
          const at = this._cellAt(event);
          const entry = list.find((p) => p.key === key);
          if (at) {
            const pos = this._at(at.cell[0], at.cell[1]);
            mesh.position.set(pos.x, -this._drop() + entry.h / 2, pos.z);
          }
        }
        mesh.material.color.copy(this._colour(ThemeColor.state(result.ok ? "Success" : "Error")));
        mesh.material.transparent = true;
        mesh.material.opacity = 0.8;
        this._renderer.domElement.style.cursor = result.ok ? "grabbing" : "not-allowed";
        this._requestRender();
      },

      _onUp(event) {
        const down = this._down;
        this._down = null;
        if (!this._renderer || !down) return;
        this._controls.enabled = true;
        this._renderer.domElement.style.cursor = "default";
        if (!down.moved) {
          this._clickOn(down.key);
          return;
        }
        if (!down.key || !this.getEditable()) return;
        const result = down.result;
        if (result && result.ok) this._commit(result.entry, this._actionOf(down.key, result.entry));
        else {
          this._buildItems();
          if (result && result.reason) Util.fireWhenIdle(this, () => this.fireReject({ key: down.key, reason: result.reason }));
        }
        if (event) this._tip(null);
      },

      _cancelDrag() {
        if (!this._down) return;
        this._down = null;
        if (this._controls) this._controls.enabled = true;
        this._buildItems();
      },

      _actionOf(key, entry) {
        const before = this._list.find((p) => p.key === key);
        if (!entry.loaded) return "unload";
        if (entry.on) return "stack";
        return before && before.loaded ? "move" : "load";
      },

      // a click: select the item; one on the dock is loaded at the first free place
      _clickOn(key) {
        if (!key) return;
        const entry = this._list.find((p) => p.key === key);
        this._selectKey(key);
        if (!entry || entry.loaded || !this.getEditable()) return;
        this._loadFirstFree(entry);
      },

      _loadFirstFree(entry) {
        const placed = C.place(this._list, entry, this._floor);
        if (placed) this._commit(placed, "load");
        else {
          const tooHeavy = this._floor.payload > 0 && C.balance(this._list, this._floor).weight + entry.kg > this._floor.payload;
          Util.fireWhenIdle(this, () => this.fireReject({ key: entry.key, reason: tooHeavy ? "payload" : "occupied" }));
        }
      },

      _selectKey(key) {
        if (key === this.getSelectedKey()) return;
        this.setProperty("selectedKey", key, true);
        this._buildItems();
        Util.fireWhenIdle(this, () => this.fireSelect({ key }));
      },

      // the item stands where `entry` says: the rows, the picture, the event
      _commit(entry, action) {
        this.setProperty("items", C.write(this.getItems(), entry), true);
        this.setProperty("selectedKey", entry.key, true);
        this._buildItems();
        Util.fireWhenIdle(this, () => this.fireChange({ key: entry.key, action }));
      },

      _onKey(event) {
        const list = this._list || [];
        if (!list.length) return;
        const key = this.getSelectedKey();
        const index = list.findIndex((p) => p.key === key);
        if (event.key === "Tab") {
          const next = index + (event.shiftKey ? -1 : 1);
          // past the last item the focus leaves the picture
          if (next < 0 || next >= list.length) return;
          event.preventDefault();
          this._selectKey(list[next].key);
          return;
        }
        const entry = list[index];
        if (!entry || !this.getEditable()) return;
        const step = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[event.key];
        let result = null;
        let action = "move";
        if (step && entry.loaded && !entry.on) {
          result = C.drop(list, entry.key, { cell: [entry.x + step[0], entry.y + step[1]] }, this._floor);
        } else if (event.key === "t" || event.key === "T") {
          result = C.turn(list, entry.key, this._floor);
          action = "turn";
        } else if ((event.key === "Delete" || event.key === "Backspace") && entry.loaded) {
          result = C.drop(list, entry.key, { dock: true }, this._floor);
          action = "unload";
        } else if (event.key === "Enter" && !entry.loaded) {
          event.preventDefault();
          this._loadFirstFree(entry);
          return;
        } else return;
        event.preventDefault();
        if (result.ok) this._commit(result.entry, action);
        else Util.fireWhenIdle(this, () => this.fireReject({ key: entry.key, reason: result.reason }));
      },

      // the title, the text and the weight of the item under the pointer
      _tip(event) {
        const tip = document.getElementById(`${this.getId()}-tip`);
        if (!tip) return;
        const key = event && this._renderer ? this._itemAt(event, "") : "";
        const entry = key && this._list.find((p) => p.key === key);
        if (!entry) {
          tip.style.display = "none";
          if (this._renderer && !this._down) this._renderer.domElement.style.cursor = "default";
          return;
        }
        const row = (this.getItems() || [])[entry.index];
        tip.textContent = "";
        [C.text(row?.TITLE) || entry.key, C.text(row?.TEXT)].filter(Boolean).forEach((line, i) => {
          const div = document.createElement("div");
          div.textContent = line;
          if (i === 0) div.style.fontWeight = "bold";
          tip.appendChild(div);
        });
        const rect = this.getDomRef().getBoundingClientRect();
        tip.style.left = `${event.clientX - rect.left + 14}px`;
        tip.style.top = `${event.clientY - rect.top + 14}px`;
        tip.style.display = "block";
        this._renderer.domElement.style.cursor = this.getEditable() ? "grab" : "pointer";
      },

      // ------------------------------------------------------------------
      // drawing
      // ------------------------------------------------------------------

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

      setItems(value) {
        this.setProperty("items", value, true);
        // not from under the finger: the drop draws anew
        if (this._renderer && !this._down) this._buildItems();
        return this;
      },

      setSelectedKey(value) {
        this.setProperty("selectedKey", value, true);
        if (this._renderer && !this._down) this._buildItems();
        return this;
      },

      _refloor() {
        if (!this._renderer) return;
        this._buildFloor();
        this._buildItems();
        this._resetView();
      },

      setFloorWidth(value) {
        this.setProperty("floorWidth", value, true);
        this._refloor();
        return this;
      },

      setFloorDepth(value) {
        this.setProperty("floorDepth", value, true);
        this._refloor();
        return this;
      },

      setPayload(value) {
        this.setProperty("payload", value, true);
        if (this._renderer) this._floor = this._deck();
        return this;
      },

      setVehicle(value) {
        this.setProperty("vehicle", value, true);
        this._refloor();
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
        this._meshes = new Map();
        this._down = null;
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
            if (!button) return;
            const action = button.dataset.action;
            if (action === "home") this._resetView();
            if (action === "in") this._zoom(1.25);
            if (action === "out") this._zoom(1 / 1.25);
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
          .catch((e) => Util.logError("CargoLoad: library not available", e));
      },

      exit() {
        this._destroyScene();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          rm.openStart("div", control);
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
