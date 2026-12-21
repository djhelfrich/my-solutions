---
session_hash: 04809855
title: Meal-prep app H4 — green links, green hover and click, purple accents
author: DJ
scribe: Karl
created: 2026-12-21
completion_date: TBD — set by DJ at approval
story_points: 2 (sub-task H4; follows H2, whose primary-blue override it replaces)
status: approved
---

# Meal-prep app H4 — color theme

## Summary
The dark theme (H2) drops its blue. Links become `#00FA27`, hover and click (pressed) states use `#008214`, and accents use `#7748D7`. This replaces the primary-blue override from H2 (`--bs-primary-bg: rgb(0 116 218)`) and Bootstrap's default link blue, in the one style block of the shared layout, so every page changes together. The warning, danger, info, secondary and success colors do not change.

## User requirements
- DJ needs links in `#00FA27` instead of blue so that they stand out on the dark page.
- DJ needs hover and click states in `#008214` so that interaction is visible.
- DJ needs accents in `#7748D7` so that primary actions and highlights have their own color.
- Not for: a light mode, changing the logo, new components, changing the semantic colors (success, warning, danger, info).

## Scope of work
- One color block in `layout()` (`ui.ts`), overrides only, no new class names, no new files. Step 1 of the build reads the shipped `bootstrap.css` (read-only) to find the variables to override: link color and link hover color, the primary background and contrast, the button hover and pressed variables, the focus ring, and the subtle-badge tint.
- **Links** (every `a` outside buttons, including navbar links, table links, "Shopping list →", "change", carousel titles): text `#00FA27` at rest, hover, and while pressed, with an underline. On hover and while pressed the underline is `#008214`, 2 px thick (the text color does not change, because `#008214` as text is only about 3.8 : 1 on the page).
- **Accent `#7748D7`:** the primary theme: solid primary buttons (Add, Save, Edit, "Lock in week", "+ Add recipe"), the active filter pill, the "today" badge, the selected carousel dot, and the keyboard focus ring. Text on these is white.
- **Hover and pressed:** every `.btn` and the filter pills go to a `#008214` background with white text (about 5.0 : 1), including outline and secondary buttons. Disabled buttons do not change.
- The H2 override and its test assertion are replaced; the primary-blue value appears nowhere.
- Tests update; README gets one line.

## Out of scope
- The success, warning, danger, info and secondary colors; the logo and favicon; fonts and spacing.
- A theme switcher or user-chosen colors.
- Any change to layout, routes, data or other pages' content.

## Acceptance criteria
- [ ] AC1: On every page, every link outside a button has computed text color `#00FA27` at rest and a text contrast of at least 4.5 : 1 against the page background.
- [ ] AC2: On hover and while pressed, a link's text stays `#00FA27` and its underline is `#008214` (2 px); the underline is visible against the page (at least 3 : 1).
- [ ] AC3: Solid primary buttons, the active filter pill, the "today" badge and the selected carousel dot use `#7748D7` (the badge and dot may use the tinted subtle style), with text at least 4.5 : 1; the keyboard focus ring is `#7748D7` (at least 3 : 1 against the page).
- [ ] AC4: On hover and while pressed, every enabled `.btn` and filter pill has a `#008214` background and white text (at least 4.5 : 1); disabled buttons are unchanged.
- [ ] AC5: No element on any page uses the old blue (`rgb(0 116 218)`, `rgb(0 135 254)` or Bootstrap's link blue); success, warning, danger, info and secondary badges and alerts are unchanged.
- [ ] AC6: One shared style block drives all pages (`/`, `/recipes`, a recipe page, its edit form, `/plan`, `/shop`, `/calendar`, `/settings`); the class-token test and no-external-hosts test pass; the contrast sweep finds no text under 4.5 : 1; all earlier suites are updated and green.

**Example:** on `/recipes`, "Carrot Ribbon Salad" is bright green (`#00FA27`); hovering it adds a dark-green (`#008214`) underline. "+ Add recipe" is purple with white text; hovering or pressing it turns it dark green. The active filter pill is purple. Nothing is blue.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Find the variables in the shipped CSS, write the color block, update tests, measure in the browser | AC1–AC6 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; one file (`ui.ts`) plus tests.
- Bound by Guardrails below.

## Implementation plan
1. Read the shipped `bootstrap.css` (read-only) for the link, primary, button hover and pressed, focus-ring and subtle-badge variables; list them in the amendment log.
2. `ui.ts`: replace the H2 primary-blue override with the color block (links, accent, hover/pressed, focus ring, link underline) — decision: variables first, a small number of direct rules only where a variable does not exist.
3. Tests: update the H2 assertion in `home.test.ts`; add assertions that the three colors are in the shared block on every page and the old blues are gone.
4. Browser check on a scratch copy: computed colors at rest, hover and pressed (links and buttons), contrast sweep across all pages, focus ring, subtle badges.

## Test strategy
- **Unit / functional:** HTTP on a test port: the shared block contains `#00FA27`, `#008214` and `#7748D7` on every page and not `rgb(0 116 218)`; class-token and no-external-hosts tests still pass.
- **Other:** browser measurement of computed colors for links and buttons at rest, hover and pressed; contrast sweep over eight page types; focus ring; derived colors (subtle badges, dots) checked by eye and by number.
- Mapping: AC1, AC2 → link measurements; AC3 → accent measurements; AC4 → button hover and pressed; AC5 → old-blue search plus semantic-badge comparison; AC6 → tests and sweep.

## Smoke test steps
1. Copy the real DB to the scratch folder; start a second server on port 3001 (stopped afterward).
2. On `/`, `/recipes`, a recipe page, its edit form, `/plan`, `/shop`, `/calendar`, `/settings`: measure link and button colors at rest; hover and press a link and a button on each of three pages.
3. Run the contrast sweep and look for any remaining blue.
4. Tab through a page to see the focus ring.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; G2a is finished and committed first; new asks are logged.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (tests, servers, scratch DB copy, git) presented for DJ to approve, or run only on explicit "you run it"; stop only servers I started. This work starts only after G2a is committed (on a branch from updated `main`, with DJ's say-so).
- Hot zones: none for data (no schema or data change); the real `meal-prep.db` is never opened by a test or smoke server (scratch copy only).

## Risks and open items
- Derived colors (subtle badges, focus ring, selected dot, pressed states) may not follow the one primary variable; the build measures them and the amendment log records any extra rule.
- A pure `#00FA27` on near-black is very bright; the colors are DJ's choice and are applied as given.
- Hover and pressed for links is underline-only, so it is subtle on touch screens; the underline is the non-color cue.
- Contrast numbers here are hand-calculated (`#00FA27` about 12 : 1 as text; white on `#008214` about 5.0 : 1; white on `#7748D7` about 5.7 : 1; `#7748D7` on the page about 3.4 : 1) and are confirmed in the browser.
- Defaults assumed, confirm at approval: link hover is an underline, not a text-color change; purple buttons turn `#008214` green on hover and press; semantic colors stay as they are.

## Approval
- [x] Approved by DJ on 2026-12-21
