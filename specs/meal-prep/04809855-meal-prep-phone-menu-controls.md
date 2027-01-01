---
session_hash: 04809855
title: Meal-prep app UI6 — phone menu look and collapsible planner controls
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 3
status: approved
---

# Meal-prep app UI6 — phone menu look and collapsible planner controls

## Summary
On an upright phone, make the menu look finished and give the planner back the top of the screen.

## User requirements
- DJ needs a menu that looks good, with the three burger lines centered.
- DJ needs the planner's top controls hidden until asked for, sliding down and up.
- Not for: landscape and desktop.

## Scope of work
Upright phones only:
- Menu button: three drawn bars, exactly centered, turning into ✕ when open.
- Menu: slides up over a dimmed page; full-width rows, white text, the current page filled purple. Tap outside, ✕ or Esc closes.
- `/plan`: a "Dates & fasting" button under the title row. Hidden by default: Today, shop non-perishables, prep day, date jump, fast from/to. They slide down on tap and up on the next tap.
- Prev, title, Next, recipes and the day view stay visible.
- Tests and README updated.

## Out of scope
- New controls, other pages' layout, hiding on page scroll, landscape and desktop.

## Acceptance criteria
- [ ] AC1: The bars sit centered in the round button and become ✕ when open.
- [ ] AC2: The menu has full-width rows with the current page marked, over a dimmed page, and closes by outside tap, ✕ and Esc.
- [ ] AC3: The planner opens with the controls hidden; the button slides them down and up.
- [ ] AC4: Without JavaScript the controls show as today.
- [ ] AC5: Landscape and larger screens are unchanged.
- [ ] AC6: Reduced-motion settings get no animation.
- [ ] AC7: Existing tests stay green.

**Example:** DJH opens Plan and sees the title, then recipes; taps "Dates & fasting", sets a fast, taps again to tuck it away.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Menu styles, controls toggle, tests, README | AC1–AC7 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `ui.ts`: menu button, sheet and current-page mark; collapse rules — default: CSS, no library.
2. `plan-routes.ts`: toggle button around `#plan-controls`.
3. Tests, README, smoke test.

## Test strategy
- **Functional:** HTTP checks for markup and rules.
- **Other:** all existing suites; DJ judges the look.
- Mapping: AC7 → regression; AC1–AC6 → smoke, markup tests.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. Narrow tall window: open and close the menu three ways.
3. Plan: toggle the controls; widen the window.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's unless DJ asks.
- Hot zone, real database: not touched.

## Risks and open items
1. "Scroll down/up for toggling" is read as a button that slides the controls, not hiding on page scroll.

## Approval
- [x] Approved by DJ on 2027-01-01
