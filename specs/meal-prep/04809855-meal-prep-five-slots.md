---
session_hash: 04809855
title: Meal-prep app G2b — five meal slots per day (add snack and dessert)
author: DJ
scribe: Karl
created: 2026-12-21
completion_date: TBD — set by DJ at approval
story_points: 4 (sub-task G2b; G2c, the shared recipe palette with tap-to-place, is a separate spec of about 5 points)
status: approved
---

# Meal-prep app G2b — five meal slots per day

## Summary
Every day gets two more meal slots. A day is now breakfast, lunch, **snack** (afternoon, between lunch and dinner), dinner and **dessert** (after dinner): five slots, 35 per week. Snack and dessert behave exactly like the existing meals: a recipe can be placed, auto-fills the same slot on the following days, can be fasted, is age-flagged against its shelf life, and feeds the shopping list. Any recipe can go in any slot (a dessert in a snack slot and a snack in a dessert slot are both fine). This replaces the old "treat/extra cannot take a slot" rule for treat-tagged recipes. In the earlier G2a spec the palette was called G2b; the palette is now **G2c** and is built after this spec, because its drop route has to place into all five slots.

## User requirements
- DJ needs a snack slot between lunch and dinner and a dessert slot after dinner, every day, so that treats and snacks are planned and shopped for like any other meal.
- DJ needs any recipe to be placeable in any slot so that a dessert can be a snack and a snack can be a dessert.
- DJ needs fasting, auto-fill, shelf-life flags, protein and the shopping list to cover the new slots so that nothing about the plan is half-counted.
- Not for: the shared recipe palette or tap-to-place (G2c), a separate portion size for snacks and desserts (one multiplier for all slots), shopping across weeks (G3), users (U1).

## Scope of work
- Meals become `breakfast, lunch, snack, dinner, dessert` in that order (labels Breakfast, Lunch, Snack, Dinner, Dessert). Every place that assumes three meals uses the length of that list instead.
- **Data (additive only):**
  - New table `plan_meals_v2` with the same columns and rules as `plan_meals`, but `meal` may be any of the five. Primary key `(week_start, day, meal)`; `plan_recipe_id` references `plan_recipes(id)` with `ON DELETE CASCADE`.
  - A one-time, guarded migration copies every existing `plan_meals` row into `plan_meals_v2` (a marker row in `settings` stops it running again, so a slot cleared later stays cleared). The old `plan_meals` and `plan_slots` tables are kept untouched and never dropped.
  - All reads and writes of plan meals (grid, assign, fast, fast-range, summary, calendar overview, shopping list) move to `plan_meals_v2`.
- **Planner (`/plan`):** each week's grid is 7 days × 5 meal rows. The per-cell select (recipes of that week, Fast, empty), drag-and-drop from the week's pool cards, "Fast all day" and the top "Fast from – to" form all work on the five slots. "Fast all day" and "Fast from – to" fast all five slots of each day.
- **Auto-fill:** unchanged in rule: a recipe covering N days fills the same slot on the following days, up to Sunday, stopping at an occupied slot or a fast.
- **Treat tag:** a recipe tagged `treat` is no longer made an "extra" automatically; it can take a slot like any recipe. The explicit "extra" checkbox on the pool add form stays and still makes a pool item an extra (a side such as a dressing), which cannot take a slot. Pool rows already stored as extras keep that flag.
- **Shelf life, protein, multiplier:** age = days since the prep weekday, flagged when over `keeps_days`, for all five slots; protein to add and the portion multiplier apply to every slot with the one existing multiplier.
- **Shopping list:** counts a recipe's meals across all five slots; fasted slots add nothing; the existing merging, have/got marks, pantry and protein rules are unchanged.
- **Home page:** the read-only current-week grid is 7 × 5, still without any form, select or button.
- **Calendar (`/calendar`):** a day's count covers all five slots ("N meals", "N meals + M fast"); a day shows "Fast" when all five slots are fasted.
- Tests, README and the spec's amendment log are updated.

## Out of scope
- The shared recipe palette, tap-to-place (G2c); moving a placed meal by dragging; copying a week forward.
- A separate portion multiplier for snacks and desserts, per-slot portion sizes.
- Shopping across several weeks (G3), intake and ratings (D), users (U1).
- Dropping or rewriting the old `plan_meals` and `plan_slots` tables.
- Restricting which recipe can go in which slot (any recipe in any slot).

## Acceptance criteria
- [ ] AC1: Each week block on `/plan` shows 7 day columns × 5 meal rows in the order Breakfast, Lunch, Snack, Dinner, Dessert (35 cells per week, 140 for the four-week window); the home-page grid is 7 × 5 with no form, select, button or input.
- [ ] AC2: A recipe placed on any of the five slots (including a dessert-tagged recipe in a snack slot and a snack in a dessert slot) is saved and shown; the same slot on the following days is filled up to Sunday for a recipe that covers more than one day, stopping at an occupied slot or a fast; a second week is unaffected.
- [ ] AC3: Fasting works per slot, per day (all five slots) and over a date range across weeks (all five slots of every day in the range); a range touching a locked or past week is rejected with 403 and changes nothing; fasted cells show "Fast" and adds nothing to the shopping list.
- [ ] AC4: Age flags, the per-week flag and shortfall counts, "What to make" meal counts and protein total include snack and dessert meals, using the existing prep-weekday and multiplier rules.
- [ ] AC5: The shopping list for a week includes ingredients of recipes placed in snack and dessert slots, with the same merge, have/got and pantry behaviour as before; its item names and counts for a week with only breakfast, lunch and dinner are identical to before this change.
- [ ] AC6: A recipe tagged `treat` can be added to a week's pool and placed in a slot; an item added with the "extra" checkbox still cannot take a slot (400, "Extras cannot take a meal slot."); existing pool rows keep their extra flag.
- [ ] AC7: The migration copies existing `plan_meals` rows into `plan_meals_v2` exactly once (marker-guarded), never drops or alters `plan_meals` or `plan_slots`, and a slot cleared afterwards stays cleared after a restart; the schema change is additive and a database with no plan rows starts cleanly.
- [ ] AC8: `/calendar` day counts include the five slots and show "Fast" only when all five are fasted; the plan, home and calendar pages use the shared layout and only v6 classes that exist; no horizontal page scroll at 375 px (each grid scrolls inside its container); text contrast stays at least 4.5 : 1; all earlier suites are updated and green.

**Example (today = 2026-12-21, multiplier 1.5):** On the week of Dec 21, a recipe that covers 2 days dropped on Wednesday **snack** fills Wednesday and Thursday snack. A dessert-tagged recipe selected in Friday **snack** is saved there. "Fast all day" on Saturday fasts all five Saturday slots; the calendar shows Saturday as "Fast". The shopping list for that week includes the snack and dessert recipes' ingredients and nothing for the fasted Saturday.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Make meals five, add `plan_meals_v2` and its guarded migration, update planner, home, calendar and shopping reads, treat-tag rule; update tests | AC1–AC8 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; the work is in `plan.ts`, `plan-routes.ts`, `shop.ts`, `home.ts`, the calendar route and the tests.
- Bound by Guardrails below.

## Implementation plan
1. `plan.ts`: `MEALS` becomes five (with labels); add `plan_meals_v2` and the guarded migration from `plan_meals`; point `getGrid`, `putMeal`, `clearMeal`, `setFast`, `fastDay`, `fastRange`, `assign`, `summarize` and `weeksOverview` at it, using `MEALS.length` instead of 3; a fully-fasted day means all five slots; `addToPool` stops forcing the extra flag from the `treat` tag.
2. `plan-routes.ts`: the week grid, per-cell select, drop targets and meal validation use the five meals; labels in the grid rows.
3. `shop.ts`: read meals from `plan_meals_v2`; no change to its merge rules.
4. `home.ts` and the calendar page: 7 × 5 grid and the five-slot counts.
5. Tests: update the existing tests that assume three meals or 84 cells; add tests for AC1–AC8 (including the migration run once and the cleared-slot-stays-cleared case, the treat tag, and the parity check for a three-meal week); README.
6. Browser check on a scratch copy: place in snack and dessert, a cross-over (dessert in snack), fast day, calendar, shopping list, 375 px, contrast.

## Test strategy
- **Unit:** the meal list and labels, `coverageDays` and auto-fill on the snack and dessert rows, `summarize` over five slots, `fastDay` and `fastRange` write five slots, the migration (copies once, idempotent, leaves the old tables), `addToPool` with a `treat` tag.
- **Functional / integration:** HTTP on a test port with an injected today: the grid has 35 cells per week; place and clear in snack and dessert; a dessert recipe in a snack slot; auto-fill stops at an occupied slot or a fast; fast range across weeks; locked and past weeks 403; the shopping list includes snack and dessert ingredients; a three-meal week gives the same list as before; the calendar counts and "Fast" for a fully fasted day.
- **Other:** class-token and no-external-hosts tests on the changed pages, browser drag test onto the snack row, 375 px overflow, contrast sweep.
- Mapping: AC1 → grid and home markup tests; AC2, AC3 → assign and fast tests; AC4 → summary tests; AC5 → shopping tests and parity; AC6 → pool tests; AC7 → migration tests; AC8 → calendar, class, layout, browser checks and regression.

## Smoke test steps
1. Copy the real DB to the scratch folder; start a second server on port 3001 from the project code (stopped afterward).
2. Open `/plan`: every week shows five rows (Breakfast, Lunch, Snack, Dinner, Dessert); add a recipe to a week's pool, drag it to a snack cell and to a dessert cell; select a dessert-tagged recipe in a snack cell.
3. Place a multi-day recipe on Wednesday snack and check Thursday fills; fast all of Saturday and check all five slots show "Fast".
4. Open `/shop?week=…`: the snack and dessert recipes' ingredients appear; the fasted day adds nothing.
5. Open `/` and `/calendar`: the 7 × 5 home grid (no controls), calendar counts and the "Fast" day.
6. Resize to 375 px: no page-level horizontal scroll; measure contrast of the new rows and labels.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; G2c, G3, D and U1 are separate specs; new asks are logged.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (tests, servers, scratch DB copy, git) presented for DJ to approve, or run only on explicit "you run it"; stop only servers I started. A new branch for this work is created only with DJ's say-so (local `main` is behind the merged G2a and H4 pull requests; update it first).
- Hot zones: the schema change is additive (a new table, old tables untouched and never dropped); viewing creates no rows; the real `meal-prep.db` is never opened by a test or smoke server (scratch copy only); DJ's own server on port 3000 is never stopped by me.

## Risks and open items
- **Page weight:** 35 cells per week × 4 weeks is 140 cell selects on `/plan` (was 84); measured in the smoke test (page responds in well under a second on the scratch copy).
- **Real database:** the new table is created, and the old rows copied, the first time DJ restarts the server on the new code; the real DB currently has no plan rows, so the copy is empty. The old `plan_meals` table stays in place; going back to older code would not see data saved in `plan_meals_v2`.
- **Treat rule change:** treat-tagged recipes (for example the bark and bars) now take a slot instead of being forced to extras; plans built earlier with a treat as an extra keep that flag until it is removed and re-added.
- **Portions:** one multiplier (default 1.5) covers all five slots; a smaller snack or dessert portion would need a separate setting (not in this spec).
- **Mobile:** drag-and-drop does not work on touch screens; tap-to-place arrives with G2c, and the per-cell select works on touch now.
- **Mid-week data:** none yet exists, so the copy migration is only tested on generated rows; any plan DJ builds before this lands is copied on first run.

## Approval
- [x] Approved by DJ on 2026-12-21
