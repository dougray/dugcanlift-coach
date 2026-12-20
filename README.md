# LIFT Coach

A dashboard for trainers whose clients use LIFT. Clients send their training and
eating from the app; this collates it into a roster you can read on a Monday
morning and tell at a glance who has gone quiet.

There is no server, no account, and no sign-up — for you or for them.

**Live at [dugcanlift.com/coach](https://www.dugcanlift.com/coach/).** Free, and
licensed [Apache 2.0](LICENSE).

## How a log gets here

```
client's phone            their email app            your inbox              here
  "Send to Coach"  ──▶  opens pre-filled  ──▶  "LIFT log from …"  ──▶  tap the button
```

The log rides inside the link, in the fragment after the `#`. Browsers never
transmit a fragment to the server, so although this page is served from GitHub
Pages, the training data itself goes phone → mail provider → your browser and
dugcanlift.com never sees it. What lands here stays in this browser's
`localStorage`, on this device.

That also means: **clearing site data deletes your roster.** Connect → *Save a
backup file* exists for exactly that reason.

The wire format is [SHARE-FORMAT.md](coach/SHARE-FORMAT.md), shared by all four
LIFT clients. Change it in one and you change it in four. The backup file the
apps write is a different thing again — that one is
[BACKUP-FORMAT.md](coach/BACKUP-FORMAT.md), and plans going the other way are
[PLAN-FORMAT.md](coach/PLAN-FORMAT.md).

## What it shows

**Roster** — everyone you coach, quietest first, with sessions, sets, volume
against last week, average calories against target, and how often protein
landed. Anyone silent for a week floats to the top with a banner.

**Client** — week-by-week table, training volume, calories and protein against
goal, bodyweight trend, per-lift estimated 1RM progression, **Booked** — the
week you sent against the week they logged — and every session expandable down
to the individual set.

Booked counts and never grades. It says a day was booked and whether one was
logged, puts the sets you asked for above the sets that came back, and stops:
no score, no percentage, no colour on an absence, nothing carried across weeks
and nothing comparing one client to another. The words are *not logged*, never
"missed" — a client may have trained and not sent, been ill, or been told to
rest, and Coach cannot tell those apart. A day past the end of the window they
sent reads *outside the log they sent* instead, so the first is never claimed
wrongly. It needs a plan sent from this device after the feature shipped; plans
sent before it cannot be reconstructed and are simply absent.

**Tape measurements** sit beside bodyweight when a client's link carries any
(SHARE-FORMAT.md `tm`): one line per site, in the kit's site order, the latest
reading and the earliest one beside it -- "Waist 32.5 in · Nov 28 (33.5 in ·
Oct 3)" -- in inches for a pound reader and centimeters for a kilogram one.
Shown, never graded: no color, no arrow, no "lost", no roster column. The
sites are `tape.js`, checked against dugcanlift-kit's
`coach/fixtures/tape-sites.json` (pinned by its `.sha256`). A day stores its
tape under the backup's site names, in inches, so a backup carries it as it is.

**Connect** — the invite to send a client, backup/restore, and *Show effort
as RIR*: every RPE on screen (a client's logged sets, Booked, the workout
cards, the printout, the template editor's field) reads as reps in reserve,
`10 − RPE`, and a typed RIR is stored as RPE, so nothing stored or sent
changes. Off by default. The rule is `effort.js`, a port of dugcanlift-kit's
`data/effort-reference.mjs`, checked against the kit's
`coach/fixtures/effort-cases.json`; change it in every build or in none.

**Cook** — recipes you write, a week built for one client, the shopping
list that falls out of it, and the Road Food items you are happy with for that
client — picks that ride in the same link and sit at the top of their list on
the road. Sends as a link the same way a log arrives, in the
opposite direction: the plan rides in the fragment, so dugcanlift.com never
sees it either. A plan is addressed to one client and their app refuses one
meant for someone else.

**Dough** is a calculator in baker's percentages for pizza and bread: pick a
style, how many pieces and how heavy, the yeast and how long it ferments, and
it gives the flour, water, salt and yeast. *Save as recipe* makes an ordinary
recipe of it. The rules and words are the kit's (`dough.js`, checked against
dugcanlift-kit's shared fixtures in `coach/fixtures/`); change them in every
Cook build or in none. A recipe card also has *Share* and *Print*, which give
the recipe as plain text, and the recipe list has a search field.

The **shopping list** is one client's: the lines their planned week needs, plus
whatever you add — typed, or from a recipe card's *Add ingredients to the list*
at the servings you choose. Any line can carry a note and a tick; *Clear ticks*
unticks that client's list and removes the ticked items you added. *Share* and
*Print* give it as plain text, notes and ticks included. Added items and notes
stay on this device and travel in backups (`shopping.js`,
[BACKUP-FORMAT.md](coach/BACKUP-FORMAT.md)); they never ride in a plan link.

**Day totals.** Under each day in Cook → *Plan* sit two lines: "1640 of 1748
kcal" and "Protein 120 of 160 g · Carbs 150 of 167 g · Fat 55 of 49 g". Each
meal's figures are its recipe's *current* per-serving nutrition times its
servings, looked up by `recipeId` exactly as the plan link reads them, so the
day matches what the client is sent; a meal whose recipe is gone, or whose
macros were never entered (all zeros), has no nutrition and is never counted
as zero -- the first line ends "· from 3 of 4 meals" instead, and a day with no
such meal shows nothing. The goal is the selected client's own, from their
link; a client who sent none, or a 0-calorie one, gets totals only ("1640
kcal"). Measured against, never graded: no color, no bar, no "over". Sums are
rounded once, last, half away from zero (`dough.js`'s `roundText`), with no
grouping. The rule is `plan-day-totals.js`, a port of dugcanlift-kit's
`data/plan-day-totals-reference.mjs`, checked against the kit's
`coach/fixtures/plan-day-totals-cases.json` (pinned by its `.sha256`); change
it in all six builds or in none. Nothing new is stored and the plan link is
byte for byte what it was. Spec: LIFT superproject
`docs/superpowers/specs/2026-11-30-plan-day-totals-design.md`.

**By aisle.** The list is grouped under ten aisle headings (Produce, Meat &
seafood, Dairy & eggs, Bakery, Frozen, Canned & jarred, Pantry, Spices, Drinks,
Other) unless *Group by aisle* is switched off, a setting of this browser
(`coach.shoppingByAisle`) and never in a backup. *Share* and *Print* follow the
switch. The matcher and its keyword table are dugcanlift-kit's
`cook/web/aisles.js` (tag 1.21.0), copied byte for byte into `coach/cook/` with the kit's
`cook-files.sha256`, and checked against the kit's 413 hand-written cases
(`coach/fixtures/aisles-cases.json` + `.sha256`). A line is matched on its
parsed item name only; a can or jar unit makes it Canned & jarred; a line
nothing parsed is Other. An added line is read the way the kit's README says
(the whole text, or the "Name, amounts" shape *Add ingredients* writes).
Nothing about an aisle is stored, and grouping changes no tick, amount or note.
"Other is fine, a wrong aisle is not."

**Cook mode.** *Cook* on a recipe card shows it one step at a time in large
type: *Back* and *Next* (or the arrow keys, or a sideways swipe), *Ingredients*
with a servings stepper that scales the list (never the numbers in a step), and
*Done* or Escape. The screen is kept on while it is open, with the Screen Wake
Lock API (`screen-hold.js`, Coach web's one owner of it), and let go on close
and when the page is hidden. The rules are the kit's `cook/web/cook-mode.js`.

**Tags.** A recipe can carry tags ("dinner", "meal prep"): the editor's *Tags*
field, and a chip row over the recipe list that filters it together with the
search. The rules (trimmed, the case first typed, one tag ignoring case, the
chips most used first) are the kit's `cook/web/tags.js`; `recipe-tags.js` is
Coach's storage and restore. A recipe's `tags` is in the backup
([BACKUP-FORMAT.md](coach/BACKUP-FORMAT.md)), unioned on restore, and never in
a plan link.

**Cook week tools.** Four small tools, the same in all six Cook builds (spec:
LIFT superproject
`docs/superpowers/specs/2026-12-02-cook-fill-week-drag-collections-duplicate-design.md`).
None of them changes the plan link, the backup or the format documents: a
moved, filled or duplicated thing is an ordinary one.

- *Fill this week* on Cook → *Plan* picks from the coach's recipes toward the
  plan client's **own** goal, the one day totals read against, in one plain
  greedy pass (dugcanlift-kit's `cook/web/fill-week.js`, tag 1.22.0, checked
  against the kit's `coach/fixtures/fill-week-cases.json`). It fills only empty meals, uses
  a recipe at most once a day and twice a week, keeps a recipe tagged
  breakfast, lunch, dinner or snack to that meal, and never uses a recipe
  without macros. A review shows each day's lines as they would read, and every
  suggestion can be re-served, changed or removed; nothing is booked until *Add
  N meals to the plan*, and nothing is sent. It ranks recipes, never the client:
  no score, no percentage, no color. A client who sent no goal gets the button
  off, with their name in the line under it. The meals to fill are a setting of
  this browser (`coach.fillWeekSlots`), never in a backup. Coach's side is
  `fill-week-plan.js`.
- *Move* on every planned meal (`plan-move.js`) moves it to another shown day
  or meal; so does dragging it onto a slot, which carries only its id under the
  private type `application/x-dugcanlift-meal`. Only the day and meal change,
  a meal dropped on a full slot goes beside what is there, and a screen reader
  hears "Moved Turkey chili to Tuesday, dinner."
- *Add all to the list*, under a selected tag chip (a collection is a tag),
  puts every recipe the list shows onto one client's shopping list in one
  aggregate, as added items (`add-all.js`).
- *Duplicate* on a recipe card and a workout card makes a copy named by the
  kit's `cook/web/copy-name.js` (tag 1.22.0; "Turkey chili copy", "Turkey chili copy 2";
  checked against `coach/fixtures/copy-name-cases.json`), with every field
  copied deep and a new id, and opens it in its editor (`duplicate.js`). A
  workout's sides, supersets and drop sets come with it; its scheduled days,
  and a recipe's planned meals and list lines, stay with the original.

**Import from a photo.** Cook → *Import from a photo* takes up to four
pictures from the device's picker (no camera button), reads them in this
browser and puts the text in the *Paste a recipe* box, in the order picked,
exactly as a paste would: the coach checks it, taps *Read it*, and saves. The
reader is Tesseract.js 7.0.0 with the English data, vendored in `coach/ocr/`
from dugcanlift-kit's `ocr/web/` at tag 1.21.0 (with `photo-text.js`, the kit's loader and
join rule), byte for byte and pinned by the kit's `ocr-files.sha256`; never a
CDN and never npm. Nothing is fetched until a picture is picked, and then only
from `/coach/ocr/`: the library, the worker, one of the three LSTM cores (the
browser's best: relaxed SIMD, SIMD, or plain) and the data, about 6 MB, kept by
the service worker in `coach-ocr-assets-c58b46a4` so a later read works
offline. Only `photo-text.js` is in the install bundle. The picture is never
stored, backed up or sent. `photo-import.test.mjs` pins the bytes, the
same-origin paths and the five vendored scripts that alone may name a CDN.

In the shopping list's text, unparsed text that only repeats the line's own
name (trimmed, any case) is left out, and an added item follows the same rule:
"1 tbsp olive oil" plus a bare "olive oil" reads "olive oil, 1 tbsp" on the
list, in Share and Print, and when added (kit 1.19.1).

A recipe gets into Cook four ways: written by hand, copied from the bundled
catalogue, pasted as text, or sent from a recipe website with the **Send to
Coach** bookmarklet (Cook → *Send recipes from your browser*). See "Recipe
links" below.

**Train** — workout templates, and the client's week they are booked into.
*Print or save as PDF* under the send buttons prints that week for a client
who wants it on paper: the booked days, each workout, and each exercise read
as its card reads it, through the browser's own print dialog, which offers
Save as PDF. The lines are Coach iPhone's and Coach Android's, in their order
(`printout.js`); change them in all three or in none. Printing records
nothing — a printout is not a plan the client's app received.

## Setting a client up

Once, per client. Connect → fill in your name and the address logs should come
to → *Copy invite*. They put your address into LIFT's Coach card, and from then
on it is one tap on their end.

A client who reinstalls LIFT gets a new id and arrives as a second person in the
roster. Remove the stale one; the history you already have from them stays.

## Layout

The app lives in `coach/`, not at the repo root. That is deliberate: `sw.js`,
`manifest.webmanifest` and the shell list all use absolute `/coach/…` paths, and
the app is served from a `/coach/` subpath in production. Keeping the same
subpath here means local development and production resolve identically, and
deploying is a straight directory copy with nothing rewritten.

## Running it locally

Static files, no build. Serve the repo root:

```bash
python3 -m http.server 4173
```

Then open `http://localhost:4173/coach/`. The service worker caches the shell,
so bump `CACHE` in `sw.js` whenever a shell file changes or browsers keep
serving the old one.

## Deployment

This repo is the source of truth. The files are served at
`https://www.dugcanlift.com/coach/` by copying `coach/` into the
`dugcanlift-site` repo, which GitHub Pages builds.

```bash
./deploy.sh --dry-run    # see what would change
./deploy.sh              # copy, test, commit, push
```

Before committing it runs what the site's CI runs: it fetches the food database,
then the LIFT and Coach tests in the site copy. If anything fails, nothing is
committed or pushed and the site's `coach/` is put back. It needs `node`.

If the push itself fails, the commit stays in the site copy. Run `./deploy.sh`
again and it tests and pushes it.

It runs from your machine over SSH with the same key every other push to the
site has used. There is no CI job and no token stored on GitHub — one less
credential to rotate, and one less thing to go quiet when it expires.

It expects the site checked out at `~/Projects/dugcanlift-site`; set
`SITE_REPO` if it lives elsewhere. It refuses to run if the site's `coach/` has
uncommitted changes, because the copy deletes.

**That URL cannot move.** Three things are pinned to it:

- `CoachShare.coachURL` is compiled into shipped LIFT builds on both platforms,
  so every share link already in someone's inbox points at it.
- The PWA's `scope` and `start_url` are `/coach/`, and installed copies are
  installed against that origin.
- A coach's entire roster lives in `localStorage` for the origin
  `www.dugcanlift.com`. Serving from a different origin does not migrate it —
  it is simply gone, and every coach would have to restore from a backup file
  they may not have made.

Moving the source here changes nothing a user can see. That is the point.

## Contributing

The wire format is the sharp edge: `SHARE-FORMAT.md` is implemented by four
clients, and all of them must emit identical bytes. Change it in one and you
change it in four — bump the version, update the spec, and ship the clients
together.

The ingredient parser (`coach/parser.js`) is the other one. It exists four
times -- here, LIFT web's `app.js`, and the iOS and Android kits -- and all four
must read the same line the same way. `coach/fixtures/ingredient-lines.json` is
`dugcanlift-kit/data/ingredient-lines.json`, the case table every one of them
is tested against, written by hand from the rules in that repo's
`data/README.md`; `parser.test.mjs` runs it and checks the copy against
`ingredient-lines.sha256`. Change a rule there first, then all four parsers, and
copy both files over together. Never edit them here, and never regenerate them
from this parser.

## Bundled data

Five datasets ship with the app and are read offline, so the lookups work in
a kitchen or a gym with no signal.

| File | Rows | Size | Source |
|---|---|---|---|
| `coach/exercises.json` | 873 | 31 KB | [free-exercise-db](https://github.com/yuhonas/free-exercise-db), public domain |
| `coach/foods.json` | 7,793 | 718 KB (166 KB gzipped) | USDA FoodData Central, SR Legacy — public domain |
| `coach/road-food.json` | 13 chains, 22 snacks | 55 KB | `dugcanlift-kit/data/road-food.json`, curated by hand |
| `coach/recipes.json` | 622 recipes | 1.0 MB (200 KB gzipped) | `dugcanlift-kit/data/recipes.json`, exported from the kit's `recipes.db` |
| `coach/bookmarklets.json` | 4 bookmarklets | 5 KB | `dugcanlift-kit/bookmarklet/bookmarklets.json`, built from `send-recipe.js` |
| `coach/ocr/` | Tesseract.js 7.0.0, 3 cores, `eng` | 13.8 MB in the folder, ~6 MB on first use | `dugcanlift-kit/ocr/web/`, tag 1.21.0 (Apache-2.0); fetched only when a photo is picked |

`road-food.json` is a verbatim copy of `dugcanlift-kit/data/road-food.json`,
the file LIFT bundles too — item ids are the contract road picks travel on, so
the two copies must not drift. Edit it in the kit and copy it here; never here
alone. It is fetched the first time the Road section is opened and cached from
then on, which means a new copy needs a `CACHE` bump in `sw.js`.

That used to be prose and nothing more. `road-food.sha256` is the kit's
checksum of those bytes, copied across with the JSON, and `road-picks.test.mjs`
hashes the file and asserts it matches — the tests either side of it check what
the data *means*, and pass perfectly well on a copy several chains behind, so
nothing else here would ever report one.

**When that test fails**, copy `road-food.json` *and* `road-food.sha256` from
`dugcanlift-kit/data/` over together, and bump `CACHE` in `sw.js`. Never edit
either file here, and never re-write the checksum by hand to make the test pass:
the kit writes it with `node data/validate-road-food.mjs --write-checksum`, and
the other four app repos pin the same one, so a hand-written hash only moves the
failure somewhere further away.

A chain in that file carries two dates: `checkedOn`, the day a person read its
chart, and the optional `publishedOn`, the date the document states about
itself (`"2021-03-29"`, or `"2022-11"` where the chart names only a month).
Cook → Road says both on the chain's card, as Coach iPhone does: "Published Nov
2022 · checked Sep 20, 2026", in the reader's locale, a month-only date printed
only to the month, and a value that is neither shape left out with its clause
(never "Invalid Date"). A chain with no `publishedOn` reads "Checked …" alone.
Coach does not warn — LIFT warns from `publishedOn`, and no Coach build says
anything about staleness — so the line gains a clause in all three Coach builds
or in none. A copy that lost the field here would be a copy that had drifted;
`road-picks.test.mjs` pins the field and `CoachRoadPicks.dateLine`.

The client page's charts put a few dates under each line ("Oct 4 · Oct 13 ·
Oct 22 · Oct 31"), chosen by `chart-dates.js`: each label under its own point,
from the local day key, in the reader's locale, with the year only when the
chart crosses one, and fewer labels rather than overlapping ones on a narrow
screen. `chart-dates.test.mjs` pins it. Bodyweight and estimated 1RM are fitted
to their values rather than drawn from zero; volume and calories start at zero,
because half as much has to look like half as much.

`foods.json` is deliberately **not** in the service worker's install bundle;
718 KB is not something to spend before someone has asked for it. It is cached
the first time it is actually used, which is what makes the lookup work offline
without making every install pay for it.

Both are derived files. `foods.json` is a verbatim copy of `lift/foods.json` in
the dugcanlift-site repo, which is its source of truth: it is built there by
`scripts/build_foods_json.py` (per 100 g: the five macros, then saturated fat,
sugar and sodium, null where USDA has no value). Rebuild it there and copy it
here; the generator is deliberately not duplicated in this repo. The row shape
is documented at the top of `foods.js`. For the exercises, take the upstream
database and keep only what `exercises.json` carries.

A pasted or typed recipe is costed against USDA, and anything that cannot be
weighed is reported as uncosted rather than guessed at.

`recipes.json` is the starter catalogue Cook → *From the catalogue* browses,
the same 622 recipes Coach iPhone reads out of `recipes.db`, and a port of that
screen (`recipe-catalogue.js`). It is a verbatim copy of
`dugcanlift-kit/data/recipes.json`, which the kit's
`Tools/export_recipes_json.py` derives from the database, pinned by
`recipes.sha256` exactly as `road-food.json` is: `recipe-catalogue.test.mjs`
hashes the bytes. Copy both files together, bump `CACHE`, never edit either
here and never write the checksum by hand. Like `foods.json` it is not in the
install bundle: it is fetched from this origin the first time the catalogue is
opened and cached from then on.

Nothing in it is re-costed here; its build already priced what converts to a
weight and says in `nutritionNote` what it could not. A recipe whose source
states no yield has a null `servings` and whole-dish totals, and the coach picks
how many it serves on Add. Every recipe carries its own `license` and
`attribution` (CC BY-SA 4.0 or public domain), shown with it, and kept on the
library copy as `sourceAuthor`. **Attribution does not travel on the plan
wire** — PLAN-FORMAT has no field for it — so a CC BY-SA recipe sent to a
client arrives uncredited. That is the iPhone's open question too, and it needs
a wire-format decision across all the clients, not a patch here.

## Recipe links

The **Send to Coach** bookmarklet reads a recipe page the coach already has
open and comes here with the page's address and the raw text of its
schema.org JSON-LD blocks in the fragment:

```
https://www.dugcanlift.com/coach/#r1<base64url(deflate-raw(JSON))>
JSON = {"v":1,"url":"<page address>","jsonld":["<block text>", ...]}
```

Coach never requests the page, and the fragment never reaches a server. The
format, the bookmarklet's source and the reference decoder are
`dugcanlift-kit/bookmarklet/`; its README's "Rules every build follows" bind
this app too. `recipe-link.js` is the port of the decoder, with the same
refusals, and `recipe-link.test.mjs` checks it against the kit's fixture pair
(`coach/fixtures/recipe-link.txt` and `recipe-link-expected.json`, written by
the bookmarklet itself; never regenerate them here).

A log link's fragment opens with its version number (`1z`, `1u`) and a recipe
link's with `r1`, and `consumeAny` in `app.js` routes on that before either
decoder runs. Like a log link, a recipe link is stripped from the address with
`history.replaceState` as soon as it is read. The blocks go to
`recipeFromJsonLdPayload` in `recipe-import.js`, unchanged (LIFT web copies
that file whole), and the recipe opens in the recipe form for the coach to
check: servings only from the page's own yield, the page's nutrition kept
and marked an estimate, the page address kept as the recipe's `sourceUrl`.
Nothing is saved until Save. A link that cannot be read, or a page with no
recipe in it, says so and fills nothing.

`bookmarklets.json` and `bookmarklets.sha256` are verbatim copies of the
kit's, pinned the way `recipes.json` is: `recipe-link.test.mjs` hashes the
bytes. Copy both together, bump `CACHE`, and never edit either here. Cook →
*Send recipes from your browser* shows its `coachWeb` entry, to drag to a
bookmarks bar or copy into a phone bookmark. It is small enough to sit in the
service worker's install bundle.

## Street maps

A client's last route is drawn over streets once the coach has downloaded the
area around it: **Download streets for this route**, under the route, or
Connect → *Maps* to update or delete what is saved. The module is
dugcanlift-kit's `map/` folder (tag 1.18.1), shared with LIFT web, copied byte for byte into
`coach/map/` (`map.js`, MapLibre GL JS 5.24.0, the two styles, the Noto Sans
glyph ranges, `tile-size-sample.json` and the licenses). `coach/map/map-files.sha256` is the kit's
manifest, and `map.test.mjs` hashes every file against it. When the kit
changes, copy its `map/` folder over with the new manifest and bump `CACHE`;
never edit a file in `coach/map/`, and never rewrite a manifest line by hand.

The one request to a map server is a download the coach starts, from `map.js`
to OpenFreeMap, and the sheet says so first. It tells OpenFreeMap the tile
coordinates of the area around the client's route, so roughly where the client
runs, and the coach's IP address. Nothing goes to the developer. Looking at a map asks for nothing
but this app's own files: tiles come out of Cache Storage (`coach-map-tiles`),
which the service worker keeps across updates. The 1 MB MapLibre script is not
in the page or the install bundle; `app.js` loads it the first time a downloaded
area could be shown, and the service worker keeps it. Only `map.js` may name the
tile server, and only the pinned `maplibre-gl.js` (by hash) may contain `fetch(`
or `XMLHttpRequest`; `map.test.mjs` checks both.

## License

[Apache License 2.0](LICENSE), with an explicit patent grant. Recipes keep their
own license and attribution (see [NOTICE](NOTICE)).

Same license as the LIFT apps
([iOS](https://github.com/dougray/dugcanlift-lift-ios),
[Android](https://github.com/dougray/dugcanlift-lift)).

## Browser support

Decoding a link needs `DecompressionStream`, which means Safari 16.4+, Chrome
103+, or anything newer. Older browsers get a clear message rather than a blank
screen. Senders that lack `CompressionStream` fall back to uncompressed links,
which this reads too.
