---
session_hash: "04809855"
title: "Meal prep: one-line inventory items (UI9)"
author: DJ
scribe: Karl
created: 2027-01-01
completion_date:
story_points: 3
status: approved
---

# Meal prep: one-line inventory items (UI9)

## Summary
Each inventory item becomes a compact line: name, quantity and expiry date, with Edit and Delete on the right.

## User requirements
1. "Simplify each inventory item: show the name and the quantity with expire date, on the right edit delete button, everything inline."

## Scope of work
1. One line per item: name, quantity, expiry date, then any flags (Out, Low, Expired, Expiring soon) and the "left" text in small grey type. − and + beside the quantity. Edit and Delete at the right end.
2. An item with several dated amounts shows one line per amount under the same name, each with its own − and +; Edit and Delete stay on the first line.
3. Delete removes the item after a confirmation.
4. Edit opens one panel under the line with everything else: item fields, each amount's fields, add amount, remove amount, and have or out for uncounted items.
5. The Food or Household label leaves the line; the filter buttons still separate them.
6. Items are rows of one list, not separate cards.

## Out of scope
1. The add form, filter and search.
2. Any change to what is stored or to the Low rule.

## Acceptance criteria
1. AC1: A closed item with one amount takes one line on desktop: name, quantity, date, flags, −, +, Edit, Delete.
2. AC2: Two amounts with different dates show two lines and one pair of Edit and Delete.
3. AC3: Edit shows and saves everything that could be changed before.
4. AC4: Delete asks first, then removes the item.
5. AC5: On an upright phone Edit and Delete stay at the right; text wraps, and fields in the panel are full width (UI8).

## Amendment 1 (DJ, 2027-01-01: "Overall qty is good enough no - or + buttons")
The − and + buttons are removed, here and wherever scope, criteria and smoke steps above mention them. Quantities are changed under Edit ("How many").

## Amendment 2 (DJ, 2027-01-01: "Either keep the 5 x 32 oz or the about 36.3cups but not both")
The line shows the quantity as entered (5 × 32 oz). The "cups left" text is not shown, which replaces it in scope item 1 here and item 7 of INV2. Cups are still used to decide Low.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. Rework the item markup in `inventory.ts`.
2. Tests in `inventory.test.ts`; adjust `README.md`.

## Test strategy
`bun test`; the look is checked by eye.

## Smoke test steps
1. `/inventory` with a counted item having two dates and an uncounted item.
2. Use −, +, Edit, Delete; repeat in a narrow tall window.

## Guardrails
1. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Changing have or out takes one more tap, inside Edit.

## Approval
- [x] DJ, 2027-01-01 ("2approve")
