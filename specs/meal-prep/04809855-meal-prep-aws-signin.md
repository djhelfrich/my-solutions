---
session_hash: "04809855"
title: "Got Vittles on AWS: Google sign-in, invite only (task 3a)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 6
status: draft
---

# Got Vittles on AWS: Google sign-in, invite only

## Summary
Only invited people can get past the front page of gotvittles.com. They sign in with Google through Cognito. No meal data goes online in this task.

## User requirements
1. Cognito with Google sign-in, invitation only.
2. Tight security. Stay signed in for 3 days at most.
3. MFA is required: built next as task 3b (authenticator code). No real data goes online before 3b.

## Scope of work
1. Table `gv-app` as in the data design, with deletion protection, point-in-time recovery and `prevent_destroy`.
2. Cognito user pool with Google, `prevent_destroy`, using the Cognito-provided sign-in address. No email and password sign-up.
3. Invite check before an account is created; an uninvited Google account is refused and nothing is stored.
4. DJ adds and removes invites with a command from `infra/README.md` (screens come with task 4).
5. Write Lambda handles `/auth/login`, `/auth/callback`, `/auth/logout`; Cognito tokens never reach the browser.
6. Session kept in `gv-app`; cookie is HttpOnly, Secure, SameSite=Lax. "Remember this device" ticked: 3 days. Not ticked: until the browser closes, 12 hours at most.
7. Removing a person ends their sessions at their next request.
8. A signed-in page shows the name and a Sign out button; everyone else sees a Sign in button.
9. The API answers only requests that come through gotvittles.com, and posts only from that origin.

## Secrets
The Google client secret is typed by DJ into Secrets Manager, not into any file or chat. Terraform reads it from there; it is then also held in the private, encrypted state bucket.

## Out of scope
1. Authenticator code (task 3b), invite screens and households (task 4), meal data.

## Acceptance criteria
1. AC1: an invited account signs in and sees its name.
2. AC2: an uninvited account is refused and leaves no user or profile behind.
3. AC3: sign out ends the session; an old cookie no longer works.
4. AC4: a session is refused after 3 days, or 12 hours when not remembered.
5. AC5: a removed person is signed out at the next request.
6. AC6: the API's own AWS address refuses requests.
7. AC7: a second `terraform plan` shows no changes.

## AI roles and agents
Claude writes the files; DJ runs every command and the Google and AWS console steps.

## Implementation plan
1. DJ creates the Google OAuth client and stores its secret (steps written in `infra/README.md`).
2. Terraform: table, Cognito, Lambdas, routes.
3. Lambda code with tests, then the pages.

## Test strategy
`bun test` on the Lambda code with stand-ins for AWS (AC2 to AC6); DJ checks AC1, AC2, AC6 and AC7 on the real site.

## Smoke test steps
1. Phone on mobile data: sign in with an invited account, sign out, then try an uninvited one.

## Guardrails
1. No secrets, account numbers or email addresses in the repo.
2. DJ runs commands.

## Risks and open items
1. Until 3b, sign-in relies on Google alone.
2. Offline shopping: if the 3 days run out with no signal, the saved list still opens and taps wait until signed in again.

## Results (2027-01-02, run by DJ)
1. AC1 and AC2 passed on gotvittles.com, AC6 (the API's own address answers forbidden) and AC7 (plan shows no changes) passed; AC3 to AC5 pass in `bun test` (236 tests, 0 fail).
2. The Google secret in Secrets Manager is named `got-vittles`.

## Approval
- [x] DJ, 2027-01-02 ("1 approve")
