---
session_hash: 04809855
title: Meal-prep app G1 — 7 days × 3 meals, fasting, prep-day setting
author: DJ
scribe: Karl
created: 2026-12-20
completion_date: TBD — set by DJ at approval
story_points: 5 (sub-task G1 of ~12; supersedes parts of spec B; G2 = stacked 4-week page, G3 = shopping list across meals; branch monthly-calendar)
status: approved
---

# Meal-prep app G1 — meals model

## Summary
Extends the planner (spec B) from five Mon–Fri lunch slots to every day of the week with three meals (breakfast, lunch, dinner), adds fasting (one meal, a whole day, or several days), and adds a prep-day setting that drives shelf-life ages. The week page becomes a 7-day × 3-meal grid for one week. Existing lunch plans migrate without loss. The stacked four-week Google-Calendar-style page is G2.

## User requirements
- DJ needs to plan breakfast, lunch and dinner for all seven days so that the whole week is covered.
- DJ needs to mark fasting (a meal, a whole day, or several days) so that those slots have no food and no groceries.
- DJ needs to choose his prep day so that shelf-life warnings match when he actually cooks.
- Not for: other users yet (prep day is a setting now, per-user in Phase 2), calorie tracking.

## Scope of work
- Additive schema (nothing dropped): `plan_meals(week_start, day 0-6 Mon..Sun, meal 'breakfast'|'lunch'|'dinner', kind 'recipe'|'fast', plan_recipe_id nullable, PK(week_start, day, meal))`. `plan_slots` stays untouched and unused after migration.
- One-time idempotent migration: copy each `plan_slots` row to `plan_meals` as that day's lunch (mon→0 … fri→4, kind 'recipe'), guarded by a `settings` marker `plan_meals_migrated=1`, so a slot cleared later is never resurrected on reopen.
- `settings.prep_weekday` (0-6, default 6 = Sunday), editable on `/settings` as a weekday select.
- Age of a meal = (weekday of its date − prep weekday) mod 7 (prep day itself = 0, never flagged). Age flag when age > the recipe's keeps_days.
- Assign: recipe to any (day, meal) of a week, or clear. Same recipe can fill many slots. Extras cannot take a slot (unchanged).
- Auto-fill (unchanged coverage rule, `max(1, floor(batches × yield ÷ multiplier))`): fills the same meal on the following days, only empty slots, stops at an occupied slot (recipe or fast) or at Sunday of that week.
- Fasting: fast a single slot; "Fast all day" for one day (all three meals); "Fast from [date] to [date]" for several days, which may cross week boundaries. A fast is an occupied slot with no recipe. Assigning a recipe over a fast replaces it; clearing removes it. A range touching any locked or past week is rejected (403) and changes nothing.
- Summary (per recipe): meals (count of slots using it, any meal), portions needed = meals × effective multiplier, yield, batches, age/shortfall flags, protein total over all meals — same rules as B, one multiplier for all meals.
- `/plan?week=` (Monday) shows a grid: columns Mon–Sun, rows breakfast/lunch/dinner; each cell has a select (empty, each non-extra pool recipe, Fast); per-day "Fast all day" button; a "Fast from–to" form; the existing pool, batches, multiplier override and lock controls; prep weekday shown in the header. Locked and past-week rules unchanged.
- Shopping list (`buildShop`) reads the new model: includes recipes used in any meal, ignores fasts; no other change to C.
- `/calendar` month page: each week row shows, per day, the number of planned meals or "fast"; lock badge and links unchanged.
- UI uses `layout()` and Bootstrap 6.0.0-alpha.2 classes only (class-token test), no horizontal scroll at 375 px (grid in `table-responsive`).
- Update the existing tests that assume five lunch slots; README gains lines.

## Out of scope
- Four-week stacked page, Google-Calendar styling, recipe palette, −4/+2 year navigation (G2).
- Shopping across several weeks (G3).
- Per-meal multipliers, per-user prep day (Phase 2), fasting hours or windows, calorie tracking.
- Dropping `plan_slots`, editing past weeks.

## Acceptance criteria
- [ ] AC1: Given a database with old `plan_slots` rows, when the app opens it, then each row appears as that day's lunch in `plan_meals`; opening it again changes nothing; a slot cleared afterwards stays cleared after a restart; `plan_slots` is untouched.
- [ ] AC2: I can assign a recipe to any of the 21 slots of a week, clear it, and use the same recipe in several slots; extras are rejected for slots.
- [ ] AC3: Auto-fill fills the same meal on following days, never overwrites a recipe or a fast, and stops at Sunday.
- [ ] AC4: I can fast one slot, a whole day (3 slots), and a date range crossing a week boundary; fasted slots hold no recipe, appear as "Fast", count as occupied for auto-fill, can be replaced by a recipe, and can be cleared.
- [ ] AC5: A fast range that includes a locked or past week returns 403 and changes nothing in any week.
- [ ] AC6: Prep weekday persists (default Sunday), is validated to a weekday, and age = (weekday − prep weekday) mod 7; age flags appear only when age > keeps_days.
- [ ] AC7: The summary counts meals across breakfast, lunch and dinner, with needed, batches, shortfall, age flags and protein computed with the single multiplier.
- [ ] AC8: `/plan?week=` renders the 7 × 3 grid with selects (including Fast), per-day fast button, fast-range form and the existing controls; lock and read-only rules behave as in B.
- [ ] AC9: The shopping list includes recipes used in breakfasts and dinners and adds nothing for fasts.
- [ ] AC10: `/calendar` shows per-day meal counts or "fast" and links to the week.
- [ ] AC11: Existing recipes and plan data are intact; all updated tests pass; the new pages use only v6 classes present in the shipped CSS and have no horizontal scroll at 375 px.

**Example:** week of Mon 2026-12-28, multiplier 1.5, prep day Sunday. Mon lunch = La Scala (yield 4, keeps 2) → auto-fills Tue lunch. Wed lunch = Carrot Ribbon (yield 2, keeps 3), Thu lunch = Carrot Ribbon → Thu age 4 > 3 flag. Fri dinner = Thai Coconut Shrimp Soup (yield 4, keeps 3) → age 5 > 3 flag, fills Fri dinner and Sat dinner (floor(4 ÷ 1.5) = 2) unless Sat dinner is fasted. "Fast all day" on Sat → Sat breakfast, lunch, dinner = Fast, so the soup fills only Fri dinner (stops at the fast). Change prep day to Wednesday → Thu ages become 1, Tue lunch (La Scala) age 6 > 2 → flag.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Schema + migration, meals model, fasting, prep setting, grid page, calendar and shop adaptations, test updates | AC1–AC11 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; files overlap (`plan.ts`, `plan-routes.ts`, `shop.ts`).
- Bound by Guardrails below.

## Implementation plan
1. `plan.ts`: days × meals types, `plan_meals` schema + guarded migration, prep-weekday setting, age function, assign/auto-fill/fast functions, summary — decision: replace the Mon–Fri slot code, default: smallest change that keeps the same coverage rule.
2. Routes: `/plan/assign` takes `day` and `meal`; add `/plan/fast`, `/plan/fast-day`, `/plan/fast-range`; `/settings` gains the prep weekday; every write keeps the locked-or-past guard.
3. Views: 7 × 3 grid, fast controls, calendar cells, settings field, through `layout()`, v6 classes only.
4. `shop.ts`/`shop-routes.ts`: read meals from the new model; ignore fasts.
5. Update tests (`plan.test.ts`, `shop.test.ts`) and add new ones for AC1–AC11; README lines.

## Test strategy
- **Unit:** age cycle for every prep weekday, coverage and clipping at Sunday, fast and occupied rules, migration idempotence and marker, summary across meals (`bun test`, injected today, in-memory DB).
- **Functional / integration:** HTTP flow on a test port: assign per meal, auto-fill, fast slot/day/range including week crossing and 403, settings prep day, lock and past-week guards, calendar render, shop list with breakfasts and fasts.
- **Other:** regression — all earlier suites updated and green; class-token test against `bootstrap.css`; 375 px overflow checked in the browser.
- Mapping: AC1 → migration test on a file DB; AC2 → assign test; AC3 → fill test; AC4 → fast tests; AC5 → range 403 test; AC6 → age + settings tests; AC7 → summary test with the example; AC8 → page test; AC9 → shop test; AC10 → calendar test; AC11 → regression, class tokens, browser.

## Smoke test steps
1. On a scratch copy of the real DB, open `/plan` for a week that already has lunches → they appear as lunches in the 7 × 3 grid.
2. Add breakfast and dinner recipes → grid, summary and flags update.
3. Choose Fast on one slot, "Fast all day" on Saturday, and a "Fast from–to" range across two weeks → cells show Fast.
4. Drop a multi-day recipe next to a fast → fill stops at the fast.
5. Change prep weekday on `/settings` → ages and flags change as in the example.
6. Lock a week, then try a fast range touching it → rejected, nothing changed.
7. Open `/shop` → breakfasts and dinners included, fasts add nothing.
8. Open `/calendar` → per-day meal counts; resize to 375 px → no horizontal scroll.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; G2 and G3 are separate specs; new asks are logged.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands presented for DJ to approve (or run only on explicit "you run it"). Work stays on branch `monthly-calendar`; no push without DJ's say-so.
- Hot zones: `meal-prep.db` migration copies real plan data. Make a file copy of the real DB before the first run against it; smoke tests run on a scratch copy.

## Risks and open items
- Defaults assumed, confirm at approval: shared recipe palette instead of per-week pool arrives in G2 (G1 keeps the per-week pool); prev/next by one week plus Today and a date jump, range −4y/+2y (G2); keep the month `/calendar` page (adapted in G1); one multiplier for all meals; auto-fill stops at Sunday and at a fast.
- "By current day" was ambiguous: G1 assumes age counts from the chosen prep weekday; the stacked view anchored on today's week is G2.
- Age cycle assumes DJ preps every prep day; a prep-day meal is age 0 even if eaten a week later — mitigation: flags are advisory.
- Migration touches real data — mitigation: guarded by a marker, idempotent, old table kept, DB copy first.
- Many tests assume Mon–Fri lunches — mitigation: update them in this spec, keep the spec examples as the contract.

## Approval
- [x] Approved by DJ on 2026-12-20
