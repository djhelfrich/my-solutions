---
session_hash: 6e7e6248
title: Caveman ultra as default + init-work gate clears on bare "init-work"
author: DJ
scribe: Karl
created: 2026-10-29
completion_date: TBD (same day once approved)
story_points: 2
status: approved
---

# Caveman ultra as default + init-work gate fix

## Summary
Every session starts in caveman ultra unless DJ says otherwise ("stop caveman", "normal mode", or another level). Separately, the init-work gate hook keeps nagging because it only clears on `/init-work` or the phrase `init-work skill`, not on a bare `init-work` prompt.

## User requirements
- DJ needs ultra from session start so replies stay short and token cost drops.
- DJ needs the init-work nag to stop once he has typed `init-work`.
- Not for: other users of the shared caveman plugin; vendor/caveman source stays untouched.

## Scope of work
- Create user-level caveman config `~/.config/caveman/config.json` with the default mode set to ultra.
- Edit `~/.ai-resources/hooks/init-work-tracker.js`: gate clears when the prompt starts with `init-work` or `/init-work`.
- Verify both in a fresh session.

## Out of scope
- Editing `vendor/caveman/` or the installed hooks in `~/.claude/hooks/`.
- Setting `CAVEMAN_DEFAULT_MODE` in the shell profile (config file chosen instead; env var is the fallback).
- Porting the gate to Copilot/Gemini.
- Silencing the SessionStart announcement text.

## Acceptance criteria
- [ ] AC1: Given a brand-new Claude Code session with no `/caveman` command typed, when SessionStart runs, then the hook context reads ultra (`ultracave`, or `ultra` on the older installed version), not `full`.
- [ ] AC2: Given an ultra session, when DJ types `stop caveman`, then replies return to normal prose.
- [ ] AC3: Given a new session and a first prompt of `init-work`, then no "INIT-WORK GATE" reminder appears on that or later prompts.
- [ ] AC4: Given a prompt like `edit the init-work SKILL.md`, then the gate does **not** clear (the pattern anchors at the start of the prompt).

**Example:** new session → first prompt `init-work` → hook says `CAVEMAN MODE ACTIVE (ultra…)` and no gate nag.

## AI roles and agents

| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Config + hook editor | Write the config file (by DJ's command) and edit the tracker regex | AC3, AC4 pass by inspection; config file content matches the verified schema | Sonnet, medium |

Single agent, sequential. Bound by Guardrails below.

## Implementation plan
1. **Verify the schema against the installed version** (read-only). Installed hook text says `level: full`, which is older than vendor's `ultracave` model. Read `~/.claude/hooks/caveman-config.js` and confirm the accepted `defaultMode` value (`ultra` vs `ultracave`) and the config path. Owner: builder. Default: use whatever the installed file accepts.
2. **Create `~/.config/caveman/config.json`** — hot zone (user-global, affects every Claude Code session). Content: `{"defaultMode": "<value from step 1>"}`. Owner: DJ runs the command (init-work §6). Rollback: delete the file.
3. **Edit `hooks/init-work-tracker.js` line 14:** `CLEARS_GATE = /^\s*\/?init-work\b|\binit-work skill\b/i`. Owner: builder. Default: anchor at prompt start so mid-sentence mentions don't clear the gate.
4. **Fresh-session verification** per smoke steps.

## Test strategy
- **Unit:** n/a, no test runner for hooks. Regex checked by inspection against four sample prompts below.
- **Functional:** fresh session smoke test.
- Mapping: AC1 → smoke 1; AC2 → smoke 2; AC3 → smoke 3; AC4 → regex samples.
- Regex samples: `init-work` ✔ clears · `/init-work` ✔ clears · `run the init-work skill` ✔ clears (existing) · `edit the init-work SKILL.md` ✘ does not clear.

## Smoke test steps
1. Open a new Claude Code session, type nothing special → expect hook text says ultra.
2. Ask a short question → expect ultra-terse reply.
3. Type `init-work` → expect no gate reminder, now or on the next build-shaped prompt.
4. Type `stop caveman` → expect normal prose.

## Guardrails
Copied from init-work, binding on this agent and every subagent: smallest complete change; reuse before writing; scope lock (new asks become their own spec); three-strike cap; no redundant re-reads; no duplicate subagents; brief output; command gate (init-work §6) so DJ runs or approves each command; hot zone confirmation before touching global config; spec must be `approved` before any edit (spec-work no-skip rule).

## Risks and open items
- Installed caveman is older than vendor. If its config reader ignores `~/.config/caveman/config.json` or rejects the value, AC1 fails — mitigation: step 1 verifies first; fallback is `CAVEMAN_DEFAULT_MODE` in `~/.zshrc`.
- Config is global: ultra applies to all projects and sessions for this user — mitigation: delete the file to revert; repo-local `.caveman.json` can override per project.
- Plugin updates may change the schema — mitigation: re-run smoke test after upgrades.
- Earlier assumption "init-work flips the session to ultra via the hook" is dropped; a global default covers it and avoids hook logic. The init-work §7 skill text stays as a fallback.

## Approval
- [x] Approved by DJ on 2026-10-29
