---
session_hash: "04809855"
title: "Got Vittles on AWS: shopping list (task 7a)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 6
status: draft
---

# Got Vittles on AWS: shopping list

## Summary
The shopping list on gotvittles.com, built from each person's AWS plan, with Got it, Have it, "+ pantry" and Fresh/Stock.

## User requirements
1. Shopping and pantry are split in four (order approved): 7a list, 7b added items, 7c Pantry Items, 7d flags and the Pantry popup.
2. Plans, pantry and added items start empty on AWS; nothing is copied.
3. Separate Lambdas for reads and writes.

## Scope of work
1. The one-week list and the four-week view (stock across the window, fresh a week at a time), as locally.
2. Got it, Undo, Have it, Need it, "+ pantry", "− pantry", Move to Fresh, Move to Stock.
3. The "Add protein" line.
4. Ticks and "+ pantry" names are each person's own; Fresh/Stock choices are shared by the household.
5. "Shopping" joins the menu, and the shopping links return to Plan.
6. The list rules are the local app's, from the same code.

## Out of scope
1. "+ Add item" (7b), Pantry Items page (7c), the Pantry popup after Got it (7d).
2. "Maybe on hand" hints and the Home page list (meal log task).
3. Offline use (after 7d).

## Acceptance criteria
1. AC1: the same plan and taps give the same list and counts on AWS as in the local app.
2. AC2: nobody can see or change another person's ticks, and no household can reach another's choices.
3. AC3: bad input, another site or signed out change nothing.
4. AC4: one tap covering several weeks saves all of them or none.
5. AC5: the local app behaves as before.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Make the list rules work on plain data, shared with the local app.
2. Make the shopping pages shared, then add AWS storage, routes, Terraform and tests.

## Test strategy
`bun test`: same steps on both apps and compared; DJ tries it on phone and desktop.

## Smoke test steps
1. Plan two recipes, open Shopping, tap Got it, Have it, "+ pantry", Move to Fresh, reload.

## Guardrails
1. DJ runs commands.

## Risks and open items
1. A "+ pantry" name will not appear on a Pantry Items page until 7c.
2. No signal in the store means no taps until offline use is built.

## Results (2027-01-02)
1. `bun test`: 269 pass, 0 fail (one older test that expected no Shopping link was updated).
2. Applied by DJ: 4 added, 4 changed, 0 destroyed. DJ approved the merge without reporting a live check.

## Approval
- [x] DJ, 2027-01-02 ("Approve")
