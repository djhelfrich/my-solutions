---
session_hash: "04809855"
title: "Meal prep: recipe links and image"
author: DJ
scribe: Karl
created: 2027-01-02
completion_date:
story_points: 5
status: approved
---

# Meal prep: recipe links and image

## Summary
Each recipe can carry a YouTube link, a web link, an Instagram link and one picture, to follow the tutorial on meal prep day.

## User requirements
1. "add extra fields to recipes, youtube-link, web-link, image, instgram-link this will help for meal prep day as user can then view the recipe tutorail to spend the preperation"
2. Image: "both" (upload from the device, or paste a web address).

## Scope of work
1. Add and edit recipe form: three link fields, an image upload and an image address field, and "Remove image".
2. Recipe page: picture at the top; "YouTube", "Web page" and "Instagram" buttons that open in a new tab. Nothing shown for an empty field.
3. One picture per recipe. An uploaded file wins over an address entered in the same save.
4. Uploads: JPG, PNG, WebP or GIF, up to 5 MB, kept in an `uploads` folder beside the database, not in git.
5. Links must start with http:// or https://.

## Out of scope
1. Videos played inside the app.
2. Fetching a title or picture from a link.
3. Pictures in the recipe list and favorites.
4. Prep Day page (step 3).

## Acceptance criteria
1. AC1: The three links save, show as buttons, and can be cleared.
2. AC2: Any other kind of address is refused and nothing is saved.
3. AC3: An uploaded picture shows on the recipe page after a restart.
4. AC4: A wrong file type or a file over 5 MB is refused with a message.
5. AC5: A picture address shows the picture; "Remove image" clears either kind.
6. AC6: Existing recipes are unchanged.

## AI roles and agents
Claude only, inline.

## Implementation plan
1. `db.ts` (new columns, added only), `validate.ts` (link and file checks), `server.ts` (form, recipe page, serving uploads), `.gitignore`, README, tests.

## Test strategy
`bun test` on in-memory databases and a temporary uploads folder.

## Smoke test steps
1. Smoke script copy: add each link, upload a photo, then try an address instead.

## Guardrails
1. Stop the server and back up `meal-prep.db` before the build starts.
2. The file type is checked from the file's contents; stored names are made by the app.
3. DJ runs commands unless DJ says otherwise.

## Risks and open items
1. A picture linked by address disappears if that site removes it.
2. Backups of the database do not include the `uploads` folder.

## Amendment 1 (approved)
"Rename dont sho if blank but can be added with edit form" (DJ, 2027-01-02): "Method" is called "Instructions"; the recipe page leaves the section out when there are none; the edit form still has the field.

## Amendment 2 (approved)
Requirement: "Add image thumbnail if there is one and show yout icon small if there is a video link to yt and web link icon if there is a web site link". About 2 points. Replaces out-of-scope item 3 for the recipe list only (not favorites).

1. Recipe list: a small square picture left of the name when the recipe has one; no placeholder otherwise.
2. A small YouTube icon after the name when there is a YouTube link, and a small globe icon when there is a web link. Each opens in a new tab and has a spoken label. Drawn in the page, no outside files.
3. An Instagram icon too, and all icons sit in the lower right corner of the entry (DJ, 2027-01-02: "We add instagran icon as well but let put them in the lower right corner"). Icons are 28px in a 48px tap square, spaced apart (DJ, 2027-01-02).
4. AC7: a recipe with none of these looks as it does now; each of the three shows only when set, on wide screens and upright phones.

## Approval
- [x] DJ, 2027-01-02 ("1 approve")
- [x] Amendment 2: DJ, 2027-01-02 ("1 approve")
