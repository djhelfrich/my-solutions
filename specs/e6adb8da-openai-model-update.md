---
session_hash: e6adb8da
title: OpenAI model retirement - Lambda-side alias + Node 26 + SDK v3
author: DJ
scribe: Karl
created: 2026-12-20
completion_date: 2027-01-08 (assumed; OpenAI shutdown is 2027-01-14)
story_points: 9 (over the 7-pt gate; DJ explicitly overrode the split on 2026-12-20: "lets fold it in we can go over this time")
status: approved
Restart:  claude --resume e6adb8da-b198-44ad-b2a3-59d1647ba9df
---

# OpenAI model retirement - Lambda-side alias + Node 26 + SDK v3

**Session hash:** `e6adb8da` | **Status:** approved | **PR:** https://github.com/djhelfrich/ai-chat-window/pull/1

Repo: `/Users/davidhelfrich/Repos/clients/derek-carr/ai-chat-window`, branch `open-ai-model-update`.

## Summary
OpenAI shuts down `gpt-4o`, `gpt-4o-mini`, `gpt-4.1`, `gpt-4.1-mini` on 2027-01-14 (third-party sources; verify at platform.openai.com/docs/deprecations). Activity JSONs in `frontend/public/` send the old names (26x `gpt-4o-mini`, 2x `gpt-4.1-mini`) and the client wants to avoid republishing each one. The chat Lambda will translate old model names to `gpt-6-luna` server-side via a terraform-managed alias map, so only what is on AWS changes. In the same change: move all three Lambdas off `nodejs18.x` (blocked from updates since 2026-09-30) to `nodejs26.x`, and migrate `handler.js` from AWS SDK v2 to v3.

## User requirements
- Derek Carr (client) needs old activities to keep working after the OpenAI shutdown, with no activity republish, so that course content stays live.
- Client keeps control of which model is used per activity (client-sent model is honored, then aliased; not ignored).
- Derek deploys from a Windows machine (PowerShell); DJ deploys from macOS. Each gets a walkthrough.
- Not for: end learners (no UI change); other OpenAI models/features.

## Scope of work
1. `infra/main.tf`: chat Lambda runtime `nodejs18.x` -> `nodejs26.x` (line ~161).
2. `infra/main.tf`: add Lambda env `MODEL_ALIASES = jsonencode({ "gpt-4o-mini" = "gpt-6-luna", "gpt-4.1-mini" = "gpt-6-luna", "gpt-4o" = "gpt-6-luna" })` and `AI_REASONING_EFFORT = "none"`.
3. `infra/quicksuite-lambda.tf` (~85) and `infra/spreadsheet-export.tf` (~25): runtime -> `nodejs26.x`. No code change.
4. `backend/handler.js` model logic:
   - default model (`:384`) -> `gpt-6-luna`
   - parse `MODEL_ALIASES` (try/catch, `{}` fallback); `resolvedModel = aliases[model] || model`
   - allowlist (`:420`) -> `['gpt-6-luna']`, checked against `resolvedModel`
   - OpenAI request body (`:459`) sends `model: resolvedModel` and `reasoning_effort` from `AI_REASONING_EFFORT` (default `none`)
   - response `model` fields (`:544`, `:601`) return `resolvedModel`
5. `backend/handler.js` SDK v2 -> v3 (4 call sites):
   - DynamoDB `DocumentClient.put` x2 (`:304`, `:572`) -> `DynamoDBDocumentClient` + `PutCommand` (`@aws-sdk/lib-dynamodb`)
   - Secrets Manager `getSecretValue` (`:16`) -> `GetSecretValueCommand`
   - Comprehend `detectPiiEntities` (`:89`) -> `DetectPiiEntitiesCommand`
6. `backend/package.json`: remove `aws-sdk`; add `@aws-sdk/client-dynamodb`, `@aws-sdk/lib-dynamodb`, `@aws-sdk/client-secrets-manager`, `@aws-sdk/client-comprehend`; `engines.node` -> `>=26.0.0`; `package` script -> cross-platform zip (`bestzip` devDependency) because `zip` does not exist on Windows.
7. READMEs: root `README.md` (Node 18.x at ~199 and ~1558; zip steps ~155, ~1579; add model-alias section), `backend/README.md`, `spreadsheet-export/README.md` if they mention runtime/packaging.
8. Two walkthroughs (new files, location assumed `docs/model-update/`): `WINDOWS-POWERSHELL.md` for Derek, `MACOS.md` for DJ. Each: prerequisites, AWS creds, build, plan, apply, smoke test, rollback.

## Out of scope
- Editing the 28 activity JSONs or the frontend default model (`apiService.ts:122`, `:273`).
- Choosing models other than Luna; per-activity reasoning settings.
- Terraform refactors, other repo cleanup, `deploy*.sh` changes (they use bash; walkthroughs avoid them).
- New automated test suite.

## Acceptance criteria
- [ ] AC1: Given a request with `model: "gpt-4o-mini"`, when sent to `/chat`, then HTTP 200 and the response `model` is `gpt-6-luna`.
- [ ] AC2: Given `model: "gpt-4.1-mini"` or `"gpt-4o"`, same result as AC1.
- [ ] AC3: Given no `model`, then `gpt-6-luna` is used.
- [ ] AC4: Given `model: "bogus"`, then HTTP 400 `INVALID_MODEL`.
- [ ] AC5: Changing `MODEL_ALIASES` in terraform and applying changes the target model with no code or activity change.
- [ ] AC6: All three Lambdas show runtime `nodejs26.x` after apply.
- [ ] AC7: A chat request still writes to DynamoDB, reads the secret, and runs PII detection (v3 paths) with no errors in CloudWatch.
- [ ] AC8: The daily/exports Lambdas (`quicksight-export`, `spreadsheet-export`) still run on Node 26.
- [ ] AC9: `npm run package` produces `infra/lambda/lambda.zip` on both Windows (PowerShell) and macOS.
- [ ] AC10: Reply latency stays under the 25 s axios timeout (reasoning off).
- [ ] AC11: READMEs and both walkthroughs reflect the new runtime, packaging, and alias behavior.

**Example:** POST `/chat` `{"message":"Hello","model":"gpt-4o-mini"}` -> 200, body has `"model":"gpt-6-luna"` and a normal reply.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| main | Builder | Scope items 1-8, in order | All AC1-AC11 pass or are listed as user-run | Sonnet latest, medium |

- No parallel agents; single task, one in flight.
- Bound by Guardrails below.

## Implementation plan
1. Terraform edits (items 1-3) - decision: alias map in `main.tf` only (single source, no console drift); default: inline `jsonencode`.
2. `handler.js` model logic (item 4) - decision: aliasing happens before the allowlist; default: `reasoning_effort` from env, `none`.
3. `handler.js` SDK v3 (item 5) - decision: bundle v3 clients in the zip (same as `quicksight-export`); default: bundle, not runtime-provided.
4. `package.json` + packaging script (item 6).
5. READMEs (item 7).
6. Walkthroughs (item 8).
7. Hand commands to user to run (plan, apply, smoke test). Build never runs terraform apply or hits prod.

## Test strategy
- **Static:** `node --check backend/handler.js`; `terraform validate`.
- **Functional:** smoke tests below against deployed Lambda.
- **Regression:** CloudWatch review after smoke test for v3 call errors.
- Mapping: AC1-AC4 -> smoke steps 2-5; AC5 -> change-and-apply drill (step 8); AC6 -> step 1; AC7 -> step 6; AC8 -> step 7; AC9 -> build step on each OS; AC10 -> step 2 timing; AC11 -> review.

## Smoke test steps
1. After apply: `terraform plan` shows no further changes; AWS console or CLI shows all three Lambdas `nodejs26.x` -> expect yes.
2. POST `/chat` `{"message":"Hello","model":"gpt-4o-mini"}` -> expect 200, `model: gpt-6-luna`, under ~10 s.
3. Same with `gpt-4.1-mini` -> expect same.
4. Omit `model` -> expect `gpt-6-luna`.
5. `model: "bogus"` -> expect 400 `INVALID_MODEL`.
6. CloudWatch log group for chat Lambda -> expect no SDK/Secrets/Comprehend/DynamoDB errors; item present in chatlogs table.
7. Invoke `quicksight-export` and `spreadsheet-export` once -> expect success.
8. Change one alias value in `main.tf`, `plan`, `apply`, repeat step 2 -> expect new model, then revert.

## Guardrails
- init-work checklist applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Command gate: agent runs no shell/AWS/terraform command without explicit per-command approval. Terraform apply and any prod call are user-run.
- Role/task/done fence; scope lock; three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Hot zones (confirm first): `terraform apply`, calls to the prod API, anything touching DynamoDB/secrets data.

## Risks and open items
- `reasoning_effort: "none"` on Chat Completions for Luna is from a pasted third-party source, unverified. Mitigation: smoke step 2; env var lets us change without code. A 400 means adjust.
- Node 26 GA vs preview: user-supplied table lists `nodejs26.x` active, deprecation 2029-04-30. Confirm in the AWS console before apply.
- `spreadsheet-export` has no bundled deps and relies on the runtime-provided SDK v3. Confirm Node 26 still ships it; else bundle. Mitigation: smoke step 7.
- Apply targets which environment (`var.environment`)? Prefer dev/staging first if it exists. Open.
- `gpt-4o` -> Luna mapping is assumed.
- Luna cost: third-party pricing ($0.10/$0.50); old models' prices from memory. Verify at OpenAI.
- Terraform drift: no console edits to env vars or runtime, ever.
- Windows: bash-only scripts (`deploy.sh`, `sso-credentials.sh`) unusable; Derek's AWS credential method unknown (assumed env vars or `aws sso login`).
- 9 pts: over the gate by explicit override; scope must not grow further.

## Approval
## Amendment 1 (2026-12-20, reopened to draft)
Found by `terraform validate`: AWS provider 6.30.0 (locked) rejects `runtime = "nodejs26.x"` on `main.tf:161` and `spreadsheet-export.tf:25` (and `quicksuite-lambda.tf:85`). Provider list tops out at `nodejs24.x`. Proposed, pick one:
- A (recommended first try): `terraform init -upgrade` (updates `infra/.terraform.lock.hcl`), re-run `validate`. Review `plan` for unrelated drift from the provider jump. If a provider release accepts `nodejs26.x`, keep Node 26.
- B (fallback if A still rejects): runtime `nodejs24.x` (supported to 2028-04-30) on all three Lambdas; `engines.node` -> `>=24`; README/walkthrough Node 26 -> 24. Revisit Node 26 later via its own task.
Both still get off the blocked `nodejs18.x` in time for 2027-01-14.

**Result:** A worked. `terraform init -upgrade` -> aws provider 6.75.0; `terraform validate` -> valid with `nodejs26.x`. B not needed. New scope item 9: commit the updated `infra/.terraform.lock.hcl` (Derek's `terraform init` must use it, not re-resolve). Risk: provider jump 6.30 -> 6.75 may show unrelated diffs in `terraform plan`; any change beyond the 3 expected Lambda updates is a stop-and-review.

## Full workflow: check-in, PR, deploy to Derek's AWS account (copy-paste)

Roles: **DJ** commits and opens the PR (Part 1). **Derek** reviews/merges and deploys from his machine to his AWS account (Parts 2-4, PowerShell). Do not skip a gate. Nothing in Part 3 runs until Part 2 is merged.

Base branch assumed `main` (confirm: `git branch -r`). Derek's AWS account is `184933499551` (confirmed by DJ), region `us-east-1`. Repo: `https://github.com/djhelfrich/ai-chat-window.git`.

### Gate 0: before any check-in (DJ)
1. Spec `status: approved` (Amendment 1 approved) and `terraform plan` reviewed (see Part 3, step 5; plan can be run by DJ with creds or by Derek).
2. Check CI: does merging to `main` auto-deploy? Look in `.github/workflows/` (open the files). If a workflow runs `terraform apply` or deploys the Lambda on merge, tell Derek **before** merging and treat the merge itself as the deploy.

### Part 1: Check in and open PR (DJ, macOS/any shell, repo root)
**DONE 2026-12-20:** PR https://github.com/djhelfrich/ai-chat-window/pull/1 (11 files, branch `open-ai-model-update` -> `main`). No `terraform plan` run by DJ (no access to account); Derek's Part 3 step 5 is the first plan.
```bash
cd /Users/davidhelfrich/Repos/clients/derek-carr/ai-chat-window
git branch --show-current            # expect: open-ai-model-update
git status                           # review every changed file
```
Expected changed/new files: `backend/handler.js`, `backend/package.json`, `backend/package-lock.json`, `backend/README.md`, `README.md`, `infra/main.tf`, `infra/quicksuite-lambda.tf`, `infra/spreadsheet-export.tf`, `infra/.terraform.lock.hcl`, `docs/model-update/WINDOWS-POWERSHELL.md`, `docs/model-update/MACOS.md`. If `infra/lambda/*.zip` shows as modified, include it only if the repo already tracks zips. Anything else unexpected: stop and ask.

```bash
git add backend/handler.js backend/package.json backend/package-lock.json backend/README.md README.md infra/main.tf infra/quicksuite-lambda.tf infra/spreadsheet-export.tf infra/.terraform.lock.hcl docs/model-update/
git status                           # confirm only the files above are staged
git commit -m "Alias retired OpenAI models to gpt-6-luna; Node 26; AWS SDK v3

- chat Lambda maps gpt-4o-mini / gpt-4.1-mini / gpt-4o to gpt-6-luna via MODEL_ALIASES (terraform)
- reasoning_effort via AI_REASONING_EFFORT (default none)
- all three Lambdas to nodejs26.x; AWS provider 6.30.0 -> 6.75.0
- handler.js AWS SDK v2 -> v3; cross-platform packaging (bestzip)
- README and macOS/Windows deploy walkthroughs updated"
git push -u origin open-ai-model-update
gh pr create --base main --title "Alias retired OpenAI models to gpt-6-luna; Node 26; SDK v3" --body "OpenAI retires gpt-4o, gpt-4o-mini, gpt-4.1, gpt-4.1-mini on 2027-01-14. Lambda now aliases old names to gpt-6-luna via terraform-managed MODEL_ALIASES, so no activity republish. Also: nodejs26.x on all 3 Lambdas (nodejs18.x is blocked from updates), AWS SDK v3 in handler.js, AWS provider 6.75.0. Deploy steps: docs/model-update/. Plan must show exactly 3 Lambda updates in place before apply."
```
No `gh`? Open the PR in the GitHub web UI from the pushed branch with the same title/body.

### Part 2: Review and merge (Derek)
1. Open the PR; check the Files changed list matches Part 1's expected list.
2. Confirm in the PR that `infra/main.tf` shows `MODEL_ALIASES` and runtime `nodejs26.x`, and that no secrets are in the diff.
3. Merge (squash or merge commit, his preference). If Gate 0 found auto-deploy CI, watch the Actions run and skip Part 3 apply if CI already applied (still do the Part 4 smoke tests).

### Part 3: Deploy to Derek's AWS account (Derek, PowerShell)
Prerequisites (once): `node -v` (v26+), `npm -v`, `git --version`, `terraform -v`, `aws --version` (v2). Install missing: `winget install OpenJS.NodeJS`, `Hashicorp.Terraform`, `Amazon.AWSCLI`, `Git.Git`; reopen PowerShell.

```powershell
# 1. Get the merged code
cd <folder-for-repos>
git clone https://github.com/djhelfrich/ai-chat-window.git ai-chat-window       # skip if already cloned
cd ai-chat-window
git switch main
git pull
git log -1 --oneline                      # expect the merge/squash commit for this PR
```

```powershell
# 2. Sign in to AWS: pick ONE method. Account must be 184933499551, region us-east-1.
# A) SSO
aws configure sso                         # first time only; profile name e.g. derek-prod
aws sso login --profile derek-prod
$env:AWS_PROFILE = "derek-prod"
# B) Access keys
$env:AWS_ACCESS_KEY_ID = "<key id>"
$env:AWS_SECRET_ACCESS_KEY = "<secret>"
$env:AWS_SESSION_TOKEN = "<only if temporary credentials>"
# C) Named profile
aws configure --profile derek-prod
$env:AWS_PROFILE = "derek-prod"
# all methods:
$env:AWS_REGION = "us-east-1"
aws sts get-caller-identity               # STOP if Account is not 184933499551
```

```powershell
# 3. Build the Lambda zip
cd backend
npm run package                           # expect: "zipped!"
cd ..
Get-Item infra\lambda\lambda.zip          # fresh timestamp
```

```powershell
# 4. Init (uses the committed lock file: provider aws 6.75.0)
cd infra
terraform init
terraform validate                        # expect: Success! The configuration is valid.
```

```powershell
# 5. Plan. STOP and send the output to DJ if it shows anything other than 3 updates in place
terraform plan -var="environment=prod" -out=tfplan
```
Expected: `Plan: 0 to add, 3 to change, 0 to destroy.` (chat Lambda: runtime nodejs18.x -> nodejs26.x, env `MODEL_ALIASES` and `AI_REASONING_EFFORT`, new code hash; both export Lambdas: runtime only.) A destroy/replace, or any other resource, means stop.

```powershell
# 6. Apply (only the saved plan)
terraform apply tfplan                    # expect: Apply complete! Resources: 0 added, 3 changed, 0 destroyed.
cd ..
```

### Part 4: Verify (Derek, PowerShell)
```powershell
$url = "https://yg73qhex14.execute-api.us-east-1.amazonaws.com/chat"   # confirm this is Derek's API (terraform output / API Gateway console)
Invoke-RestMethod -Method Post -Uri $url -ContentType "application/json" -Body '{"message":"Hello","model":"gpt-4o-mini"}'
Invoke-RestMethod -Method Post -Uri $url -ContentType "application/json" -Body '{"message":"Hello","model":"gpt-4.1-mini"}'
Invoke-RestMethod -Method Post -Uri $url -ContentType "application/json" -Body '{"message":"Hello"}'
try { Invoke-RestMethod -Method Post -Uri $url -ContentType "application/json" -Body '{"message":"Hello","model":"bogus"}' } catch { $_.Exception.Response.StatusCode.value__; $_.ErrorDetails.Message }
```
Expect: first three return a reply with `metadata.model` = `gpt-6-luna`; the fourth gives `400` and `INVALID_MODEL`.

```powershell
aws logs tail /aws/lambda/<chat-lambda-name> --since 15m           # no Error lines
aws lambda invoke --function-name <quicksight-export-name> out1.json; Get-Content out1.json
aws lambda invoke --function-name <spreadsheet-export-name> out2.json; Get-Content out2.json
```
Expect: `StatusCode: 200`, no `FunctionError`. Then play one real published activity end to end.

### Part 5: Rollback and follow-up
- Runtime cannot go back to `nodejs18.x` (AWS blocks updates). To undo only the model change, edit `MODEL_ALIASES` in `infra/main.tf`, PR, merge, then repeat Part 3 steps 3-6.
- If OpenAI rejects `reasoning_effort`: change `AI_REASONING_EFFORT` in `infra/main.tf`, same path.
- Never edit env vars or runtime in the AWS console (terraform drift).
- When all Part 4 checks pass: set this spec `status: done` and note the date.

## Approval history
- [x] Approved by DJ on 2026-12-20 (original spec)
- [x] Re-approved by DJ on 2026-12-20 incl. Amendment 1 and the Full workflow section. Base branch: `main`.
- Approval notes: no dev/staging env (apply hits the only environment, so plan review is mandatory). Walkthroughs must document all three AWS auth methods (SSO login, access keys as env vars, named profile) since Derek's method is unknown.
