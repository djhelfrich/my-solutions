---
session_hash: 72201afe
title: ai-chat-window shared deployment (S3 state + GitHub "Run workflow")
author: DJ
scribe: Karl
created: 2026-12-28
completion_date: TBD, waiting on Derek Carr to confirm he wants this
story_points: 8 total, split into Phase 1 (3 pts) and Phase 2 (5 pts); build as two do-work passes, each <=7
status: approved
---

# ai-chat-window shared deployment

## Summary
Terraform state for ai-chat-window lives only on DJ's laptop, so only DJ can deploy. Move state to a locked-down S3 bucket, then add a GitHub Actions workflow so Derek (non-technical) deploys by clicking "Run workflow" and approving the apply. Removes DJ as a single point of failure and Derek's need for local Git, Node, Terraform or AWS CLI.

## User requirements
- Derek needs to deploy the chat app from GitHub with one click so that he does not depend on DJ or local tooling.
- DJ needs state in one shared place so that either of them can plan and apply safely, never at the same time.
- Not for: public or unauthenticated users, other AWS accounts, multiple environments.

## Scope of work
Phase 1 (3 pts), remote state:
- S3 state bucket in Derek's account: versioned, encrypted, public access blocked, private policy.
- Bucket created by a small bootstrap config kept separate from the main state (assumed, avoids chicken-and-egg).
- `backend "s3"` block in `infra/main.tf` with S3 native locking (`use_lockfile`, assumed: needs Terraform >= 1.10, replaces a DynamoDB lock table).
- Migrate DJ's local state with `terraform init -migrate-state`; plan afterwards shows no changes.

Phase 2 (5 pts), Run-workflow deploy:
- GitHub OIDC provider and one IAM deploy role in AWS, trust limited to repo `djhelfrich/ai-chat-window` on `main`.
- Committed, reproducible build script for the Lambda zips (today built by hand, zips are gitignored).
- `.github/workflows/deploy.yml`, `workflow_dispatch` only: build, plan, then apply behind a GitHub Environment that requires Derek's approval (assumed).
- Short README: how Derek clicks Run workflow, how to read the plan, how to roll back.

## Out of scope
- Multiple environments (dev/staging).
- QuickSight resources.
- Rewriting git history for old committed state (repo private, two users, decision made 2026-12-28).
- CI on every PR (plan-on-PR can follow later).
- Scoping the deploy role below AdministratorAccess (follow-up, noted in risks).
- Rotating or changing the OpenAI key or models.

## Acceptance criteria
- [ ] AC1: Given local state migrated, when `terraform plan` runs from a clean clone with AWS access, then it reports no changes.
- [ ] AC2: Given Derek's login, when he runs `terraform plan` locally or in CI, then it reads the same S3 state.
- [ ] AC3: Given two runs at once, when the second starts, then it fails on the lock instead of writing.
- [ ] AC4: Given the workflow, when Derek clicks Run workflow on `main`, then it builds, shows a plan, and waits for his approval before apply.
- [ ] AC5: Given a branch other than `main` or another repo, when it tries to assume the deploy role, then AWS denies it.
- [ ] AC6: Given the state bucket, when checked, then public access is blocked, versioning and encryption are on.
- [ ] AC7: No secrets or state files are committed.

**Example:** Derek opens Actions, picks "Deploy", clicks Run workflow. After a few minutes the job pauses with "2 to change, 0 to destroy". He approves. Apply completes and `/health` responds.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | implements Terraform and workflow files | Phases 1 and 2 files, one phase at a time | files written, `terraform validate` passes, plan shows no changes | Sonnet latest, medium |

- No parallel agents: phases are sequential and share state.
- Bound by the Guardrails section.

## Implementation plan
1. Confirm Terraform version on DJ's machine and Derek's CI target (>= 1.10) — owner: builder, decision: S3 native lock vs DynamoDB, default: S3 native lock (fewer resources).
2. Write and apply the bootstrap config for the state bucket — owner: builder, default: separate directory `infra/bootstrap/`, local state for the bootstrap only. HOT ZONE: creates AWS resources, DJ confirms.
3. Add backend block, back up state, run `terraform init -migrate-state` — owner: builder. HOT ZONE: hard to reverse, backup first, DJ runs it.
4. Verify AC1 to AC3, AC6.
5. Phase 2: OIDC provider and deploy role, DJ applies with admin SSO (one time) — HOT ZONE.
6. Build script plus workflow plus Environment approval — owner: builder, default: `workflow_dispatch` only.
7. Dry run on `main`, verify AC4 and AC5, write README.

## Test strategy
- **Unit:** n/a: infrastructure only, `terraform fmt -check` and `terraform validate` stand in.
- **Functional / integration:** plan after migration, two-terminal lock test, full workflow run.
- **Other:** security (bucket policy, OIDC trust conditions), regression (plan shows no changes).
- Mapping: AC1 to post-migration plan, AC2 to Derek or CI plan, AC3 to lock test, AC4 and AC5 to workflow dry run, AC6 to `aws s3api` checks, AC7 to `git status` review.

## Smoke test steps
1. Clone fresh, `terraform init`, `terraform plan` -> expect no changes.
2. Start two applies at once -> expect one fails with a lock error.
3. Click Run workflow on `main` -> expect plan then approval pause.
4. Approve -> expect apply success and `/health` returns a response.
5. Try the workflow from a non-`main` branch -> expect role assumption denied.

## Guardrails
Copied from init-work and binding on this agent and every subagent:
- init-work applies to subagents: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence. Out-of-row work is logged, not absorbed.
- Scope lock: one task in flight. New asks are logged and handled as their own task.
- Three-strike cap: same check fails twice, fix and retry; third failure, stop, report, ask.
- No redundant re-reads. No duplicate subagents.
- Brief output.
- Hot zones (state migration, IAM and OIDC changes, any apply): confirm before acting.
- Command gate: no shell command runs without DJ saying who runs it.

## Risks and open items
- State holds secrets in plain text — mitigation: private bucket, encryption, versioning, no public access; backups of local state kept until migration verified.
- Lambda zips are built by hand and gitignored; CI cannot build what it cannot see — mitigation: locate the real build steps (source appears to live outside `infra/lambda/`) and commit a script. OPEN, blocks Phase 2.
- Deploy role would be AdministratorAccess — mitigation: acceptable for now on a private repo, scope down in a follow-up.
- Derek may not want this — OPEN, DJ asking him. Hold all work until answered.
- Derek's Terraform version unknown — mitigation: check before choosing S3 native locking.
- Chat currently fails with a 502 until `gpt-6-luna` is enabled on Derek's OpenAI project. Separate issue, see the 2026-12-28 deploy record spec.

## Approval
- [x] Approved by DJ on 2026-12-28
