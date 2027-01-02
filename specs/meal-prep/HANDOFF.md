# Meal-prep app — handoff for the next AI session

Written 2026-12-21 by DJ's Claude session. DJ paused here. Read this first, then verify the state below before acting.

## How to work with DJ (non-negotiable)
- The pipeline is init-work → spec-work → do-work (`~/.ai-resources/skills/*/SKILL.md`). Run init-work first, write a spec in `~/Repos/clients/solutions/specs/meal-prep/`, get an explicit "approved", then build. "Go ahead" is not approval.
- Session hash for every meal-prep spec: `04809855` (file names `04809855-meal-prep-<slug>.md`). Use `04809855-meal-prep-users.md` as the template for format.
- Caveman ultra reply style (terse, no filler). Code, commits and security text stay normal prose.
- Command gate: do not run shell commands (including read-only ones) unless DJ says "you run it" for that command or batch. Present the command and ask. File tools (Read, Edit, Write) are fine inside an approved spec. Approval does not carry to later commands.
- Number open questions and open items 1., 2., 3. so DJ can answer by number.
- DJ makes and pushes branches and does merges unless they explicitly ask otherwise. Commit messages end with the Co-Authored-By line from the session's attribution reminder.
- Only stop servers you started. Never open the real `meal-prep.db` in tests or smoke runs; use `:memory:` or a scratch copy.
- Never put olives in any recipe (olive oil is fine).

## Repos and paths
- App: `/Users/davidhelfrich/Documents/Professional/work/DigitalEnthusiast/Entities/djhelfrich/meal-prep/` (GitHub `djhelfrich/got-vittles-meal-prep-app`). Bun + SQLite, localhost only, Bootstrap 6 alpha served from `node_modules`. Run: `bun run start` (port 3000). Tests: `bun test` (126 passing at hand-off).
- Specs: `/Users/davidhelfrich/Repos/clients/solutions/specs/meal-prep/` (GitHub `djhelfrich/my-solutions`). Branch `specs-g3-u1` was pushed with the G3 and U1 specs; check whether it was merged.
- Cheat sheets for reusable commands: `/Users/davidhelfrich/Repos/clients/solutions/cheat-sheets/` (not created yet).

## Done (on main in the app repo, per DJ)
B planner, meals model, recipes, shopping list, home dashboard, header carousel, color theme, logo and dark theme, G1, G2a (four stacked weeks), G2b (five meals, palette), G2c (tap-to-place palette), G3 (shopping window), U1 (users). DJ said the U1 commit, push and merge were done; verify with `git log` before assuming.

## Design facts you will need
- Per-user data lives in new tables (`users`, `plans_u`, `plan_recipes_u`, `plan_meals_v3`, `shop_checks_u`, `pantry_u`, `user_settings`), created and filled once from the old tables by `users.ts` (`ensureUsersSchema`, marker `users_migrated`). The old tables (`plans`, `plan_recipes`, `plan_meals_v2`, `shop_checks`, `pantry`, `settings`, `plan_slots`, `plan_meals`) are never dropped or edited; only read by the migrations.
- Every per-user function ends in `user = CURRENT_USER` (`"DJH"`, from `favorites.ts`). New per-user code follows the same pattern. Shared: `recipes`, `ingredients`, `shop_kind`.
- Selected user = cookie `user=<name>`, read in `server.ts`; no sign-in until Phase 2. The navbar selector is a `<!--user-nav-->` placeholder in `ui.ts` swapped in by `withSelector` in `server.ts`.
- Shopping window (`/shop?start=`): Stock merged across four weeks, Fresh for one chosen week. Fresh vs Stock default comes from `FRESH` and `STOCK_RE` in `shop.ts`; DJ fixes names with the "Move to Fresh/Stock" button (`shop_kind`). A tap writes check rows for every week the line covers.
- Locked weeks use the `[data-locked]` CSS rule in `ui.ts` (green background, black text) on `/plan` and the home card.
- Tests that simulate old databases (two in `plan.test.ts`) seed the old `plan_recipes` table in their setup because the pool now lives in `plan_recipes_u`.

## Update 2026-12-29 (read this before the sections around it)
- U1 is merged (PR #8). D1, the daily food log, is built on app branch `food-log`: spec `04809855-meal-prep-log.md` with Amendments 1 and 2, 135 tests passing. New files `log.ts`, `log-routes.ts`, `log.test.ts`; table `meal_log`. Check that the commit, push and merge were done.
- Phone-width check (AC9) was not confirmed. Before the first start on the real `meal-prep.db`, back it up to `meal-prep.db.pre-d1`.
- DJ has changes and additions to D1 for next session: ask what they are, then amend or write a new spec.
- D is split: D2 shop-list "maybe on hand" hint from skipped or eaten-out meals, D3 history page; ratings and graphs deferred. Phone access over cellular: Tailscale proposed, not set up.

## Update 2027-01-01
- D1 is merged (app PR #9, specs PR #2); no D1 changes wanted.
- D2 "maybe on hand" shop hint is built (spec `04809855-meal-prep-on-hand-hint.md`): 139 tests pass and DJ's smoke test looked good. Commit, push and merge are DJ's; check they were done.
- D3 is split, in order: D3a change and usage tracking, D3b history page with metrics (eating out, common foods and favorites, fresh produce counts, plan adherence, grocery list size, snack habit), D3c user picks shown metrics, D3d waste/spoiled guess. No new taps; phone-specific views get their own later spec.
- D3a is built (spec `04809855-meal-prep-events.md`): 145 tests pass and DJ's smoke test showed events recorded. Commit and merge are DJ's; check. Before the first real start, back up `meal-prep.db` to `meal-prep.db.pre-d3a`.
- Smoke server on a DB copy: `bash ~/Repos/clients/solutions/cheat-sheets/meal-prep-smoke.sh`.
- D3a app and specs are committed and pushed (branches `event-tracking`, `specs-d3a`).
- D3b history page is built (spec `04809855-meal-prep-history.md`): 150 tests pass; app branch `history-page`, specs branch `specs-d3b`. Smoke result not reported. Merges are DJ's (D2, D3a, D3b in that order).
- Phone testing waits for the AWS deploy; no Tailscale step.
- D3c choose and save History filters is built (spec `04809855-meal-prep-history-filters.md`): 152 tests pass; app branch `history-filters`, specs branch `specs-d3c`. Smoke result not reported. Merge after D3b.
- D3d mark wasted food is built (spec `04809855-meal-prep-waste.md`): 155 tests pass; app branch `waste-log`, specs branch `specs-d3d`. Smoke result not reported. Merge after D3c.
- That completes D. Merge order, app: `on-hand-hint`, `event-tracking`, `history-page`, `history-filters`, `waste-log`; specs: `specs-d2`, `specs-d3a`, `specs-d3b`, `specs-d3c`, `specs-d3d`. Back up `meal-prep.db` before the first real start.
- D2 to D3d are merged (app PRs #10-14, specs PRs #3-7).
- UI1 (theme, Today flyout, header, phone favorites; spec `04809855-meal-prep-ui-polish.md`) and UI2 (upright-phone menu; `04809855-meal-prep-phone-menu.md`) are built: 159 tests pass; app branch `ui-polish`, specs branch `specs-ui1`, not merged. DJ's final visual check not reported.
- UI3 (planner columns, centered links, softer green, no maximum width; spec `04809855-meal-prep-plan-columns.md`): 161 tests pass; app branch `ui-plan-columns` (on top of `ui-polish`), specs branch `specs-ui3`, not merged.
- UI4 (day-at-a-time planner on upright phones; `04809855-meal-prep-phone-planner.md`) is built: 162 tests pass, DJ confirmed it works. At DJ's ask UI1 to UI4 were then sent to `main` by PR (this replaces the "not merged" notes above; check `git log`).
- DJ's rule: never cap the width; layouts keep growing on very large screens.
- UI5 (picked recipe purple, drop slots green, no link underlines; spec `04809855-meal-prep-pick-highlight.md`): merged into `main` (app PR #18, specs PR #11), 163 tests passed.
- UI6 (phone menu sheet, folding planner controls; spec `04809855-meal-prep-phone-menu-controls.md`): 164 tests pass; sent to `main` by PR at DJ's ask.
- UI7 (three recipe cards and half side padding on phones; spec `04809855-meal-prep-phone-recipe-cards.md`): 165 tests pass, DJ says it looks good; sent to `main` with UI6.
- `bash start-local.sh` (app root) stops an older app server on port 3000 and starts one with auto-reload (real database).
- INV1 inventory page (spec `04809855-meal-prep-inventory.md`, with Amendment 1: labels and unit drop-down): app branch `inventory`, specs branch `specs-inv1`, merged into `main` (app PR #21, specs PR #13), 172 tests passed.
- INV2 low warning (spec `04809855-meal-prep-low-stock.md`): 178 tests pass; sent to `main` by PR at DJ's ask.
- UI9 one-line inventory items (spec `04809855-meal-prep-inventory-rows.md`, amendments: no − and + buttons, show the quantity as entered and not "cups left"): 179 tests pass, DJ says it looks good; sent to `main` with INV2. Next in that line: auto-subtract when a meal is marked Ate (8+ points, split first), ahead of staples and the "Got it" popup.
- UI10 uncluttered recipe list (spec `04809855-meal-prep-recipe-list.md`, with amendments: star carries the count, no heart; centred columns, dimmed tags): 180 tests pass; sent to `main` by PR at DJ's ask.
- Recipe casing and spelling (spec `04809855-meal-prep-recipe-casing.md`, `casing.ts`): 185 tests pass, DJ checked a database copy; sent to `main` by PR. The real database is fixed at its next start; backup `meal-prep.db.pre-casing`.
- History charts (spec `04809855-meal-prep-history-charts.md`, `charts.ts`, new Trends card): 191 tests pass, sent to `main` by PR. DJ: good for now, may update later.
- Auto-subtract plan (DJ agreed 2027-01-02, one spec each): 1. "Got it" popup adds to inventory (~3, spec `04809855-meal-prep-got-it-inventory.md`); 2. recipe fields youtube link, web link, instagram link, image by upload AND by web address (DJ: "both", ~5); 3. Prep Day page: this week's planned recipes, ready = Got it or Have, on the Settings prep weekday (~5); 4. "Cooked it" on Prep Day, recipe page and Today card takes the whole recipe from inventory, with undo; eating takes nothing (~6); 5. cooked servings left, each user's Ate takes one (~5); 6. list what could not be subtracted (~3); 7. Tossed / Wasted lowers inventory (~3). Count only cooking from launch; never guess a conversion.
- Step 1 done: 195 tests pass, DJ approved the popup, sent to `main` by PR. Then: DJ approved a dark green tint (light text) for locked weeks, replacing solid green.
- UI11 section spacing and titles (spec `04809855-meal-prep-section-spacing.md`): 60px between `main` sections; a section title sits above its box, never inside (tint goes on `[data-box]`). Keep both rules for new pages. 197 tests pass, DJ: looks good, sent to `main` by PR.
- Home shopping (spec `04809855-meal-prep-home-shopping.md`): defaults to the first week not starting in the past, This week / Next week toggle, section links as upper-right buttons. 201 tests pass, sent to `main` by PR. Next small task: roomier shopping page (spec `...-shop-declutter.md`, approved).
- Shopping declutter and Got it checks (specs `...-shop-declutter.md`, `...-got-it-checks.md`): 203 tests pass, DJ approved, sent to `main` by PR.
- Pantry Items wording (spec `...-pantry-language.md`): say "Pantry Items" everywhere (page stays `/inventory`), lists always shown, "+ pantry" also lists the name there. Protein reminder is plain text at the top of the list, right aligned, needs-review yellow. 204 tests pass, DJ approved, sent to `main` by PR.
- Step 2, recipe links and image (spec `...-recipe-media.md`, approved): in `media.ts`; plus "Instructions" (hidden when blank), list thumbnails and YouTube/web/Instagram icons. 211 tests pass, DJ approved, sent to `main` by PR. Uploads live in `uploads/`, outside git and database backups. Backup `meal-prep.db.pre-media` exists.
- Step 3, Prep Day page (spec `...-prep-day.md`, approved): in `prep.ts`. Link text is now `#e1e1e1` and the purple accent is green `#008214`. 216 tests pass, DJ approved, sent to `main` by PR. Now: vertical spacing spec (`...-vertical-rhythm.md`, approved). Then step 4 "Cooked it".
- Shop from Home and added items (spec `...-shop-from-home.md`, approved): in `extras.ts`, with the "Add item" popup (amendment 1). 220 tests pass, DJ approved, sent to `main` by PR.
- "Cooked it" (spec `...-cooked-it.md`) in `cook.ts`: 223 tests pass, DJ approved, sent to `main` by PR. Backup `meal-prep.db.pre-cooked`.
- Servings left (spec `...-servings-left.md`, with amendment 1: no "Cooked it" on the Today card): 225 tests pass, DJ approved, sent to `main` by PR. 
- "Not taken" list (spec `...-not-taken.md`): 226 tests pass, DJ approved, sent to `main` by PR. Backup `meal-prep.db.pre-skips`. 
- "+ Wasted" lowers Pantry Items and servings (spec `...-waste-lowers.md`): 229 tests pass, DJ approved, sent to `main` by PR. Backup `meal-prep.db.pre-waste`. The auto-subtract split is complete; AWS waits until DJ has been through all UI and UX. Backup `meal-prep.db.pre-extras` exists. Spacing change is merged.
- 2027-01-02: DJ has no more UI/UX fixes for now; Phase 2 (AWS) planning started (interview, then split; no code yet). DJ bought `gotvittles.com` on namecheap.com. This handoff edit is not committed yet.
- Phase 2 decisions and task order: spec `04809855-meal-prep-aws-data-design.md` (approved, with offline shopping as Amendment 1). Order: 1 data design, 2 hello app on gotvittles.com with $20 alarm, 3 Google sign-in invite-only, 4 households and invites, 5 database code to DynamoDB one area per spec, 6 photos to S3, 7 data move and backups; offline shopping after shopping runs on AWS. Still to do from the design: check every app query needs no table scan (before task 5). New separate AWS account, which DJ creates.
- Task 2 is deployed (spec `04809855-meal-prep-aws-hello.md`, results inside): gotvittles.com is live from `infra/`, `backend/`, `frontend/` in the app repo. Account is the `got-vittles` member account, CLI profile `gotvittles`; DJ runs all commands (steps in `infra/README.md`). DNS is in Route 53. `infra/bootstrap/terraform.tfstate` and `infra/terraform.tfvars` exist only on DJ's Mac. Next: task 3, Google sign-in, invite-only.
- Task 3a is done (spec `04809855-meal-prep-aws-signin.md`): Cognito with Google, invite-only, 3-day sign-in. Invites: `bash infra/invite.sh add|remove <email>`. Google secret is `got-vittles` in Secrets Manager. Next: task 3b, an app-enforced authenticator code (Cognito does not apply MFA to Google sign-ins). No real data goes online before 3b.
- Task 3b is done (spec `04809855-meal-prep-aws-mfa.md`): authenticator code after Google, `bash infra/reset-mfa.sh <email>` for a lost phone; run `bun install` in `backend/` before applying. The front page has the logo and ramen cartoon. Next: move the app to AWS area by area, recipes first (after checking the data design needs no table scans), then households and invitations.
- Task 5a is done (spec `04809855-meal-prep-aws-recipes-view.md`): recipes can be viewed on gotvittles.com. Run `bun run build` in `backend/` before applying. Pages are shared with the local app (`recipe-pages.ts`). Next: 5b, add, edit and favorite.
- Task 5b is done (spec `04809855-meal-prep-aws-recipes-edit.md`): recipes are added, edited, favorited and switched off on gotvittles.com, and the AWS book is now the real one. `bash infra/invite.sh admin <email>` lets a person edit every recipe. Next: the planner on AWS.
- Task 6a is done (spec `04809855-meal-prep-aws-plan-view.md`): plan and calendar can be viewed and settings saved on gotvittles.com. DJ chose not to copy local plans, so they start empty there. "Today" is US Eastern. Next: 6b planning, then 6c batches, week multiplier and lock.
- Task 6b is done (spec `04809855-meal-prep-aws-planning.md`): planning works on gotvittles.com, and the AWS plan is now the real one. The local shopping list does not see it. Next: 6c.
- Task 6c is done (spec `04809855-meal-prep-aws-plan-lock.md`): batches, week multiplier and lock work on AWS, which finishes the planner. Next: shopping and pantry (needs splitting).
- Shopping is split (approved): 7a list, 7b added items, 7c Pantry Items, 7d flags and the Pantry popup. Plans, pantry and added items start empty on AWS.
- Task 7a is done (spec `04809855-meal-prep-aws-shopping.md`): the shopping list works on gotvittles.com from the AWS plan. Next: 7b.
- Task 7b is done (spec `04809855-meal-prep-aws-added-items.md`): "+ Add item" works on gotvittles.com, one list per household. Next: 7c Pantry Items.
- Task 7c is done (spec `04809855-meal-prep-aws-pantry.md`): Pantry Items works on gotvittles.com, one inventory per household. Next: 7d (Low/Out flags and the popup after Got it).
- Task 7d is applied (spec `04809855-meal-prep-aws-low-popup.md`): Low flags and the Got it popup. Merged. Next: meal log and Home.
- Meal log and Home are split (approved): 8a Home at `/home`, 8b Today card, 8c Home shopping list, 8d "maybe on hand".
- Task 8a is done (spec `04809855-meal-prep-aws-home.md`): Home works at `/home`; the logo leads there. Next: 8b.
- UI8 (full-width form fields on upright phones, a rule for new forms too; spec `04809855-meal-prep-phone-form-width.md`): 173 tests pass; sent to `main` by PR at DJ's ask. Visual check not reported.
- Inventory split, in order: INV2 low warning (qty 1 or less and not enough for 2 average recipes), INV3 staples onto the shop list when low or out, INV4 "Got it" popup adds to inventory (asks how many). Later: households with head-of-household approval (needs real logins, AWS stage) and subtracting stock when cooking.
- Next: more UI/UX rounds from DJ. Phase 2 (AWS) starts only after DJ has gone through all UI and UX. Reading `ai-chat-window` is OK'd.

## What is left
1. **D** — intake log, ratings (flavor, fullness, crash after), history and graphs, per-day portion tracking. Per-user, so build on the `user = CURRENT_USER` pattern. Probably over 7 story points: propose a breakdown in init-work. For graphs follow the dataviz skill.
2. **Phase 2** — AWS move: Lambda, DynamoDB and Google sign-in in `infra/`, `frontend/`, `backend/`. It is modeled on DJ's `ai-chat-window` repo; ask DJ for explicit OK before reading that repo. Replace the cookie selector with Google sign-in. Do D first so the DynamoDB schema matches the final per-user data shape.
3. Later: notifications and list delivery for shopping (shop on Saturday or Sunday before the week), a household shopping list, user deletion, dropping the old tables (a separate cleanup spec).

## Housekeeping DJ may still want
- The five or six old merged local branches (home-dashboard, monthly-calendar, stacked-plan, color-theme, five-slots, recipe-palette) were kept on purpose; do not delete them unasked.
- Real DB backup before U1: `meal-prep.db.pre-u1` in the app folder. First start of the new code migrates the real `meal-prep.db`; to roll back, stop the server and copy the backup over it.
- DJ planned to add users JSchmo, Sledey and Mikey2Bags in Settings after the merge.
- Port 3000 server must be restarted to pick up new code. Port 3001 was busy with a process that is not Claude's; do not touch it. Smoke runs used 3101 and 3102.
- Git committer identity was auto-configured (`David Helfrich <davidhelfrich@Davids-MacBook-Pro.local>`); DJ may want to set it.

## Smoke test recipe (needs DJ's "you run it" each time)
Scratch dir under the session scratchpad; `cp meal-prep.db` there; symlink `node_modules` and `assets` into it; run `PORT=<free> bun run <app>/server.ts` from the scratch dir so it opens the copy. zsh does not word-split unquoted variables: use `IFS=: read -r a b c <<< "$x"` in loops.

## First steps for the next session
1. Read this file and the approved specs `04809855-meal-prep-shop-window.md` and `04809855-meal-prep-users.md`.
2. Ask DJ to confirm the state (app repo on main with U1 merged, tests green) rather than running git yourself.
3. Ask which to start: D or Phase 2 (recommend D), then run init-work.
