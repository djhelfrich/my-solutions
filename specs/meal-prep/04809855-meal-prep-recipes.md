---
session_hash: 04809855
title: Meal-prep app A — recipes, ingredients, active toggle, seed
author: DJ
scribe: Karl
created: 2026-12-20
completion_date: TBD — set by DJ at approval
story_points: 4 (sub-task A of ~10-pt build; B planner, C shopping list, D intake/ratings/graphs get their own specs)
status: approved
---

# Meal-prep app A — recipes, ingredients, active toggle, seed

## Summary
Local Bun + SQLite web app, localhost only, one user. Sub-task A is the foundation: a recipe library with structured ingredients, add/edit, an active/inactive toggle, and ~27 recipes seeded from the chat. Later specs (B, C, D) add the weekly planner, shopping list/pantry, and intake log/ratings/graphs on top of this schema.

## User requirements
- DJ needs to store and edit recipes with structured ingredients (name, qty, unit, note) so later features can merge and scale them.
- DJ needs to deactivate recipes he's not using and reactivate them, so the planner only offers active ones.
- DJ needs his existing recipes preloaded so he doesn't retype them.
- Not for: other users, remote access, multi-device sync, auth.

## Scope of work
- Project at `/Users/davidhelfrich/Documents/Professional/work/DigitalEnthusiast/Entities/djhelfrich/meal-prep` (Bun, TypeScript, zero npm deps).
- `bun:sqlite` file `meal-prep.db` in project root; schema created on start.
- Tables: `recipes` (id, name, servings, keeps_days nullable, active, tags, method, protein_oz nullable, notes), `ingredients` (id, recipe_id, group_label nullable e.g. "dressing", name, qty nullable real, unit nullable, note nullable, position).
- `servings` = servings as the source recipe states them (a portion = one serving). Where the source gives none, seed value is an assumed estimate and recipe is tagged `needs-review`.
- Pages (server-rendered HTML via `Bun.serve`, bound to 127.0.0.1): recipe list (filter: active / inactive / all; search by name), recipe view, add form, edit form, one-click active toggle.
- Seed script, idempotent (skips recipes whose name exists), loads the recipes pasted in this chat. Incomplete sources (Chakauni, garlic-Dijon bean salad, apple/Dijon notes) seed what exists and get tag `needs-review`. Reese's cups seeded inactive (not "healthy natural"); all others active.
- `README` of 5 lines: how to start, how to seed.

## Out of scope
- Weekly planner, portion multiplier use, shelf-life warnings (spec B).
- Shopping list, pantry, protein shopping line (spec C).
- Intake log, ratings, history, graphs (spec D).
- Delete recipe (deactivate instead), unit conversion, aisle/category, images, auth, import from URL, nutrition/calorie math.

## Acceptance criteria
- [ ] AC1: Given a seeded DB, when I open `/`, then I see all recipes with name, servings, tags, active state; default filter = active.
- [ ] AC2: Given a recipe, when I click its toggle, then `active` flips, persists after server restart, and it appears under the other filter.
- [ ] AC3: Given the add form with name, servings > 0 and ≥1 ingredient, when I submit, then the recipe and its ingredients (order kept) are saved and shown on its view page.
- [ ] AC4: Given an existing recipe, when I edit fields and ingredients (add/remove/reorder-by-position) and save, then changes persist and show on view page.
- [ ] AC5: Given invalid input (empty name, servings ≤ 0, non-numeric qty), when I submit, then the form re-renders with an error and nothing is saved.
- [ ] AC6: Given an empty DB, when I run the seed twice, then recipe count is the same after both runs and ≥ 25 recipes exist.
- [ ] AC7: The server listens on 127.0.0.1 only and the DB file survives restart.
- [ ] AC8: Seeded recipes with missing source data show tag `needs-review`.

**Example:** Seed "La Scala Chopped Salad" → view page lists group "dressing": olive oil ⅓ cup, red wine vinegar 3 Tbsp, garlic 2 clove, Dijon 3 tsp, salt ½ tsp, Pecorino ⅓ cup; main: iceberg 1 head, romaine 1 head, chickpeas 1 can (15 oz), salami 4 oz, mozzarella 2 cup; keeps_days 2, servings assumed 4 (`needs-review`).

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Implements the app in the project folder | Write server, schema, forms, seed, README for A | All AC1–AC8 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; single builder (files overlap).
- Bound by Guardrails below.

## Implementation plan
1. Scaffold `package.json`, `server.ts`, `db.ts` — owner: builder, decision: no framework, template-string HTML, default: smallest thing that works.
2. Schema + queries (recipes, ingredients) — decision: ingredient qty stored as real + unit text; fractions parsed in seed only, default: keeps later scaling simple.
3. List/view/add/edit/toggle routes — decision: plain HTML forms with POST + redirect, default: no JS needed except repeatable ingredient rows (small inline script).
4. Seed data file `seed.ts` with the chat recipes — decision: hand-structured TS array, default: reviewable and diffable.
5. Tests + README — `bun test` for db/validation/seed idempotence.

## Test strategy
- **Unit:** validation, qty parsing, seed idempotence (`bun test`, temp in-memory DB).
- **Functional / integration:** HTTP calls against `Bun.serve` on a test port: list, toggle, create, edit, invalid submit.
- **Other:** bind check that server host is 127.0.0.1.
- Mapping: AC1 → list test; AC2 → toggle + restart test; AC3/AC4 → create/edit tests; AC5 → validation test; AC6 → seed test; AC7 → bind + restart check; AC8 → seed tag test.

## Smoke test steps
1. Start server (README command) → console prints `http://127.0.0.1:<port>`.
2. Run seed → prints recipe count ≥ 25; run again → same count.
3. Open `/` → active recipes listed; Reese's absent.
4. Click toggle on one recipe → moves to inactive filter; restart server → still inactive.
5. Add recipe with 2 ingredients → appears in list and view page.
6. Edit it, change servings, save → view shows new value.
7. Submit empty name → error shown, nothing saved.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; new asks logged; B/C/D are separate specs.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (bun install/run/test) are presented for DJ to approve before running.
- Hot zones: never delete or overwrite `meal-prep.db` or outside the project folder without confirmation.

## Risks and open items
- Seed data parsed from messy pasted text — mitigation: `needs-review` tag, DJ reviews in UI.
- Unknown servings for several recipes — mitigation: assumed values flagged, editable.
- Schema may need columns for B–D (e.g. protein, keeps_days already included) — mitigation: additive migrations in later specs.
- Bun 1.4.4 `bun:sqlite` API assumed stable.

## Approval
- [x] Approved by DJ on 2026-12-20
