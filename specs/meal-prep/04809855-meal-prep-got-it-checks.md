---
session_hash: "04809855"
title: "Meal prep: Got it checks and list order"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 3
status: approved
---

# Meal prep: Got it checks and list order

## Summary
The inventory popup no longer saves an entry with nothing filled in, and bought items drop to the bottom of the shop list.

## User requirements
1. "the add to inventory popup allows me to add a blank form to inventory and marks the item as not need/crossed out"
2. "crossed out items should be moved to the bottom of the list"

## Scope of work
1. Popup: "How many" above 0 and a "Unit" are required to save. "Weight / volume" and "Expires" stay optional. An item kept without a count is not affected.
2. Popup buttons: "Save to inventory" (stays crossed out, added), "Bought, don't track" (stays crossed out, nothing added), "Cancel" (un-marks the item).
3. Crossed-out lines move below the lines still to buy, on both shopping views.

## Out of scope
1. The Inventory page's own add form.
2. Got it, Have it and + pantry keep their meanings.

## Acceptance criteria
1. AC1: Saving without a unit or with 0 saves nothing and says why.
2. AC2: Cancel returns the line to "to buy".
3. AC3: "Bought, don't track" leaves the line crossed out and the inventory unchanged.
4. AC4: Crossed-out lines are last; each group stays in its usual order.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `inventory.ts` (popup), `shop-routes.ts` (checks, cancel, order); adjust `bought.test.ts`.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Shopping: Got it on three lines, use each popup button once.

## Guardrails
1. No change to stored data shapes.
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Items sold by the piece need the unit "count".

## Approval
- [x] DJ, 2027-01-02 ("2 approve")
