---
session_hash: 485bfaf8
title: iTerm2 random background + character-name label per shell
author: DJ
scribe: Karl
created: 2026-10-29
completion_date: 2026-10-29 (single sitting)
story_points: 2
status: draft
---

# iTerm2 random background + character-name label per shell

## Summary
A zsh snippet, sourced from `.zshrc`, that gives every new iTerm2 shell (window, tab, split) a random dark background color and a label showing an Alice in Wonderland (2010 film) character name. It avoids names already used by open shells. Purpose: tell identical-looking terminals apart at a glance.

## User requirements
- DJ needs each iTerm2 window to have a distinct tint and a character label so that windows are quickly identifiable.
- Not for: non-iTerm2 terminals, scripts, or non-interactive shells; these must be unaffected.

## Scope of work
- `~/.iterm-characters.zsh`: names array, color palette, pick/claim logic, escape-code emit.
- One line appended to `~/.zshrc`: `[[ -r ~/.iterm-characters.zsh ]] && source ~/.iterm-characters.zsh`.
- Names (film-specific, actors never shown): Chessur, Absolem, Nivins McTwisp, Mallymkun, Thackery Earwicket, Bayard, Tweedledee, Tweedledum, Ilosovic Stayne, Jabberwocky, Uilleam.
- Runs once per shell startup; no per-prompt hook.
- Guard: only in interactive shells with `$TERM_PROGRAM == iTerm.app`.
- Background via `OSC 1337;SetColors=bg=RRGGBB`. Label via window/tab title (`OSC 0`) plus corner badge (`OSC 1337;SetBadgeFormat=<base64>`).
- Color: random pick from a hard-coded palette of 12 dark muted hex values (no HSL math; smallest change that keeps text readable).
- Duplicate avoidance: claim file per name in `~/.cache/iterm-characters/<name>` containing the shell PID. A claim is stale if its PID is dead (`kill -0`). If all 11 are claimed, allow repeats.
- Release claim on shell exit (`zshexit` hook).

## Out of scope
- tmux/screen passthrough.
- Per-prompt or timed color changes.
- iTerm2 profile edits, plugins, Python API.
- Light-theme support.
- Restoring original background on exit.
- Showing actor names anywhere.

## Acceptance criteria
- [ ] AC1: Given iTerm2 interactive shell, when `.zshrc` loads, then the bg-color escape is emitted with a hex from the palette.
- [ ] AC2: Given the same, then the title and badge contain exactly one of the 11 character names and no actor name.
- [ ] AC3: Given a non-iTerm terminal (`TERM_PROGRAM` != `iTerm.app`) or non-interactive shell, then nothing is emitted and no files are created.
- [x] AC4 (verified by DJ in iTerm2, 2026-10-29): Given 3 open shells, then their names are distinct.
- [ ] AC5: Given a claimed name whose PID is dead, then that name is reusable.
- [ ] AC6: Given all 11 names claimed, then a new shell still starts and picks a repeat without error.
- [ ] AC7: Given shell exit, then its claim file is removed.
- [ ] AC8: `.zshrc` startup stays under 50 ms added (no subprocess loops).

**Example:** Open a new iTerm2 tab → background becomes `#1f2a33`, title and badge read `Mallymkun`. Open a second tab → different name, e.g. `Thackery Earwicket`. Never `Barbara Windsor`.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Shell scripter | Write `~/.iterm-characters.zsh` and the one-line `.zshrc` hook per this spec | File exists, all ACs pass in the smoke/unit checks below, no extra features | Sonnet, latest, medium |

- Single agent, no parallelism (tasks are sequential and tiny).
- Bound by Guardrails below.

## Implementation plan
1. Write the names array and palette — owner: builder, decision: names data, default: film-specific names only so actors can't leak.
2. Write guard (`[[ -o interactive && $TERM_PROGRAM == iTerm.app ]]`) — owner: builder, decision: bail-out style, default: early `return`.
3. Write pick/claim with stale-PID check — owner: builder, decision: dedupe store, default: claim files in `~/.cache`, no daemon.
4. Emit escapes (bg, title, badge) — owner: builder, decision: label placement, default: title plus badge.
5. Register `zshexit` release — owner: builder, decision: cleanup, default: `add-zsh-hook`.
6. Append source line to `~/.zshrc` — owner: builder, decision: wiring, default: guarded single line, after backup shown to DJ (hot zone: edits a dotfile).

## Test strategy
- **Unit:** `zsh -f` runs with `TERM_PROGRAM=iTerm.app` and a temp `HOME`; capture output, assert escapes/names/palette membership.
- **Functional / integration:** open 3 real iTerm2 tabs; confirm distinct names and colors.
- **Other:** regression: `TERM_PROGRAM=Apple_Terminal zsh -ic exit` prints nothing; grep the file for actor names (must be none).
- Mapping: AC1,AC2 → unit capture; AC3 → regression run; AC4,AC5,AC6,AC7 → unit with temp `HOME` and fake PIDs; AC8 → `time zsh -ic exit` before/after.

## Smoke test steps
1. Open a new iTerm2 window → expect dark tinted background, character name in title and corner badge.
2. Open 2 more tabs → expect different names and colors.
3. Close one tab, open another → expect no error; the freed name may reappear.
4. Open Terminal.app → expect no change.
5. `grep -ri "fry\|rickman\|sheen\|windsor\|whitehouse\|spall\|lucas\|glover\|lee\|gough" ~/.iterm-characters.zsh` → expect no actor names.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; outside work is logged and returned.
- Scope lock: one task in flight; new asks are logged and run through init-work.
- Three-strike cap: third failure of the same check → stop, report, ask.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: every shell command is shown first; DJ chooses who runs it.
- Hot zones: editing `~/.zshrc` requires showing the exact change and confirmation first.

## Risks and open items
- iTerm2 may overwrite the title with the running job name — mitigation: badge is the durable label.
- Badge may be disabled in the profile — mitigation: title still shows; note in smoke test.
- Open questions 2–5 from the interview resolved by defaults (title + badge, avoid duplicates, all names, every new shell). DJ answered only Q1 (film-specific names).
- Palette is 12 fixed colors, not true random RGB; deviates from assumption 4 for simplicity.

## Amendments
- 2026-10-29: `~/.zshrc` line 48, uncomment `DISABLE_AUTO_TITLE="true"` so oh-my-zsh stops overwriting the title. Applied by DJ (manual edit). Keep.

## Approval
- [x] Approved by DJ on 2026-10-29
