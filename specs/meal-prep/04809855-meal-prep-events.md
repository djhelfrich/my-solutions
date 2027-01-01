---
session_hash: 04809855
title: Meal-prep app D3a — change and usage tracking
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 5 (slice D3a; order is D3a tracking, D3b history page, D3c metric picker, D3d waste)
status: approved
---

# Meal-prep app D3a — change and usage tracking

## Summary
The app records what each user does and what changes as a result: actions, page views, and before/after copies of every changed row. This is the raw material for history, progress and metrics (D3b–D3d) and for improving the app from real usage. Nothing new appears on screen. It starts first because what is not recorded cannot be recovered.

## User requirements
- DJ needs every action, page view, recipe update and plan change saved with the user so that history and progress can be tracked later.
- DJ needs usage recorded so that improvements can be based on it.
- Not for: undo, an audit screen, or any outside analytics service.

## Scope of work
- New append-only table `events`: `id`, `at`, `user`, `request`, `type` (`view`, `action`, `insert`, `update`, `delete`, `baseline`), `target` (path or table name), `data` (JSON).
- Server: one `view` event per HTML page (path and query) and one `action` event per POST (path, form values, response status). Static files are not recorded.
- Database triggers on recipes, ingredients, plans, plan recipes, plan meals, food log, shop checks, pantry, fresh/stock names, favorites, settings and users: `update` stores before and after, `insert` after, `delete` before.
- Every event has a user. Change events take the user of the request that caused them, including changes to shared recipes; changes made outside a request (seed, scripts) are `system`.
- POSTs are handled one at a time so a change is never credited to the wrong user.
- One-time `baseline` events holding the current rows.
- Tests and README updated.

## Out of scope
- Any screen, export or metric (D3b–D3d).
- Tracking in the browser (scrolls, hovers, time on page).
- Cleanup or retention limits: events are kept forever.
- The old pre-U1 tables.
- AWS and DynamoDB (Phase 2).

## Acceptance criteria
- [ ] AC1: Opening a page adds one `view` event with user and path; a static file adds none.
- [ ] AC2: A POST adds one `action` event with user, path, values and status, including rejected ones.
- [ ] AC3: Adding, editing and deleting a row in each tracked table adds a change event with the right before and after.
- [ ] AC4: Change events from a request carry that request's user and id, also for recipes; seed changes carry `system`.
- [ ] AC5: Two users posting at the same time are each credited only with their own changes.
- [ ] AC6: A meal placed on the planner records every row it changes, auto-filled days included.
- [ ] AC7: Baseline events are written once; a second start adds none.
- [ ] AC8: Existing tests stay green unedited and no existing row or column changes.

**Example:** DJH changes Tuesday dinner from Ate to Ate out, Burger. `events` gains an `action` (`/log/meal`, the form values) and an `update` on `meal_log` with before `kind: ate` and after `kind: ateout`, both with user `DJH` and the same request id.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | `events.ts`, triggers, server hook, tests, README | AC1–AC8 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `events.ts`: table, triggers built from each table's column list and rebuilt at start, baseline — decision: triggers over per-function calls, default: yes, no write path can be missed. Turn on `recursive_triggers` so replaced rows are recorded.
2. `server.ts`: queue POSTs, set the current user and request id for the triggers, record views and actions.
3. Tests on `:memory:` and over HTTP, README, scratch-copy smoke test.

## Test strategy
- **Unit:** each tracked table, before/after, baseline once.
- **Functional:** HTTP views, actions, rejected POSTs, two users at once.
- **Other:** all existing suites unedited and green.
- Mapping: AC3, AC6, AC7 → unit tests; AC1, AC2, AC4, AC5 → HTTP tests; AC8 → regression run.

## Smoke test steps
1. Start a server on a free port against a scratch copy of the DB.
2. Open Home and Shop, mark a meal, edit a recipe.
3. `sqlite3 meal-prep.db "SELECT at, user, type, target FROM events WHERE type <> 'baseline' ORDER BY id DESC LIMIT 20"` → the views, actions and changes appear with the right user.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's.
- Hot zone, real database: adds a table and triggers on live tables. DJ copies `meal-prep.db` to `meal-prep.db.pre-d3a` before the first start. Tests use `:memory:`, the smoke test a scratch copy.

## Risks and open items
1. A faulty trigger would block saves: AC3 covers every tracked table; roll back by restoring the backup.
2. Triggers do not carry over to DynamoDB: Phase 2 writes the same event shape from code.
3. Editing a recipe may rewrite all its ingredient rows, so one edit can add many events.

## Approval
- [x] Approved by DJ on 2027-01-01
