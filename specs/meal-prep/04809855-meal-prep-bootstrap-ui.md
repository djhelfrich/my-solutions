---
session_hash: 04809855
title: Meal-prep app E — Bootstrap UI
author: DJ
scribe: Karl
created: 2026-12-20
completion_date: TBD — set by DJ at approval
story_points: 2 (sub-task E; A built, B planner drafted next, C shopping list, D intake/ratings/graphs; F users parked)
status: approved
---

# Meal-prep app E — Bootstrap UI

## Summary
Replace the hand-written CSS in the meal-prep app (spec A) with Bootstrap `6.0.0-alpha.2` from npm, served locally by the app, and introduce one shared page layout (navbar + container) that every current and future page uses. Behaviour does not change. Landing E before B means the planner, calendar and settings pages are built on the new layout from day one.

## User requirements
- DJ needs a cleaner, responsive UI so that the app is pleasant to use at the stove, on a laptop or on a phone.
- DJ needs one shared layout so that later pages (planner, calendar, shopping list, charts) look consistent.
- Not for: other users yet (the app is a single-user POC; AWS and office users come later), theming or branding.

## Scope of work
- Add `bootstrap` pinned to the exact version `6.0.0-alpha.2` to `package.json` (`bun install`, npm registry).
- Serve the built Bootstrap CSS and JS bundle from `node_modules` at `/static/…` through a whitelist route (named files only; no directory listing, no path traversal). No CDN, so the app works offline.
- One `layout(title, body)` helper used by every page: viewport meta, navbar (brand "Meal Prep", link "Recipes"; later specs add their own links), `container`, Bootstrap CSS in head and bundle JS at the end of body.
- Restyle existing pages with Bootstrap classes only:
  - Recipe list: filter as nav pills, search as input-group, table with `table` classes, tags as badges (`needs-review` highlighted), active/inactive as badge plus toggle button.
  - Recipe view: header, badges, ingredient groups as list groups or cards, method and notes in cards, Edit and Activate/Deactivate buttons.
  - Add/Edit form: `form-control`, `form-label`, ingredient rows in a responsive grid, error list as `alert-danger`.
- Remove the inline `<style>` block (keep at most a few lines for the ingredient-row spacing if Bootstrap utilities can't do it).
- README gets one line on the Bootstrap version and where it is served from.

## Out of scope
- New features, routes or data changes.
- Dark mode toggle, custom theme or brand colors, icons library, images.
- Planner, calendar, drag-and-drop (spec B).
- Users, auth, hosting on AWS (spec F, parked).

## Acceptance criteria
- [ ] AC1: `package.json` pins `bootstrap` to `6.0.0-alpha.2` (exact, no caret) and `bun install` resolves it; if the version cannot be resolved, the build stops and reports instead of substituting another version.
- [ ] AC2: `GET /static/bootstrap.css` and `GET /static/bootstrap.js` return 200 with the correct content types, served from `node_modules`; any other `/static/…` path (including `..` traversal attempts) returns 404.
- [ ] AC3: Every page is rendered by the shared layout and contains the navbar, the Bootstrap CSS link and no references to external hosts (no `http(s)://` asset URLs other than the app's own).
- [ ] AC4: The recipe list uses Bootstrap components for filter, search, table, tag badges and the active/inactive toggle, and `needs-review` tags are visually distinct.
- [ ] AC5: The add/edit form uses Bootstrap form classes, shows validation errors in an alert, and still saves, edits and rejects invalid input exactly as before.
- [ ] AC6: A's existing 10 tests pass without changing their assertions.
- [ ] AC7: Pages are usable at 375 px width (no horizontal scroll on the list, view or form pages).

**Example:** open `/` → navbar "Meal Prep | Recipes", pills `active / inactive / all`, a search box with button, a striped-or-plain table of 28 recipes with colored tag badges; `Reese's Peanut Butter Cups` appears under `inactive` with a grey badge.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Restyles the existing app | Install Bootstrap, add static route and shared layout, restyle A's pages, update README | AC1–AC7 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; the work is one file family (`server.ts`, `package.json`).
- Bound by Guardrails below.

## Implementation plan
1. Install `bootstrap@6.0.0-alpha.2` and locate its dist CSS and JS bundle — owner: builder, decision: exact pin, default: reproducible; stop and report if the version is missing.
2. `/static/` whitelist route — decision: map of two named files, default: no traversal surface.
3. Extract `layout()` and convert `page()` to use it; add navbar — decision: one helper, default: later specs extend its nav list.
4. Restyle list, view and form templates with Bootstrap classes; delete inline CSS — decision: classes only, default: no custom stylesheet.
5. Tests: static route and layout assertions added to the suite; A's tests untouched. README line.

## Test strategy
- **Unit / integration (`bun test`):** static route 200 and content types, 404 on non-whitelisted and traversal paths, every page's HTML contains the navbar and CSS link and no external URLs.
- **Regression:** A's 10 tests unchanged and green.
- **Other:** accessibility basics checked by eye (labels tied to inputs, contrast of badges); responsiveness checked at 375 px in the browser.
- Mapping: AC1 → install output + package.json check; AC2 → static route tests; AC3 → layout assertion test; AC4 and AC5 → existing list/form tests plus class assertions and smoke steps; AC6 → A suite; AC7 → smoke step.

## Smoke test steps
1. Run `bun install` → resolves `bootstrap@6.0.0-alpha.2` with no errors.
2. Start the app and open `/` → styled list with navbar, pills, search, badges.
3. View a recipe → ingredients grouped (for example La Scala "dressing"), buttons styled.
4. Add a recipe with an empty name → red alert with the error, nothing saved.
5. Toggle a recipe → badge changes, stays on the same filter.
6. Resize the browser to 375 px → no horizontal scroll on list, view and form.
7. Disconnect from the network (or check dev tools network tab) → page still styled, no external requests.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; new asks are logged and handled as their own specs.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (including `bun install`) presented for DJ to approve, then run only on explicit "you run it".
- Hot zones: `bun install` adds `node_modules` and may rewrite `bun.lock`; no changes to `meal-prep.db`.

## Risks and open items
- `6.0.0-alpha.2` is an alpha: the package or version may not exist on the registry, class names and dist file names may differ from Bootstrap 5, and APIs may change before release — mitigation: AC1 stop-and-report; no silent fallback to 5.x; exact pin; builder reads the package's own dist and docs rather than assuming 5.x names.
- Single-user POC today, AWS and office users later — mitigation: no per-user code now; static assets served locally keep the app portable.
- Dist file paths in an alpha may differ — mitigation: the whitelist route maps to wherever the build finds them.

## Approval
- [x] Approved by DJ on 2026-12-20
