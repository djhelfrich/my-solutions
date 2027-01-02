---
session_hash: "04809855"
title: "Got Vittles on AWS: add, edit and favorite recipes (task 5b)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 6
status: draft
---

# Got Vittles on AWS: add, edit and favorite recipes

## Summary
On gotvittles.com people can add recipes, edit their own, favorite them and switch them off for themselves.

## User requirements
1. Recipes are one book everyone can access; whoever added one, and DJ, may edit it.
2. Active or deactivated is each person's own choice; all active by default.
3. Separate Lambdas for reads and writes.

## Scope of work
1. Add and edit forms, with the same fields, checks, spelling tidy-up and look as the local app, from the same code.
2. Favorite star with count and "Favorited by".
3. Activate and deactivate for yourself, with the active, inactive and all pills.
4. Only the person who added a recipe, and DJ, sees Edit and can save it. DJ is marked by a command (`invite.sh admin <email>`), so no address is in the code.
5. All saving goes through the write Lambda, which accepts posts only from gotvittles.com.

## Out of scope
1. Uploading pictures (a web address works; uploads come with photos to S3).
2. Deleting recipes (the local app has none), Cooked it, page-view records.

## Acceptance criteria
1. AC1: a saved new or changed recipe shows for everyone, and invalid input saves nothing.
2. AC2: two recipes cannot have the same name, even when saved at the same moment.
3. AC3: someone else's recipe cannot be edited, by button or by hand-made request.
4. AC4: favorite and deactivate change only your own choice.
5. AC5: a post from another site, or without a full sign-in, changes nothing.
6. AC6: the local app behaves as before.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Share the form and its checks with the local app.
2. Write routes, per-person rows, Terraform, tests.

## Test strategy
`bun test` with stand-ins for DynamoDB for all criteria; DJ tries add, edit, star and deactivate on a phone.

## Smoke test steps
1. Add a test recipe, edit it, star it, deactivate and reactivate it.

## Guardrails
1. DJ runs commands.

## Risks and open items
1. From here the AWS book is the real one: recipes changed in the local app do not follow.
2. Recipes that are inactive locally show as active on AWS until you deactivate them.
3. A test recipe cannot be deleted, only deactivated.

## Results (2027-01-02)
1. `bun test`: 252 pass, 0 fail. Applied by DJ: 6 added, 5 changed, 0 destroyed; admin mark set.
2. DJ on the live site: star, edit and save, deactivate and activate work. Adding a new recipe and the block on other people's recipes are checked by tests only.

## Approval
- [x] DJ, 2027-01-02 ("Approve")
