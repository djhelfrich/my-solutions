---
session_hash: 088c10a4
title: Token dashboard status line
author: DJ
scribe: Karl
created: 2026-10-29
completion_date: 2026-10-30 (assumed, one sitting)
story_points: 4
status: approved
---

# Token dashboard status line

## Summary
A Claude Code status line that works like a car dashboard for the current session. One colored strip along the bottom of the terminal shows six gauges, each with a label and a value colored green, yellow, or red. It tells DJ at a glance whether cold cache, high input, high output, or a full context window is burning tokens. Cache read, cache write, and uncached input are priced separately so the spend figure matches the vendor invoice.

## User requirements
- DJ needs a live, color-coded view of the current session's token health so that wasteful sessions are caught while they happen.
- DJ needs the cause visible, not just the total: when a gauge goes red it says why (e.g. `cache: idle 7m`).
- Not for: other team members, other providers (OpenAI, Vertex), historical or cross-session reporting.

## Scope of work
- `statusline.js`: single-file Node script. Reads status line JSON on stdin, parses the session transcript JSONL, computes gauges, prints one ANSI-colored line.
- `thresholds.json`: green/yellow/red cut-offs and the per-model price table, editable without touching code.
- Settings entry: `statusLine` command in the `solutions` project `.claude/settings.json` (project-scoped, not global).
- Six gauges: cache hit %, cold cache, input/turn, output/turn, context fill, burn ($ last 10 min plus session $ total).
- Hint text replaces a gauge's label only when that gauge is red.
- Subagent/sidechain tokens in the transcript are included in totals.
- A few fixture transcripts for the smoke tests.

## Out of scope
- OpenAI and Vertex fields.
- Persistence, history, dashboards, or multi-session rollups.
- A custom TUI or cross-shell bar (tmux, zsh prompt).
- Packaging for the team.
- TypeScript build step (plain JS, no dependencies).
- Auto-tuning thresholds.

## Acceptance criteria
- [ ] AC1: Given a transcript with known read, write, and uncached counts, when the script runs, then hit % = read / (read + uncached) and spend prices the three categories separately (read 0.1x, write 1.25x of input rate, output at the output rate).
- [ ] AC2: Given hit % values of 85, 60, and 30, then the cache gauge renders green, yellow, and red respectively.
- [ ] AC3: Given the last turn wrote more cache than it read, or the idle gap is over 5 min, then the cold-cache gauge is red with a hint like `cache: idle 7m`. An idle gap over 4 min and up to 5 min is yellow.
- [ ] AC4: Given last-turn uncached input of 3k, 10k, and 30k, then input/turn renders green, yellow, and red. Output/turn follows the same pattern at 2k and 6k.
- [ ] AC5: Given context use of 40%, 60%, and 80%, then context fill renders green, yellow, and red.
- [ ] AC6: Given sidechain (subagent) entries in the transcript, then their tokens are included in totals.
- [ ] AC7: Given a missing, empty, or malformed transcript, then the script prints a neutral fallback strip and exits 0 without a stack trace.
- [ ] AC8: Given a changed value in `thresholds.json`, then gauge colors change with no code edit.
- [ ] AC9: Output is a single line, and the script runs in under 200 ms on a transcript of at least 5 MB.

**Example:** Last turn has cache_read 90,000, cache_creation 2,000, input 3,000, output 1,500, and the session hit rate is 87%. The strip shows `cache 87% 🟢 | cold ok | in 3k | out 1.5k | ctx 42% | $0.31/10m · $2.10`, with every label and value colored green. If the idle gap is 7 min, the cold-cache segment becomes red with the text `cache: idle 7m`.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| statusline-builder | Writes the status line script and config | Implement `statusline.js`, `thresholds.json`, and the settings entry | AC1 to AC9 pass against fixtures and the smoke test passes | Sonnet, latest, medium |

- One agent, no parallelism. The task is a single script and does not split cleanly.
- Bound by the Guardrails section below.

## Implementation plan
1. Confirm the status line stdin schema and transcript field names (`usage.cache_read_input_tokens`, `cache_creation_input_tokens`, `input_tokens`, `output_tokens`, sidechain flag, timestamps) — owner: statusline-builder, decision: read one real transcript with file tools only, default: trust the real file over assumptions.
2. Write `thresholds.json` with cut-offs and the price table — owner: statusline-builder, decision: per-model price keyed by model id, default: hardcoded, with a fallback entry for unknown models.
3. Write `statusline.js`: parse, compute the six gauges, and render with ANSI — owner: statusline-builder, decision: context window size, default: 200k unless the model id marks 1M.
4. Add the fixture transcripts and run the checks — owner: statusline-builder, decision: test tool, default: Node built-in `node:test`, no dependencies.
5. Add the project-scoped `statusLine` setting — owner: statusline-builder, decision: scope, default: project `.claude/settings.json` only.

## Test strategy
- **Unit:** `node:test` on the gauge math, thresholds, and price calculation, using fixture JSONL files.
- **Functional / integration:** run the script with sample stdin JSON and fixtures, then assert the ANSI output.
- **Other:** performance check on a large transcript (AC9). Malformed-input handling (AC7).
- Mapping: AC1 → price/hit-rate unit test. AC2, AC4, AC5 → threshold boundary tests. AC3 → idle and rebuild fixtures. AC6 → sidechain fixture. AC7 → bad-input tests. AC8 → alternate `thresholds.json` test. AC9 → large fixture timing.

## Smoke test steps
1. Run `echo '<sample stdin json>' | node statusline.js` against a fixture → expect one colored line with six segments.
2. Start a fresh Claude Code session in the `solutions` project → expect the strip at the bottom, mostly green.
3. Leave the session idle for over 5 min, then send a prompt → expect the cold-cache segment red with the idle hint.
4. Edit a threshold in `thresholds.json` → expect the color to change on the next refresh.
5. Rename the transcript path → expect the neutral fallback strip, no error.

## Guardrails
- **init-work applies to subagents.** Smallest complete change, reuse before writing, no unrequested abstraction.
- **Role, task, definition of done are the fence.** Anything outside is logged and returned to the main agent.
- **Scope lock.** One task in flight. New asks are logged and run through init-work as their own task.
- **Three-strike cap.** Same check fails twice: fix and retry. Third failure: stop, report, ask.
- **No redundant re-reads** of files just edited or context already held.
- **No duplicate subagents.**
- **Brief output.** Report results against the definition of done.
- **Command gate.** No shell command runs without DJ's explicit go-ahead for that command.
- **Hot zones.** Editing `.claude/settings.json` changes live behavior: confirm before writing. Never touch the global `~/.claude/settings.json`.

## Amendments
- 2026-10-29 (location only, status stays approved): tool files live in `~/.ai-resources/statusline/`, not `solutions/`. Settings entry stays project-scoped in `solutions/.claude/settings.json`. Decision: keep.
- 2026-10-29 (scope change, DJ approved "yes"): settings entry moved from project to global `~/.claude/settings.json`, chained after the existing caveman badge. Full nvm node path used (bare `node` not on PATH). Project settings file emptied.
- 2026-10-29: AC1 hit formula flaw flagged (ignores cache writes). Decision pending; spec formula kept.

## Risks and open items
- Status line stdin or transcript schema may differ from assumptions — mitigation: implementation step 1 checks a real transcript first, and the script degrades to the fallback strip.
- Thresholds are guesses — mitigation: they live in `thresholds.json` and are tuned after first use.
- Price table drifts from published rates — mitigation: prices live in one file with a "last checked" date field.
- A long transcript parse each refresh could be slow — mitigation: AC9 performance gate. If missed, read only the tail plus a cached running total.
- Context window size is inferred from the model id and may be wrong — mitigation: configurable override in `thresholds.json`.

## Approval
- [x] Approved by DJ on 2026-10-29
