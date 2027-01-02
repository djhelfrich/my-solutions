---
session_hash: "04809855"
title: "Got Vittles on AWS: hello page on gotvittles.com"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date: 2027-01-02
story_points: 5
status: draft
---

# Got Vittles on AWS: hello page on gotvittles.com

## Summary
Prove the whole path before any app code moves: gotvittles.com shows a hello page over HTTPS, one Lambda answers a health check, everything is built by Terraform, and a $20 budget alert is on.

## User requirements
1. Task 2 of the agreed Phase 2 order.
2. Tight security; a Terraform run must not change the address or lose data.

## Scope of work
In the app repo, region `us-east-1`, in the new AWS account. Folders follow `ai-chat-window`: `infra/` (Terraform), `backend/` (Lambda code), `frontend/` (the hello page). The local app stays where it is.

1. `infra/bootstrap`: the state bucket (versioned, encrypted, private, locked, `prevent_destroy`), run once.
2. DNS zone for gotvittles.com in Route 53 and the HTTPS certificate, both `prevent_destroy`.
3. CloudFront in front of a private bucket holding one hello page; `www` goes to the bare domain.
4. One read Lambda behind an HTTP API, reached at `/health`, with request rate limits. Its role may only write its own logs. Logs kept 30 days.
5. Budget alert emails at 50%, 80% and 100% of $20.
6. The alert email and AWS profile are local values, not committed.

## Out of scope
1. Sign-in, database tables, the write Lambda, app code.
2. Automatic deploys.

## Acceptance criteria
1. AC1: `https://gotvittles.com` shows the hello page; `http` and `www` end up there.
2. AC2: `https://gotvittles.com/health` answers OK from Lambda.
3. AC3: a second `terraform plan` shows no changes.
4. AC4: a plan that would destroy the DNS zone, certificate or state bucket fails.
5. AC5: the page bucket cannot be read directly.
6. AC6: the budget and its three alerts exist.

## AI roles and agents
Claude writes the files; DJ runs every command.

## Implementation plan
1. Bootstrap, then zone.
2. DJ sets the four Route 53 name servers at Namecheap and waits for them to take effect.
3. Certificate, CloudFront, Lambda, budget.

## Test strategy
`terraform fmt`, `validate` and a reviewed `plan` before each apply; then AC1 to AC6 by hand.

## Smoke test steps
1. Open the address on a phone on mobile data, and `/health`.

## Guardrails
1. Sign in with short-lived credentials (IAM Identity Center), not root or long-lived keys; root has MFA.
2. No keys, account numbers or email addresses in the repo or chat.

## Risks and open items
1. Changing name servers moves all DNS for the domain: any email or forwarding set up at Namecheap stops unless copied first.
2. The name server change can take hours.

## Results (2027-01-02, run by DJ)
1. Passed: page over HTTPS, `www` redirect, `/health`, second plan shows no changes, destroy refused for the DNS zone and certificate, page bucket answers 403.
2. Budget and its three alerts exist in Terraform state.
3. Passed afterwards: the plain `http` redirect (301) and the destroy refusal for the state bucket. All acceptance criteria are met.
4. For task 3: the HTTP API's own address still answers without going through gotvittles.com; close or guard it before it serves any data.

## Approval
- [x] DJ, 2027-01-02 ("3 go for it I also like the folder structure for ai-chat window"). Nothing is set up on the domain at Namecheap yet.
