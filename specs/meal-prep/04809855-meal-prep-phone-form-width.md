---
session_hash: "04809855"
title: "Meal prep: full-width form fields on upright phones (UI8)"
author: DJ
scribe: Karl
created: 2027-01-01
completion_date:
story_points: 2
status: approved
---

# Meal prep: full-width form fields on upright phones (UI8)

## Summary
On an upright phone every form field takes the full width, one per line. A rule for the whole app, including forms added later.

## User requirements
1. "For phone portrait each form element should be 100% width, this should be a global rule."

## Scope of work
On upright phones only, on every page:
1. Text, number, date and search boxes, drop-downs and text areas are 100% wide, one per line, with their labels above.
2. The button that submits a form with fields (Add, Save, Search) is 100% wide under them.
3. Fields that now sit side by side (search box and button, recipe ingredient rows) stack.

## Out of scope
1. Small action buttons (− and +, star, Got it, Have it, ✕, Delete, Mark out, Activate): they keep their size.
2. Tick boxes and round choice buttons keep their size, with their text beside them.
3. The user drop-down in the header.
4. Landscape and desktop.

## Acceptance criteria
1. AC1: Inventory add, edit and amount forms show one full-width field per line.
2. AC2: Recipe add and edit, recipe search, planner, settings and History forms do the same.
3. AC3: Small action buttons, tick boxes and the header drop-down are unchanged.
4. AC4: Landscape and desktop layouts are unchanged.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. One shared rule in `THEME_CSS` (`ui.ts`) under the upright-phone media query; mark submit buttons where the rule cannot tell them apart.
2. Test in `ui.test.ts`; one line in `README.md`.

## Test strategy
`bun test` checks the rule is present; the look is checked by eye.

## Smoke test steps
1. Narrow tall window: Inventory, Recipes, add recipe, Plan, Settings, History.
2. Widen: layouts as before.

## Guardrails
1. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Pages get longer on phones.

## Approval
- [x] DJ, 2027-01-01 ("Approve implement it")
