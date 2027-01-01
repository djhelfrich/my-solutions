---
session_hash: 04809855
title: Meal-prep app UI3 — planner columns, centered menu and softer green
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 6
status: approved
---

# Meal-prep app UI3 — planner columns, centered menu and softer green

## Summary
The planner shows recipes beside the weeks, the header links sit in the center, and the bright green is toned down until pointed at.

## User requirements
- DJ needs the recipe catalog and the weeks side by side so that dragging a recipe needs less scrolling.
- DJ needs a calmer green that brightens on use.
- Not for: new planner features.

## Scope of work
- `/plan`, every view except upright phones: two columns, recipe catalog on the left at 1/3 width, weeks on the right at 2/3. The catalog stays in view while the weeks scroll and scrolls on its own. Title, date and "Fast" controls stay full width above.
- Upright phones keep today's stacked layout.
- 60px between week blocks.
- Header links centered between the logo and the user selector.
- All green links and text, app-wide, at 50% strength at rest (`#00FA27` mixed half with the background, about `#169229`), full `#00FA27` on hover, focus and press.
- Tests and README updated.

## Out of scope
- Other pages' layout, colors other than the bright green, the locked week's green background, the logo, planner behavior.

## Acceptance criteria
- [ ] AC1: On a wide screen or a phone held sideways, `/plan` shows catalog left (1/3) and weeks right (2/3).
- [ ] AC2: The catalog stays visible while scrolling the weeks; drag and tap-to-place still work.
- [ ] AC3: On an upright phone the page is stacked as before.
- [ ] AC4: Week blocks are 60px apart.
- [ ] AC5: Header links are centered; the upright-phone menu is unchanged.
- [ ] AC6: Green is half strength at rest and full on hover, focus and press.
- [ ] AC7: Existing tests stay green; the only edits are to assertions about the old green.

**Example:** on a laptop DJH drags chili from the left column onto Tuesday dinner three weeks down without scrolling back to find it.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Planner layout, header and color rules, tests, README | AC1–AC7 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `plan-routes.ts`: wrap catalog and weeks in a two-column grid — default: CSS grid in `ui.ts`, no new script.
2. `ui.ts`: week spacing, centered links, green variables.
3. Tests, README, smoke test.

## Test strategy
- **Functional:** HTTP checks for the column markup and CSS rules.
- **Other:** all existing suites; DJ judges layout and color.
- Mapping: AC1, AC3–AC6 → tests and smoke; AC2 → smoke; AC7 → regression run.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. Plan: two columns, drag and tap a recipe, scroll down.
3. Narrow upright window: stacked.
4. Hover a link and a header item.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's unless DJ asks.
- Hot zone, real database: not touched.

## Risks and open items
1. Half-strength green is harder to read (contrast about 3.5:1, under the usual 4.5:1). 65% would pass.
2. Seven days in 2/3 width may need sideways scrolling inside a week on smaller screens.

## Amendment 1 (2027-01-01): no maximum width
DJ: never max out the width; screens can be over 50 inches. Adds about 1 point (7 total).

- Scope: on every page, the header and the content use the full window width, with a small side margin, and keep growing with the screen. This overrides "Other pages' layout" under Out of scope.
- Text sizes and small form boxes (such as Settings) keep their current sizes.
- [ ] AC8: at any window width, no page or header stops at a fixed maximum width.
- Files: `ui.ts`, `ui.test.ts`, `README.md`. Code for AC1–AC7 is kept.

## Approval
- [x] Approved by DJ on 2027-01-01 (before Amendment 1)
- [x] Amendment 1 approved by DJ on 2027-01-01
