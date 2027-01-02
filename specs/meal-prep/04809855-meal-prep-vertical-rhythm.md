---
session_hash: "04809855"
title: "Meal prep: one vertical spacing system"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 3
status: approved
---

# Meal prep: one vertical spacing system

## Summary
Every page spaces things from one small scale, replacing the per-page margins.

## User requirements
1. "nbneed a better solution for verticle rythmn"

## Scope of work
1. Three gaps, all in the shared style: 12px within a group (title to its list, label to field), 24px between groups (form, notice, list, buttons), 48px between sections (40px on upright phones). List rows get 12px of padding above and below.
2. Headings, paragraphs, forms, alerts, lists, tables and cards get no margins of their own; the gaps set all spacing, on every page and on pages added later.
3. Remove the old rules and one-off margins: the 60px section and week gaps (replaces the earlier "60px apart" requests) and the shopping page's header spacing.

## Out of scope
1. Side padding, widths, fonts and colors.
2. Spacing inside table cells, charts, menus and popups.

## Acceptance criteria
1. AC1: The three sizes are defined once and used by the shared rules.
2. AC2: On Home, Shopping, Plan, Prep Day, Recipes, a recipe, Pantry Items and History, each title sits closer to its own content than to what is above it.
3. AC3: Sections are 48px apart, 40px on upright phones.
4. AC4: Nothing else changes: all earlier tests pass apart from the ones checking old spacing.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `ui.ts` (scale and rules), then remove margin classes and inline margins in the page files; adjust tests.

## Test strategy
`bun test`, plus a look at each page in AC2, narrow and wide.

## Smoke test steps
1. Smoke script copy: visit the AC2 pages at both widths.

## Guardrails
1. No change to data or behaviour.
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Spacing is judged by eye; expect one round of tuning of the three numbers.

## Approval
- [x] DJ, 2027-01-02 ("1 approve")
