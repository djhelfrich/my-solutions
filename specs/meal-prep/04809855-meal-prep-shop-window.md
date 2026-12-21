---
session_hash: 04809855
title: Meal-prep app G3 — shopping across the four-week window (Stock + Fresh)
author: DJ
scribe: Karl
created: 2026-12-21
completion_date: TBD — set by DJ at approval
story_points: 5 (sub-task G3; notifications and list delivery are a later spec)
status: approved
---

# Meal-prep app G3 — shopping across the four-week window

## Summary
`/shop` gains a window view over the same four weeks as `/plan`. Non-perishables ("Stock": protein, sauces, seasonings, dairy, anything that is not fruit or veg) are merged across all four weeks so DJ can buy ahead once. Perishables ("Fresh": fruit and veg) are listed one week at a time, chosen by week toggles, defaulting to the upcoming week, because produce does not last. "Have it" means DJ has it for the needs shown. Locked weeks show with a green background and black text on the plan page and the home screen. Existing single-week `/shop?week=` stays.

## User requirements
- DJ needs one Stock list for the whole window so that shelf-stable items and freezable protein are bought in one trip.
- DJ needs a Fresh list for one chosen week (default: the upcoming week) so that produce is bought for the week it will be eaten, on the Saturday or Sunday before.
- DJ needs "have it" to cover the needs shown so that nothing already owned is re-bought.
- DJ needs locked weeks to read as locked at a glance (green, black text).
- Not for: notifications, list delivery or sharing (later spec), users (U1), intake and ratings (D).

## Scope of work
- `GET /shop?start=YYYY-MM-DD` (a Monday): window view over `windowWeeks(start)`. Bounds and Prev/Next/Today/date-jump reuse the `/plan` window helpers. Non-Monday or out-of-range start: 400 with message page. No parameters: `/shop` keeps today's behavior (single week, `nextMonday(today)`). `?week=` is unchanged.
- Window view sections:
  - **Fresh** for one selected week: week toggles (one of the four weeks, default `nextMonday(today)` if inside the window, else the first week). Lines merged by `name|unit`, quantities scaled by that week's batches and multiplier, same as `buildShop`.
  - **Stock** across all four weeks: same merge, summed over the window, sources shown as `recipe (Mon d)`.
  - **Protein box:** cooked ounces only, summed over the window (raw figure not shown here).
  - Banner "N of 4 weeks not locked" if any non-empty week is unlocked.
- Check state: "Got it", "Have it", "Undo", "Need it" write or clear `shop_checks` rows for every week the line applies to (Fresh line: its selected week; Stock line: every window week that contains it). No change to `shop_checks`. Pantry stays global.
- Classification (only schema change, additive): table `shop_kind (name_key TEXT PRIMARY KEY, kind TEXT CHECK (kind IN ('fresh','stock')))`. Default for a name with no row: Fresh if it matches a built-in produce keyword list, else Stock. Each line gets a "Move to Fresh" / "Move to Stock" button that writes the row.
- `/plan`: link "Shop non-perishables, 4 weeks" to `/shop?start=<window start>`; per-week "Shopping list →" links unchanged. Locked week blocks get a green background with black text.
- Home screen: the week card shows the same green and black style when that week is locked.
- Tests and README updated.

## Out of scope
- Notifications, list delivery, email or print.
- Per-user lists (U1), intake and ratings (D), the AWS move (Phase 2).
- Changing `/shop?week=` single-week behavior, recipe or ingredient editing, a category field on ingredients.
- Dairy/egg or other special-casing beyond Fresh = produce keywords; mistakes are fixed with the move button.

## Acceptance criteria
- [ ] AC1: `/shop?start=<Monday>` returns a page with a Stock section (all four weeks merged) and a Fresh section (one week); a non-Monday or out-of-range start returns 400 and creates no rows; `/shop` and `/shop?week=` behave exactly as before.
- [ ] AC2: Prev, Next, Today and date jump move the window like `/plan`; the Fresh week toggle selects one of the four weeks and defaults to the upcoming week.
- [ ] AC3: A Stock line's quantity equals the sum over the four weeks of ingredient qty × batches × multiplier; a Fresh line equals the same for the selected week only; unstated amounts keep the "amount not stated" note; sources list recipe and week.
- [ ] AC4: Produce-keyword names (for example carrots, cilantro, lemon) appear in Fresh; protein, sauces, seasonings, dairy appear in Stock; "Move to Fresh/Stock" persists in `shop_kind` and survives reload.
- [ ] AC5: "Have it" or "Got it" on a Fresh line writes a check row for the selected week only; on a Stock line it writes rows for every window week containing the line; undo clears the same rows; the single-week `/shop?week=` page shows the same states.
- [ ] AC6: The protein box shows cooked ounces summed over the window; the "N of 4 weeks not locked" banner appears only when a non-empty week is unlocked.
- [ ] AC7: Locked weeks show green background with black text on `/plan` week blocks and the home week card (contrast at least 4.5 : 1); unlocked weeks are unchanged.
- [ ] AC8: Viewing creates no rows; the page uses the shared layout and existing v6 classes; no horizontal page scroll at 375 px; all earlier suites updated and green.

**Example (today = Sat 2026-12-19, plan window starts 2026-12-21):** `/shop?start=2026-12-21` shows Fresh for the week of Dec 21 (carrots, cilantro, lemon) and Stock for Dec 21 – Jan 17 (chicken, olive oil, soy sauce, spices). "Have it" on soy sauce marks it for all four weeks; "Got it" on carrots marks Dec 21 only.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Add `shop_kind` schema and classification, window builder in `shop.ts`, window routes and page in `shop-routes.ts`, plan and home links and locked styling, tests, README | AC1–AC8 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; work is in `shop.ts`, `shop-routes.ts`, `plan-routes.ts`, `home.ts` and tests.
- Bound by Guardrails below.

## Implementation plan
1. `shop.ts`: `ensureShopSchema` adds `shop_kind`; `kindOf(name_key)` with produce keyword list; `buildShopWindow(db, start, freshWeek)` reusing `buildShop` merge logic per week — default: loop `buildShop` per week and merge Stock lines, to avoid duplicating the merge code.
2. `shop.ts`: check helpers that apply a state to a list of weeks; `setKind`.
3. `shop-routes.ts`: `/shop?start=` handling, window page, week toggles, `POST /shop/kind`, window-aware check POST (carries the week list), redirects back to the window page.
4. `plan-routes.ts` and `home.ts`: link and locked green/black style via existing theme classes where they exist, else one small CSS rule.
5. Tests for AC1–AC8 and README; browser check on a scratch copy.

## Test strategy
- **Unit:** `kindOf` defaults and override, window merge sums, check-apply to week lists.
- **Functional / integration:** HTTP on a test port with injected today: window page, bounds, toggles, Stock and Fresh contents, check and kind POSTs, parity with the single-week page, no rows on view.
- **Other:** class-token and no-external-hosts tests, 375 px overflow, contrast of locked style.
- Mapping: AC1, AC2 → routing tests; AC3 → merge unit tests; AC4 → kind tests; AC5 → check tests; AC6 → protein and banner tests; AC7 → style and contrast checks; AC8 → regression and browser checks.

## Smoke test steps
1. Copy the real DB to the scratch folder; start a second server on port 3001 from the project code (stopped afterward).
2. Open `/shop?start=<current Monday>`: Fresh shows the upcoming week; switch the toggle to another week.
3. Check a protein appears once in Stock with a summed quantity; "Have it" it and confirm the single-week page for each week shows it as have.
4. Move one ingredient from Stock to Fresh; reload; it stays.
5. Lock a week: it is green with black text on `/plan` and on the home card.
6. Resize to 375 px: no page-level horizontal scroll.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; D, U1, Phase 2 and notifications are separate specs.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (tests, servers, scratch DB copy, git) presented for DJ to approve, or run only on explicit "you run it". Branch `shop-window` created only by DJ (or on explicit "you run it"). The six merged local branches are kept for now.
- Hot zones: only additive schema (`shop_kind`); viewing creates no rows; the real `meal-prep.db` is never opened by a test or smoke server (scratch copy only).

## Risks and open items
- Produce keyword list will misclassify some names (for example "lemon juice", "tomato paste"); mitigation: the persistent move button, and the list is one constant to extend.
- Stock "have" covers all four weeks; if DJ has only enough for one week, they use "Need it" or the single-week page. Tell DJ after trying it; this is the "see if I like it" trial.
- The home screen file (`home.ts`) was not read in this phase; the locked style is confirmed against it during the build.
- Window helper names are taken from the merged G2a/G2c work; the builder confirms them in `plan.ts` first.

## Approval
- [x] Approved by DJ on 2026-12-21
