---
session_hash: 04809855
title: Meal-prep app H1 — home dashboard, favorites carousel, brand name
author: DJ
scribe: Karl
created: 2026-12-21
completion_date: TBD — set by DJ at approval
story_points: 6 (sub-task H1; U1 = users + selector + per-user data + "who favorited" is a separate later spec; branch home-dashboard, cut from monthly-calendar)
status: approved
---

# Meal-prep app H1 — home dashboard

## Summary
Today the brand link and the Recipes link both open the recipe list at `/`, and the brand reads "Meal Prep". This spec renames the brand to the full app name, makes `/` a real home page, and moves the recipe list to `/recipes`. The home page shows a carousel of the top 4 favorited recipes, this week's plan (read-only), and this week's shopping list (read-only, one row per item). Favorites arrive as a single-user star (DJH). Users, a selector and per-user data are U1.

## User requirements
- DJ needs the navbar brand to read "Got Vittles Meal Prep App" so that the app has its real name.
- DJ needs `/` to be a home page distinct from the recipe list so that the brand and Recipes links go to different places.
- DJ needs to star favorite recipes so that his best recipes surface on the home page.
- DJ needs the home page to show a carousel of the top 4 favorited recipes (not on the plan page), the current week's plan, and the shopping list, so that one page answers "what am I eating and what do I buy".
- Not for: editing from the home page, other users or a user selector (U1), "who favorited" (U1).

## Scope of work
- Brand text in `layout()` becomes "Got Vittles Meal Prep App" (still links to `/`); the home page `<title>` is the same. The navbar Recipes link points to `/recipes`.
- Routing: `GET /` renders the home page; `GET /recipes` renders the recipe list (same filter, search and table as today; filter links become `/recipes?filter=…`). Every existing link that pointed to `/` for the list is updated: "← Recipes" on view/form pages, the toggle redirect fallback, pill filters. `POST /recipes` (create), `/recipes/new`, `/recipes/:id`, edit and toggle are unchanged.
- Favorites, additive schema: `favorites(user TEXT, recipe_id INTEGER, created_at TEXT, PK(user, recipe_id))`, created from `openDb`; the user is the constant "DJH" until U1. `POST /recipes/:id/favorite` toggles it and redirects back (referer, falling back to `/recipes`); 404 for an unknown recipe. A star button (outline / solid) shows on each recipe-list row and on the recipe page, with the favorite count.
- Carousel ranking: active recipes only, ordered by favorite count desc, then most recently favorited, then name; at most 4. Fewer than 4 show what exists. None shows an empty state with a link to `/recipes`.
- Carousel build: plain HTML + a small inline vanilla-JS script, no new dependency. All slides render server-side, all but the first with the `hidden` attribute, so it degrades to the first slide without JS. Previous/next buttons, one dot per slide, wraps at the ends, auto-advance every 5 s, paused on hover and focus, no auto-advance when `prefers-reduced-motion` is set, controls hidden when there is a single slide. A slide shows the recipe name (link to `/recipes/:id`), servings, keeps days, tags, protein oz if any, and the favorite count.
- Home plan section: the week containing today (Monday start, injected `today`), read-only 7-day × 3-meal grid (`table-responsive`): each cell shows the recipe name, "Fast", or "—"; today's column header gets a "today" badge; a lock badge if the week is locked; a "Open planner" link to `/plan?week=`. No form, select or button in this section. No plan this week shows "Nothing planned this week" with the link.
- Home shopping section: this week's list from `buildShop` (no change to C), read-only: one row per item (quantity unit name, source recipes as small text), a "have" or "got" badge where the week's marks say so, pantry and "have" items in a collapsed `<details>` "Already have", the counts line, the protein line, and a "Open full list" link to `/shop?week=`. No form or button in this section. No plan this week shows "Nothing to shop for yet".
- UI uses `layout()` and Bootstrap 6.0.0-alpha.2 classes only (class-token test); no custom CSS classes; no horizontal scroll at 375 px.
- Update tests that fetch `/` expecting the recipe list so they use `/recipes`; README gains lines.

## Out of scope
- Users, user selector, per-user plan or favorites, "who favorited" expansion (U1).
- Editing the plan or shopping marks from the home page.
- Carousel photos, ingredient previews, drag/swipe gestures.
- The four-week stacked plan page (G2) and multi-week shopping (G3).

## Acceptance criteria
- [ ] AC1: Every page shows the brand "Got Vittles Meal Prep App" linking to `/`; the navbar Recipes link goes to `/recipes`; `/` and `/recipes` render different pages.
- [ ] AC2: `/recipes` behaves exactly as the old `/` list (filters, search, toggle, add); no link on view, edit, add or list pages still points the list to `/`; toggling from `/recipes?filter=…` returns there.
- [ ] AC3: I can star and unstar a recipe from the list and the recipe page; the count and star state persist across a restart; an unknown id returns 404.
- [ ] AC4: The carousel shows up to 4 active favorited recipes ordered by count, then most recently favorited, then name; an inactive favorite is excluded; fewer than 4 shows what exists; none shows the empty state.
- [ ] AC5: The carousel switches slides with prev, next and dots, wraps, auto-advances, pauses on hover and focus, does not auto-advance under reduced motion, and hides its controls with one slide; with JS off the first slide is visible.
- [ ] AC6: The home plan shows the current week's 7 × 3 grid with recipes, "Fast" and "—" cells, a today badge and a lock badge when locked, and contains no form, select or button.
- [ ] AC7: The home shopping list shows one row per item with source recipes, have/got badges, a collapsed "Already have" section, counts and the protein line, matches `/shop` for the same week, and contains no form or button.
- [ ] AC8: A week with no plan shows the empty states for plan and shopping on the home page, and the home page still renders with zero favorites.
- [ ] AC9: Existing recipes, plans and settings are intact; all updated tests pass; the new and changed pages use only v6 classes present in the shipped CSS and have no horizontal scroll at 375 px.

**Example:** today = Mon 2026-12-28, multiplier 1.5, prep day Sunday, the G1 example week planned (La Scala Mon/Tue lunch, Carrot Ribbon Wed/Thu lunch, soup Fri dinner). Star in this order: La Scala, Carrot Ribbon, Thai Coconut Shrimp Soup, Char Siu, Korean Cucumber Salad → the carousel shows Korean Cucumber, Char Siu, Soup, Carrot Ribbon (newest first, equal counts) and not La Scala. The home plan shows La Scala in Mon and Tue lunch, Carrot Ribbon in Wed and Thu lunch, and the soup in Fri dinner; the home list matches `/shop` (39-style merged rows, 24 oz cooked protein). Deactivate Carrot Ribbon → it leaves the carousel, and La Scala takes the fourth slot.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Brand, routing change, favorites schema + toggle + star UI, home page with carousel, read-only plan and shop sections, test updates | AC1–AC9 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; files overlap (`server.ts`, `ui.ts`, `db.ts`).
- Bound by Guardrails below.

## Implementation plan
1. `ui.ts`: brand text; NAV Recipes → `/recipes`. `server.ts`: `/` → home, `/recipes` → list, update list/view/form links and toggle fallback — decision: keep recipe code where it is, add a new `home.ts` for the dashboard, default: smallest change.
2. `db.ts` (or a small `favorites.ts`): additive `favorites` table from `openDb`, toggle, count, top-N query (active only, count, recency, name).
3. Routes + views: `POST /recipes/:id/favorite`; star button on list rows and recipe page.
4. `home.ts`: carousel markup + inline script, read-only plan grid from `getGrid`, read-only shop rows from `buildShop`; empty states; through `layout()`, v6 classes only.
5. Update tests that fetch `/`; add tests for AC1–AC9; README lines.

## Test strategy
- **Unit:** favorites toggle, persistence on a file DB, ranking (count, recency, name), inactive excluded, limit 4, empty; schema is additive.
- **Functional / integration:** HTTP on a test port: `/` vs `/recipes` pages and links, brand on all pages, favorite POST + redirect + 404, carousel slide count and `hidden` markup, home plan cells (recipe, Fast, "—", today badge, lock badge) with injected `today`, no `<form>`/`<select>`/`<button>` inside the plan and shop sections, home shop rows equal `/shop` rows for the same week, empty states.
- **Other:** regression — all earlier suites green after the `/` → `/recipes` updates; class-token test against `bootstrap.css`; carousel behaviour and 375 px overflow checked in the browser.
- Mapping: AC1 → link/brand test; AC2 → list regression; AC3 → favorite tests; AC4 → ranking test with the example; AC5 → markup test + browser; AC6 → plan section test; AC7 → shop parity test; AC8 → empty-state test; AC9 → regression, class tokens, browser.

## Smoke test steps
1. On a scratch copy of the real DB, open `/` → brand reads "Got Vittles Meal Prep App", home page shows, Recipes link opens `/recipes`.
2. On `/recipes`, star five recipes → counts show; open `/` → carousel shows the 4 newest.
3. Click next, prev and a dot; wait for auto-advance; hover to pause → behaves as specified.
4. Deactivate a carousel recipe on `/recipes` → it leaves the carousel.
5. Plan a week on `/plan` → home plan grid matches, fasts show, no edit controls.
6. Compare the home shopping list with `/shop` for the same week → same rows; no controls.
7. Open a week with nothing planned → empty states.
8. Resize to 375 px on `/`, `/recipes` → no horizontal scroll.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; U1, G2, G3 are separate specs; new asks are logged.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands presented for DJ to approve (or run only on explicit "you run it"). Work stays on branch `home-dashboard`, cut from `monthly-calendar`; no push without DJ's say-so.
- Hot zones: `meal-prep.db` gets one new empty table (`favorites`); make a file copy of the real DB before the first run against it; smoke tests run on a scratch copy.

## Risks and open items
- Ranking by count is moot with one user (every count is 0 or 1), so recency decides; it becomes real in U1.
- Favorite is tied to the constant user "DJH" — U1 replaces it with the selected user; the table already has the user column.
- `/` stops being the recipe list: any bookmark of `/?filter=…` now opens the home page — mitigation: noted in README.
- Branch `home-dashboard` starts from `monthly-calendar`, which is pushed but not merged to `main`, so it carries G1.

## Approval
- [x] Approved by DJ on 2026-12-21
