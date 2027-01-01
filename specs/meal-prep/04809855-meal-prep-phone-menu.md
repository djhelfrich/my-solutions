---
session_hash: 04809855
title: Meal-prep app UI2 — hamburger menu on upright phones
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 2
status: approved
---

# Meal-prep app UI2 — hamburger menu on upright phones

## Summary
On a phone held upright the navigation links take up the top of the screen. They move behind a hamburger button in the lower right corner.

## User requirements
- DJ needs the header kept short on an upright phone, with the menu one thumb-tap away.
- Not for: landscape or larger screens, which stay as they are.

## Scope of work
- Upright phones (`max-width:767px` and portrait): the header's links are hidden; logo and user selector stay.
- A round ☰ button fixed in the lower right corner, on every page, opens a menu of the same links above it. Tapping ☰ again or Esc closes it.
- Room at the bottom of each page so the button covers no content.
- Tests and README updated.

## Out of scope
- Changing the links, moving the user selector, landscape or desktop layout.

## Acceptance criteria
- [ ] AC1: On an upright phone the header shows no links and the ☰ button shows lower right on every page.
- [ ] AC2: The menu lists the same links as the header and each one navigates.
- [ ] AC3: Landscape and larger screens show the header links and no button.
- [ ] AC4: The menu opens without JavaScript.
- [ ] AC5: The last control on a page can be scrolled clear of the button.
- [ ] AC6: Existing tests stay green unedited.

**Example:** on an upright phone DJH taps ☰, taps Shopping, and lands on the shop list with the menu closed.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Menu markup and rules, tests, README | AC1–AC6 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `ui.ts`: a `<details>` menu built from `NAV`, shown by media query — default: no script except Esc.
2. Tests, README, smoke test.

## Test strategy
- **Functional:** HTTP checks for the menu links and CSS rules on each page.
- **Other:** all existing suites; DJ checks both orientations.
- Mapping: AC1–AC4 → tests and smoke; AC5 → smoke; AC6 → regression run.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. Narrow upright window: open ☰, visit two pages, scroll to the bottom.
3. Widen or rotate: header links return, button gone.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's unless DJ asks.
- Hot zone, real database: not touched.

## Risks and open items
1. The flyout covers the button while open: intended, close the card first.

## Approval
- [x] Approved by DJ on 2027-01-01
