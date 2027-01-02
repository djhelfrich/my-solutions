---
session_hash: "04809855"
title: "Got Vittles on AWS: Low flags and the Got it popup (task 7d)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 5
status: draft
---

# Got Vittles on AWS: Low flags and the Got it popup

## Summary
Pantry Items says when something is running low, and Got it on the shopping list offers to add the purchase to Pantry Items.

## User requirements
1. Last part of the shopping split (approved).
2. Separate Lambdas for reads and writes.

## Scope of work
1. "Low" badge, by the local app's rules and the household's active recipes.
2. "Low under" and "One package makes" fields when editing an item. New rolls start with a limit of 4.
3. Popup after Got it, on shopping-list lines and added items, one week and four weeks: Save to Pantry Items, Bought don't track, Cancel.
4. Size and unit filled in from the last purchase, or from what was typed on the added item.

## Out of scope
1. "Maybe on hand" hints, the Home list (meal log task).
2. Cooked it and waste lowering the pantry.
3. The popup while offline.

## Acceptance criteria
1. AC1: the same items give the same Low flags on AWS as in the local app.
2. AC2: the same Got it steps add the same things to Pantry Items on both.
3. AC3: Cancel takes the tick back; bad input changes nothing.
4. AC4: only the person's household is read or changed.
5. AC5: the local app behaves as before.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Make the low rules and the popup work on plain data, shared with the local app.
2. AWS pages, route, Terraform and tests.

## Test strategy
`bun test`: same steps on both apps and compared; DJ tries it on phone and desktop.

## Smoke test steps
1. Tap Got it, save to Pantry Items, check the item there.
2. Set "Low under" above what is there and see the Low badge.

## Guardrails
1. DJ runs commands.

## Risks and open items
1. What counts as an active recipe is read as: not deactivated by the signed-in person.

## Results (2027-01-02)
1. `bun test`: 277 pass, 0 fail. Applied by DJ: 1 added, 3 changed, 0 destroyed.
2. DJ did not report live checks before asking for the pull requests.

## Approval
- [x] DJ, 2027-01-02 ("approve")

## Build note
The draft said "how much is left". The local page does not show it, so only the Low badge was built.
