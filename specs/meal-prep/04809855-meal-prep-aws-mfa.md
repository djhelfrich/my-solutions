---
session_hash: "04809855"
title: "Got Vittles on AWS: authenticator code (task 3b)"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 4
status: draft
---

# Got Vittles on AWS: authenticator code

## Summary
After Google sign-in, every person also enters a 6-digit code from an authenticator app before they count as signed in.

## User requirements
1. MFA is required, enforced by the app (Cognito does not apply it to Google sign-ins).
2. Stay signed in for 3 days at most.

## Scope of work
1. Standard time-based codes (works with Google Authenticator, 1Password, Apple Passwords and the like).
2. First sign-in: a QR code, plus the setup key and a tap-to-add link for setting up on the same phone. The person confirms with one code.
3. Every later sign-in: Google, then the code. No "signed in" until both pass.
4. Between the two, a 10-minute half-session that can only reach the code page.
5. Five wrong codes lock that account's code entry for 15 minutes. A used code is not accepted twice.
6. Each person's secret is encrypted with a dedicated AWS key (about $1 a month); only the write Lambda can decrypt it.
7. DJ resets a lost phone with a command; the person sets up again at next sign-in.

## Out of scope
1. Printed backup codes, text-message codes, invite screens (task 4).

## Acceptance criteria
1. AC1: a new person is asked to set up and cannot skip it.
2. AC2: a correct code signs in; a wrong or reused code does not.
3. AC3: the half-session shows as signed out everywhere else and ends after 10 minutes.
4. AC4: the sixth try after five wrong codes is refused for 15 minutes.
5. AC5: after a reset, setup is asked again and old sessions no longer work.
6. AC6: the secret is never returned after setup is confirmed.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Code check against the published test values for the standard, then the pages and Terraform.

## Test strategy
`bun test` with stand-ins for AWS, all criteria; DJ checks AC1 and AC2 on a phone.

## Smoke test steps
1. Sign in, set up the authenticator, sign out, sign in with the code.

## Guardrails
1. DJ runs commands.

## Risks and open items
1. The QR code needs one small third-party library in the write Lambda.
2. A lost phone means waiting for DJ; DJ's own reset needs the AWS sign-in.

## Results (2027-01-02)
1. `bun test`: 242 pass, 0 fail. Applied by DJ: 5 added, 5 changed, 0 destroyed.
2. DJ set up the authenticator by QR code and signed in on gotvittles.com.
3. AC2 to AC6 are covered by tests only, not checked on the live site.

## Approval
- [x] DJ, 2027-01-02 ("2 yes")
