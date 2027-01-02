---
session_hash: "04809855"
title: "Got Vittles on AWS: data design"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 3
status: draft
---

# Got Vittles on AWS: data design

## Summary
The paper design that the AWS tasks build from: who owns which data, how it sits in DynamoDB, which Lambda may touch it, and what a Terraform run must never change. Nothing is created in AWS and no app code changes.

## User requirements
1. Lambda and DynamoDB, with separate Lambdas for reads and writes.
2. gotvittles.com, Google sign-in, invitation only, DJ and friends.
3. At most $20 a month. Separate AWS account from `ai-chat-window`.
4. Tight security. A Terraform rebuild must not break the address or lose data.
5. All current data and photos move over.
6. Recipes are one book that everyone can access.

## Households and accounts
1. DJ invites by email. An invited person signs in with Google and starts as head of a new household.
2. A head can invite family into their own household (open item 1). A person belongs to one household.
3. An uninvited Google account sees nothing and creates nothing.
4. Personal: plan, meal log, shopping ticks, "+ pantry" names, favorites, settings.
5. Shared in a household: Pantry Items, added shopping items, Cooked it, servings left, waste, Fresh/Stock choices.
6. Shared by everyone: the recipe book. Anyone can add; the person who added a recipe, and DJ, can edit or deactivate it (open item 2).

## DynamoDB tables
Table `gv-app` (on-demand, encrypted):

| Partition key | Sort key | Holds |
|---|---|---|
| `EMAIL#<email>` | `INVITE` | household, role, invited by |
| `EMAIL#<email>` | `MFA` | sealed authenticator secret, tries, lock |
| `USER#<id>` | `PROFILE` | name, household, role |
| `SESSION#<hash>` | `SESSION` | signed-in session, removed by TTL |
| `RECIPES` | `RECIPE#<id>` | recipe with its ingredients, links, photo key, added by |
| `RECIPES` | `FAV#<recipe>#<user>` | favorite |
| `HH#<id>` | `MEMBER#<user>` | name, role |
| `HH#<id>` | `U#<user>#PLAN#<monday>` | pool and meals for that week |
| `HH#<id>` | `U#<user>#LOG#<date>#<meal>` | Ate, Skipped, Ate out, snacks |
| `HH#<id>` | `U#<user>#CHECK#<week>#<item>` | Got it, Have it |
| `HH#<id>` | `U#<user>#PANTRY#<name>` | staple name |
| `HH#<id>` | `U#<user>#SETTINGS` | prep day, History choices |
| `HH#<id>` | `ITEM#<id>` | Pantry Item with its dated amounts |
| `HH#<id>` | `EXTRA#<id>` | added shopping item |
| `HH#<id>` | `KIND#<name>` | Fresh or Stock |
| `HH#<id>` | `COOK#<week>#<recipe>` | cooking, what was taken and not taken |
| `HH#<id>` | `WASTE#<date>#<id>` | waste entry and what it took |

Table `gv-events`: partition `HH#<id>`, sort `<time>#<id>`. Same record as today's `events`; the app writes it, since DynamoDB has no SQLite triggers.

Multi-item changes (Cooked it, Wasted, Undo) use one transaction with conditions, so two people tapping at once cannot take the same amount twice.

## Lambdas and access
| Lambda | Handles | May do |
|---|---|---|
| read | page loads | read `gv-app`; add page views to `gv-events` |
| write | every tap and form | read and write `gv-app`; add to `gv-events` |

The household comes from the signed-in account on the server, never from the browser. Pages that now create rows while loading must do that in the write Lambda.

## Rebuild safety and security
1. Address is gotvittles.com (CloudFront; DNS in Route 53, registration stays at Namecheap).
2. `prevent_destroy` on both tables, photo bucket, sign-in user pool, DNS zone and certificate; DynamoDB deletion protection and point-in-time recovery.
3. Terraform state in a versioned, encrypted, locked S3 bucket.
4. Sign-in through Cognito with Google. Secrets in Secrets Manager, never in Terraform files or the browser.
5. HTTPS only, private buckets, request rate limits, no open CORS, least-privilege roles.
6. Budget alert at $20 a month. Expected spend is a few dollars (estimate, not priced).

## Moving current data
1. A one-time script reads `meal-prep.db` and writes both tables; DJ's users go into DJ's household, each matched to an email.
2. Photos go from `uploads/` to the private bucket. `meal-prep.db` is not changed.

## Out of scope
1. Creating any AWS resource, DNS change or app code.
2. Offline use and phone app.

## Acceptance criteria
1. AC1: every table the app has today has a place in the design.
2. AC2: every screen can be loaded by key lookups or queries, with no table scan.
3. AC3: no person can reach another household's data by design.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. After approval, check every app query against AC2 and add any missing key or index to this file.

## Test strategy
Review against AC1 to AC3. No code to run.

## Smoke test steps
None.

## Guardrails
1. DJ runs all AWS and shell commands unless DJ says otherwise.

## Risks and open items
1. Open: may heads invite their own family, or only DJ invites? Proposed: heads may.
2. Open: who may edit a recipe? Proposed: whoever added it, and DJ.
3. Bun with SQLite does not run on Lambda as it is; all data code is rewritten in the later tasks.
4. Favorite names on a recipe would be visible across households.

## Query check (AC2), 2027-01-02
Checked the app's queries in `db.ts`, `plan.ts`, `shop.ts`, `log.ts`, `cook.ts`, `inventory.ts`, `waste.ts`, `history.ts`, `extras.ts`, `favorites.ts` and `events.ts`: every screen loads by key lookups and queries, with no table scan. What the move must add:

| Need | Addition |
|---|---|
| Recipe names stay unique | `RECIPES` / `NAME#<lower-case name>`, written in the same transaction as the recipe |
| Recipe ids stay numbers in addresses | `RECIPES` / `COUNTER`, increased atomically; imported recipes keep their ids |
| Pantry item names stay unique | `HH#<id>` / `ITEMNAME#<name key>`, same transaction |
| Active or deactivated per person | `HH#<id>` / `U#<user>#HIDDEN#<recipe>` |
| "Favorited by" shows names | each `FAV#` row keeps the person's name |
| Servings left counts everyone's Ate | read the household's `MEMBER#` rows, then each member's `LOG#` date range |
| More than 1 MB of results | queries follow the paging key |

## Approval
- [x] DJ, 2027-01-02 ("3 approve"), with the answers below.

## Decisions at approval
1. Only DJ invites, for now. An invite starts a new household or, when DJ chooses, joins DJ's own. Heads cannot invite. This replaces household rule 2.
2. Active or deactivated is each person's own choice; every recipe is active for everyone by default. Stored as `HH#<id>` / `U#<user>#HIDDEN#<recipe>`. This replaces "deactivate" in household rule 6; editing a recipe stays with whoever added it, and DJ.

## Amendment 1: offline shopping
Grocery stores often have no signal. Replaces "Offline use" in Out of scope.

1. Works with no signal: open Home and Shopping with the last loaded list, Got it, Have it, Undo, Add item.
2. Taps are saved on the phone and sent when signal returns; the page shows how many are waiting.
3. The app must have been opened with signal before entering the store.
4. Got it offline shows no Pantry popup; those items are listed afterwards to add to Pantry Items.
5. Design rules this adds: a tap sends the wanted state ("bought"), never "toggle"; added items get their id on the phone; sending the same tap twice changes nothing; the latest tap wins.
6. Built as its own task (about 7 points) once shopping runs on AWS.

- [x] DJ, 2027-01-02 ("1 approve")
