---
session_hash: 04809855
title: Meal-prep app C — shopping list, pantry, protein line
author: DJ
scribe: Karl
created: 2026-12-20
completion_date: TBD — set by DJ at approval
story_points: 3 (sub-task C; A, E, B approved/built; D intake/ratings/graphs next; users, favorites, sharing, print/PDF are Phase 2)
status: approved
---

# Meal-prep app C — shopping list

## Summary
Adds a shopping list to the meal-prep app. For a chosen week it builds one merged list from the planned recipes, scales quantities by batches, takes off what DJ already has (a standing pantry plus per-week marks), shows a protein section for his 8 oz, and lets him tick items off while shopping.

## User requirements
- DJ needs one merged list for next week's prep so that he buys each thing once.
- DJ needs to mark what he already has (standing pantry, or just this week) so that he buys only what's missing.
- DJ needs to tick items as he buys them so that he can see what's left in the store.
- DJ needs to see how much protein to buy for his 8 oz per lunch, in case he needs fish, beef, pork or chicken.
- Not for: other users, prices, aisle ordering, printing (Phase 2).

## Scope of work
- Additive schema (new tables only): `pantry(name_key PK, name)`; `shop_checks(week_start, line_key, state 'have'|'got', PK(week_start, line_key))`.
- Pure logic in `shop.ts`: normalize keys (name_key = lower-case, trimmed, single-spaced name; unit key = lower-case trimmed unit or empty; line_key = `name_key|unit_key`), build the merged list from a week's plan, counts, protein.
- Source data: `plan_recipes` for the week (batches and extras as in B) joined live to the `ingredients` table by `recipe_id`.
- Included recipes: those with lunches > 0, plus extras. Pool recipes never placed on a day are left out.
- Scaling: each ingredient qty × that recipe's batches (override, else B's default). The multiplier already shaped batches, so it is not applied again.
- Merge: same `name_key` + `unit_key` → quantities summed; different units stay separate lines (no conversion, no aliases). Each line lists its source recipes (expandable).
- No-amount ingredients: shown as "amount not stated"; mixed with amounts, the sum plus "+ amount not stated".
- Pantry: toggle on every line adds/removes its name in the standing pantry (global). Pantry items and per-week "have it" lines sit in a collapsed "Already have" section; "got it" lines stay in place, struck through.
- Line states per week: none, `have`, `got`, stored in `shop_checks`; allowed in any week (also locked and past), never change the plan.
- Protein section: oz to add = Σ (recipe protein_oz × effective multiplier × lunches); approximate raw weight = cooked × 1.25; reminder line "Pick: chicken, pork, beef or fish". Protein data comes from B's snapshot.
- Counts line: `N items · X to buy · Y got`, where to buy = lines not pantry/have; X counts those still not got.
- `/shop?week=YYYY-MM-DD` (default next Monday; prev/next; date jump as in B). Unlocked weeks show "Plan may still change." `Shopping` added to `NAV`; plan page gets a "Shopping list" link.
- Empty plan: "Nothing planned for this week" with a link to the planner.
- UI: `layout()` and Bootstrap 6.0.0-alpha.2 classes only (no v5 names), no horizontal scroll at 375 px.
- README gains 2 lines.

## Out of scope
- Aisles, unit conversion, ingredient aliases ("olive oil" vs "extra virgin olive oil" stay separate), prices, stores.
- Print, PDF, share (Phase 2).
- Protein recipes (Char Siu, Mongolian Beef) as an auto-paired protein (later).
- Editing ingredients from the list; manual list items.
- Users and per-user pantry (Phase 2).

## Acceptance criteria
- [ ] AC1: `/shop` with no week shows next Monday's week; prev/next and the date jump open the right week; `Shopping` is in the navbar and the plan page links to it.
- [ ] AC2: The list includes recipes with lunches > 0 and extras, and excludes pool recipes with no lunches.
- [ ] AC3: Each ingredient quantity equals qty × that recipe's batches; a batches override changes it.
- [ ] AC4: Lines with the same normalized name and unit merge into one summed line listing its source recipes; the same name with a different unit stays a separate line.
- [ ] AC5: An ingredient with no amount shows "amount not stated"; mixed with amounts it shows the sum plus "+ amount not stated"; none are dropped.
- [ ] AC6: Toggling an item into the pantry persists across restart, moves every matching line to "Already have" in all weeks, and toggling it out brings it back.
- [ ] AC7: Marking a line `have` or `got` persists for that week only; works in locked and past weeks; the plan is unchanged.
- [ ] AC8: The protein section shows Σ(protein_oz × multiplier × lunches) cooked oz, about ×1.25 raw, and the pick-a-protein reminder.
- [ ] AC9: The counts line is correct after pantry, `have` and `got` changes.
- [ ] AC10: An unlocked week shows "Plan may still change."; a locked week doesn't.
- [ ] AC11: An empty plan shows "Nothing planned for this week."
- [ ] AC12: Existing meal-prep.db data (recipes, plans) is intact after the new tables are created, and the earlier 28 tests still pass.
- [ ] AC13: `/shop` uses `layout()`, only v6 class names present in the shipped CSS, no external hosts, and no horizontal scroll at 375 px.

**Example:** week with Mon/Tue La Scala (1 batch), Wed/Thu Carrot Ribbon orange-miso (2 batches), Fri Thai Coconut Shrimp Soup (1 batch), multiplier 1.5.
- Garlic cloves: La Scala 2 × 1 + Carrot 1 × 2 + Soup 3 × 1 = **7 clove**, sources: three recipes.
- Carrots: 1.25 lb × 2 = **2.5 lb**. Sesame seeds: 3 tbsp × 2 = **6 tbsp**. Chickpeas: **1 can**.
- Soup's "cilantro" has no unit and a different name from Carrot's "fresh cilantro 1 cup × 2": two lines, not merged.
- Protein: Carrot 8 oz × 1.5 × 2 lunches = **24 oz cooked ≈ 30 oz raw**; La Scala and soup have none.
- Pantry has "salt": every salt line moves to "Already have"; counts line drops by the number of salt lines.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Add schema, shop logic, routes, views, nav, tests, README for C | AC1–AC13 pass; smoke steps pass; prior 28 tests still pass | Sonnet latest, medium |

- No parallel agents; files overlap (`server.ts`, `ui.ts`, `plan-routes.ts`).
- Bound by Guardrails below.

## Implementation plan
1. `shop.ts`: key normalization, merge/scale, protein, counts, pantry and checks queries — owner: builder, decision: pure functions plus small SQL, default: smallest thing that is testable.
2. Schema: add the two tables to `ensurePlanSchema` (or a sibling called from `openDb`) — decision: additive only, default: existing data cannot be harmed.
3. `shop-routes.ts`: `GET /shop`, `POST /shop/check`, `POST /shop/pantry`; wired into `server.ts` like the plan routes.
4. View through `layout()`; add `Shopping` to `NAV`; "Shopping list" link in the plan page — v6 classes only.
5. Tests in `shop.test.ts` (including the class-token test for `/shop`) plus README lines.

## Test strategy
- **Unit:** key normalization, scaling by batches, merge/no-merge by unit, no-amount handling, protein, counts (`bun test`, in-memory DB).
- **Functional / integration:** HTTP flow on a test port: build the spec example week, toggle pantry, `have` and `got`, locked and past weeks, empty week, default week and date jump.
- **Other:** regression — the earlier 28 tests green; class-token test against `bootstrap.css`; 375 px overflow checked in the browser.
- Mapping: AC1 → default week + nav test; AC2 → inclusion test; AC3 → scaling test; AC4 → merge test; AC5 → no-amount test; AC6 → pantry test; AC7 → checks test; AC8 → protein test using the example; AC9 → counts test; AC10 → note test; AC11 → empty test; AC12 → reopen and regression; AC13 → UI test + browser.

## Smoke test steps
1. Open the planner, build the example week, click "Shopping list" → merged list; garlic shows 7 clove with three sources.
2. Expand a line → source recipes shown.
3. Click the pantry toggle on salt → its lines move to "Already have"; reload and restart the server → still there; toggle off → back.
4. Tick "have" on one line and "got" on another → persisted after reload; open the next week's list → neither is marked.
5. Lock the week, then tick another line → still works; plan unchanged.
6. Protein section → 24 oz cooked, about 30 oz raw, reminder line present.
7. Open an empty week → "Nothing planned for this week."
8. Resize to 375 px → no horizontal scroll.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; new asks (aliases, unit conversion, protein pairing, print/PDF, users) are logged and handled as their own specs.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands presented for DJ to approve, then run only on explicit "you run it".
- Hot zones: `meal-prep.db` holds real data. Schema change is additive only. Smoke tests run against a scratch copy of the DB. Confirm with DJ before restarting against the real DB.

## Risks and open items
- Ingredient names are inconsistent across recipes ("olive oil" vs "extra virgin olive oil", "garlic" vs "garlic clove") — mitigation: exact name+unit merge only, visible source recipes; an alias list is a later spec.
- Many seeded recipes have no quantities or guessed servings — mitigation: "amount not stated" lines, `needs-review` tag in A.
- Ingredients are read live from the recipe, so editing a recipe after planning changes the list (servings and batches stay snapshots from B) — mitigation: documented; lock freezes the plan, not the ingredient text.
- Unit variants (tbsp vs tsp, cup vs oz) won't merge — mitigation: shown as separate lines; conversion is out of scope.
- Raw-weight factor 1.25 is a rough guess — mitigation: labeled "about".
- Phase 2 (DynamoDB) migration — mitigation: new tables additive, keys are plain strings.

## Approval
- [x] Approved by DJ on 2026-12-20
