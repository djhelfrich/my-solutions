---
session_hash: "04809855"
title: "Got Vittles on AWS: view plan and calendar, settings (task 6a)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 6
status: draft
---

# Got Vittles on AWS: view plan and calendar, settings

## Summary
On gotvittles.com each person sees their own plan and calendar and sets their portion multiplier and prep day. DJ's existing plans are copied up.

## User requirements
1. The planner is split in three (approved): 6a view, 6b planning, 6c batches, week multiplier and lock.
2. Each person has their own plan.
3. Only the local user DJH's plans are copied; other local users were for testing.

## Scope of work
1. Plan page (four weeks, meals grid, "What to make" summary, flags, protein) and calendar, read-only, from the same page code as the local app, including the phone day-by-day view.
2. Settings page: portion multiplier and prep day.
3. Menu gains Plan, Calendar and Settings.
4. A script copies DJH's plans, meals, week multipliers, locks and settings to one signed-in person, named by email. It only reads the local database and only adds what is missing.

## Out of scope
1. Changing a plan (6b, 6c).
2. Shopping list and its links, users list (households), page-view records.

## Acceptance criteria
1. AC1: plan and calendar show the same meals and summary as the local app for the copied weeks.
2. AC2: a person sees only their own plan and settings.
3. AC3: a saved multiplier or prep day changes the plan page; invalid input saves nothing.
4. AC4: copying twice adds nothing.
5. AC5: without full sign-in, or posting from another site, nothing is read or changed.
6. AC6: the local app behaves as before.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Separate the plan and calendar drawing from the database reads, shared with local.
2. Read and write routes, copy script, Terraform, tests.

## Test strategy
`bun test` with stand-ins for DynamoDB for all criteria; DJ compares one week with the local app, on desktop and phone.

## Smoke test steps
1. Open Plan, compare this week with local; open Calendar; change prep day and change it back.

## Guardrails
1. DJ runs commands.

## Risks and open items
1. Running the copy again adds only weeks not already on AWS; later local changes to a copied week do not follow.

## Results (2027-01-02)
1. `bun test`: 257 pass, 0 fail. Applied by DJ: 4 added, 4 changed, 0 destroyed.
2. DJ on the live site: "looks good". AC1 with a filled week is checked by tests only, as AWS plans start empty.

## Change after approval
- 2027-01-02, DJ: "I dont weant to import my plans". No plans or settings are copied: scope item 4 and AC4 are dropped, and plans on AWS start empty.

## Approval
- [x] DJ, 2027-01-02 ("Approve")
