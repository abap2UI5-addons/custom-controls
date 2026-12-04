// z2ui5_cci.cc.Kanban - a board of columns with cards the user drags from
// one column to the next and up and down inside one, with SortableJS.
//
// Opportunities from lead to won, orders from open to shipped, tasks from to
// do to done: two ABAP tables, one row per column and one per card, and the
// order of the card rows is the order of the cards in their column. A card
// shows a title, a subtitle, a text, tags and an info line (a due date, an
// amount) and the colour of its state as a stripe on the left; a column a
// title, an info line (a total) and how many cards it holds - against its WIP
// limit, with the header in the colour of a warning when the limit is reached
// and of an error when it is exceeded.
//
// A card that is dropped changes the bound table: its row gets the new
// COLUMN and moves to its new place among the rows, every other row stays as
// it was. Then `cardMove` is raised once, with the key, the column it came
// from, the column it went to and its position there - the ABAP handler reads
// its own table. A click on a card raises `cardPress`. A column is folded to
// a narrow strip with the button in its header, which writes COLLAPSED back
// into the column table.
//
// The DOM stays UI5's: SortableJS moves the card's node while it is dragged,
// and on the drop the node goes back where the last rendering put it before
// the rows change - the move is then drawn from the rows like any other
// change, and the renderer (apiVersion 2, which patches the DOM it finds)
// never meets a DOM it did not write. The SortableJS of every list is made
// anew after each rendering; the focus and how far the board and the columns
// are scrolled survive one. Rows that arrive during a drag are drawn after the
// drop, and a rendering the drag cannot wait for gives it up.
//
// With the keyboard: Tab reaches the cards, the arrow keys go from card to
// card, Enter or Space presses one, and Ctrl with an arrow key moves it - up
// or down in its column, into the column on the left or right. A move is
// announced to a screen reader.
//
// Plain HTML: the board is drawn by the renderer and follows the theme
// through its CSS variables. SortableJS (lib/sortable.js, loaded on first
// use) only does the dragging, with the mouse or a finger - it evaluates no
// string and fetches nothing. A card in DISABLED stays where it is.
sap.ui.define(
  ["sap/ui/core/Control", "z2ui5_cci/cc/Util", "z2ui5_cci/cc/LibUrls", "z2ui5_cci/cc/KanbanMath", "z2ui5_cci/cc/ThemeColor"],
  (Control, Util, LibUrls, KanbanMath, ThemeColor) => {
    "use strict";

    const STYLE_ID = "z2ui5-cci-kanban-style";

    // UI5 theme parameters with a fallback, so the board follows the theme
    // and still has a colour on a page that defines none of them
    const CSS = `
.z2ui5CciKanban{box-sizing:border-box;font-family:var(--sapFontFamily,Arial,Helvetica,sans-serif);
font-size:var(--sapFontSize,.875rem);color:var(--sapTextColor,#32363a)}
.z2ui5CciKanbanBoard{display:flex;gap:.5rem;align-items:stretch;height:100%;overflow-x:auto;padding-bottom:.25rem;box-sizing:border-box}
.z2ui5CciKanbanColumn{display:flex;flex-direction:column;flex:0 0 auto;box-sizing:border-box;min-height:8rem;
background:var(--sapGroup_ContentBackground,#fff);border:1px solid var(--sapGroup_TitleBorderColor,#d9d9d9);
border-top:3px solid var(--sapGroup_TitleBorderColor,#d9d9d9);border-radius:.25rem}
.z2ui5CciKanbanHead{display:flex;flex-wrap:wrap;align-items:center;gap:.25rem;padding:.5rem;
border-bottom:1px solid var(--sapGroup_TitleBorderColor,#d9d9d9)}
.z2ui5CciKanbanTitle{font-weight:bold;flex:1 1 auto;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.z2ui5CciKanbanCount{font-size:var(--sapFontSmallSize,.75rem);padding:0 .375rem;border-radius:.625rem;
background:var(--sapNeutralBackground,#f4f4f4);border:1px solid var(--sapNeutralBorderColor,#6a6d70);white-space:nowrap}
.z2ui5CciKanbanHeadInfo{flex:1 0 100%;font-size:var(--sapFontSmallSize,.75rem);color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciKanbanReached .z2ui5CciKanbanHead{background:var(--sapWarningBackground,#fef7f1)}
.z2ui5CciKanbanReached .z2ui5CciKanbanCount{border-color:var(--sapCriticalColor,#e9730c);color:var(--sapCriticalTextColor,#e9730c)}
.z2ui5CciKanbanExceeded .z2ui5CciKanbanHead{background:var(--sapErrorBackground,#ffebeb)}
.z2ui5CciKanbanExceeded .z2ui5CciKanbanCount{border-color:var(--sapNegativeColor,#bb0000);color:var(--sapNegativeTextColor,#bb0000);font-weight:bold}
.z2ui5CciKanbanToggle{width:1.5rem;height:1.5rem;padding:0;cursor:pointer;border-radius:.25rem;line-height:1;
border:1px solid var(--sapButton_Lite_BorderColor,transparent);background:var(--sapButton_Lite_Background,transparent);
color:var(--sapButton_Lite_TextColor,#0854a0);font-size:.75rem}
.z2ui5CciKanbanList{flex:1 1 auto;display:flex;flex-direction:column;gap:.5rem;padding:.5rem;overflow-y:auto;min-height:4rem}
.z2ui5CciKanbanCard{position:relative;box-sizing:border-box;padding:.5rem .5rem .5rem .75rem;cursor:grab;
background:var(--sapTile_Background,#fff);border:1px solid var(--sapTile_BorderColor,#d9d9d9);border-radius:.25rem;
border-left:4px solid var(--sapNeutralColor,#6a6d70);
box-shadow:var(--sapContent_Shadow0,0 0 .125rem 0 rgba(0,0,0,.15));user-select:none;-webkit-user-select:none;touch-action:manipulation}
.z2ui5CciKanbanCard:focus{outline:2px solid var(--sapContent_FocusColor,#000);outline-offset:1px}
.z2ui5CciKanbanCard:hover{background:var(--sapTile_Hover_Background,#f5f5f5)}
.z2ui5CciKanbanFixed .z2ui5CciKanbanCard,.z2ui5CciKanbanCard.z2ui5CciKanbanDisabled{cursor:pointer}
.z2ui5CciKanbanDisabled{opacity:.7}
.z2ui5CciKanbanCardTitle{font-weight:bold;overflow-wrap:anywhere}
.z2ui5CciKanbanCardSub,.z2ui5CciKanbanCardInfo{font-size:var(--sapFontSmallSize,.75rem);color:var(--sapContent_LabelColor,#6a6d70)}
.z2ui5CciKanbanCardText{margin-top:.25rem;overflow-wrap:anywhere}
.z2ui5CciKanbanCardInfo{margin-top:.25rem;font-weight:bold}
.z2ui5CciKanbanTags{display:flex;flex-wrap:wrap;gap:.25rem;margin-top:.25rem}
.z2ui5CciKanbanTag{font-size:var(--sapFontSmallSize,.75rem);padding:0 .375rem;border-radius:.25rem;
background:var(--sapInformationBackground,#f5faff);border:1px solid var(--sapInformationBorderColor,#0a6ed1)}
.z2ui5CciKanbanGhost{opacity:.4}
.z2ui5CciKanbanChosen{box-shadow:var(--sapContent_Shadow2,0 .625rem 1.875rem 0 rgba(0,0,0,.15))}
.z2ui5CciKanbanColumn.z2ui5CciKanbanCollapsed{min-width:2.75rem;width:2.75rem}
.z2ui5CciKanbanCollapsed .z2ui5CciKanbanHead{flex-direction:column;flex-wrap:nowrap;border-bottom:0;height:100%}
.z2ui5CciKanbanCollapsed .z2ui5CciKanbanTitle{writing-mode:vertical-rl;white-space:nowrap;flex:0 1 auto}
.z2ui5CciKanbanCollapsed .z2ui5CciKanbanHeadInfo{display:none}
.z2ui5CciKanbanLive{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0);white-space:nowrap}
`;

    function ensureStyle() {
      if (document.getElementById(STYLE_ID)) return;
      const tag = document.createElement("style");
      tag.id = STYLE_ID;
      tag.textContent = CSS;
      document.head.appendChild(tag);
    }

    // the colour of a stripe or an accent: the row's own, else its state's
    const colour = (entry, none) => entry.color || (entry.state ? ThemeColor.state(entry.state) : none);

    const ARROWS = { ArrowUp: "up", ArrowDown: "down", ArrowLeft: "left", ArrowRight: "right" };

    return Control.extend("z2ui5_cci.cc.Kanban", {
      metadata: {
        properties: {
          // [{ KEY, TITLE, INFO, STATE, COLOR, LIMIT, COLLAPSED }] - bind
          // two-way to keep a column folded
          columns: { type: "object[]", defaultValue: [] },
          // [{ KEY, COLUMN, TITLE, SUBTITLE, TEXT, INFO, STATE, COLOR, TAGS,
          //    DISABLED }] - bind two-way to read moves back
          cards: { type: "object[]", defaultValue: [] },
          // cards can be dragged and moved with the keyboard
          editable: { type: "boolean", defaultValue: true },
          // the width of a column
          columnWidth: { type: "string", defaultValue: "16rem" },
          width: { type: "string", defaultValue: "100%" },
          // empty: as high as the cards need; else the columns scroll
          height: { type: "string", defaultValue: "" },
          libUrl: { type: "string", defaultValue: LibUrls.sortable },
        },
        events: {
          // a card was dropped somewhere else; `cards` holds the new order
          cardMove: {
            parameters: {
              key: { type: "string" },
              // the column it came from and the one it went to
              from: { type: "string" },
              to: { type: "string" },
              // its position in that column, counted from 0
              index: { type: "int" },
            },
          },
          // a card was clicked, or Enter or Space pressed on it
          cardPress: { parameters: { key: { type: "string" } } },
        },
      },

      _board() {
        return KanbanMath.board(this.getColumns(), this.getCards());
      },

      _signature() {
        return KanbanMath.signature(this.getColumns(), this.getCards());
      },

      // a table changed: draw again - unless it says what is already drawn,
      // e.g. the rows of a move coming back from the server. Not in the
      // middle of a drag: the rendering would take the card from under the
      // finger, so it waits for the drop.
      _refresh() {
        if (this._drawn === undefined || this._drawn === this._signature()) return;
        if (this._drag) this._stale = true;
        else this.invalidate();
      },

      setColumns(value) {
        this.setProperty("columns", value, true);
        this._refresh();
        return this;
      },

      setCards(value) {
        this.setProperty("cards", value, true);
        this._refresh();
        return this;
      },

      // a card goes to column `to` at `index`: the rows, the event, a new
      // drawing, the focus back on the card and a word for a screen reader
      _commit(key, to, index) {
        const columnKeys = KanbanMath.columns(this.getColumns()).map((col) => col.key);
        const moved = KanbanMath.move(this.getCards(), columnKeys, key, to, index);
        if (moved) {
          this.setProperty("cards", moved.rows, true);
          const col = KanbanMath.columns(this.getColumns()).find((entry) => entry.key === moved.to);
          this._announce = `${key}: ${col ? col.title : moved.to}, ${moved.index + 1}`;
        }
        // drawn again from the rows - also when they did not change, so that
        // nothing SortableJS did to the DOM is left over
        this.invalidate();
        if (moved) this.fireCardMove({ key, from: moved.from, to: moved.to, index: moved.index });
      },

      // the cards of a list, without what SortableJS may have put in
      _cardsOf(list) {
        return Array.prototype.filter.call(list.children, (node) => node.classList.contains("z2ui5CciKanbanCard"));
      },

      // a drag begins: where the card was drawn, to put it back there
      _onStart(event) {
        const item = event.item;
        this._drag = {
          item,
          from: event.from,
          at: this._cardsOf(event.from).indexOf(item),
          focus: document.activeElement === item,
        };
      },

      // The card SortableJS moved goes back to where the last rendering drew
      // it, so that the DOM is again what UI5 wrote: the renderer of
      // apiVersion 2 patches the DOM it finds node by node, and it must find
      // its own. The move itself then arrives as rows and is drawn from them.
      _putBack(drag) {
        const { item, from, at } = drag;
        if (!item || !from) return;
        // a node that is taken out loses the focus: only when it must
        if (item.parentNode === from && this._cardsOf(from).indexOf(item) === at) return;
        if (item.parentNode) item.parentNode.removeChild(item);
        from.insertBefore(item, this._cardsOf(from)[at] || null);
      },

      _onEnd(event) {
        const drag = this._drag;
        this._drag = null;
        // a rendering during the drag already put the card back
        if (!drag) return;
        this._draggedAt = Date.now();
        const item = event.item;
        const list = event.to;
        const key = item ? item.getAttribute("data-key") : "";
        const to = list ? list.getAttribute("data-column") : "";
        const index = list ? this._cardsOf(list).indexOf(item) : -1;
        this._putBack(drag);
        const stale = this._stale;
        this._stale = false;
        if (drag.focus) this._focusKey = key;
        if (!key || !to || index < 0 || (event.from === event.to && drag.at === index)) {
          // nothing moved; rows that arrived during the drag are drawn now
          if (stale) this.invalidate();
          else {
            this._focusKey = undefined;
            if (drag.focus && item && document.activeElement !== item) item.focus({ preventScroll: true });
          }
          return;
        }
        this._commit(key, to, index);
      },

      _destroySortables() {
        (this._sortables || []).forEach((sortable) => {
          try {
            sortable.destroy();
          } catch (e) {
            Util.logError("Kanban: could not destroy the drag and drop", e);
          }
        });
        this._sortables = [];
      },

      _createSortables() {
        const Sortable = window.Sortable;
        const root = this.getDomRef();
        if (!Sortable || !root || !this.getEditable()) return;
        this._destroySortables();
        // one group per board: two boards on a page do not swap cards
        const group = `z2ui5CciKanban-${this.getId()}`;
        root.querySelectorAll(".z2ui5CciKanbanList").forEach((list) => {
          this._sortables.push(
            Sortable.create(list, {
              group,
              draggable: ".z2ui5CciKanbanCard",
              filter: ".z2ui5CciKanbanDisabled",
              // a click on a disabled card is still a press
              preventOnFilter: false,
              animation: 150,
              // on a touch screen a finger scrolls; it drags after a moment
              delay: 150,
              delayOnTouchOnly: true,
              emptyInsertThreshold: 24,
              ghostClass: "z2ui5CciKanbanGhost",
              chosenClass: "z2ui5CciKanbanChosen",
              onStart: (event) => this._onStart(event),
              onEnd: (event) => this._onEnd(event),
            }),
          );
        });
      },

      _card(node) {
        return node && node.closest ? node.closest(".z2ui5CciKanbanCard") : null;
      },

      onclick(event) {
        const toggle = event.target.closest ? event.target.closest("button[data-toggle]") : null;
        if (toggle) {
          const rows = KanbanMath.toggle(this.getColumns(), toggle.getAttribute("data-toggle"));
          if (rows) {
            this.setProperty("columns", rows, true);
            this.invalidate();
          }
          return;
        }
        const card = this._card(event.target);
        // the click that ends a drag is not a press
        if (!card || Date.now() - (this._draggedAt || 0) < 300) return;
        this.fireCardPress({ key: card.getAttribute("data-key") });
      },

      onkeydown(event) {
        const card = this._card(event.target);
        if (!card || event.target !== card) return;
        const key = card.getAttribute("data-key");
        if (event.key === "Enter" || event.key === " ") {
          event.preventDefault();
          this.fireCardPress({ key });
          return;
        }
        const direction = ARROWS[event.key];
        if (!direction) return;
        event.preventDefault();
        const board = this._board();
        if (event.ctrlKey || event.metaKey) {
          if (!this.getEditable() || card.classList.contains("z2ui5CciKanbanDisabled")) return;
          const target = KanbanMath.step(board, key, direction);
          if (!target) return;
          this._focusKey = key;
          this._commit(key, target.to, target.index);
          return;
        }
        // without a modifier the focus walks: up and down in the column, left
        // and right to the card at the same height next door
        const open = board.filter((col) => !col.collapsed && col.cards.length);
        const c = open.findIndex((col) => col.cards.some((entry) => entry.key === key));
        if (c < 0) return;
        const at = open[c].cards.findIndex((entry) => entry.key === key);
        let next;
        if (direction === "up") next = open[c].cards[at - 1];
        else if (direction === "down") next = open[c].cards[at + 1];
        else {
          const col = open[c + (direction === "left" ? -1 : 1)];
          next = col && col.cards[Math.min(at, col.cards.length - 1)];
        }
        if (next) this._focus(next.key);
      },

      _focus(key, preventScroll) {
        const root = this.getDomRef();
        if (!root) return;
        const node = Array.prototype.find.call(
          root.querySelectorAll(".z2ui5CciKanbanCard"),
          (entry) => entry.getAttribute("data-key") === key,
        );
        if (node && document.activeElement !== node) node.focus({ preventScroll: Boolean(preventScroll) });
      },

      // What a rendering must not lose: how far the board and each column
      // are scrolled, and which card or header button has the focus - by its
      // key, because the patcher reuses a node for whatever card is drawn at
      // its place, and a string rendering replaces the nodes altogether.
      _saveView() {
        const root = this.getDomRef();
        if (!root) return;
        const board = root.querySelector(".z2ui5CciKanbanBoard");
        const tops = {};
        root.querySelectorAll(".z2ui5CciKanbanList").forEach((list) => {
          tops[list.getAttribute("data-column")] = list.scrollTop;
        });
        const active = document.activeElement;
        const inside = active && active !== root && root.contains(active);
        this._view = {
          left: board ? board.scrollLeft : 0,
          tops,
          card: inside && active.classList.contains("z2ui5CciKanbanCard") ? active.getAttribute("data-key") : undefined,
          toggle: inside && active.hasAttribute("data-toggle") ? active.getAttribute("data-toggle") : undefined,
        };
      },

      _restoreView() {
        const view = this._view;
        this._view = undefined;
        const root = this.getDomRef();
        if (!root) return;
        if (view) {
          const board = root.querySelector(".z2ui5CciKanbanBoard");
          if (board && board.scrollLeft !== view.left) board.scrollLeft = view.left;
          root.querySelectorAll(".z2ui5CciKanbanList").forEach((list) => {
            const top = view.tops[list.getAttribute("data-column")];
            if (top !== undefined && list.scrollTop !== top) list.scrollTop = top;
          });
        }
        // a card moved with the keyboard or the mouse is scrolled into view
        if (this._focusKey !== undefined) {
          this._focus(this._focusKey, false);
          this._focusKey = undefined;
        } else if (view && view.card !== undefined) this._focus(view.card, true);
        else if (view && view.toggle !== undefined) {
          const button = Array.prototype.find.call(
            root.querySelectorAll("button[data-toggle]"),
            (entry) => entry.getAttribute("data-toggle") === view.toggle,
          );
          if (button && document.activeElement !== button) button.focus({ preventScroll: true });
        }
      },

      onBeforeRendering() {
        // a rendering in the middle of a drag - the app changed something
        // else: the drag is given up and the card put back first
        if (this._drag) {
          const Sortable = window.Sortable;
          const source = Sortable && Sortable.get(this._drag.from);
          // destroyed in the middle of a native drag, SortableJS leaves its
          // dragend listener on the card, which then fails on the drop
          if (source) this._drag.item.removeEventListener("dragend", source, false);
          const ghost = Sortable && Sortable.ghost;
          if (ghost && ghost.parentNode) ghost.parentNode.removeChild(ghost);
          this._putBack(this._drag);
          this._drag = null;
          this._stale = false;
        }
        this._saveView();
        this._destroySortables();
      },

      onAfterRendering() {
        this._drawn = this._signature();
        this._restoreView();
        const live = document.getElementById(`${this.getId()}-live`);
        if (live && this._announce) {
          live.textContent = this._announce;
          this._announce = "";
        }
        if (!this.getEditable()) return;
        Util.loadScript(this.getLibUrl(), () => typeof window.Sortable === "function")
          .then(() => {
            if (Util.isDestroyed(this)) return;
            this._createSortables();
          })
          .catch((e) => Util.logError("Kanban: library not available", e));
      },

      exit() {
        this._destroySortables();
      },

      renderer: {
        apiVersion: 2,
        render(rm, control) {
          ensureStyle();
          const editable = control.getEditable();
          const board = control._board();

          rm.openStart("div", control);
          rm.class("z2ui5CciKanban");
          if (!editable) rm.class("z2ui5CciKanbanFixed");
          rm.attr("role", "region");
          rm.attr("aria-label", "Kanban board");
          rm.style("position", "relative");
          rm.style("width", Util.toCssSize(control.getWidth()));
          if (control.getHeight()) rm.style("height", Util.toCssSize(control.getHeight()));
          rm.openEnd();

          rm.openStart("div", `${control.getId()}-live`);
          rm.class("z2ui5CciKanbanLive");
          rm.attr("aria-live", "polite");
          rm.openEnd();
          rm.close("div");

          rm.openStart("div");
          rm.class("z2ui5CciKanbanBoard");
          rm.openEnd();

          board.forEach((col) => {
            rm.openStart("div");
            rm.class("z2ui5CciKanbanColumn");
            if (col.collapsed) rm.class("z2ui5CciKanbanCollapsed");
            if (col.load === "reached") rm.class("z2ui5CciKanbanReached");
            if (col.load === "exceeded") rm.class("z2ui5CciKanbanExceeded");
            rm.attr("role", "group");
            rm.attr("aria-label", `${col.title}, ${KanbanMath.countText(col.count, col.limit)}`);
            const accent = colour(col, "");
            if (accent) rm.style("border-top-color", accent);
            if (!col.collapsed) rm.style("width", Util.toCssSize(control.getColumnWidth()));
            rm.openEnd();

            rm.openStart("div");
            rm.class("z2ui5CciKanbanHead");
            rm.openEnd();
            rm.openStart("button");
            rm.class("z2ui5CciKanbanToggle");
            rm.attr("type", "button");
            rm.attr("data-toggle", col.key);
            rm.attr("aria-expanded", String(!col.collapsed));
            rm.attr("title", col.collapsed ? "Expand" : "Collapse");
            rm.attr("aria-label", `${col.collapsed ? "Expand" : "Collapse"} ${col.title}`);
            rm.openEnd();
            rm.text(col.collapsed ? "▸" : "▾");
            rm.close("button");
            rm.openStart("span");
            rm.class("z2ui5CciKanbanTitle");
            rm.attr("title", col.title);
            rm.openEnd();
            rm.text(col.title);
            rm.close("span");
            rm.openStart("span");
            rm.class("z2ui5CciKanbanCount");
            if (col.load) rm.attr("title", col.load === "exceeded" ? "WIP limit exceeded" : "WIP limit reached");
            rm.openEnd();
            rm.text(KanbanMath.countText(col.count, col.limit));
            rm.close("span");
            if (col.info) {
              rm.openStart("div");
              rm.class("z2ui5CciKanbanHeadInfo");
              rm.openEnd();
              rm.text(col.info);
              rm.close("div");
            }
            rm.close("div");

            if (!col.collapsed) {
              rm.openStart("div");
              rm.class("z2ui5CciKanbanList");
              rm.attr("role", "list");
              rm.attr("data-column", col.key);
              rm.openEnd();
              col.cards.forEach((card) => {
                rm.openStart("div");
                rm.class("z2ui5CciKanbanCard");
                if (card.disabled) rm.class("z2ui5CciKanbanDisabled");
                rm.attr("role", "listitem");
                rm.attr("tabindex", "0");
                rm.attr("data-key", card.key);
                rm.attr("aria-label", [card.title || card.key, card.subtitle, card.info].filter(Boolean).join(", "));
                if (card.disabled) rm.attr("aria-disabled", "true");
                const stripe = colour(card, "");
                if (stripe) rm.style("border-left-color", stripe);
                rm.openEnd();
                [
                  ["z2ui5CciKanbanCardTitle", card.title],
                  ["z2ui5CciKanbanCardSub", card.subtitle],
                  ["z2ui5CciKanbanCardText", card.text],
                ].forEach(([cls, value]) => {
                  if (!value) return;
                  rm.openStart("div");
                  rm.class(cls);
                  rm.openEnd();
                  rm.text(value);
                  rm.close("div");
                });
                if (card.tags.length) {
                  rm.openStart("div");
                  rm.class("z2ui5CciKanbanTags");
                  rm.openEnd();
                  card.tags.forEach((tag) => {
                    rm.openStart("span");
                    rm.class("z2ui5CciKanbanTag");
                    rm.openEnd();
                    rm.text(tag);
                    rm.close("span");
                  });
                  rm.close("div");
                }
                if (card.info) {
                  rm.openStart("div");
                  rm.class("z2ui5CciKanbanCardInfo");
                  rm.openEnd();
                  rm.text(card.info);
                  rm.close("div");
                }
                rm.close("div");
              });
              rm.close("div");
            }
            rm.close("div");
          });

          rm.close("div");
          rm.close("div");
        },
      },
    });
  },
);
