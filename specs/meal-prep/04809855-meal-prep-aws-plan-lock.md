---
session_hash: "04809855"
title: "Got Vittles on AWS: batches, week multiplier and lock (task 6c)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 4
status: draft
---

# Got Vittles on AWS: batches, week multiplier and lock

## Summary
The rest of the planner on gotvittles.com: set batches for a recipe, a multiplier for one week, and lock or unlock a week.

## User requirements
1. Third part of the planner split (approved).
2. Each person changes only their own plan.
3. Separate Lambdas for reads and writes.

## Scope of work
1. Batches per recipe in "What to make" (empty returns to the worked-out number).
2. Multiplier for one week (empty returns to the default).
3. Lock in week and Unlock week, with the same locked look as local. A locked week refuses every change except unlock.
4. Same rules and messages as the local app. Past weeks stay read-only.

## Out of scope
1. Shopping list and its links.

## Acceptance criteria
1. AC1: the same steps give the same week and summary as in the local app.
2. AC2: a locked week changes in no way until unlocked, including drag, tap and fasting.
3. AC3: bad numbers, past weeks, another site or signed out change nothing.
4. AC4: the local app behaves as before.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Add the three changes to the shared week edits, routes, tests.

## Test strategy
`bun test` comparing with the local app; DJ tries it on the live site.

## Smoke test steps
1. Set batches, set a week multiplier, lock, try to change a meal, unlock.

## Guardrails
1. DJ runs commands.

## Risks and open items
None.

## Results (2027-01-02)
1. `bun test`: 266 pass, 0 fail. Applied by DJ: 4 added, 3 changed, 0 destroyed.
2. Live check: DJ approved the merge; no problems reported.

## Approval
- [x] DJ, 2027-01-02 ("approve")
