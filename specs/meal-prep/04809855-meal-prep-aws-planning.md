---
session_hash: "04809855"
title: "Got Vittles on AWS: planning (task 6b)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 6
status: draft
---

# Got Vittles on AWS: planning

## Summary
On gotvittles.com each person plans their own weeks: recipes onto meals, extras and fasting.

## User requirements
1. The planner is split in three (approved): 6a view (done), 6b planning, 6c batches, week multiplier and lock.
2. Each person has their own plan. Plans on AWS start empty; nothing is copied.
3. Separate Lambdas for reads and writes.

## Scope of work
1. Recipe palette with search: drag, or tap then tap a meal, on desktop and phone, as locally.
2. A meal can be changed, cleared or set to Fast; "Fast all day" and "Fast these days".
3. Placing a recipe fills the same meal on following empty days as far as the portions reach, up to Sunday (same rule as local).
4. Add extra, and Remove a recipe from a week.
5. The palette shows the recipes this person has not deactivated.
6. Past weeks stay read-only. The rules are the local app's, from the same code.
7. Saving goes through the write Lambda, which accepts posts only from gotvittles.com.

## Out of scope
1. Batches, week multiplier, lock and unlock (6c).
2. Shopping list and its links.

## Acceptance criteria
1. AC1: the same steps give the same week on AWS as in the local app.
2. AC2: nobody can see or change another person's plan.
3. AC3: past weeks, inactive recipes and bad input change nothing.
4. AC4: a fasting range saves completely or not at all.
5. AC5: two taps close together do not lose each other.
6. AC6: a post from another site, or without full sign-in, changes nothing.
7. AC7: the local app behaves as before.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Make the planning rules work on plain week data, shared with the local app.
2. Write routes, Terraform, tests.

## Test strategy
`bun test`: the same steps run on both and compared; DJ tries drag and tap on desktop and phone.

## Smoke test steps
1. Place a recipe on Monday lunch, change one day, fast a day, add and remove an extra.

## Guardrails
1. DJ runs commands.

## Risks and open items
1. From here the AWS plan is the real one: local planning does not follow.
2. The local shopping list will not reflect meals planned on AWS until shopping moves.

## Results (2027-01-02)
1. `bun test`: 263 pass, 0 fail. Applied by DJ.
2. DJ on the live site: planning works; fill-forward and age flags confirmed as wanted.

## Approval
- [x] DJ, 2027-01-02 ("approve")
