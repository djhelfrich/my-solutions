---
session_hash: "04809855"
title: "Got Vittles on AWS: added shopping items (task 7b)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 4
status: draft
---

# Got Vittles on AWS: added shopping items

## Summary
"+ Add item" on the AWS shopping pages, for things no recipe asks for, such as paper towels.

## User requirements
1. Second part of the shopping split (approved).
2. One list for the household, as the data design says; nothing is copied from the local app.
3. Separate Lambdas for reads and writes.

## Scope of work
1. "+ Add item" button and popup on the one-week and four-week shopping pages, with the same fields as local: name, Food or Household, Count it, how many, size, unit.
2. Got it, Undo, Remove. A bought item shows crossed out for the rest of that day.
3. Adding a name already on the list returns it to "to buy" instead of listing it twice.
4. The rules and look are the local app's, from the same code.

## Out of scope
1. The "Add to Pantry Items" popup after Got it (7d).
2. The Home page list (meal log task).
3. Offline use (after 7d).

## Acceptance criteria
1. AC1: the same steps give the same list on AWS as in the local app.
2. AC2: everyone in a household sees the same list; no other household can see or change it.
3. AC3: bad input, another site or signed out change nothing.
4. AC4: the local app behaves as before.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Make the added-item rules and page block work on plain data, shared with the local app.
2. AWS storage, routes, Terraform and tests.

## Test strategy
`bun test`: same steps on both apps and compared; DJ tries it on phone and desktop.

## Smoke test steps
1. Add "Paper Towels", tap Got it, Undo, add it again, Remove.

## Guardrails
1. DJ runs commands.

## Risks and open items
1. Bought items do not go to Pantry Items until 7c and 7d.

## Results (2027-01-02)
1. `bun test`: 271 pass, 0 fail. Applied by DJ: 3 added, 3 changed, 0 destroyed.
2. DJ on the live site: add and remove work. Got it and Undo were not reported; the tests cover them.

## Approval
- [x] DJ, 2027-01-02 ("approve")

## Build note
An added item is stored as `EXTRA#<name key>` (the design said `EXTRA#<id>`), so a name cannot be listed twice.
