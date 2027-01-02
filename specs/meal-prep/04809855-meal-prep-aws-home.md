---
session_hash: "04809855"
title: "Got Vittles on AWS: Home page (task 8a)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 5
status: draft
---

# Got Vittles on AWS: Home page

## Summary
A Home page at gotvittles.com/home with the top favorites and this week's plan.

## User requirements
1. First part of the meal log and Home split (approved).
2. Home is at `/home` (DJ).
3. Separate Lambdas for reads and writes (this page only reads).

## Scope of work
1. Logo, top favorites carousel (four most starred, across everyone), this week's plan table with "Open planner".
2. "Home" joins the menu. After signing in you land on Home; `/` stays the sign-in page and gets a Home link when signed in.
3. Look and rules are the local app's, from the same code.

## Out of scope
1. Today card and what was eaten (8b), shopping list (8c), "maybe on hand" (8d).
2. Prep Day link (cooking task).

## Acceptance criteria
1. AC1: the same favorites and plan give the same carousel and table as the local app.
2. AC2: a person sees their own plan; favorites count everyone.
3. AC3: signed out, nothing is read and you go to `/`.
4. AC4: the local app behaves as before.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Make the carousel and plan table work on plain data, shared with the local app.
2. AWS route, CloudFront path, sign-in landing, tests.

## Test strategy
`bun test`: both apps compared; DJ tries it on phone and desktop.

## Smoke test steps
1. Sign in and see Home; star a recipe and see it in the carousel.

## Guardrails
1. DJ runs commands.

## Risks and open items
1. Landing on Home after sign-in is the scribe's reading of "/home"; say if sign-in should stay on `/`.

## Results (2027-01-02)
1. `bun test`: 279 pass, 0 fail.
2. DJ reported all looks good and approved the merge. No apply output was shown.

## Approval
- [x] DJ, 2027-01-02 ("approve")

## Build note
DJ, 2027-01-02: no "Home" menu item; the logo leads to Home. This replaces scope item 2's menu entry.

"Most recently starred" breaks ties. Stars on AWS now record when they were made; older ones have no time, so their ties fall to the name.
