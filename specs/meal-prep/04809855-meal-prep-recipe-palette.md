---
session_hash: 04809855
title: Meal-prep app G2c — shared recipe palette with drag and tap-to-place
author: DJ
scribe: Karl
created: 2026-12-21
completion_date: TBD — set by DJ at approval
story_points: 5 (sub-task G2c; follows G2a stacked plan and G2b five slots; G3 shopping across weeks is separate)
status: approved
---

# Meal-prep app G2c — shared recipe palette

## Summary
`/plan` gets one searchable palette of all active recipes, sticky at the top of the window so it stays in reach while scrolling across the four stacked weeks. DJ drags a recipe card onto any slot in any editable week, or taps a card and then taps a slot (this works on phones, where drag-and-drop does not). A drop adds the recipe to that week's pool automatically and places it with the existing rules (auto-fill to Sunday, stop at an occupied slot or a fast), in one step. The per-week "add to pool" form and the per-week draggable cards go away; each week keeps its recipe list, batches and multiplier, plus a small "Add extra" form for sides (dressings and the like) that must not take a slot. This replaces the per-week pool described in B and G2a.

## User requirements
- DJ needs one place to find any recipe and put it on any slot in any week so that planning a month does not mean opening each week's section first.
- DJ needs to search the palette by name and tag so that a recipe is found quickly among 40+.
- DJ needs tap-to-place so that the planner works on a phone.
- DJ needs sides such as dressings to still be addable as extras that never take a slot.
- Not for: moving a placed meal by dragging, copying a week forward, shopping across weeks (G3), users (U1), favorites-first sorting.

## Scope of work
- **Palette** (rendered once on `/plan`, not per week):
  - A sticky panel (`position:sticky; top:0`, about one third of the window height, scrolls inside itself) inside a `<details open>` so it can be collapsed, summary "Recipes (N)".
  - A search box (`type="search"`) and one draggable card per active recipe: name, yield, keeps days, tags. Inactive recipes are not listed. Cards are keyboard reachable (`tabindex="0"`, `role="button"`, `aria-pressed`).
  - Search filters the cards on the page as DJ types, matching name or tag, case-insensitive, with no server call; clearing the box shows all cards again. A count ("12 of 42") shows how many match.
- **Place route:** `POST /plan/place` with `week`, `start`, `day`, `meal`, `recipe_id`:
  - Same gates as the other plan POSTs: `week` must be a Monday (400), a past week is 403, a locked week is 403.
  - Bad `day` or `meal` is 400; an unknown recipe is 400 ("Recipe not found."); an inactive recipe is 400 ("Recipe is inactive.").
  - If the recipe is already in that week's pool, its row is reused (no duplicate). If that row is an extra, the request is 400 ("Extras cannot take a meal slot.") and nothing changes.
  - Otherwise the recipe is added to the pool (snapshot of name, servings, keeps days, protein; not an extra) and placed on (day, meal) with the existing assign rules (replaces what is there, fills the same meal on following days up to Sunday while empty, stops at an occupied slot or a fast).
  - All-or-nothing: on any error no pool row is created and no meal changes. On success: redirect to `/plan?start=<start>#week-<week>` (same fallback rules as the other POSTs).
- **Drag:** a drag from a palette card to an editable cell posts to `/plan/place` with that cell's week, day and meal, then reloads. Read-only cells (locked or past weeks) have no drop target. The old "a card only drops inside its own week" guard goes away; palette cards are week-agnostic.
- **Tap-to-place:** tapping (or Enter/Space on) a palette card selects it (visible highlight, `aria-pressed="true"`); tapping it again clears the selection. While a card is selected, tapping an editable cell (outside its select, buttons and links) posts to `/plan/place` for that cell. The per-cell select keeps working as it does today.
- **Per-week section (collapsed `<details>`):**
  - Removed: the "add recipe" select and the draggable pool cards.
  - Kept: the "Recipes this week" list (name, yield, keeps, extra badge, Remove), "What to make" with batches, the protein total and the week multiplier.
  - New: a small "Add extra" form (a recipe select plus a button; it posts to the existing `/plan/pool/add` with the extra box on). Extras still never take a slot.
- No schema change. `/plan/pool/add`, `/plan/pool/remove` and `/plan/assign` keep their fields and rules.
- Tests update for the removed UI (the drag-card and per-week add-form assertions), add the place route, palette, search markup and tap-to-place markup; README line updated.

## Out of scope
- Moving a placed meal between slots or weeks by dragging; copying a week forward.
- Shopping across several weeks (G3), intake and ratings (D), users (U1).
- Sorting the palette by favorites or filtering by active tags beyond the search box.
- Any schema change; changes to the home or calendar pages.

## Acceptance criteria
- [ ] AC1: `/plan` has exactly one palette (not one per week): a collapsible, sticky panel with a search box and one card per active recipe (no inactive ones), each card carrying its id, name and tags; the out-of-range 400 page has none.
- [ ] AC2: `POST /plan/place` adds a recipe not yet in the week's pool and places it in one step (snapshot saved, auto-fill to Sunday, stops at an occupied slot or a fast); it reuses an existing pool row without duplicating it; it works for all five meals; it redirects to `/plan?start=<start>#week-<week>`.
- [ ] AC3: `/plan/place` rules: past or locked week 403; non-Monday week, bad day, bad meal, unknown recipe, inactive recipe 400; an existing extra in the pool 400; on every error no pool row is created and no meal changes.
- [ ] AC4: Dragging a palette card onto a cell of any editable week (not just the first) places it there and only there; cells in locked or past weeks have no drop target.
- [ ] AC5: Tap-to-place: tapping a card selects it (highlight, `aria-pressed="true"`), tapping a cell then places it; tapping the card again clears the selection; the cell's own select, buttons and links are not hijacked.
- [ ] AC6: Search filters the cards by name and tag, case-insensitive, on the page with no server call; an empty box shows all cards; the count matches.
- [ ] AC7: Each week's section no longer has the add-recipe form or draggable cards; it keeps the recipe list with Remove, "What to make", batches, the protein total and the multiplier, and an "Add extra" form that adds an extra which still cannot take a slot (400 on assign).
- [ ] AC8: No schema change and viewing creates no rows; the page uses the shared layout and only v6 classes that exist; no horizontal page scroll at 375 px; the palette takes at most about a third of the window height and scrolls inside itself; text contrast stays at least 4.5 : 1; all earlier suites are updated and green.

**Example (today = 2026-12-21):** On `/plan`, drag "Carrot Ribbon Salad" from the palette onto Wednesday snack in the week of Jan 4. The week's pool gains the recipe, Wednesday snack shows it, and a recipe that covers 2 days also fills Thursday snack. Typing "chick" shows only the matching cards. On a phone, tap "La Scala Chopped Salad", tap Monday lunch in the week of Dec 28, and it is placed. A locked week shows no drop targets.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Add the palette, `/plan/place`, drag and tap-to-place script, per-week "Add extra", remove the old pool UI; update tests | AC1–AC8 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; the work is in `plan-routes.ts`, `plan.ts` and the tests.
- Bound by Guardrails below.

## Implementation plan
1. `plan.ts`: add `placeRecipe(db, week, day, meal, recipeId)` (transaction: find or add the pool row, refuse an existing extra, then `assign`), returning `{ error?, status? }`; unit tests.
2. `plan-routes.ts`: add `place` to the POST route table; validation and error mapping; the redirect through `backToPlan`.
3. `plan-routes.ts` page: render the palette once above the weeks (sticky `<details open>`, search box, cards with `data-recipe`, `data-name`, `data-tags`); replace the per-week add form and draggable cards with the recipe list, "Add extra" form; one script for search, drag, and tap-to-place.
4. Tests: update the G2a drag-card and pool-form assertions; add AC1–AC8 (palette markup, place route and every error, reuse of a pool row, tap-to-place markup, search markup, extras); README.
5. Browser check on a scratch copy: real drag of a card to the second and third week, tap-to-place, search, 375 px, contrast.

## Test strategy
- **Unit:** `placeRecipe` (adds then places, reuses a pool row, refuses an existing extra, inactive, unknown, nothing created on error, auto-fill and stop rules, all five meals).
- **Functional / integration:** HTTP on a test port with an injected today: one palette on `/plan`, only active recipes, absent on the 400 page; place route success and each error status; redirect format; locked and past weeks 403; palette cards carry the data the script needs; read-only cells have no drop target; the per-week add form and draggable cards are gone, "Add extra" works and the extra cannot take a slot; no rows created by viewing.
- **Other:** class-token and no-external-hosts tests, browser drag test into the second and third week, tap-to-place, search, 375 px overflow, contrast sweep.
- Mapping: AC1 → palette markup tests; AC2, AC3 → place route tests; AC4, AC5 → markup tests plus browser checks; AC6 → search markup test plus browser check; AC7 → section markup and extras tests; AC8 → no-rows, class, layout, browser checks and regression.

## Smoke test steps
1. Copy the real DB to the scratch folder; start a second server on port 3001 from the project code (stopped afterward).
2. Open `/plan`: one sticky palette with all active recipes; collapse and expand it; type a tag and a name fragment and check the count and the filtering.
3. Drag a card onto a snack cell in the second week and onto a dessert cell in the third week; check the pool, the cells and the auto-fill, and that the first week is unchanged.
4. Tap a card, tap a cell, then tap the card again to clear; check the cell's own select still works.
5. Lock a week and check it shows no drop targets and `/plan/place` returns 403; add an extra from a week's section and confirm it cannot be placed.
6. Resize to 375 px: no page-level horizontal scroll; the palette stays within about a third of the height; measure contrast of the new palette text and buttons.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; G3, D and U1 are separate specs; new asks are logged.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (tests, servers, scratch DB copy, git) presented for DJ to approve, or run only on explicit "you run it"; stop only servers I started. A new branch for this work is created only with DJ's say-so (update local `main` for the merged G2b pull request first).
- Hot zones: no schema change; viewing creates no rows; the real `meal-prep.db` is never opened by a test or smoke server (scratch copy only); DJ's own server on port 3000 is never stopped by me.

## Risks and open items
- **Sticky panel on small screens:** a panel about a third of the window height leaves less room on a phone; it is collapsible and scrolls inside itself, and is checked at 375 px.
- **Dragging across a long page:** the browser's drag auto-scroll decides how far a card can be dragged to week 3 or 4 in one gesture; the sticky palette and tap-to-place cover the case where it is awkward.
- **Touch:** HTML drag-and-drop does not fire on touch screens, so tap-to-place is the phone path; the cell's select also still works on touch.
- **Behavior change:** a drop used to need a recipe in the week's pool first; now it adds it automatically. An unplaced pool entry stays (harmless to the shopping list) until removed from the week's recipe list.
- **Extras:** sides now come only through the per-week "Add extra" form; a recipe dropped from the palette is never an extra. A treat-tagged recipe takes a slot (G2b).
- **Defaults assumed, confirm at approval:** extras via a small per-week "Add extra" form; the palette is sticky and collapsible; the per-week draggable cards are removed so the palette is the only source.

## Approval
- [x] Approved by DJ on 2026-12-21
