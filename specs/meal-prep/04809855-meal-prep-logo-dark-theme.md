---
session_hash: 04809855
title: Meal-prep app H2 — logo (navbar, favicon, home) and forced dark theme
author: DJ
scribe: Karl
created: 2026-12-21
completion_date: TBD — set by DJ at approval
story_points: 2 (sub-task H2; follows H1; stays on branch home-dashboard)
status: approved
---

# Meal-prep app H2 — logo and dark theme

## Summary
DJ picked logo option 1 ("Got Vittles — Meal Prep & Shopping List": a lunch-tray bag with a green check, fork and spoon). The app shows it in three places: a small icon beside the brand name in the navbar, the browser-tab favicon, and the full logo at the top of the home page. The logo is made transparent and trimmed to its used pixels. The app background becomes black or a very dark grey on every page, always (no light mode).

## User requirements
- DJ needs the logo in the navbar, as the favicon, and on the home page so that the app looks like his product.
- DJ needs the logo image to be transparent and trimmed to used pixels so that it sits cleanly on any background.
- DJ needs the app background to be black or very dark grey on every page so that it matches his taste ("black, and sometimes very, very dark grey").
- Not for: a light/dark toggle, a rename (the app name stays "Got Vittles Meal Prep App"), re-drawing or vectorizing the logo.

## Scope of work
- Asset prep, once, by hand (no runtime image code, no new runtime dependency): from the supplied 1024 × 1024 PNG make
  - `assets/logo.png`: the full lockup (icon + "GOT VITTLES" + tagline), background removed, trimmed to the used pixels;
  - `assets/icon.png`: the icon only (bag, tray, check, fork, spoon), background removed, trimmed, plus a 64 × 64 `assets/favicon.png` made from it.
- Background removal: flood-fill from the image border only, so whites enclosed by the artwork (the tray's light interior, the check's outline) stay; soft edges are kept (alpha, no hard fringe).
- Legibility on dark: the wordmark and tagline are dark navy and would vanish on black, so the wordmark and tagline pixels in `logo.png` are recolored to near-white. The icon keeps its own colors; its light tray interior defines it on dark. If the icon's outline looks wrong on the dark background, fall back to showing the icon on a small light rounded tile and tell DJ.
- Serving: extend the static whitelist with `/static/logo.png`, `/static/icon.png`, `/static/favicon.png` (exact paths, fixed files in `assets/`, correct `content-type`, no directory serving).
- Navbar: the icon (about 32 px high, `width`/`height` attributes set, empty `alt` since the brand text follows) before the brand text "Got Vittles Meal Prep App"; the brand still links to `/`.
- Favicon: `<link rel="icon" type="image/png" href="/static/favicon.png">` in `layout()`, so every page has it.
- Home page: the full logo above "Home"/the carousel, `alt="Got Vittles — Meal Prep & Shopping List"`, fixed `width`/`height`, `max-width:100%; height:auto` so it never overflows.
- Dark theme, always: `layout()` forces the shipped Bootstrap 6 dark mode on (whichever mechanism the shipped CSS provides, an attribute or `color-scheme`, found by reading `bootstrap.css` before building) and sets the page background to a near-black grey (`#0f0f10`) with a plain element-selector `<style>` in `layout()` (no new class names). Text, links, cards, tables, badges, form fields and alerts remain readable (checked by contrast, see AC).
- Class-token test and no-external-hosts test keep passing; the new markup uses only v6 classes already used elsewhere.

## Out of scope
- Light mode or a theme toggle.
- Changing the app name or the logo artwork; an SVG version.
- Per-page headers, a loading animation, social/OG images.
- Print styling.

## Acceptance criteria
- [ ] AC1: `assets/logo.png`, `assets/icon.png` and `assets/favicon.png` exist as PNGs with an alpha channel; the four corner pixels are fully transparent; every edge row and column of `logo.png` and `icon.png` holds at least one non-transparent pixel (trimmed to used pixels); `favicon.png` is 64 × 64.
- [ ] AC2: The three assets are served at `/static/…` with `image/png`; any other file under `/static/` (including traversal attempts) is still 404.
- [ ] AC3: Every page's navbar shows the icon before the text "Got Vittles Meal Prep App" and the brand links to `/`; every page has the favicon `<link>`; the home page shows the full logo with the alt text above, above the carousel.
- [ ] AC4: On every page the computed `body` background is near-black (relative luminance under 0.02) and body text and links have contrast of at least 4.5 : 1 against it.
- [ ] AC5: The wordmark and tagline in `logo.png` are light (sampled opaque pixels have contrast of at least 4.5 : 1 against `#0f0f10`); the icon is visible against the dark background (checked by eye on the rendered page).
- [ ] AC6: No page scrolls sideways at 375 px; all earlier suites stay green; the class-token test and no-external-hosts test pass on the home, list, plan, shop, calendar and settings pages.

**Example:** open `/` on a dark background → the navbar shows the small bag icon then "Got Vittles Meal Prep App", the tab shows the icon, the page body is near-black, and the full logo with a light "GOT VITTLES" and tagline sits above "Home". Open `/recipes` and `/plan` → the same background and navbar, forms and tables still readable.

## AI roles and agents
| Agent | Role | Task | Definition of done | Model |
|---|---|---|---|---|
| builder | Extends the existing app | Prepare the three assets, static routes, navbar/favicon/home markup, forced dark theme, tests | AC1–AC6 pass; smoke steps pass | Sonnet latest, medium |

- No parallel agents; files overlap (`ui.ts`, `server.ts`, `home.ts`).
- Bound by Guardrails below.

## Implementation plan
1. Inspect `bootstrap.css` for the dark-mode mechanism and the tools available for images (decision: use a one-time local tool such as macOS `sips` plus an alpha step in Pillow or ImageMagick if installed; default: do not add an npm dependency; if no tool can remove the background cleanly, stop and ask DJ).
2. Make `assets/logo.png`, `assets/icon.png`, `assets/favicon.png` from the supplied image; verify transparency, trim, and wordmark color on `#0f0f10`.
3. `server.ts`: add the three files to the static whitelist (paths under `assets/`).
4. `ui.ts`: dark mode on, background style, favicon link, navbar icon; `home.ts`: logo above the page content.
5. Tests: asset PNG header checks (signature, IHDR alpha color type, size limits), static routes (200, `image/png`, traversal 404), markup checks (icon, favicon link, logo alt, dark attribute), regression and class tokens; README line.

## Test strategy
- **Unit:** each asset starts with the PNG signature, IHDR color type has alpha, `favicon.png` is 64 × 64, sizes are under 300 KB.
- **Functional / integration:** HTTP on a test port: `/static/logo.png`, `/icon.png`, `/favicon.png` return 200 with `image/png`; `/static/logo.png.bak`, `/static/../package.json`, `/static/assets/` return 404; every page has the icon before the brand text, the favicon link, the dark-mode setting and the background style; home has the logo with the alt text before the carousel section.
- **Other:** regression (all suites green), class-token test, 375 px check; in the browser, measure the computed body background and the contrast of body text and links; look at the logo on the dark page and compare the wordmark color.
- Mapping: AC1 → asset checks (plus pixel checks done once during prep and recorded in the build report); AC2 → static route tests; AC3 → markup tests; AC4 → browser measurement; AC5 → prep check + browser view; AC6 → regression, class tokens, browser.

## Smoke test steps
1. Run a server from a scratch copy of the DB, open `/` → navbar icon, near-black body, full logo above the carousel.
2. Check the tab for the favicon and `GET /static/favicon.png` → 200.
3. Open `/recipes`, `/plan`, `/shop`, `/calendar`, `/settings`, a recipe edit form → same background; text, links, tables, selects and alerts readable.
4. Measure body background and text/link contrast in the browser.
5. Resize to 375 px on `/` and `/recipes` → no horizontal scroll; the logo scales down.
6. Try `/static/` traversal paths → 404.

## Guardrails
- init-work applies: smallest complete change, reuse before writing, no unrequested abstraction; no runtime image processing, no new runtime dependency.
- Role, task, definition of done are the fence; anything outside is logged and returned.
- Scope lock: one task in flight; U1, G2, G3 are separate specs; new asks are logged.
- Three-strike cap on failing checks.
- No redundant re-reads; no duplicate subagents; brief output.
- Command gate: shell commands (copying the supplied image from the temp folder into `assets/`, image processing, tests, servers) presented for DJ to approve, or run only on explicit "you run it". Work continues on branch `home-dashboard` with the H1 changes; no commit or push without DJ's say-so.
- Hot zones: none for data (no schema change). The supplied PNG is DJ's file: copy it, never modify the original.

## Risks and open items
- Dark navy parts of the logo (wordmark, tray outline, list panel) disappear on a near-black page. Mitigation: wordmark and tagline recolored light; icon kept as is and reviewed by eye; fallback is a light rounded tile behind the icon.
- Flood-fill removal can eat the check's white outline where it touches the background; mitigation: inspect the result on dark, soften edges, redo with a tighter tolerance if needed.
- Forcing dark mode may expose v6 elements that were styled for a light page; mitigation: the six-page readability pass and contrast measurements.
- Default assumed, confirm at approval: the app name stays "Got Vittles Meal Prep App" (the logo says "Got Vittles — Meal Prep & Shopping List"); background `#0f0f10`.

## Amendment log
- 2026-12-21: DJ supplied an already transparent `resources/logo.png` with a white wordmark. Removed from scope: background removal and wordmark recoloring (assets are trimmed, split and resized only). Asset size limit raised from 300 KB to 400 KB (`logo.png` is 322 KB at 555 × 558). Dark-mode mechanism confirmed: `data-bs-theme="dark"` on `<html>`. Weak spot logged: the fork and spoon are dark navy and show as dim silhouettes on the near-black page.

## Approval
- [x] Approved by DJ on 2026-12-21
