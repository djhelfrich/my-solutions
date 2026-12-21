---
session_hash: e9093fa2
title: Language-neutral AI agent repo pattern + governance triage agent repo
author: DJ
scribe: Karl
created: 2026-11-14
completion_date: TBD (depends on DJ running the listed commands)
story_points: 7 (pattern + template 5, governance instance 2; within the gate, one spec)
status: approved
---

# Language-neutral AI agent repo pattern + governance triage agent repo

## Summary
A repeatable repo structure for AI agent solutions that works in any language. Responsibility folders, file formats and the command interface (Makefile verbs) are the same everywhere; only `src/` code and one `starter.mk` change per language. Delivered as an example template, a copy of the pattern doc beside the cheat sheets, and the first instance: the Governance Request-Triage Agent (v2) repo, built from the template in TypeScript on Bun. Closes tracker task "Create v2 repo + README skeleton".

## User requirements
- DJ needs one standard agent-repo layout so every new agent project starts the same way and CI is identical across languages.
- DJ needs the governance triage agent repo to exist with README, ADR folder and CI stub so later tasks can build on it.
- Not for: teams wanting a multi-agent platform (planner, scheduler, WebSocket, RBAC). Not for production users.

## Scope of work
- `~/Repos/sandboxes/agent-template/` (plain folder, language-neutral):
  - `README.md` skeleton (problem, what the agent does, architecture, roadmap), `AGENTS.md`, `LICENSE` (MIT), `.gitignore`
  - `Makefile` with verbs `setup lint test eval run` that includes `starter.mk` when present; with no starter it prints help and a clear "no starter installed" error
  - `.github/workflows/ci.yml` running only `make lint`
  - `docs/architecture.md`, `docs/adr/0000-template.md`
  - `prompts/`, `policies/`, `evals/` (`datasets/`, rubric stub), `config/.env.example`, each with a one-screen README stating the folder's rule
  - `src/{agents,tools,mcp,providers,policy,audit}/` and `tests/{unit,integration}/` with `.gitkeep`
  - opt-in notes in the pattern doc for `middleware/` (tracing, cost, latency) and safety cases in `evals/`
  - `starters/ts-bun/`: `starter.mk`, `package.json`, `tsconfig.json`, `biome.json`, `src/index.ts`, one trivial smoke test, `make eval` placeholder
- `~/Repos/clients/solutions/agent-repo-pattern.md`: the pattern doc (layout, rules per folder, Makefile contract, how to add a language starter, opt-in modules).
- Cheat-sheet entries in `~/Repos/clients/solutions/cheat-sheets/` (new `make-cmds.md`; scaffold commands go in the existing `terminal-cmds.md` if present, else a new one): Makefile verbs and the scaffold/copy commands, parameterized, no secrets.
- Governance repo at `~/Repos/sandboxes/porfolio/` (folder name kept; package name `governance-triage-agent`):
  - template contents (without `starters/`) plus the ts-bun starter applied at the root
  - README filled from the Notion design doc and task plan (problem, agent behaviour, architecture diagram, roadmap)
  - stub READMEs in `providers/` and `policy/` describing the planned Ollama/Claude interface and the deterministic rule engine, no code
  - `git init`
  - AMENDED 2026-11-14: first commit on `main`, remote `origin` = `https://github.com/djhelfrich/governance-triage-agent.git`, push `main` (DJ created the repo on GitHub)

## Out of scope
- Python (or any other) starter; added when a second project needs it.
- Any agent logic, LLM calls, MCP server, policy engine or audit log code.
- GitHub template-repo setting, `git init` on the template, branch protection, GitHub Actions secrets. (Remote and first push moved into scope by amendment, governance repo only.)
- `deployment/`, auth, memory, workflows, middleware code (documented as opt-in only).
- Updating Notion (DJ ticks the task; the sync automation handles the tracker).
- Updating the architecture draft's FastAPI mention to Hono (logged as a follow-up).

## Acceptance criteria
- [ ] AC1: Given the template folder, when listed, then every file and folder in Scope exists.
- [ ] AC2: Given the template with no starter, when `make lint` runs, then it exits non-zero with a message that no starter is installed and lists the verbs.
- [ ] AC3: Given the template plus `starters/ts-bun` copied to a root, when `make setup lint test` runs, then all three exit 0.
- [ ] AC4: Given `ci.yml`, when read, then it calls only `make lint` (no language-specific commands).
- [ ] AC5: Given `agent-repo-pattern.md`, when compared with the template tree, then every folder and verb in the doc exists in the template and nothing extra is described.
- [ ] AC6: Given `porfolio/`, when listed, then it has README (problem, behaviour, architecture, roadmap), `docs/adr/` with the template, CI workflow, `.gitignore`, LICENSE, and `src` / `tests` / `evals` / `docs` folders.
- [ ] AC7: Given `porfolio/`, when `make lint test` runs, then both exit 0.
- [ ] AC8: Given `porfolio/`, when `git remote -v` and `git log` run, then `origin` is the governance-triage-agent URL, `main` has one commit, and `git status` shows it in sync with `origin/main`. No secrets or `.env` in the commit.
- [ ] AC9: Given the cheat-sheet files, when read, then entries follow the `### what it does` + fenced command + one line format, with placeholders and no secrets.
- [ ] AC10: Given the session, when finished, then no file outside the paths in Scope was created or changed.

**Example:** in `porfolio/`, `make lint` runs `bunx biome check .` and exits 0; in `agent-template/` with no starter, `make lint` prints `No starter installed. Copy a folder from starters/ to the repo root.` and exits 1.

## AI roles and agents
Roles are listed here; the agent definitions themselves are created later, during do-work.

| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder (main) | Writes the template, starter, pattern doc, cheat sheets and governance README | Create files listed in Scope using file tools; give DJ each command to run | AC1, AC4, AC5, AC6, AC9, AC10 verified by reading files; commands handed to DJ with purpose and expected output | Sonnet, latest, medium |

- No parallel agents. Single path.
- Every agent is bound by the Guardrails section below.

## Implementation plan
1. Write `agent-template/` files — owner: builder, decision: Makefile includes `starter.mk`, default: keeps CI and verbs identical across languages.
2. Write `starters/ts-bun/` — owner: builder, decision: Biome only, default: one tool for lint and format.
3. Write `agent-repo-pattern.md` from the finished template so doc and tree match — owner: builder, decision: doc generated after template, default: avoids drift.
4. Write cheat-sheet entries — owner: builder, decision: parameterized commands only.
5. Give DJ the commands (build the instance, then verify): copy template without `starters/` into `porfolio/`, copy `starters/ts-bun/` to its root, `git init`, `bun install`, `make lint test`, plus a scratch-copy check of AC2/AC3 — owner: DJ runs each (or says "you run it" per command), default: DJ runs.
6. Write governance README and the `providers/` and `policy/` stubs — owner: builder, decision: content from Notion design doc and plan page.
7. Verify AC1–AC10, report pass/fail — owner: builder.

## Test strategy
- **Unit:** starter's single smoke test (`bun test`); no other code exists.
- **Functional / integration:** Makefile behaviour with and without a starter (AC2, AC3, AC7); CI file read check (AC4).
- **Other:** structure check by listing the trees (AC1, AC5, AC6, AC10); git state check (AC8).
- Mapping: AC1 → listing; AC2 → `make lint` in bare template copy; AC3 → `make setup lint test` in scratch copy; AC4 → read `ci.yml`; AC5 → doc vs tree diff; AC6 → listing + read README; AC7 → `make lint test` in `porfolio/`; AC8 → `git remote -v`, `git log`; AC9 → read files; AC10 → listing of touched paths.

## Smoke test steps
1. `cd ~/Repos/sandboxes/porfolio && make lint test` → both pass.
2. `ls` → README, Makefile, docs, evals, src, tests, `.github` present.
3. Open README → problem, behaviour, diagram, roadmap present.
4. `git remote -v` → empty.
5. In a scratch copy of `agent-template/` with no starter, `make lint` → "No starter installed" and exit 1.
6. Open `agent-repo-pattern.md` → tree matches `agent-template/`.

## Guardrails
Copied from init-work and binding on this agent and every subagent (see spec-work §4).
- init-work applies to subagents: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; new asks are logged and handled as their own task; unplanned sub-steps amend or split the spec.
- Three-strike cap: third failure of the same check stops and reports.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: no shell command runs without DJ's per-command "you run it".
- Hot zones (destructive, outward-facing, hard to reverse): confirm before acting. Push to GitHub is a hot zone: DJ confirms the file list first, and the repo must be private (DJ requirement, 2026-11-14) and confirmed private before any push. No Notion edits.

## Risks and open items
- Makefile recipes need tabs, and `include` of a missing file errors — mitigation: `-include starter.mk` and a test for AC2.
- Biome flags config keys that change by version — mitigation: use `bunx biome init` output when DJ runs it, or pin the installed version in `package.json`.
- Empty dirs untracked by git — mitigation: `.gitkeep`.
- LLM interface (Ollama dev, Claude main) is only described, not built — follow-up task.
- Architecture draft still says FastAPI — follow-up: update to Hono after approval.

## Approval
- [x] Approved by DJ on 2026-11-14 (original scope)
- [x] Re-approved by DJ on 2026-11-14 (amendment: first commit, remote, push of governance repo)

## Amendments
- 2026-11-14: added first commit, `origin` remote and push to `https://github.com/djhelfrich/governance-triage-agent.git`. Trigger: DJ pasted GitHub's quickstart for the new repo. Kept: all earlier scope. Changed: out-of-scope list, AC8, guardrail hot zone.
- 2026-11-14: DJ moved the governance repo to `~/Repos/sandboxes/porfolio/governance-triage-agent/` (the `.git` went with it). Wherever this spec says `porfolio/`, read that path. The empty `porfolio/` folder is now a parent folder only.
- 2026-11-14: pushed commit `1a80794` to `origin/main` (private repo). Author is the auto-generated `David Helfrich <davidhelfrich@Davids-MacBook-Pro.local>` because no global git identity was set. DJ chose to leave it.
- 2026-11-14: stray `index.ts` in `porfolio/` deleted at DJ's request (pre-existing `bun init` file).
