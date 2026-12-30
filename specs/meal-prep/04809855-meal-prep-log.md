---
session_hash: 04809855
title: Meal-prep app D1 — daily food log
author: DJ
scribe: Karl
created: 2026-12-29
completion_date: TBD — set by DJ at approval
story_points: 6 (slice D1 of D; D2 shop hint and D3 history page are separate specs)
status: approved
---

# Meal-prep app D1 — daily food log

## Summary
The home page gets a "Today" card where the selected user marks each planned meal Ate, Skipped or Ate out, and adds extra eat-outs and snacks, in a tap or two on a phone. The data later feeds the shopping list (D2) and a history page (D3). Logging must cost almost nothing: burnout is the failure case.

## User requirements
- DJ needs to mark a planned meal Ate, Skipped or Ate out so that the app knows what really happened.
- DJ needs to add eating out more than once a day, and extra snacks, so that unplanned food is counted.
- DJ needs it to be quick and phone friendly, with no reminders or nagging.
- Not for: calorie or portion tracking, ratings, other people watching your log.

## Scope of work
- New table `meal_log` (additive only): `id`, `user`, `date`, `meal` (one of the five slots, or NULL for an extra), `kind` (`ate`, `skipped`, `ateout`, `snack`), `recipe_id` and `name` (copied from the plan at tap time, so later plan edits do not change history), `food_type`, `created_at`. At most one row per user, date and slot.
- New `log.ts` (schema, read, write); every function ends in `user = CURRENT_USER`.
- "Today" card at the top of the home page:
  - One row per planned recipe for the day, with Ate / Skipped / Ate out. Tap the active choice again to clear it; tap another to change it.
  - Ate out shows one-tap food types: Chinese, Burger, Fried chicken, Pizza, Mexican, Other.
  - "+ Ate out" (food type) and "+ Snack" (one tap from a list: Cookies, Cake, Fruit, Veggies, Jerky, Chips, Candy, Nuts, Other; no typing) add extras, as many as wanted, each removable.
  - Previous and next day links to fill gaps (`/?day=YYYY-MM-DD`); no future days.
- Routes: `POST /log/meal`, `POST /log/extra`, `POST /log/delete`, each redirecting back.
- Plain forms and existing Bootstrap classes; tests and README updated.

## Out of scope
- History page (D3, next after D2); graphs; ratings; portions.
- Shop list or inventory changes (D2).
- Phone access over cellular (Tailscale): a separate small setup after this.
- Reminders, sign-in, AWS.

## Acceptance criteria
- [ ] AC1: A planned meal can be marked Ate, Skipped or Ate out with a type; changing replaces the row; tapping the active choice removes it.
- [ ] AC2: An unmarked meal has no row and shows nothing selected.
- [ ] AC3: Several extra eat-outs and snacks can be added to one day and removed one at a time.
- [ ] AC4: Past days can be logged; a future or invalid date is rejected with 400 and no row.
- [ ] AC5: A bad slot, kind, food type or snack type, a slot with no planned recipe, or deleting another user's row is rejected with no change.
- [ ] AC6: One user's log never shows or changes for another.
- [ ] AC7: Changing the plan after logging leaves the logged name unchanged.
- [ ] AC8: Viewing a page creates no rows; existing tests stay green; no existing table is altered.
- [ ] AC9: At phone width the card's buttons are usable without sideways scrolling.

**Example:** Tuesday plans chili for dinner. DJH taps Ate out, then Burger, then "+ Snack" then Chips. The day holds two rows: dinner `ateout` / Burger (name chili) and an extra `snack` / Chips.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | `log.ts`, routes, Today card, tests, README | AC1–AC9 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `meal_log` schema and functions in `log.ts`, with tests on `:memory:` — owner: builder, decision: snapshot name and recipe id, default: yes.
2. Routes in a `handleLogRoutes`, wired into `server.ts` — default: same pattern as the plan and shop routes.
3. Today card in `home.ts` above the carousel — default: server-rendered forms, `<details>` for the food types, no new script.
4. HTTP tests, README, scratch-copy smoke test at phone width.

## Test strategy
- **Unit:** table rules, replace and clear, validation, user isolation.
- **Functional:** HTTP with an injected today: log, change, extras, delete, past and future days.
- **Other:** all existing suites unedited and green; no rows on view.
- Mapping: AC1–AC3, AC6, AC7 → log tests; AC4, AC5 → route tests; AC8 → regression and no-rows tests; AC9 → smoke step 4.

## Smoke test steps
1. Start a server on a free port against a scratch copy of the DB.
2. Home: mark a planned meal Ate, then Ate out → Burger; only the last choice shows.
3. Add two eat-outs and a snack; remove one.
4. Narrow the window to phone width: no sideways scrolling in the card.
5. Switch user: their card is empty.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's.
- Hot zone, real database: one new table only, nothing altered. DJ copies `meal-prep.db` to `meal-prep.db.pre-d1` before the first start of the new code. Tests use `:memory:`, the smoke test a scratch copy.

## Risks and open items
1. Food type labels use sentence case ("Fried chicken"), my reading of "keep casing the same".
2. The snack list is fixed in code; DJ named Cookies, Cake, Fruit, Veggies, Jerky "and etc", and Chips, Candy, Nuts, Other fill in the rest.
3. History page is its own slice (D3) to stay under the 7-point gate.
4. Days with nothing planned still offer "+ Ate out" and "+ Snack".
5. Logging fatigue: if the taps feel like a chore, stop before D2 and rethink.

## Amendment 1 (2026-12-29, from DJ's smoke test)
Logged food did not show in the "This week's plan" table on the home page. Adds about 2 points (8 total, over the 7-point gate).

- Scope: the home week table shows the log, still read-only. A planned cell shows the recipe with Ate, Skipped or "Ate out: type". Extra snacks show in that day's Snack cell. Extra eat-outs show in a new "Ate out" row, present only when the week has one. A week with a log but no plan shows the table instead of "Nothing planned".
- [ ] AC10: after adding or removing a log entry on a day of the current week, the reloaded table matches the card, for the selected user only.
- Files: `home.ts`, `log.ts` (read a week), `log.test.ts`. Code already written for AC1–AC9 is kept.

## Amendment 2 (2026-12-29): eating out takes a meal's place
DJ: "the ate out would be in place of the food per meal dinner, lunch, breakfast." Replaces the extra eat-out entries in Scope, AC3 and Amendment 1. About 2 more points (10 total).

- The card always shows Breakfast, Lunch and Dinner. A meal with nothing planned offers only Ate out. Planned snack and dessert keep their rows as before.
- The "+ Ate out" button and the table's "Ate out" row are removed. "+ Snack" stays.
- Ate out shows in place of the food, in the card and the week table: "Ate out: Burger" in that meal's cell. Tapping the chosen type again brings the planned recipe back.
- One answer per meal per day; eating out more than once a day means more than one meal.
- [ ] AC11: eating out on a planned or empty breakfast, lunch or dinner shows the type in that meal's cell instead of a recipe; clearing it restores the cell; an extra `ateout` request is rejected.

## Approval
- [x] Amendment 2 approved by DJ on 2026-12-29
- [x] Approved by DJ on 2026-12-29 (before Amendment 1)
- [x] Amendment 1 approved by DJ on 2026-12-29
