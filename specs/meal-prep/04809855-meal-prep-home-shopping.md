---
session_hash: "04809855"
title: "Meal prep: Home shopping section"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 2
status: approved
---

# Meal prep: Home shopping section

## Summary
Home shows the upcoming shopping week by default, with a toggle, and section links become buttons at the upper right.

## User requirements
1. "Open full list -> should be a button upper right of the section"
2. "The date should never for the past unles I I toggle it but home page there is no toggle"

## Scope of work
1. "Open full list" becomes a button at the right of the Shopping list title; it opens the week shown.
2. "Open planner" gets the same place and style, so sections match.
3. The Home shopping list shows the first week that does not start in the past: today's week on a Monday, otherwise next week.
4. A "This week / Next week" toggle on that section switches to the current week. It is not remembered; Home opens on the default again.

## Out of scope
1. "This week's plan" stays on the current week (it holds today).
2. The Shopping page.

## Acceptance criteria
1. AC1: On any day but Monday, Home's shopping title shows next Monday's date; on Monday, today's.
2. AC2: The toggle shows the current week and back; the full-list button follows it.
3. AC3: Both buttons sit at the upper right of their section, on wide and phone screens.
4. AC4: Home's shopping section still changes no data.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `home.ts` (title row, toggle by a `?shop=this` address), `server.ts` passes it; tests; README line if needed.

## Test strategy
`bun test` with fixed dates (a Monday and a Saturday).

## Smoke test steps
1. Home: toggle both ways, open full list and planner, narrow window.

## Guardrails
1. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Midweek, items still needed for this week are one tap away instead of shown first.

## Approval
- [x] DJ, 2027-01-02 ("1 approve")
