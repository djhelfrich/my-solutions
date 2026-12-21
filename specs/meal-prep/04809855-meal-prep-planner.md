---
session_hash: 04809855
title: Meal-prep app B — weekly planner, calendar, drag-and-drop, lock-in
author: DJ
scribe: Karl
created: 2026-12-20
completion_date: TBD — set by DJ at approval
story_points: 5 (sub-task B, amended 2026-12-20 for calendar, drag-and-drop, lock-in, auto-fill, then for the shared Bootstrap layout; A and E approved/built; C shopping list, D intake/ratings/graphs are separate specs; users moved to Phase 2)
status: approved
---

# Meal-prep app B — weekly planner

## Summary
Adds a weekly planner to the existing meal-prep app (spec A). DJ opens a calendar, selects a week, adds recipes to that week's pool, and drags them onto Mon–Fri lunch days. A recipe whose batch covers more than one day auto-fills the following days. The app scales to his portion multiplier (default 1.5), shows batches to cook, flags picks that won't keep or won't stretch, and lets him lock in the week. Saved plans feed C (shopping list) and D (intake log).

## User requirements
- DJ needs to pick a week from a calendar and plan its 5 lunches by dragging recipes onto days, so he knows what to prep on Sunday.
- DJ needs a recipe that makes 2 days of food to fill 2 days on its own, so he doesn't place it twice.
- DJ needs quantities scaled to his portion size (1.5 servings per lunch, changeable).
- DJ needs warnings when a pick is too old or too small, and a lock to freeze the week once decided.
- Not for: other users (see F), calorie or nutrition planning.

## Scope of work
- Additive schema (new tables only, existing data untouched): `settings(key PK, value)`; `plans(week_start PK, multiplier_override nullable, locked 0/1)`; `plan_recipes(id, week_start, recipe_id, name, servings, keeps_days, protein_oz, batches_override nullable, extra 0/1)` as a snapshot of the recipe when added; `plan_slots(week_start, slot mon..fri, plan_recipe_id)`.
- `settings`: `portion_multiplier`, default 1.5, editable on `/settings`.
- **Calendar (a):** `/calendar?month=YYYY-MM` month grid, one row per week; each week shows its 5 lunch names (or empty), a lock badge, and links to `/plan?week=`. Prev/next month, "today" link.
- **Jump (b):** date input on `/plan` and `/calendar`; any date resolves to its week's Monday.
- `/plan?week=YYYY-MM-DD` (default = next Monday): Sunday prep date, recipe pool, 5 day columns, summary, flags, protein total.
- **Pool:** search and add any active recipe to the week; pool cards are draggable; removing a pool card removes its slots. Cards tagged `treat` are extras (not draggable onto days).
- **Drag and drop:** HTML5 drag from a pool card onto a day column. A dropdown on each day does the same via the same endpoint (no-JS fallback and test path).
- **Auto-fill:** dropping on day D fills D and the following days up to coverage n = max(1, floor(batches × yield ÷ multiplier)), where batches = override if set, else 1. It fills only empty slots, stops at the first occupied slot or at Friday, and reports how many days were filled. Clearing a slot clears only that slot.
- Same recipe may be dropped on several days. Each day holds one recipe.
- Per-recipe summary: lunches = slots using it; portions needed = lunches × effective multiplier; yield = snapshot servings; batches = override if set, else ceil(needed ÷ yield) (extras default 1); batches override editable.
- Effective multiplier = week override if set, else global. Blank override = use global.
- Flags (never block): **age** when age > keeps_days, where age = days after Sunday prep (Mon 1 … Fri 5), skipped if keeps_days null; **shortfall** when batches × yield < portions needed.
- Total protein to add = Σ over filled lunch slots of snapshot protein_oz × effective multiplier.
- **Lock in week:** button sets `locked`; locked weeks reject every change (403) except unlock. Past weeks (before the current week's Monday) are always read-only. Unlock allowed for current and future weeks.
- **UI (built on spec E):** every new page is rendered by the existing `layout()` helper (no new CSS, no CDN). Add `Plan`, `Calendar`, `Settings` entries to the `NAV` list in `server.ts`. Use Bootstrap **6.0.0-alpha.2** classes only, as shipped (not v5 names): buttons `btn btn-solid theme-primary|secondary` and `btn-outline`, badges `badge theme-warning|success|muted`, alerts `alert theme-danger`, muted text `fg-secondary`, grid `row g-*` with `col-N` (no breakpoint variants in this build), `card`, `list-group`, `table table-striped`, `nav nav-pills`.
  - Pool cards: `card`; draggable. Day columns: `card` drop targets (stacked on narrow screens). Flags: age → `badge theme-warning`, shortfall → `badge theme-danger`. Lock state: `badge theme-secondary` on `/calendar` and `/plan`.
  - Calendar month grid: `table` (one row per week), usable at 375 px.
- README gains a few lines.

## Out of scope
- Users and sign-in (Phase 2: Cognito + Google), Google Calendar sync. Bootstrap itself is done (spec E); B only uses it.
- Pairing a protein recipe (for example Char Siu, Mongolian Beef) to a lunch as the 8 oz protein — logged for spec C.
- Shopping list, pantry, ingredient merging (spec C).
- Intake log, ratings, graphs (spec D).
- Second prep day; per-day multiplier; auto-scaling of ingredient quantities; freezing/thaw logic.
- Dragging a filled day to another day (v1: clear and re-drop); copying a week; editing past weeks.
- Any nutrition or calorie calculation.

## Acceptance criteria
- [ ] AC1: `/plan` with no week shows next Monday's week, the Sunday prep date, an empty pool and 5 empty Mon–Fri slots.
- [ ] AC2: `/calendar` shows the month as weeks with each week's lunch names and lock badge, and each week links to its plan; the date input on `/plan` and `/calendar` resolves any date to its Monday's plan.
- [ ] AC3: I can add an active recipe to a week's pool; removing a pool recipe removes its slots; treats are extras only.
- [ ] AC4: Dropping a pool card on a day (or choosing it in that day's dropdown) fills the slot; same recipe on several days is allowed; clearing empties one slot; both paths use the same endpoint.
- [ ] AC5: Auto-fill: with batches 1, yield 4, multiplier 1.5 a drop on Mon fills Mon and Tue; yield 2 fills only the dropped day; the fill never overwrites an occupied slot and never passes Friday.
- [ ] AC6: Settings multiplier persists and applies to weeks without an override; a week override replaces it for that week only; blank override reverts to global.
- [ ] AC7: Summary shows lunches, portions needed, yield and batches (default ceil(needed ÷ yield)); a batches override persists and replaces the default.
- [ ] AC8: An age flag shows when age > keeps_days and a shortfall flag when batches × yield < portions needed; the pick still saves.
- [ ] AC9: A saved plan keeps snapshot servings, keeps_days and protein after the recipe is later edited in A.
- [ ] AC10: Locking a week makes every change POST return 403 with no change, except unlock; unlock restores editing for current or future weeks; past weeks are always locked.
- [ ] AC11: Existing meal-prep.db (28 recipes) is intact after the new schema runs, and A's 10 tests still pass.
- [ ] AC12: Total protein equals Σ(protein_oz × multiplier) over filled lunch slots.
- [ ] AC13: `/plan`, `/calendar` and `/settings` are rendered by `layout()` (navbar with Recipes, Plan, Calendar, Settings; Bootstrap CSS link; no external hosts), use only v6 class names that exist in the shipped `bootstrap.css`, and have no horizontal scroll at 375 px.

**Example:** week of Mon 2026-12-28, multiplier 1.5.
- Drop La Scala (yield 4, keeps 2) on Mon → auto-fills Mon + Tue (floor(4 ÷ 1.5) = 2). Lunches 2, needed 3.0, batches 1, no flags (Tue age 2 ≤ 2).
- Drop Carrot Ribbon (yield 2, keeps 3) on Wed → fills Wed only (floor(2 ÷ 1.5) = 1); drop again on Thu → fills Thu. Lunches 2, needed 3.0, batches 2; Thu age 4 > 3 → age flag.
- Drop Thai Coconut Shrimp Soup (yield 4, keeps 3) on Fri → coverage 2 but clipped at Friday, fills Fri only; Fri age 5 > 3 → age flag.
- Protein: Carrot 8 oz × 1.5 × 2 = 24 oz; total 24 oz. Lock the week → every edit returns 403.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Add schema, plan logic, calendar, drag-and-drop, lock, routes, views, tests, README lines for B | AC1–AC12 pass; smoke steps pass; A's 10 tests still pass | Sonnet latest, medium |

- No parallel agents; files overlap (server.ts, db.ts).
- Bound by Guardrails below.

## Implementation plan
1. `plan.ts`: pure functions (week and month math with injected `today`, auto-fill coverage, batches, flags, protein, multiplier resolution) — decision: ISO date strings, UTC math, no date library; default: smallest thing that is testable.
2. Schema + queries in `plan.ts`, created from `openDb` with CREATE IF NOT EXISTS — decision: additive only; default: existing data cannot be harmed.
3. One assignment endpoint `POST /plan/assign` used by drag-drop and the dropdown; pool add/remove, batches, multiplier, lock/unlock endpoints; every write goes through a single locked-or-past guard returning 403.
4. Views: `/plan` (pool, columns, summary), `/calendar`, `/settings`, each through `layout()`; extend `NAV`; v6 classes only — decision: reuse E's helper, default: no new stylesheet; HTML5 drag-and-drop via about 25 lines of inline JS that posts to the same endpoint.
5. Tests in `plan.test.ts` plus README lines.

## Test strategy
- **Unit:** week and month math, coverage and clipping, batches, flags, protein, multiplier resolution (`bun test`, injected today, in-memory DB).
- **Functional / integration:** HTTP flow on a test port: pool add/remove, assign (repeat, clear, auto-fill, no overwrite), extras, override, settings, lock/unlock, past-week 403, calendar render.
- **Other:** regression — A's suite unchanged and green; additive-schema check against a copy of a seeded DB. Drag-and-drop JS is verified in the smoke test (browser), since it calls the same endpoint the tests cover.
- **UI checks:** a test fetches `/plan`, `/calendar`, `/settings` and asserts navbar, CSS link, no external URLs, and that every `class` token used is present in `node_modules/bootstrap/dist/css/bootstrap.css` (catches v5 names); 375 px overflow checked in the browser.
- Mapping: AC13 → UI checks above; AC1 → week math + GET; AC2 → calendar and date-jump tests; AC3 → pool test; AC4 → assign test; AC5 → coverage and clipping tests; AC6 → settings and override; AC7 → batches; AC8 → flags; AC9 → snapshot; AC10 → lock and past-week 403; AC11 → schema copy + A suite; AC12 → protein using the spec example.

## Smoke test steps
1. Open `/calendar` → month grid; click next week → its plan opens, with Sunday prep date and an empty pool.
2. Use the date input to jump to another date → that week's plan opens.
3. Add La Scala, Carrot Ribbon and Thai Coconut Shrimp Soup to the pool.
4. Drag La Scala onto Mon → Mon and Tue fill; summary lunches 2, needed 3.0, batches 1.
5. Drag Carrot onto Wed, then Thu; drag the soup onto Fri → Thu and Fri show age flags.
6. Set Carrot batches override to 1 → shortfall flag appears; clear it → flag disappears.
7. Set multiplier to 2 in `/settings`, then this week's override to 1.5 → values return to step 4–5 numbers.
8. Lock in the week → every control is disabled; a forced POST returns 403; unlock → editable again.
9. Back on `/calendar` → the week shows its lunches and a lock badge; restart the server → plan unchanged.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; new asks (users and sign-in, Google Calendar sync, protein pairing) are logged and handled as their own specs.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands presented for DJ to approve, then run only on explicit "you run it".
- Hot zones: `meal-prep.db` holds real data. Schema change is additive only. Before the first run against the real DB, confirm with DJ; never delete or overwrite it.

## Risks and open items
- Week and month math across month/year/DST — mitigation: ISO date strings, UTC arithmetic, tests across 2026-12-28 and 2027-01-04.
- Drag-and-drop can't be unit-tested — mitigation: single shared endpoint covered by tests, plus a manual smoke step.
- Keeps_days and servings are guesses on many seeded recipes — mitigation: edit in A; flags are advisory.
- Snapshot means later recipe fixes don't reach existing plans — mitigation: documented; remove and re-add to refresh.
- Bootstrap 6 is an alpha with different class names from v5 — mitigation: AC13 plus the class-token test against the shipped CSS.
- Phase 2 (Lambda + DynamoDB + Cognito/Google) will migrate B's tables — mitigation: tables stay additive, week keys are ISO dates, no SQLite-specific features beyond plain SQL.

## Amendment log
- 2026-12-20: added calendar (a, b), recipe pool, drag-and-drop, lock-in, auto-fill (keep).
- 2026-12-20: spec E built, so B pages use `layout()`, extend `NAV`, and use v6 classes; added AC13 and UI tests; users/F moved to Phase 2; protein pairing logged for C (keep).

## Approval
- [x] Approved by DJ on 2026-12-20
