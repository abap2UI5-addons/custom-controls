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
          // a driver's cab in front of the floor and wheels under it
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

      // the floor, its grid, and - for a vehicle - the cab and the wheels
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

        if (this.getVehicle()) {
          const drop = this._drop();
          const dark = new T.MeshLambertMaterial({ color: 0x2b2f33 });
          const steel = new T.MeshLambertMaterial({ color: this._colour(ThemeColor.base("label")) });
          // the frame under the floor
          const frame = new T.Mesh(new T.BoxGeometry(floor.w, drop * 0.25, floor.d * 0.5), steel);
          frame.position.y = -SLAB - drop * 0.125;
          this._fixed.add(frame);
          // the cab, standing on the ground in front of the floor
          const cabSize = this._cab();
          const cabHeight = drop + cabSize * 0.75;
          const cab = new T.Mesh(
            new T.BoxGeometry(cabSize, cabHeight, floor.d),
            new T.MeshLambertMaterial({ color: this._colour(ThemeColor.state("Information")) }),
          );
          cab.position.set(-floor.w / 2 - cabSize / 2 - 0.3, cabHeight / 2 - drop * 0.6, 0);
          this._fixed.add(cab);
          // an axle under the cab, two at the rear
          const radius = drop * 0.48;
          const wheel = new T.CylinderGeometry(radius, radius, Math.min(floor.d * 0.14, 0.9), 24);
          const rear = floor.w / 2 - Math.max(floor.w * 0.1, radius * 1.4);
          [-floor.w / 2 - cabSize / 2 - 0.3, rear, rear - radius * 2.3].forEach((x) => {
            [-floor.d / 2 + 0.45, floor.d / 2 - 0.45].forEach((z) => {
              const mesh = new T.Mesh(wheel, dark);
              mesh.rotation.x = Math.PI / 2;
              mesh.position.set(x, -drop + radius, z);
              this._fixed.add(mesh);
            });
          });
        }

        // the centre of mass
        const dot = new T.Mesh(new T.CylinderGeometry(0.28, 0.28, 0.06, 20), new T.MeshBasicMaterial({ color: this._colour(ThemeColor.state("Error")), depthTest: false }));
        dot.renderOrder = 6;
        this._fixed.add(dot);
        this._dot = dot;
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
