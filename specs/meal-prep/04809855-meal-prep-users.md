---
session_hash: 04809855
title: Meal-prep app U1 — users, per-user plans, settings, pantry and favorites
author: DJ
scribe: Karl
created: 2026-12-21
completion_date: TBD — set by DJ at approval
story_points: 8 (over the init-work gate of 7; DJ waived the split on 2026-12-21 and asked for one spec, built in the ordered steps below)
status: approved
---

# Meal-prep app U1 — users

## Summary
The app gains users. A selector in the navbar picks who is using it. Each user has their own plans (pool, grid, locks, multipliers), shopping checks, pantry, favorites, portion multiplier and prep day. Recipes stay shared. Recipe lists and pages show an expandable "who favorited" list. Existing data becomes the user DJH's, unchanged. A small herb change to the shopping Fresh/Stock defaults rides along. There is no sign-in: anyone on localhost can pick any user until Phase 2 adds Google sign-in.

## User requirements
- DJ needs a user selector so that each person plans, shops and favorites on their own.
- DJ needs everything already built to stay as it is for DJH so that nothing is lost in the move.
- DJ needs to see who favorited a recipe so that picking meals together is easy.
- DJ needs fresh herbs (and only fresh herbs) in the Fresh shopping list, dried ones staying in Stock.
- Not for: sign-in, passwords or roles (Phase 2), deleting users, sharing or copying plans between users, a combined household shopping list, intake and ratings (D), the AWS move (Phase 2).

## Scope of work
- Schema (additive; no existing table is dropped or altered):
  - `users (name TEXT PRIMARY KEY, created_at TEXT)`; `DJH` is inserted on first run. `name` is the same value the existing `favorites.user` column already holds.
  - New per-user tables, copied once from the old ones for `DJH`, guarded by a marker row in `settings` (same pattern as the `plan_meals_v2` migration): `plans_u`, `plan_recipes_u` (ids preserved so meals still link), `plan_meals_v3`, `shop_checks_u`, `pantry_u`, `user_settings`. Old `plans`, `plan_recipes`, `plan_meals_v2`, `shop_checks`, `pantry` and `settings` rows stay untouched and are only read by the one-time migration (old `settings` also seeds DJH's multiplier and prep day).
  - Shared, not per user: `recipes`, `ingredients`, `shop_kind` (what counts as fresh).
- Code: each plan, shop, settings and favorites function that touches per-user data takes a trailing `user = CURRENT_USER` parameter (the pattern `favorites.ts` already uses), so every existing call and test keeps working; routes and pages pass the selected user.
- Selector:
  - Cookie `user=<name>` (path `/`, SameSite Lax). The server reads it per request; a missing or unknown name means `DJH`.
  - `POST /user/select` (field `name`) sets the cookie and redirects back to the page it came from.
  - The layout emits one placeholder in the navbar; the server swaps in a small `<form>` with a `<select>` of users (current one selected) on every HTML page, so page functions need no extra argument.
- Settings page: per-user portion multiplier and prep day (new users get the defaults 1.5 and Sunday); a users list and an "Add user" form (`POST /users/add`: 1–24 characters from letters, digits, space, hyphen, underscore; duplicate names rejected ignoring case; a new user gets no rows until they use the app).
- Favorites: star state and counts per selected user; a `<details>` "who favorited" with the user names on the recipe list and the recipe page; the home carousel keeps counting all users.
- Pages for the selected user: `/plan`, `/calendar`, `/shop` (single week and window), `/settings`, and the home plan and shopping sections.
- Shopping Fresh defaults: add fresh herbs to the produce words in `shop.ts` (fenugreek, thyme, rosemary, sage, oregano, tarragon, marjoram, lemongrass, curry leaf, bay leaf); a name containing "dried", "ground" or "powder" stays Stock as today.
- Tests and README updated.

## Out of scope
- Sign-in, passwords, permissions; hiding one user's data from another.
- Deleting or renaming users; moving plans between users.
- A household or combined shopping list.
- Per-user recipes, ingredient classification (`shop_kind`) or favorites on the home carousel.
- Dropping or editing the old tables; any change to existing user-facing behavior for DJH.

## Acceptance criteria
- [ ] AC1: On first run the `users` table holds `DJH`; `POST /users/add` adds a valid name, and rejects an empty, too-long, bad-character or duplicate (any case) name with 400 and no row.
- [ ] AC2: After the migration every existing plan, pool recipe (same ids), meal, lock, multiplier override, shopping check, pantry item, favorite, portion multiplier and prep day shows for DJH exactly as before; running it again changes nothing; the old tables are byte-for-byte untouched.
- [ ] AC3: The navbar on every HTML page shows the selector with the current user selected; `POST /user/select` with a known name sets the cookie and redirects back; an unknown name returns 400; an unknown or missing cookie acts as `DJH`.
- [ ] AC4: A second user starts with an empty plan, no checks, no pantry, no favorites, multiplier 1.5 and prep day Sunday; anything that user writes (assign, lock, check, pantry, favorite, settings) leaves DJH's data unchanged, and the reverse.
- [ ] AC5: Stars and counts on `/recipes` and the recipe page follow the selected user; the "who favorited" `<details>` lists every user who favorited that recipe; the home carousel still ranks by all users.
- [ ] AC6: `/plan`, `/calendar`, `/shop` (both views) and the home plan and shopping sections show the selected user's data; the shopping window "have it" and "got it" writes only that user's checks.
- [ ] AC7: Fresh defaults: "fresh thyme", "fenugreek leaves", "rosemary" are Fresh; "dried thyme", "thyme powder" and "ground oregano" are Stock; the earlier classification tests still pass.
- [ ] AC8: Viewing any page creates no rows (no user rows from a cookie); the page uses the shared layout and existing v6 classes only; all earlier suites stay green.

**Example:** DJH has Dec 28 locked with a chili plan and sesame seeds checked. Add "Sam", pick Sam in the navbar: `/plan` shows Dec 28 empty and unlocked, `/shop` empty. Sam stars La Scala; `/recipes` shows it starred for Sam, with "who favorited" listing Sam. Switch back to DJH: Dec 28 still locked, sesame seeds still checked, La Scala starred only if DJH starred it.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app; Opus is not needed, the work is wide but mechanical | Schema and one-time migration, thread `user` through plan, shop, settings and favorites, selector and add-user routes, favorites list, herb words, tests, README | AC1–AC8 pass; smoke steps pass | Sonnet latest, medium |

- One agent, sequential: the later steps depend on the migration.
- Bound by Guardrails below.

## Implementation plan
1. `users` table, the six new tables and the marker-guarded copy migration in `db.ts` / `plan.ts` / `shop.ts` / `favorites.ts` (one `ensureUsersSchema`), with migration tests on an in-memory DB seeded with old-table rows. Default: ids copied explicitly so `plan_meals_v3` links keep working.
2. Thread `user = CURRENT_USER` through the plan, shop, settings and favorites functions and switch their SQL to the new tables; all existing tests must stay green with no edits. Default: trailing parameter, no refactor.
3. Server: read the cookie, `POST /user/select`, `POST /users/add`, navbar placeholder and its swap; pass the user into every route.
4. Settings page (per-user values, users list, add form), favorites "who favorited" `<details>`, home sections for the selected user.
5. Fresh herb words; tests for AC1–AC8 (two-user isolation, cookie handling, no-rows check); README; scratch-copy smoke test.

## Test strategy
- **Unit:** migration (rows copied, ids kept, idempotent, old tables untouched), user-name validation, cookie parsing and fallback, `defaultKind` for the herb cases.
- **Functional / integration:** HTTP on a test port with an injected today and two users: select and add routes, isolation both ways for plan, check, pantry, favorites and settings, "who favorited" markup, shop window for user B, navbar selector on several pages.
- **Other:** regression (every existing suite unedited and green), no-rows-on-view, class-token and no-external-hosts tests.
- Mapping: AC1 → validation and add tests; AC2 → migration tests; AC3 → cookie and navbar tests; AC4 → isolation tests; AC5 → favorites tests; AC6 → page tests; AC7 → `defaultKind` tests; AC8 → regression and no-rows tests.

## Smoke test steps
1. Copy the real DB to the scratch folder; start a second server on a free port from the project code (stopped afterward).
2. Open `/plan`, `/shop`, `/recipes` as DJH: everything matches the real server's data.
3. Add a user; pick them: empty plan, empty shop, default settings; star a recipe; "who favorited" shows them.
4. Switch back to DJH: nothing changed; lock a week as the new user, confirm DJH's same week is unlocked.
5. Restart the scratch server: the selection and data persist; the migration does not run twice.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; D, Phase 2 and a household shopping list are separate specs; new asks are logged.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (tests, servers, DB copy, git) are presented for DJ to approve, or run only on explicit "you run it"; git commit, push and merge are DJ's; the build branch `users` is created by DJ.
- Hot zone, real database migration: only additive tables and copies (nothing dropped or edited), so rollback is checking out the old code. Before the first start of the new code on the real `meal-prep.db`, DJ makes a file copy (`cp meal-prep.db meal-prep.db.pre-u1`). Tests use `:memory:` and the smoke test a scratch copy; the real DB is never opened by me.
- Hot zone, global config: none touched.

## Risks and open items
- Wide change: about 25 functions get a `user` parameter; mitigated by the default-parameter pattern and by leaving every existing test unedited as the regression net.
- No sign-in: any visitor can pick any user. Accepted for localhost until Phase 2 (Google sign-in).
- Cookie plus placeholder swap is a pragmatic stand-in for real sessions; Phase 2 replaces it.
- Two copies of the data exist after the move (old and new tables); the old ones are dead weight to drop in a later cleanup, not now.
- Herb words are a guess at your meaning of "only fresh herbs": confirm that dried herbs staying in Stock is what you want.
- Assumed, confirm at approval: recipes, ingredients and `shop_kind` are shared; selector is a navbar dropdown with a cookie; new users start empty (no copy of DJH's plans); no user deletion.

## Approval
- [x] Approved by DJ on 2026-12-21 (dried herbs stay Stock; starting users to add in Settings after the build: JSchmo, Sledey, Mikey2Bags)
