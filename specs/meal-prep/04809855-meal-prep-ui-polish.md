---
session_hash: 04809855
title: Meal-prep app UI1 — theme, Today flyout, header and phone favorites
author: DJ
scribe: Karl
created: 2027-01-01
completion_date: TBD — set by DJ at approval
story_points: 7
status: approved
---

# Meal-prep app UI1 — theme, Today flyout, header and phone favorites

## Summary
First round of UI changes DJ wants before any AWS work: a gray theme, the Today card as an animated flyout, a header that matches the logo, and a cleaner home page on phones. More rounds may follow while DJ goes through the app.

## User requirements
- DJ needs Today's log out of the way until asked for, opening with a smooth, playful animation.
- DJ needs the app to look like its logo and read well on a phone.
- Not for: new features or data.

## Scope of work
- Page background `#2b2b2b` (neutral charcoal) everywhere, including the planner's recipe palette.
- Home page: a tag-shaped "Today" button fixed on the right edge. Tapping it slides the Today card in from a side picked at random each time (left, right, top or bottom). The tag, ✕, a tap outside or Esc closes it.
- The flyout stays open, without replaying the animation, after logging, removing or changing day.
- No animation for users who ask for reduced motion. With no JavaScript the card shows in the page as now.
- Header: icon plus white "Got Vittles" over a small "Meal Prep & Shopping List".
- Phones, portrait and landscape: favorites show only title, serving line, tags and star count.
- More space between Top favorites and the weekly plan; a larger "This week's plan" title.
- No underline on the recipe title in favorites, including hover.
- Big logo stays.
- Tests and README updated.

## Out of scope
- Other pages' layout, new colors beyond the background and header text, AWS.

## Acceptance criteria
- [ ] AC1: Every page has the `#2b2b2b` background and text stays readable.
- [ ] AC2: Home loads with the Today card hidden and the tag visible.
- [ ] AC3: Opening animates from a random side; all four ways of closing work.
- [ ] AC4: After Ate, Skipped, Ate out, Snack, Wasted, remove or a day arrow, the flyout is still open.
- [ ] AC5: Reduced motion opens it without animation; without JavaScript the card is usable.
- [ ] AC6: The header shows the icon and both lines in white and does not crowd the navigation.
- [ ] AC7: At phone size in both orientations, favorites hide ingredients, method and notes; larger screens show them.
- [ ] AC8: Spacing, plan title size and title underline match the scope.
- [ ] AC9: Existing tests stay green; the only edits are to assertions about the old color or header.

**Example:** DJH opens Home on a phone, taps "Today"; the card flies in from the bottom, DJH taps Ate, the page reloads with the card still open, then ✕ closes it.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Theme, header, flyout, carousel and spacing changes, tests, README | AC1–AC9 pass; smoke steps pass | Sonnet latest, medium |

One agent, sequential. Bound by Guardrails.

## Implementation plan
1. `ui.ts`: background, header, phone rules — default: CSS only, media query `(max-width:767px), (max-height:500px) and (max-width:1000px)`.
2. `home.ts`: flyout wrapper and a small inline script, spacing and titles — decision: CSS transitions and no library, default: yes; remember "open" in `sessionStorage`.
3. Tests, README, smoke test.

## Test strategy
- **Unit:** n/a: presentation only.
- **Functional:** HTTP checks for markup and CSS rules.
- **Other:** all existing suites; visual and motion checks by DJ.
- Mapping: AC1, AC2, AC6–AC9 → tests and smoke; AC3–AC5 → smoke steps 2–3.

## Smoke test steps
1. `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`
2. Open and close the flyout several times, each way.
3. Log a meal and change day with it open.
4. Narrow the window to phone size, then short and wide: favorites text hides.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; scope lock: one task in flight, new asks are logged.
- Three-strike cap; no redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands are presented for DJ, or run only on explicit "you run it". Branch, commit, push and merge are DJ's unless DJ asks.
- Hot zone, real database: not touched.

## Risks and open items
1. Tests cannot judge the animation: DJ's eye decides, and one round of tuning is expected.
2. The flyout hides Today's status until opened.

## Tuning (2027-01-01, DJ's smoke test)
1. After sliding to the center the flyout grows to 90% of the page.
2. The space between Top favorites and the weekly plan is 60px.
3. The "Today" tag sits on the right edge directly below the header, not at mid-height.

## Approval
- [x] Approved by DJ on 2027-01-01
