---
session_hash: "04809855"
title: "Meal prep: inventory page (INV1)"
author: DJ
scribe: Karl
created: 2027-01-01
completion_date:
story_points: 7
status: approved
---

# Meal prep: inventory page (INV1)

## Summary
A new Inventory page listing food and household items on hand, with amounts, package size and an expiry date for each quantity. One inventory is shared by everyone using the app.

## User requirements
1. Record amounts as bought, for example milk 3 × 1 gallon, pancake mix 4 × 32 oz box, BBQ rub 4 × 8 oz.
2. Decimal amounts.
3. Some items need no count, only have or out.
4. Non-perishables too: toilet paper, paper towels, laundry detergent and the like.
5. Each quantity can have its own expiry date. "Expiring soon" means within 7 days.
6. Out-of-stock warning.
7. Current pantry names are copied in as "no count".

## Scope of work
1. Inventory link in the main menu (desktop header and phone menu).
2. Items: name, category (Food or Household), counted or not.
3. Counted items hold one or more lots: quantity, size, unit, optional expiry date. Example: lot 1 = 2 × 1 gallon, expires Jan 8; lot 2 = 1 × 1 gallon, expires Jan 20.
4. Add, edit and delete items and lots. + and − buttons change a lot by 1; decimals are typed in.
5. Uncounted items: have / out toggle and an optional expiry date.
6. Flags: Out (total 0, or marked out), Expiring soon (a lot with stock dated within 7 days), Expired (date past).
7. Filter by category and search by name.
8. Adding a name that already exists (any letter case) adds a lot to that item.
9. One-time copy of all users' pantry names as uncounted Food items marked have.
10. Changes recorded in event tracking.

## Out of scope
1. "Low" warning based on recipes (INV2).
2. Staples that go on the shop list (INV3).
3. "Got it" popup that adds to inventory (INV4).
4. Households, approval and logins (with AWS).
5. Subtracting stock when cooking; unit conversion.
6. Any change to the shop list or the pantry "have" buttons.

## Acceptance criteria
1. AC1: Inventory appears in the header and the phone menu and opens the page.
2. AC2: Adding "milk, 3, 1, gal" shows 3 × 1 gal; 2.5 is also accepted.
3. AC3: Two lots of one item keep separate expiry dates and can be changed separately.
4. AC4: − never goes below 0. An item whose lots total 0 shows Out.
5. AC5: An uncounted item shows have or out and no quantity fields.
6. AC6: A lot dated 7 days ahead or less shows Expiring soon; a past date shows Expired; a lot with quantity 0 shows neither.
7. AC7: Category filter and search narrow the list.
8. AC8: Every user sees the same inventory.
9. AC9: Pantry names are copied once; deleting a copied item and restarting does not bring it back. Pantry data is left unchanged.
10. AC10: Blank name, negative or non-numeric quantity and invalid date are rejected without saving.
11. AC11: Each inventory change appears in the events table with the user who made it.

## Amendment 1 (approved by DJ, 2027-01-01: "Thats fine")
1. Fields are labelled "How many", "Weight / volume (each)" and "Unit", with an example line under the add form.
2. Unit is a drop-down: blank, gal, qt, pt, cup, fl oz, L, ml, lb, oz, g, kg, count (count was removed, then put back by DJ for packs such as 36 rolls or 12 lemons). "gallon" is read as gal; other text already saved stays selectable for that amount.
3. No package field (box, bottle): DJ said it does not matter.

## AI roles and agents
Claude only, inline. No subagents.

## Implementation plan
1. New `inventory.ts`: tables `inventory_items` and `inventory_lots`, one-time pantry copy, queries and page.
2. `server.ts`: routes. `ui.ts`: menu entry. `events.ts`: track the two new tables.
3. New `inventory.test.ts`; adjust existing tests that count menu entries or tracked tables.
4. `README.md`: one line.

## Test strategy
`bun test` on in-memory databases, one or more tests per acceptance criterion. DJ runs it.

## Smoke test steps
1. Run the smoke script (copy of the database, port 3101).
2. Add milk with two lots and dates, one uncounted item and one household item.
3. Check flags, filter, search, and the page in a narrow tall window.

## Guardrails
1. Never open the real database in tests or smoke runs.
2. Only new tables; existing data is not altered.
3. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. Until INV4, shop list "Have" and "Got it" do not update the inventory.
2. The smoke server opens a database copy. The real database gets the new tables and the pantry copy at first start; note that `start-local.sh` reloads on file change, so stop it before the build and back up `meal-prep.db` first.

## Approval
- [x] DJ, 2027-01-01 ("approve")
