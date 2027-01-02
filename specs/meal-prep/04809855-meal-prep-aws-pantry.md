---
session_hash: "04809855"
title: "Got Vittles on AWS: Pantry Items (task 7c)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 6
status: draft
---

# Got Vittles on AWS: Pantry Items

## Summary
The Pantry Items page on gotvittles.com: what the household has on hand, with amounts and expiry dates.

## User requirements
1. Third part of the shopping split (approved).
2. One inventory for the household; it starts empty.
3. Separate Lambdas for reads and writes.

## Scope of work
1. List, All / Food / Household, search by name.
2. Add item, Edit, Delete.
3. Counted items: dated amounts (how many, size, unit, expires), add, save and remove an amount. Others: have or out, and a date.
4. Out, Expired and Expiring soon badges.
5. "+ pantry" on the shopping list also lists the name here, as locally.
6. "Pantry Items" joins the menu. The rules and look are the local app's, from the same code.

## Out of scope
1. "Low" badge, the "Low under" and "One package makes" fields, and the popup after Got it (7d).
2. Cooked it and wasted food lowering the pantry (later tasks).

## Acceptance criteria
1. AC1: the same steps give the same list on AWS as in the local app.
2. AC2: everyone in a household sees the same items; no other household can see or change them.
3. AC3: bad input, another site or signed out change nothing.
4. AC4: two changes to one item at once do not lose each other.
5. AC5: the local app behaves as before.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Make the pantry rules and page work on plain data, shared with the local app.
2. AWS storage, routes, Terraform and tests.

## Test strategy
`bun test`: same steps on both apps and compared; DJ tries it on phone and desktop.

## Smoke test steps
1. Add an item with an expiry date, add a second amount, edit the name, delete it.

## Guardrails
1. DJ runs commands.

## Risks and open items
1. Rolls will not show "Low" until 7d.

## Results (2027-01-02)
1. `bun test`: 275 pass, 0 fail.
2. DJ reported "All tests doen" and approved the merge. No apply output or separate live checks were shown.

## Approval
- [x] DJ, 2027-01-02 ("approve")
