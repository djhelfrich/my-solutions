---
session_hash: "04809855"
title: "Got Vittles on AWS: see your recipes (task 5a)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 6
status: draft
---

# Got Vittles on AWS: see your recipes

## Summary
After signing in on gotvittles.com, people can browse and read the recipe book. Viewing only; adding and editing is the next task (5b).

## User requirements
1. Move the app to AWS area by area, recipes first.
2. Lambda and DynamoDB, reads separate from writes. Signed-in people only.
3. Recipes are one book that everyone can access.

## Scope of work
1. Recipe list with search, and the recipe page (ingredients, instructions, notes, links, picture by web address), looking like the local app.
2. The local app and AWS draw these pages from the same code, so a style change is made once.
3. Signed-out visitors to a recipe address go to the front page. The front page shows "Open recipes" once signed in.
4. Header on AWS: logo, Recipes, Sign out. Other menu items appear as their areas move.
5. A script copies the recipes from `meal-prep.db` into DynamoDB. It only reads the database, and only adds what is missing.
6. Stylesheet, script and icons are served from the site bucket.

## Out of scope
1. Add, edit, favorite buttons, deactivate (5b). Favorite counts are shown if any exist.
2. Cooked it, and uploaded pictures (they come with cooking and with photos to S3).
3. Page-view records (the events area).

## Acceptance criteria
1. AC1: a signed-in person sees every recipe in the local book, and search narrows it.
2. AC2: a recipe page shows the same ingredients, instructions, notes and links as the local one.
3. AC3: without a full sign-in, no recipe page or recipe data is returned.
4. AC4: running the copy twice adds nothing the second time.
5. AC5: the local app behaves as before (all tests pass).
6. AC6: an upright phone shows no sideways scroll.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Split the two page builders from their database reads, so both apps can call them.
2. Bundle them for the read Lambda with `bun build`.
3. Routes, Terraform, copy script, tests.

## Test strategy
`bun test` with stand-ins for DynamoDB for AC1 to AC5; DJ checks AC1, AC2 and AC6 on the site and a phone.

## Smoke test steps
1. Sign in, Open recipes, search, open three recipes, compare with the local app.

## Guardrails
1. DJ runs commands. `meal-prep.db` is not changed.

## Risks and open items
1. Pictures uploaded from a device will be missing until photos move to S3.
2. Recipes edited locally after the copy do not follow to AWS.

## Results (2027-01-02)
1. `bun test`: 247 pass, 0 fail. Applied by DJ with nothing destroyed; 42 recipes copied.
2. DJ checked the site: "Looks right". Added after: tab icon on the front page.

## Approval
- [x] DJ, 2027-01-02 ("Approve")
