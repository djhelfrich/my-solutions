---
session_hash: 72201afe
title: ai-chat-window redeploy and gitignore fix (retroactive record, 2026-12-28)
author: DJ
scribe: Karl
created: 2026-12-28
completion_date: 2026-12-28 (chat verification still blocked, see Risks)
story_points: 3
status: approved
---

# ai-chat-window redeploy and gitignore fix

> Retroactive. Written after the work was done; spec-work did not run first. Records what was done and what is still open. Not approved until DJ says so.

## Summary
Derek Carr merged PR #1 (retired OpenAI models aliased to `gpt-6-luna`, Node 26, AWS SDK v3) and asked DJ to deploy it. DJ recovered the Terraform state, logged in through IAM Identity Center, applied the 2 in-place Lambda changes to production, and opened PR #2 to stop ignoring `.terraform.lock.hcl`.

## User requirements
- Derek needs the merged code deployed to his AWS account so that the chat app runs on current OpenAI models.
- Not for: any other account or environment.

## Scope of work
- Update local `main`, found live `terraform.tfstate` in `infra/`.
- Confirmed state covers a single account and region (`us-east-1`, ~48 resources, no mixed old-account ARNs, no secret value stored).
- SSO profile `AdministratorAccess-<account>` created; account verified against state.
- `terraform plan`: 0 add, 2 change, 0 destroy. Applied from a saved plan.
- Changes: `chatbot_lambda` runtime nodejs18.x to nodejs26.x, new zip, new env vars `AI_REASONING_EFFORT`, `MODEL_ALIASES`; `spreadsheet_export` runtime only.
- Rollback copies: deployed zip saved to `~/chatbot-handler-pre-nodejs26.zip`; state saved to `infra/terraform.tfstate.pre-apply-20261228`.
- Branch `fix/terraform-lockfile-gitignore`, PR #2.

## Out of scope
- Shared or remote state (see spec `72201afe-ai-chat-window-shared-deploy`).
- Rewriting git history. Old state files exist in history of a private two-person repo, decision: leave.
- Enabling `gpt-6-luna` on Derek's OpenAI project (Derek's action).
- QuickSight resources.

## Acceptance criteria
- [x] AC1: Live state found and matches the target account (single account, region us-east-1).
- [x] AC2: Plan shows no destroy or replace.
- [x] AC3: Apply completes with 2 changed, 0 destroyed.
- [x] AC4: Lambda boots on nodejs26.x and runs the handler (API returned an app-level 400, not a crash).
- [ ] AC5: End-to-end chat returns a reply. NOT MET: 502, OpenAI `model_not_found` for `gpt-6-luna` on Derek's project.
- [x] AC6: PR #2 open with the gitignore change.

**Example:** `POST /chat {"message":"Say hello in five words."}` expected 200 and a short reply; actual 502 `AI_PROVIDER_ERROR` (403 from OpenAI).

## AI roles and agents
n/a: single agent (Claude Code, main thread), no subagents spawned.

## Implementation plan
1. Fetch and update `main` — done, user ran.
2. Locate state — done.
3. SSO login, verify account — done.
4. Plan, back up zip and state, apply — done.
5. Smoke test — partial, see AC5.
6. Gitignore PR — done.

## Test strategy
- **Unit:** n/a: infrastructure change.
- **Functional / integration:** `/health` call (400 validation error, handler alive), `/chat` call (fails at OpenAI), Lambda log tail.
- Mapping: AC4 to `/health` and logs, AC5 to `/chat`.

## Smoke test steps
1. `curl .../health` -> expect a response from the handler (got 400 `VALIDATION_ERROR`, Lambda alive).
2. `curl -X POST .../chat` with a message -> expect 200 (got 502).
3. `aws logs tail /aws/lambda/ai-chatbot-prod-handler --since 15m` -> expect no errors (found `model_not_found`).

## Guardrails
Copied from init-work and binding on this agent and every subagent:
- Smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence. Scope lock: one task in flight.
- Three-strike cap. No redundant re-reads. No duplicate subagents. Brief output.
- Hot zones (production apply) confirmed by DJ before acting.
- Command gate: DJ chose who ran each command.

## Risks and open items
- Chat is down (502) until `gpt-6-luna` is enabled on Derek's OpenAI project, or the alias target is changed to a model the project can use. Unknown whether chat worked before the apply.
- `lambda.zip` (built Dec 20 15:30) predates commit `37ad091` (15:43). Handler boots, but code parity with `main` is not proven.
- State files with secrets exist in git history (`infra/terraform.tfstate`, first in `940d836`). Repo is private, DJ and Derek only. DJ judged nothing exposed; not verified by reading the old state.
- Rollback copies in `~` and `infra/` to be kept until chat works, then archived.

## Approval
- [x] Approved by DJ on 2026-12-28
