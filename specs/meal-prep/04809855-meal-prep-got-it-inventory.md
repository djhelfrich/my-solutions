---
session_hash: "04809855"
title: "Meal prep: Got it adds to inventory"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 3
status: approved
---

# Meal prep: Got it adds to inventory

## Summary
Marking a shop list item "Got it" opens a popup to put what was bought into the inventory.

## User requirements
1. "Got it should be asked for item not listed in inventory if selected they should be prompted to add invetory item in popup"
2. For an item already listed, ask how many to add, starting at 1.
3. Step 1 of the auto-subtract work: without it there is little in the inventory to subtract.

## Scope of work
1. Tapping "Got it" marks the line as now, then shows a popup on the shop page (both shop views).
2. Item not in the inventory: name (filled in), Food or Household, How many (1), Weight / volume (each), Unit, Expires. Save adds the item.
3. Item already there (same name, "whole milk" = "milk"): How many (1), with size and unit copied from its latest amount, and Expires. Save adds that amount.
4. An item kept without a count: Save sets it to "have".
5. "Skip" closes the popup and changes nothing in the inventory.
6. The popup follows the phone rule (full-width fields) and works without JavaScript.

## Out of scope
1. "Have" taps (the item was already at home).
2. Undoing "Got it" does not take anything out of the inventory.
3. Guessing package sizes from the recipe amount.

## Acceptance criteria
1. AC1: After "Got it", the popup shows for that item; the line stays marked even if skipped.
2. AC2: An unlisted item can be added and then appears on the Inventory page.
3. AC3: A listed item gets a new amount, not a second item.
4. AC4: Bad values save nothing and say why.
5. AC5: Undoing a mark shows no popup.
6. AC6: The popup returns to the same shop view and weeks.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `shop-routes.ts`: after "Got it", return to the page with the item to add; draw the popup.
2. Reuse the add functions in `inventory.ts`; tests; README line.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion.

## Smoke test steps
1. Smoke script (database copy): mark an unlisted and a listed item, save one, skip one, check Inventory.

## Guardrails
1. No change to existing tables.
2. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Tapping "Got it", undoing and tapping again can add the same purchase twice.

## Approval
- [x] DJ, 2027-01-02 ("2 approve")
