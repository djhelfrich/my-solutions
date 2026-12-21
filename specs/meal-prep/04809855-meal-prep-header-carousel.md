---
session_hash: 04809855
title: Meal-prep app H3 — shorter brand, bigger header logo, home heading, richer fluid carousel
author: DJ
scribe: Karl
created: 2026-12-21
completion_date: TBD — set by DJ at approval
story_points: 3 (sub-task H3; follows H1 and H2; stays on branch home-dashboard)
status: approved
---

# Meal-prep app H3 — header and carousel polish

## Summary
Six changes to what H1 and H2 built. The navbar brand text becomes "Got Vittles" and the header logo gets bigger. The home page loses its "Home" title, and "Top favorites" becomes the bigger main heading. Each carousel slide shows more detail, with a bigger centered recipe title, and the slide text scales with the browser width. This supersedes the visible-brand rule in H1 (AC1) and the brand assumption in H2: only the visible navbar text changes, the browser-tab title stays "Got Vittles Meal Prep App".

## User requirements
- DJ needs the navbar brand text to read "Got Vittles" so that the header is short and the logo stands out.
- DJ needs a bigger header logo so that it is visible at a glance.
- DJ needs the "Home" title removed and the "Top favorites" title bigger so that the page opens on the favorites.
- DJ needs more detail in each carousel slide, with a bigger, centered, linked recipe title that scales with the browser size, so that a slide is worth reading without opening the recipe.
- Not for: editing from the home page, a different carousel library, changes to the plan and shopping sections, per-user favorites.

## Scope of work
- `layout()`: the navbar brand shows the icon and the text "Got Vittles" (the brand still links to `/`); the icon goes from 32 px to 48 px high (`width="47" height="48"`, from the 376 × 382 asset); the `<title>` and `BRAND` constant stay "Got Vittles Meal Prep App". The navbar still wraps cleanly at 375 px.
- Home page: remove the `<h1>Home</h1>`; the "Top favorites" heading becomes the page's `<h1>`, with a fluid size `clamp(1.75rem, 4vw, 2.5rem)` (also in the empty state). The logo above it is unchanged.
- Carousel slide content (read-only), centered, in this order, each part left out when it has no data:
  1. the recipe name as a link to `/recipes/:id`, fluid size `clamp(1.5rem, 4.5vw, 2.75rem)`;
  2. servings, keeps days, protein oz (as now), fluid body size `clamp(1rem, 2vw, 1.25rem)`;
  3. tags and the favorite count (as now);
  4. "Ingredients (N)" followed by the first six ingredients as `qty unit name`, joined with " · ", and "+ M more" when there are more than six;
  5. a method excerpt: the first 160 characters with whitespace collapsed, cut at a word boundary, with "…" when cut;
  6. the notes, first 120 characters with "…" when cut.
- Slide card: a minimum height `clamp(16rem, 36vw, 24rem)` with content centered vertically, so the carousel does not jump much between slides; padding scales with the same fluid rule. Only inline styles and v6 classes already used elsewhere (no new class names).
- Data: the carousel reads each top-4 recipe's ingredients, method and notes (a read-only query, no schema change).
- Tests update for the new brand text, the removed "Home", and the new slide content; README gains a line.

## Out of scope
- Changing the full logo on the home page, the plan or shopping sections, or the carousel's behavior (auto-advance, prev/next, dots, hover pause).
- Equal slide heights guaranteed by script (min-height only; see risks).
- A theme or font change; larger controls.

## Acceptance criteria
- [ ] AC1: The navbar brand text on every page is exactly "Got Vittles" (the brand links to `/`), the icon is 48 px high, and the `<title>` is still "Got Vittles Meal Prep App" on the home page.
- [ ] AC2: `/` has no "Home" title; "Top favorites" is the page's only `<h1>`, with a fluid font size; the empty state shows the same heading.
- [ ] AC3: Each slide shows the centered linked recipe title, servings/keeps/protein, tags, favorite count, "Ingredients (N)" with the first six ingredients and "+ M more" when needed, a method excerpt of at most 160 characters plus "…" when cut, and notes of at most 120 characters plus "…" when cut; empty parts are left out.
- [ ] AC4: The slide title, body text and padding use fluid sizes: measured in the browser at 375, 768 and 1280 px the title's computed font size increases with width and stays within 24–44 px, and the page does not scroll sideways at 375 px.
- [ ] AC5: The slide card has a minimum height and centered content; in the browser the carousel's height changes by no more than 80 px between slides at 1280 px with typical recipes.
- [ ] AC6: Carousel behavior (prev, next, dots, wrap, auto-advance, hover pause, hidden slides without JS) is unchanged; all earlier tests are updated and green; the class-token test, no-external-hosts test and contrast checks (text at least 4.5 : 1) still pass.

**Example:** with five favorites starred, `/` opens on a large "Top favorites" heading. The first slide, "Carrot Ribbon Salad (orange-miso)", shows the title large and centered, "2 servings · keeps 3 days · +8 oz protein", its tags and "★ 1", then "Ingredients (14): 3 tbsp extra virgin olive oil · 3/4 cup fresh orange juice · … + 8 more", a 160-character method start ending in "…", and its notes. The navbar shows the bigger icon and "Got Vittles". Narrowing the window to a phone shrinks the title and text smoothly.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Brand text and icon size, home heading, slide content and fluid styles, tests | AC1–AC6 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; files overlap (`ui.ts`, `home.ts`, `home.test.ts`).
- Bound by Guardrails below.

## Implementation plan
1. `ui.ts`: brand text "Got Vittles", icon 47 × 48 (the `<title>` keeps `BRAND`); `home.ts`: remove the "Home" `<h1>`, make "Top favorites" the `<h1>` with a fluid size — decision: keep the markup structure, default: inline styles only.
2. `home.ts` (and a small read-only helper in `favorites.ts`): load ingredients, method and notes for the top 4; build the slide content with the limits above; fluid inline styles and min-height.
3. Tests: update `home.test.ts` for the brand text and heading; add slide-content tests (ingredient count, first six, "+ M more", method and notes truncation, empty parts left out, fluid `clamp(` styles, link and centering); README line.
4. Browser check at 375, 768 and 1280 px for font sizes, slide heights, overflow and contrast.

## Test strategy
- **Unit:** excerpt helper (collapses whitespace, cuts at a word boundary, adds "…" only when cut, handles empty), ingredient line formatting and "+ M more".
- **Functional / integration:** HTTP on a test port with injected today: the navbar text and icon size on every page, `<title>` on `/`, no `>Home<`, a single `<h1>` reading "Top favorites", slide markup for a recipe with more than six ingredients and one with a short method and no notes, carousel markup unchanged (hidden slides, controls).
- **Other:** regression (all suites green after the brand and heading updates), class-token test, browser measurement of font sizes at three widths, slide heights, 375 px overflow, contrast of the new text.
- Mapping: AC1 → navbar tests + browser; AC2 → heading tests; AC3 → slide content tests; AC4 → browser measurement; AC5 → browser slide heights; AC6 → regression and the existing carousel tests.

## Smoke test steps
1. On a scratch copy of the DB, star five recipes (including one with more than six ingredients and one with notes) and open `/`.
2. Check the navbar: bigger icon, text "Got Vittles", tab title unchanged.
3. Check the heading: no "Home", large "Top favorites".
4. Step through the slides: centered large linked title, details as specified, no clipping.
5. Resize to 375, 768 and 1280 px: title and body text scale, no horizontal scroll, slide height roughly stable.
6. Hover pause, prev/next and dots still work.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; U1, G2, G3 are separate specs; new asks are logged.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (tests, servers, scratch DB copy) presented for DJ to approve, or run only on explicit "you run it". Work continues on branch `home-dashboard` with the uncommitted H1 and H2 changes; no commit or push without DJ's say-so.
- Hot zones: none for data (read-only queries, no schema change); smoke tests run on a scratch copy of the DB.

## Risks and open items
- Slide heights vary with content, so a minimum height only reduces the jump between slides; a script that equalizes heights is out of scope. Mitigation: the excerpt and ingredient limits keep slides similar in size.
- The brand text is now shorter than the app name in the tab title and elsewhere; confirmed as intended ("only Got Vittles" in the header).
- Fluid sizes with `clamp()` and `vw` also change with zoom; mitigation: bounds on both ends, checked at three widths.
- Defaults assumed, confirm at approval: icon 48 px; "Top favorites" becomes the `<h1>`; details list as above; min-height slides.

## Approval
- [x] Approved by DJ on 2026-12-21
