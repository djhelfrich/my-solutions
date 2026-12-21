---
session_hash: 7e0e018e
title: Weekly Habits checklist in Notion (auto-reset Sunday night)
author: DJ
scribe: Karl
created: 2026-11-12
completion_date: TBD (DJ to complete when time allows)
story_points: 1
status: approved
---

# Weekly Habits checklist in Notion (auto-reset Sunday night)

> **Final design as built: see "Final design (2026-11-14)" below. This note and the sections after it describe earlier designs and are superseded.**
>
> **Earlier revision 2026-11-14 (Daily Habits database, superseded).** Habits are now per day. The database is renamed Daily Habits (https://app.notion.com/p/6edbdbf67aa6410399eb851b211d0cc8): one row per day (Mon to Sun) with four independent checkboxes (Worship, Reading Scripture, Career Reading, Workout), sorted by an Order column. One Sunday-night automation must uncheck all four boxes on all seven rows. Sunday on the Weekly Plan page holds only the four core items. The old per-week checkbox and the three per-habit rows are gone. Remaining: add the automation (lightning bolt, weekly, Sunday 11:00 pm, edit all four checkboxes to unchecked), verify, and decide whether the page checklist and the database both stay.

## Final design (2026-11-14)
Supersedes the Weekly Habits and Daily Habits designs below. Built in Notion on the Weekly Plan page.

**Database:** one inline database, Weekly Tasks (https://app.notion.com/p/41883abe601d81d884b4d4b62807e5e8), the only content on the Weekly Plan page.
- Properties: Task, Day (1 Sun to 7 Sat, numbered so groups sort Sun to Sat), Type (Habit or Task), Done, Tracker task (relation to the Lead AI Engineer Tracker), Project (relation to Portfolio Hub Projects), Notes, Order.
- Views: Default view (grouped by Day, Sun to Sat), Done (history), Tracker sync (automation scope).
- Habits: Worship, Reading Scripture, Career Reading and Workout on each of the seven days, each ticked independently. Sunday holds habits only.
- One-off tasks have Type = Task (set by hand on new rows; the default cannot be set through the tools). Habits are never linked to a tracker task.

**Automations (Notion, set up by DJ):**
- On Weekly Tasks: "Move to monday if not done" (weekly) carries unticked Tasks to Monday; "Reset Daily habits" (weekly) unticks all habits. Both were enabled but have not yet been seen running (check Monday 2026-11-16).
- On the Lead AI Engineer Tracker: "Tracker sync", daily around 9:00 pm (Notion's window is up to 3 hours). Filter: Weekly Tasks is not empty, Weekly done = 100, Status is not Done. Action: Status = Done. First run 2026-11-14 evening; not yet verified.

**Tracker rollup:** the tracker has a rollup "Weekly done" (percent of linked Weekly Tasks rows ticked). A tracker task with two linked rows turns Done only when both are ticked. The filter value may need to be 1 instead of 100 if nothing matches.

**What did not work:** a trigger-based sync ("Done set to checked", define variable, edit tracker pages where Task contains the variable). The trigger fired and the tracker edit worked, but Notion gives no way to pass the ticked page into the filter: the variable picker never opened and the relation filter only offers fixed pages. The original and the "…dup" copy are off and should be deleted.

**Known limits:**
- A tick reaches the tracker at the next daily run, not instantly.
- Ticked Tasks leave the Default view and show in Done (history). Unticked Tasks stay and move to Monday.
- Part of the earlier Weekly Habits plan (lock the database, delete protection) was not done.

## Summary
Three recurring weekly habits (Worship, Reading Scripture, Career Reading) live as rows in a small Notion database on the Weekly Plan page. Each row has a "Done this week" checkbox. A Notion database automation unchecks all three every Sunday night, so the list starts fresh each week. Rows can be completed and reset, never deleted.

## User requirements
- DJ needs three fixed weekly habits on the Weekly Plan so that they are always visible and can be checked off once per week.
- The checkboxes reset themselves Sunday night without manual work.
- The habits cannot be accidentally deleted.
- Not for: one-off tasks (those stay in the day sections of the Weekly Plan) or tracker tasks (Lead AI Engineer Tracker).

## Scope of work
- Create inline database "Weekly Habits" on the Weekly Plan page (https://app.notion.com/p/Weekly-Plan-1f483abe601d806690aff10c473147de).
- Properties: Name (title), Done this week (checkbox).
- Three rows: Worship, Reading Scripture, Career Reading.
- Add a database automation: every week, Sunday, 11:00 pm (assumed), set "Done this week" to unchecked on all rows.
- Remove the interim "Every week" to-do block and the "Sunday night: uncheck the Every week items" reminder from the Weekly Plan once the automation works.
- Protect against deletion as far as Notion allows (see Risks).

## Out of scope
- Per-day tracking, streaks, history or statistics of past weeks.
- Reminders or notifications.
- Any change to the tracker, Study Notes or Portfolio Hub.
- Habits beyond the three named.

## Acceptance criteria
- [ ] AC1: Given the Weekly Plan page, when opened, then a Weekly Habits database shows exactly three rows: Worship, Reading Scripture, Career Reading.
- [ ] AC2: Given a row, when "Done this week" is ticked, then it stays ticked until the next reset.
- [ ] AC3: Given all or some rows ticked, when the Sunday-night automation runs, then every row shows unchecked.
- [ ] AC4: Given the page after the automation is live, when viewed, then the interim "Every week" to-do block and the Sunday reset reminder are gone.
- [ ] AC5: Given the protection step, when DJ tries to delete a habit row by accident, then it is blocked or easy to undo (best effort, see Risks).

**Example:** Sunday 10:50 pm: Worship and Reading Scripture ticked, Career Reading not. Sunday 11:01 pm: all three unticked.

## AI roles and agents
n/a: DJ completes this by hand in Notion. Claude may help on request (create the database and rows with the Notion tools); automations cannot be created through the tools Claude has, so the automation step is always manual.

## Implementation plan
1. Create the Weekly Habits inline database on the Weekly Plan page, with the Done this week checkbox. Owner: DJ or Claude. Default: one check per week, not per day.
2. Add the three rows. Owner: DJ or Claude.
3. In Notion: open the database, lightning-bolt menu, New automation. Trigger: recurring, weekly, Sunday, 11:00 pm (assumed; pick the time DJ wants). Action: edit property, set "Done this week" to unchecked, for all rows. Owner: DJ (manual, not available through the tools).
4. Check the plan covers automations: they likely need a paid Notion plan. If not available, fall back to the manual Sunday reminder and drop AC3.
5. Remove the interim "Every week" block and the Sunday reminder from the Weekly Plan.
6. Add deletion protection: lock the database (page menu, Lock database) so structure and views cannot be changed. Test whether rows can still be deleted; if yes, note it and rely on Notion trash/undo.

## Build status (2026-11-12)
- [x] Steps 1-2 done by Claude: database "Weekly Habits" (https://app.notion.com/p/6edbdbf67aa6410399eb851b211d0cc8) with rows Worship, Reading Scripture, Career Reading, all unticked.
- [ ] Placement: the database was created as a full-page database link at the BOTTOM of the Weekly Plan, not inline at the top. Drag it up, or ask Claude to try moving it. Not yet verified in Notion.
- [ ] Step 3 (automation): open Weekly Habits, lightning-bolt icon (top right), New automation. Trigger: recurring, weekly, Sunday, 11:00 pm. Action: Edit property, "Done this week" unchecked, all pages. If the lightning bolt is missing, the plan may not include automations: keep the manual reminder, drop AC3.
- [ ] Steps 4-6 and the smoke tests are still to do. Keep the interim "Every week" block and Sunday reminder on the Weekly Plan until the automation works.

## Test strategy
- **Functional:** manual checks in Notion only.
- Mapping: AC1 → smoke step 1, AC2 → step 2, AC3 → steps 3-4, AC4 → step 5, AC5 → step 6.

## Smoke test steps
1. Open the Weekly Plan. Expect: Weekly Habits shows three rows, all unticked.
2. Tick Worship. Reload. Expect: still ticked.
3. In the automation settings, run the automation once if Notion offers a manual run; otherwise set it to the next few minutes temporarily. Expect: all rows unticked.
4. Restore the automation to Sunday 11:00 pm. Expect: automation shows enabled with the correct schedule.
5. Scroll the Weekly Plan. Expect: no old "Every week" block, no "Sunday night: uncheck" reminder.
6. Try to delete a row. Expect: blocked, or recoverable from trash.

## Guardrails
- Change only the Weekly Plan page and the new Weekly Habits database. Do not touch DJ's other items on the page (Mon-Sun to-dos, personal items).
- Do not delete DJ's existing content without confirming.
- Three-strike cap: if the same step fails twice, stop and ask.
- Automations and locks are outward-facing config: confirm before enabling.

## Risks and open items
- Database automations may need a paid Notion plan. Mitigation: check first (step 4); fall back to manual reset.
- Notion may not stop single rows being deleted when the database is locked. Mitigation: trash/undo; accept best-effort.
- Time and timezone of the reset: assumed Sunday 11:00 pm in DJ's local timezone. Confirm.
- Interim state: the Weekly Plan already holds an "Every week" block with three to-dos (Worship, Reading Scripture, Career Reading) and a Sunday reminder. Keep them until the automation works.

## Approval
- [x] Approved by DJ on 2026-11-12 (assumptions confirmed, told Claude to build)
