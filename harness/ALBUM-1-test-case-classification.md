# ALBUM-1 — classification of the 35 deleted/changed test files

PR #212 (feat/album-1), written for review round 1 of the
feat (verdict 8120412121, items 3 and 20). Every test
case that stood in the files the feat deleted or
changed is classified here — nothing was dropped
silently. The count is 35 against main `82c5530`:
9 deleted + 26 changed. (The header said 12 until
verdict 8222260268, blocker 4: 12 was the count of
files carrying deleted-surface cases; the five
Menu-entry host-port files — menu_screen_test,
privacy_policy_test, settings_screen_test,
store_screen_test, text_scale_test — were changed by
this PR from its first rounds and are classified in
their own section below, and the remaining changed
files stand in the round sections that record them.
test/features/completion/completion_masterpiece_test.dart
joined the count on verdict 8213672357: it is changed,
not deleted, and two of its cases lost a Shelf half.)
Classes:

- **RESTORED-AS-IS** — the case stands again, unchanged
  in substance.
- **RESTORED-ADAPTED** — the case stands again on the
  new surface (Home / the wall), same assertion intent.
- **SUPERSEDED-BY-ALB** — the subject moved to the
  gallery wall; the named ALB-T1 case pins it there.
- **REMOVED-WITH-SURFACE** — the case pinned a surface
  ALBUM-1 deletes (the Shelf, the Desk, the folios,
  PuzzleSelect, ThemeSelect). Where the underlying
  behaviour still exists, the covering case is named.
- **NOT-REPLACED** — the surface is gone AND the
  behaviour the case pinned is not pinned anywhere on
  the new surfaces: a named gap, carried in the
  still-missing list of the round that records it,
  not a replacement.
- **GOLDEN-RETIRED** — a golden of a deleted surface;
  dark-mode coverage continues in the adapted
  UI2-T5 cases.

## test/features/puzzle_select/masterpiece_card_test.dart (deleted)

| Case | Class | Replacement / note |
| --- | --- | --- |
| WID-MP-01 masterpiece pill + semantics | SUPERSEDED-BY-ALB | ALB-T1-05/06. The pill itself is gone by the decision (gold border, no pill, both states); the semantics live on the wall tile — the solved-Masterpiece label ('Puzzle 24, <title>, masterpiece, solved') is pinned by the ALB-T1-06 T8 case added on verdict 8222260268. |
| WID-MP-02 ordinary cards: no pill, no suffix | SUPERSEDED-BY-ALB | ALB-T1-06 (wall tiles carry no forbidden furniture). |
| GLD-MP-01 golden: puzzle select with masterpiece | GOLDEN-RETIRED | Dark coverage: UI2-T5-04 adapted (`gallery_wall_masterpiece_dark.png`). |

## test/features/puzzle_select/masterpiece_gold_test.dart (deleted)

| Case | Class | Replacement / note |
| --- | --- | --- |
| UI31-T1-05 gold before play | SUPERSEDED-BY-ALB | ALB-T1-05, incl. the pixel half in gallery_wall_pixel_test.dart. |
| UI31-T1-06 ordinary tiles keep the UI-4 treatment | SUPERSEDED-BY-ALB | ALB-T1-06 / ALB-T1-01. |
| UI31-T1-07 solved masterpiece gold seal | SUPERSEDED-BY-ALB | ALB-T1-05 (solved masterpiece: painting + name + gold border + fox mark). |

## test/features/puzzle_select/puzzle_select_test.dart (deleted)

| Case | Class | Replacement / note |
| --- | --- | --- |
| WID-PS-01 cards, progress line, semantics | SUPERSEDED-BY-ALB | ALB-T1-15 (the counts) + ALB-T1-13 (tile semantics). |
| WID-PS-02 tap open/locked reports the asset | SUPERSEDED-BY-ALB | ALB-T1-10 (wall taps; locked goes to the store path). |
| WID-PS-03 badges: lock / check | SUPERSEDED-BY-ALB | ALB-T1-06 + ALB-T1-13. |
| WID-PS-04 accessibility guidelines at 200% text | NOT-REPLACED | The case ran the platform accessibility guideline (meetsGuideline) over PuzzleSelect at 200% text. ALB-T1-19 pins the wall's LAYOUT at the section 4 surfaces + 200% text, but no case runs a guideline check over the WALL, or over Home with a painting standing (hero + panel): the guideline half is a named gap, scoped so on verdict 8222260268, blocker 3 — Home's chrome is NOT part of the gap (the menu entry and the settings/store/privacy surfaces carry their own guideline cases: WID-ST-13, WID-PP-05, UI2-T3-09, MENU-T1-46, in the host-port section below). The gap stands in the still-missing list of the verdict 8222260268 round section below. |
| WID-PS-05 refresh signal reloads the cards | REMOVED-WITH-SURFACE | The select screen's refresh seam is gone; the wall reloads on route return (ALB-T1-18 flows). |
| WID-PS-06 empty list renders the zero line | SUPERSEDED-BY-ALB | ALB-T1-15 (an untouched theme reads 0 of 25 from data). |
| GLD-PS-01 golden: unowned | GOLDEN-RETIRED | UI2-T5-03 adapted (`gallery_wall_unowned_dark.png`). |
| GLD-PS-02 golden: owned | GOLDEN-RETIRED | UI2-T5-02 adapted (`gallery_wall_owned_dark.png`). |

## test/features/theme_select/shelf_continue_test.dart (deleted)

Restored as test/features/home/home_continue_test.dart.

| Case | Class | Replacement / note |
| --- | --- | --- |
| UI4-T1-01 continue target logic | RESTORED-AS-IS | Unit case, computeContinueCard unchanged. |
| UI4-T1-02 access filter | RESTORED-AS-IS | Unit case. |
| UI4-T1-03 card edges | RESTORED-ADAPTED | Widget half on HomeScreen (was the Shelf). |
| UI4-T1-04 one tap from the app root | RESTORED-ADAPTED | MyApp → Continue → JigsawPlayScreen directly (no dialog, no mode select). |
| UI4-T1-05 Continue card anatomy | REMOVED-WITH-SURFACE (anatomy) + NOT-REPLACED (the merged semantics node) | Shelf card anatomy; the Home card's content is pinned by UI4-T1-03 (adapted) and the shell cases. One limb does not carry: the case pinned EXACTLY ONE merged semantics node carrying the Shelf card's settled TalkBack label; Home's card exposes its lines as separate nodes and no case pins a merged node for it — that half is NOT-REPLACED (the still-missing list in the verdict 8222260268 round section below). Split on verdict 8222260268, blocker 2. |
| UI4-T1-06 (unit half) D4 inputs | RESTORED-AS-IS | Unit case. |
| UI4-T1-06 (widget half) "19 of 25" on the theme card | SUPERSEDED-BY-ALB | ALB-T1-15 (the wall heading counts solved from data). |
| UI4-T1-07 the Shelf renders | REMOVED-WITH-SURFACE | The Shelf itself. |
| UI4-T1-08 (a)/(b) Shelf surfaces | REMOVED-WITH-SURFACE | Surfaces now pinned by ALB-T1-19. |
| UI4-T1-09 brightening route | REMOVED-WITH-SURFACE | The case's own words: 'a solved tile carries the seal, an unsolved tile the frame — never colour alone'. The Shelf's brightening route died with the Shelf. What carries the rule on the new surfaces: a SOLVED tile's sign is the fox SEAL — a shape, not a colour — pinned by ALB-T1-06, and an in-progress tile carries the wooden piece mark (ALB-T1-06/13). The wall's glow cycle (ALB-T1-02/11, ALB-T1-03) is a different subject — the cycle's own marks, not this case's never-colour-alone rule; an earlier draft's pointer at the cycle (and before that at ALB-T1-01/14) is corrected here on verdict 8222260268, blocker 2. |
| UI4-T1-10 (unit half) badge percent | RESTORED-AS-IS | Unit case (newest save only). |
| UI4-T1-10 (widget half) badge % on tiles | REMOVED-BY-DESIGN | Wall tiles show no percent (Draft 4); in-progress is the wooden piece mark (ALB-T1-06/13). |
| UI4-T1-11 tile date = earliest solve | REMOVED-WITH-SURFACE | Wall tiles carry no date, by design. |
| UI4-T1-12 golden: Shelf with Continue | GOLDEN-RETIRED | — |
| UI4-T1-13 | (not in this file) | Stands untouched in test/data/solved_at_dao_test.dart. |

## test/features/theme_select/shelf_desk_test.dart (deleted)

UI5-T1-01…11 — all REMOVED-WITH-SURFACE: the Desk is
removed by the decision (the Suggested card went
with it). UI5-T1-10's "Masterpiece" pill is named in
the SHV-T1-10 row below: the Desk card's pill died
with the Desk, and a pill on Home's Continue card
awaits the owner's 1b ruling — not a settled drop.
UI5-T1-10's other two marks are named here on
verdict 8222260268, nit 8: the gold border lives on
the wall (ALB-T1-05/06), and the word "masterpiece"
in the semantics label lives on the wall's tiles
(ALB-T1-13, the ALB-T1-06 labels) — but Home's
Continue hero label ('Theme, No. N, Title') carries
NO "masterpiece" word, so that limb has no
counterpart on the Home card: NOT-REPLACED, carried
in the still-missing list of the verdict 8222260268
round section below. (An earlier draft said the
SHV-T1-10 row stood "above"; it stands below, in the
shelf_vis section.)
The Continue behaviour the Desk carried is
pinned by the restored UI4 cases on Home; the
"suggestion" role is taken by Home's rotating painting
(ALB-T1-18 shell rotation cases in
gallery_wall_test.dart).

## test/features/theme_select/shelf_folio_test.dart (deleted)

UI5-T1-12…24 (UI5-T1-16, "tapping the head of the
open folio closes its drawer", among them — round
1's table missed it) and UI5-FIX-A1a-C1 — all
REMOVED-WITH-SURFACE: the folios and the drawer are
gone with the Shelf. One case is the exception,
named on verdict 8222260268, blocker 2: UI5-T1-14,
'lock disc contrast (Q2.4)', measured the disc's
contrast from the tokens (≥3.0, light and dark);
the wall's disc has geometry and turn cases
(ALB-T1-04) but NO contrast measurement anywhere —
UI5-T1-14 is NOT-REPLACED, carried in the
still-missing list of the verdict 8222260268 round
section below. Focal cropping still applies in
AdaptiveThumbImage (test/services/focal_asset_test.dart
untouched — byte-identical to main, re-verified this
round); the lock-disc subject continues on the wall
as ALB-T1-04 (the disc's geometry and turns) with
ALB-T1-03 (the disc as painted in a lit turn).
(ALB-T1-02, named here before, is the glow cycle,
not the disc; corrected on verdict 8213672357.)

## test/features/theme_select/shelf_layout_test.dart (deleted)

| Case | Class | Replacement / note |
| --- | --- | --- |
| UI5-T1-25 surface matrix | SUPERSEDED-BY-ALB (the layout half) + NOT-REPLACED (the guideline half) | The matrix's layout half stands at ALB-T1-14/19. The case also ran meetsGuideline(androidTapTargetGuideline) over its surfaces; no case on the new surfaces runs that guideline — that half is NOT-REPLACED (the still-missing list in the verdict 8222260268 round section below). Split on verdict 8222260268, blocker 2. |
| UI5-T1-27 totals from the catalog | SUPERSEDED-BY-ALB | ALB-T1-15. |
| UI5-T1-26 landscape layout + condition edge + max-width | REMOVED-WITH-SURFACE | The Shelf's landscape two-column layout is gone with the Shelf; the wall's landscape surfaces are pinned by ALB-T1-14/19. (Round 1's table missed this case; classified now, verdict 8132397490 item 15.) |
| UI5-T1-28 shelfDecodeWidth formula | RESTORED-ADAPTED | Unit case in gallery_wall_test.dart ("the decode-width formula survives on the tile helper"): the function still lives in puzzle_tile.dart and the wall's thumbnails decode through it. |
| UI5-T1-29 lazy building | REMOVED-WITH-SURFACE | The wall builds all 25 tiles by design. |
| UI5-T1-30 goldens (drawer, landscape) | GOLDEN-RETIRED | — |

## test/features/theme_select/shelf_vis_test.dart (deleted)

| Case | Class | Replacement / note |
| --- | --- | --- |
| SHV-T1-01 locked dim 40% | SUPERSEDED-BY-ALB | ALB-T1-01, painted-pixel half in gallery_wall_pixel_test.dart. |
| SHV-T1-02 locked triptych cell | REMOVED-WITH-SURFACE | The triptych cell died with the Shelf; contract §3 classes it Gỡ (removed), so the class is REMOVED-WITH-SURFACE, not superseded (corrected on verdict 8222260268, nit 9). The locked tile's behaviour on the wall — a different surface — stands at ALB-T1-01 (the dim, as painted pixels) + ALB-T1-04 (its disc), named for the behaviour, not as this case's replacement. (ALB-T1-02, named here before, is the glow cycle, not the locked tile; corrected on verdict 8213672357.) |
| SHV-T1-03 accessible is truly clear | SUPERSEDED-BY-ALB | ALB-T1-01. |
| SHV-T1-04 unsolved masterpiece veil | SUPERSEDED-BY-ALB | ALB-T1-05. |
| SHV-T1-05 lock disc 36dp | SUPERSEDED-BY-ALB | ALB-T1-04. The fixed 36dp is superseded by the X3 decision: the icon is 56% of a disc of 0.36 × the tile's short side, clamped 18–34dp. |
| SHV-T1-06 constants both directions | SUPERSEDED-BY-ALB (the dim + disc-geometry constants) + NOT-REPLACED (the disc-contrast constants) | ALB-T1-01 + ALB-T1-04 carry the dim and the disc's geometry constants. The case ALSO measured the lock disc's CONTRAST both directions (disc face/ink ≥3.0 over black/white/grey, ink-on-face ≥4.5, the '?' ≥4.5): the wall's disc follows the X3 size law and no case measures its contrast — that half is NOT-REPLACED (the still-missing list in the verdict 8222260268 round section below; the same gap as UI5-T1-14). Split on verdict 8222260268, blocker 2. ALB-T1-16 is theme switching — round 1's pointer was wrong (verdict 8132397490 item 15). |
| SHV-T1-07 matrix T1–T9 × light/dark | SUPERSEDED-BY-ALB | ALB-T1-01/05/07 (pixel matrix). |
| SHV-T1-09 semantics T1–T9 | SUPERSEDED-BY-ALB | ALB-T1-13; the matrix's last two cells joined on verdict 8222260268 (nit 11's cases): T8 (a solved Masterpiece still holding a save) and T9 (a locked Masterpiece with a save) are pinned by the ALB-T1-06 cases added in the verdict 8222260268 round section below. |
| SHV-T1-10 Desk rules | REMOVED-WITH-SURFACE | The Desk; "Continue never picks a masterpiece" stands in computeSuggestedPrint (the Desk's suggestion), NOT in computeContinueCard — this row said the wrong function until verdict 8151160070 checked: computeContinueCard filters by validity, access and recency only (UI-4 §2.1), so a Masterpiece with the newest save IS the card, with its real placed count — pinned by the Masterpiece case in home_continue_test.dart. No secrecy is lost, but NOT for the reason an earlier draft of this row gave: "the wall opens only a SOLVED Masterpiece, so an unsolved one can never hold a save" was FALSE and is struck (verdict 8213672357). An owner opens EVERY Level 1 painting from the wall, solved or not (lib/services/accessible_puzzles.dart: ownsBasePack returns the whole Level 1 set), and this PR's own shell case opens an UNSOLVED Masterpiece off the wall's T6 cell (the ALB-T1-08 through-the-shell case in gallery_wall_test.dart) — an unsolved Masterpiece can hold a save and can be the card. The secrecy holds because the pick is filtered by the same access law as the wall (UI4-T1-02's filter): the card never names a painting the player could not open from the wall themselves. This case's PILL half is named here so it is not dropped silently: the "Masterpiece" pill the Desk's Continue card carried (this case's pill assert, and UI5-T1-10's on the Desk) died with the Desk (REMOVED-WITH-SURFACE); a pill on HOME's Continue card is NOT settled law — the contract carries it as a point awaiting the owner's ruling (contract ALBUM-1 §8, step 1b, round 13). The Masterpiece Continue case itself — thumb standing, real name standing, no dim, measured as pixels in both themes — stands in home_continue_test.dart since the verdict 8222260268 round (blocker 5: the row cited ALB-T1-18 before the case existed; it exists now, and it asserts NO pill while the 1b ruling is open). |
| SHV-T1-11 text scale 2.0 + surfaces | SUPERSEDED-BY-ALB (the §4 surfaces half) + NOT-REPLACED (the 320×568 surface and the guideline checks) | ALB-T1-19 pins the layout at 200% text over the section 4 surfaces. The case's own surface set opened at 320×568, which is NOT a section 4 surface (the wall's set starts at 360×740), and the case ran the platform guidelines over its surfaces, which no new-surface case does — those halves are NOT-REPLACED (the still-missing list in the verdict 8222260268 round section below). Split on verdict 8222260268, blocker 2. |
| SHV-T1-12 re-lock inventory | SUPERSEDED-BY-ALB | ALB-T1-06/13 (the tile marks and semantics inventory). ALB-T1-16 is theme switching — round 1's pointer was wrong (verdict 8132397490 item 15). |
| SHV-T1-13 platform hygiene | RESTORED-AS-IS | Same ID, in gallery_wall_test.dart (verdict item 3). |
| SHV-T1-08 | (not in this file) | Stands in test/features/app_shell/shelf_vis_navigation_test.dart, ADAPTED by this PR (the Home-site finder swaps of the Home rework). An earlier draft said "untouched" — the file IS in this PR's diff; corrected on verdict 8213672357. One limb of the case did NOT carry, named on verdict 8222260268, nit 10: the case's own name records that 'the triptych clause died with the folio' — the finder swap stands, the triptych clause is REMOVED-WITH-SURFACE with the folio. |

## test/features/theme_select/theme_select_test.dart (deleted)

| Case | Class | Replacement / note |
| --- | --- | --- |
| WID-TS-01 catalog shows all 5 themes in catalog order with SA-UI-2 names | SUPERSEDED-BY-ALB | ALB-T1-13 (the theme bar's labels verbatim) + ALB-T1-16 (room switching). Row added on verdict 8222260268, blocker 4 — the case was deleted with the file and had no row. |
| WID-TS-01b a theme with solves shows its solved count text and label | SUPERSEDED-BY-ALB | ALB-T1-15 (the counts from data). Row added on verdict 8222260268, blocker 4. |
| WID-TS-02 lock badge shows exactly on cards whose next level is locked | REMOVED-WITH-SURFACE | The badge died with the theme cards (and the theme bar's small lock was removed with no replacement by task 8 of the nine-task round); no replacement, by design. Row added on verdict 8222260268, blocker 4. |
| WID-TS-03 card semantics labels are the theme name plus " theme", plus ", locked" when locked | REMOVED-WITH-SURFACE | The theme cards are gone; the wall's tile labels stand under the wall's own law at ALB-T1-13. Row added on verdict 8222260268, blocker 4. |
| WID-TS-04 tap a card reports its theme | SUPERSEDED-BY-ALB | ALB-T1-16 (theme switching on the wall's theme bar). |
| WID-TS-05 tapping a card with a lock badge still selects the theme | REMOVED-WITH-SURFACE | No badge and no cards remain; theme-bar taps switch rooms at ALB-T1-16. Row added on verdict 8222260268, blocker 4. |
| WID-TS-06 labeled tap target guideline | NOT-REPLACED | Split the case in two (verdict 8213672357): the SIZE half is measured by ALB-T1-14 (the DP-layout case over the real aspects — an earlier draft of this row cited ALB-T1-19, the layout case; corrected on verdict 8222260268, blocker 6). The standing table is the ROUND 4 table, measured at commit `b6e59be`, BEFORE task 7 of the nine-task round: at 360×740 — Landscapes 41.05 (the tightest room), Landmarks 46.05, Animals 46.13, Maps 49.50, Space 48.75; at 375×667 — Space 41.34 at the real grid area 343×420, Landmarks 42.59, Landscapes 43.19, Animals 48.53, Maps 48.49. (The round 3 figures this row carried before — Space 53.8dp at a 358×590 area, 48.8dp at 328×500, 34.2dp at a 343×324 area — are WITHDRAWN: that area set was superseded, and 343×324 was a layout-fixture box, not the wall's real grid area at 375×667.) The touch-target floor is still to settle at step 1b with this table in hand. The GUIDELINE half — the case's meetsGuideline(labeledTapTargetGuideline) check — has NO case over the wall: a named gap (the still-missing list in the verdict 8222260268 round section below). |
| WID-TS-07 Android tap target guideline | NOT-REPLACED | Same split as WID-TS-06: the size half is measured by ALB-T1-14 with the round 4 table above; the meetsGuideline(androidTapTargetGuideline) half has no case over the wall — a named gap (the still-missing list below). |
| WID-TS-08 loading state shows a progress indicator with Loading semantics | NOT-REPLACED | The wall HAS the state (a spinner with the 'Loading' semantics label, gallery_wall_screen.dart) but no case pins it — a named gap (the still-missing list below). Row added on verdict 8222260268, blocker 4. |
| WID-TS-09 error state shows a Retry button and retry reloads the catalog | REMOVED-WITH-SURFACE (the surface) + NOT-REPLACED (the reload half) | The theme cards' error state is gone with them. The wall's own error text is pinned by INT-NG-06 (nav_guard_test.dart: 'Something went wrong loading the wall.'), but no case presses the wall's Try again and watches it reload — that half is NOT-REPLACED (the still-missing list below). Row added on verdict 8222260268, blocker 4. |
| WID-TS-10 golden: theme select | GOLDEN-RETIRED | UI2-T5-01 adapted (`home_dark.png`). |
| WID-TS-11 text contrast guideline | NOT-REPLACED | The case ran meetsGuideline(textContrastGuideline). Neither citation replaced it: UI2-T2 (test/theme/theme_invariance_test.dart) pins light/dark invariance of the semantics tree and the control geometry — it does not measure text contrast, and this PR CHANGED that file (it was not "untouched", as an earlier draft said); ALB-T1-19 pins layout and tile sizes, not contrast. The gap is scoped on verdict 8222260268, blocker 3: MENU-T1-46 measures the rendered-pixel contrast of Home's hamburger and main text in both modes (host-port section below), so Home's chrome is covered; no case measures text contrast over the WALL, or over Home's panel/hero text — that is the named gap (the still-missing list below). Corrected on verdict 8213672357, scoped on verdict 8222260268. |

## The five Menu-entry host-port files (changed)

Section added on verdict 8222260268, blocker 4:
these five files were changed by this PR from its
first rounds and had no section here. In each, the
only change is the Menu entry's HOST: the cases used
to open the Menu from the ThemeSelect/Shelf surface;
they now open it from HomeScreen (the fake provider
and the imports swap with the host; the assertions
are unchanged). All five: RESTORED-ADAPTED.

| File | Note |
| --- | --- |
| test/features/menu/menu_screen_test.dart | The Menu cases proper stand in the menu table below; this file also carries MENU-T1-46 — the rendered-pixel contrast of Home's hamburger and main text in both modes (a text-contrast measurement over Home's chrome; see the WID-TS-11 row). |
| test/features/store/store_screen_test.dart | Carries WID-ST-13: the accessibility guidelines over the Store's three states AND over HomeScreen with its Menu entry standing. |
| test/features/privacy/privacy_policy_test.dart | Carries WID-PP-05: the tap-target guidelines over the policy surface and the Home entry. |
| test/features/settings/settings_screen_test.dart | Carries UI2-T3-09: the settings surface AND the Home entry fitting 320dp at 200% text. |
| test/theme/text_scale_test.dart | The text-scale cases re-hosted with the entry; assertions unchanged. |

These four cases (WID-ST-13, WID-PP-05, UI2-T3-09,
MENU-T1-46) are why the still-missing list, scoped
on verdict 8222260268, blocker 3, names only the
WALL and Home-with-a-painting-standing as the
guideline/contrast gap: Home's chrome already
carries guideline and contrast cases, and any row
in this table that says Home has none is wrong.

## test/theme/ui1_overflow_test.dart (restored)

| Case | Class | Note |
| --- | --- | --- |
| UI1-OVF-01 | RESTORED-ADAPTED | Home carries the longest real artwork name (was ThemeSelect). |
| UI1-OVF-02, 03, 04, 05 | RESTORED-AS-IS | Mode select / completion / theme resolution / real font families — untouched subjects. |
| UI1-OVF-06 | MOVED | The deleted puzzle-select surface → the wall at the section 4 surfaces (from 360×740) / 200% text is ALB-T1-19. No wall case stands at 320dp — an earlier draft's "320dp" belonged to the restored overflow cases' own width and to the menu masthead's fit (MENU-T1-06); corrected on verdict 8213672357. The ID stays named in the restored file's header so the move is on the record. |

## test/theme/ui2_dark_goldens_test.dart (restored)

| Case | Class | Note |
| --- | --- | --- |
| UI2-T5-01 | RESTORED-ADAPTED | `home_dark.png` — NEW golden, generated on Linux at c4f2836 (round 2 verified them green there). |
| UI2-T5-02 | RESTORED-ADAPTED | `gallery_wall_owned_dark.png` — NEW golden, generated on Linux at c4f2836 (round 2 verified them green there). |
| UI2-T5-03 | RESTORED-ADAPTED | `gallery_wall_unowned_dark.png` — NEW golden, generated on Linux at c4f2836 (round 2 verified them green there). |
| UI2-T5-04 | RESTORED-ADAPTED | `gallery_wall_masterpiece_dark.png` — NEW golden, generated on Linux at c4f2836 (round 2 verified them green there). |
| UI2-T5-05…13 | RESTORED-AS-IS | Store, word play, privacy, settings, mode select, completion, jigsaw — untouched subjects, goldens unchanged. |

The old golden files `theme_select_dark.png`,
`theme_select.png`, `theme_select_continue*.png`,
`theme_select_drawer*.png`, `theme_select_landscape.png`,
`puzzle_select_owned*.png`, `puzzle_select_unowned*.png`
and `puzzle_select_masterpiece*.png` were deleted in
round 3 with the UI-5 gate rewrite (verdict 8132397490
item 25): no test read them, and they leave
harness/tests.lock at the same re-pinning.

## test/features/completion/completion_masterpiece_test.dart (changed)

The file stands (the completion screen is #205's surface,
kept by this step); two of its cases lost a Shelf half to
this PR, recorded here on verdict 8213672357 so neither
half drops silently:

| Case | Class | Replacement / note |
| --- | --- | --- |
| UI31-T1-12 text at 200% on 320dp | COMPLETION HALF STANDS; SHELF HALF REMOVED-WITH-SURFACE | The completion half stands as written (text at 200% on 320dp: no overflow, all reachable). The case's Shelf-tile pill tail is removed — the pill died with the Shelf (erratum E5); the file's own comment at the case records the removal. |
| UI31-T1-13 two themes, one geometry | COMPLETION HALF STANDS; SHELF HALF REMOVED-WITH-SURFACE | The completion half stands (the two themes share one geometry). The case's Shelf-tile geometry half is removed with the Shelf; the file's own comment at the case records it. |

## Home rework — the approved layout (the decision, 2026-12-28)

Home was rebuilt to the approved Draft 4
layout: one unscrolling screen — the gold-framed
hero board with its fixed missing-piece motif,
the panel under it (theme line with "No. N", the
title, the creator and year, the TRUE piece
count, the action button, the sleeping fox), and
the one foot line "Collection Archive · N of M
Prints Restored". Cases changed by the rework:

| Case / site | Class | Note |
| --- | --- | --- |
| test/features/home/home_hero_test.dart | NEW | The rework's own red-first cases: guardrail 2 both ways (a game in progress IS the hero and shows no Swap; no game → the rotation stands and Swap shows), guardrail 1 (the missing piece is a fixed motif cell — the same cell at 0 and at 20 placed, set by the grid alone), the pure cell/shape functions, the one foot line. |
| UI4-T1-03 (home_continue_test.dart) | RESTORED-ADAPTED | The card's combined line "Animals · 1 of 9 pieces" is gone: the panel now asserts "ANIMALS · NO. 1" and "1 of 9 pieces" as its two lines (the fixture card gained `number: 1`). Same assertion intent — the card stands, with its theme, number and true count. |
| UI1-OVF-01 (ui1_overflow_test.dart) | RESTORED-AS-IS | No case change: the new layout itself was fixed until the case passed (the stacked count/bar, the scale-to-fit short lines). |
| UI2-T5-01 (ui2_dark_goldens_test.dart) | RESTORED-ADAPTED | `home_dark.png` regenerated on Linux for the new Home (two captures, one sha256). |
| gallery_wall_test.dart — "the app opens on Home…" | RESTORED-ADAPTED | The two old foot texts ("COLLECTION ARCHIVE", "0 of 1 Prints Restored") are one line now, asserted whole: "Collection Archive · 0 of 1 Prints Restored". |
| gallery_wall_test.dart — "a game in progress puts its Continue card on Home" | RESTORED-ADAPTED | The combined line "Animals · 2 of 9 pieces" → the panel's two lines "ANIMALS · NO. 1" + "2 of 9 pieces". |
| gallery_wall_test.dart — Swap case (item 21) | RESTORED-ADAPTED | The caption assert "Animals · No. 2" → the panel's upper-case theme line "ANIMALS · NO. 2". The Swap tap target keeps its exact label "Swap painting" (it stands as a chip on the hero now — see the feat note in progress.md). |
| gallery_wall_test.dart — Home navigation taps (4 sites) + gallery_wall_real_render_test.dart (2 sites) | RESTORED-ADAPTED | The foot line's finder: exact "COLLECTION ARCHIVE" → the line (`find.textContaining('Collection Archive')` / `' · NO. '` for the panel's upper-case theme line). The wall's own header sites keep the exact text — the wall did not change. |
| 15 shell/flow files (menu_shell, completion_flow, masterpiece_flow, nav_guard, ramp_shell, shelf_vis_navigation, unlock_flow, word_completion_flow, sound_chime, jigsaw_play, jigsaw_restore, snap_feedback, vintage_shell, sound_hook, word_play_artwork) | RESTORED-ADAPTED | The same finder swap at every Home site (31 taps/asserts); the `scrollUntilVisible` wrappers at Home sites (5) are deleted — Home no longer scrolls. unlock_flow's solved-count pair of asserts became the one combined line "Collection Archive · 1 of 1 Prints Restored". No assertion intent changed anywhere: every site still opens the wall from Home or asserts the foot line stands. |
| gallery_wall_real_render_test.dart — Home section 4 matrix | NEW | Home rendered from the real manifest and thumbs on all 11 section 4 surfaces plus 200% text on the two low landscape surfaces: no exception, Home stands, the foot line and the hero's semantics label stand. Light throughout (dark at 390x844 stands in the Home case above it). |

## Menu disc erratum — the hero's top right (the ruling, 2026-12-28)

The chat ruling of 28/12/2026 (the menu disc to the
top right of the hero) — Home's hamburger disc moves from MENU-1
§2.2's position A (beside the wordmark, at the
masthead's end) to the hero's top RIGHT corner,
mirroring the plaque at the top-left, as the approved
draft draws it. This is a RULE CHANGE for the Home
surface only, recorded here as the erratum to
MENU-1's Home part: the wall's header disc, the
play shells' discs and the Menu pages' back discs
keep the places their own contracts give them.
The plaque's width cap keeps its exact value — the
disc's reserved place is the same size, mirrored —
so the 320dp/200% fit the cap was tuned for is
unchanged (UI2-T3-09 and MENU-T1-06 re-verified).

| Case / site | Class | Note |
| --- | --- | --- |
| MENU-T1-01 (menu_home_test.dart) | RULE-CHANGED | Was: exactly one disc at position A, right of the wordmark. Now: exactly one disc at the hero's top right — centre right of the wordmark and in the surface's right half, same band as the wordmark, 40×40; the touch target's right inset mirrors the plaque's left inset (both 32 = 12 page + 20 hero; the painted disc sits centred in its 48dp target, 4dp in from its edge). The wordmark-height part (disc must not squeeze "PaperFox" taller at 390×844) is unchanged. Red-first verified: the new geometry asserts failed on the old layout (disc centre at the left), passed after the move. |
| MENU-T1-02 (menu_home_test.dart) | RESTORED-AS-IS | Home no longer carries Store, Privacy Policy or the gear, portrait or landscape — the case stands as written in menu_home_test.dart; the surface's content changed around it, its asserts did not. (Row added on verdict 8213672357 — the case stood in the file but had no row in this table.) |
| MENU-T1-05 (menu_home_test.dart) | RULE-CHANGED | Was: landscape two-column — the disc ends the left masthead column (centre in the left half). The two-column masthead died with the old Home; now: landscape 856×384 — the disc stands at the hero's top right (centre in the right half, target right inset 32), and the tap still opens the Menu page. |
| MENU-T1-06 (menu_home_test.dart) | RESTORED-AS-IS | The masthead with the hamburger fits 320dp at 200% text. The case stood through the disc's move to the hero's top right and was re-verified after the move (the MENU-1 erratum record above); its asserts did not change. (Row added on verdict 8213672357.) |
| UI2-T5-01 (ui2_dark_goldens_test.dart) | UNCHANGED | The `home_dark` shot pumps HomeScreen with no menu callback, so no disc stands in the golden; the golden file is byte-identical and was NOT regenerated. |
| lib/features/home/home_screen.dart + lib/app.dart | CODE | The disc is a separate `Positioned(right: 20, top: 20)`; the plaque stands alone at the top-left. Doc comments in both files record the ruling and its scope. |

## Home fix round — verdict 8151160070 (API review of the Home rework)

The review of the Home rework (head `cb171b9`)
returned CHỈNH with two CHẶN, both on the low
landscape surfaces, plus two KHÔNG CHẶN taken in
the same round. Measured with the real fonts
before the fix: at 740×360 the hero stood 98dp at
100% text (the Swap chip covered the Menu disc's
touch target, centre included) and 30dp at 200%
(the disc clipped to a sliver, the Swap chip off
the hero entirely); at 856×384, 122dp and 54dp.
The fix is a SIDE LAYOUT on low landscape (height
under 500, wider than tall): the panel stands as
a column beside the hero, the Archive line still
closes the screen; portrait is untouched. After:
hero 287/273dp at 740×360 and 311/297dp at
856×384 (100%/200%), every overlay whole inside
the hero, none touching another, the disc's
right inset still 32 (MENU-T1-05 unchanged).

| Case / site | Class | Note |
| --- | --- | --- |
| test/features/home/home_landscape_geometry_test.dart | NEW | The two CHẶN pinned as outcomes, red-first: on 740×360 and 856×384 at 100% and 200% text (real fonts loaded), with the rotation standing (Swap present) and the Menu wired — hero at least 180dp tall; the disc target, the plaque and the Swap chip each whole inside the hero; no two overlays overlapping; a tap on the disc's centre opens the Menu and does not swap; a tap on the Swap chip's centre swaps and opens no Menu. Plus the Continue variant at 740×360/200%: no Swap, disc and plaque whole and separate. All red on the pre-fix layout (hero 98/30/122/54), green after. |
| test/features/home/home_progress_honesty_test.dart | NEW | KHÔNG CHẶN (a): the standing rotation painting is reported through onRotationPaintingShown; with a game in progress nothing is reported. KHÔNG CHẶN (b): when the Continue load throws, the rotation panel prints no piece count and no bar; when it answers empty, "0 of 9 pieces" prints. Both red before, green after. |
| gallery_wall_test.dart — rotation-memory case (item 19) | RESTORED-ADAPTED | The write path changed, the intent did not: loadHome alone now writes NO memory (asserted null — the pool builder used to write it on every load, seen or not); the case then notes the standing painting through noteRotationPaintingShown, exactly as the shell does, and the second load still stands a different painting first with the first still in the pool. |
| gallery_wall_test.dart — Swap case (item 21) | RESTORED-ADAPTED | notedShown now starts with the standing painting ('a1p1', reported when it stands) before the Swap's note: ['a1p1', 'a1p2']. Every other assert unchanged. |
| home_continue_test.dart — Masterpiece card case | NEW | Pins the corrected record of SHV-T1-10 above: computeContinueCard CAN pick a Masterpiece (the newest save wins), and the card carries the save's real placedCount and the masterpiece flag. |
| gallery_wall_real_render_test.dart — Home section 4 matrix | EXTENDED | The Home matrix now asserts GEOMETRY, not only "no exception": on all 11 surfaces at 100% and on the two low landscapes at 200% — hero at least 180dp, disc target / plaque / Swap chip whole inside the hero, no overlaps. (Before this round the matrix could not see a collapsed hero: the two 200% landscape captures were byte-identical across the disc move because the disc was clipped out of both.) |
| lib/features/home/home_screen.dart | CODE | Side layout + `_sidePanel`; `_HomeModel.cardFailed` threaded from `_loadCard` so a failed Continue load prints no count; HomeScreen reports the standing rotation painting after the loads land; the provider's `_rotationPool` no longer writes the rotation memory. Doc corrections: the bought pool is drawn from each theme's OPENABLE paintings (Level 1 only at S3-01 — "across every level" was the draft's plan, never the fact); the Swap stands as a chip on the hero (the class doc said "in the panel"); the plaque doc no longer claims a gold hairline the code does not draw. |
| Panel title on portrait | NOTED, NOT CHANGED | The wide panel still wraps the title to two lines with an ellipsis (the review's KHÔNG CHẶN 3): §2.5 names the mode-select screen for the always-full rule, so this is a 1b call, not a defect fixed here. In the SIDE panel the title follows the one-line fit rule like its neighbours (the column is narrow) — no ellipsis there. Left open for 1b/§0. |

## The 8166379728 round — the nine items (chat rulings, 29/12/2026)

Comment 8166379728 (the design side transcribing the
chat rulings of 29/12/2026 — NOT §0) set nine build
items on this PR; a correction the same
day put item 5 IN this round, flown with the
`card_fox.png` the card already carries (the
not-yet-existing fox-without-the-piece picture is
the only part left outside the round). All nine
are coded here.

| Case / site | Class | Note |
| --- | --- | --- |
| Item 1 — Home featured lists (theme_progress.dart, home_screen.dart, hero_painting_image.dart) | RULE-CHANGED | The rotation law CHANGED: no more random draw from the openable pool, no solved-Masterpiece branch (deleted). Bought: the fixed ten in list order (landscapes_1_19, a1p5, landmarks_1_19, maps_1_21, space_1_12, landscapes_1_21, a1p13, landmarks_1_02, maps_1_16, space_1_23); unowned: the fixed pair (landmarks_1_02, landscapes_1_02). Each open stands the NEXT after `home_rotation_last_id`; Swap walks the same list; the first ever stand is random. Hero featured paintings render from play.webp inside the ruling's per-painting crop window + alignment (numbers from tools/prep4.py in the comment, encoded in `homeFeaturedCrops`). New file home_featured_test.dart pins the lists, the crop table, the window geometry and the rendered pixels; the rotation group in gallery_wall_test.dart was rewritten to the fixed law. A live defect the pixel case caught: a cache-hit image delivered synchronously left the hero on its placeholder for good (a Swap back to a seen painting) — the decode listener now always setStates. |
| Item 2 — panel title (home_screen.dart `_FittingTitle`) | RULE-CHANGED, settles the 1b point | The panel title NEVER ellipsises now: it wraps and steps down by 0.5 to a floor of 17 AS READ (style floor 17/scale); the portrait panel grows with the text (the hero yields height); the side panel picks the largest size whose wrapped height fits its measured remainder. This settles the standing 1b point "portrait panel title truncates with …". New file home_title_fit_test.dart (portrait 100%/200%, side at 821×440 with a long name reading ≥17 — it read ~9 before, portrait very-long-name at the floor with the panel grown). The earlier "Panel title on portrait: NOTED, NOT CHANGED" row above is superseded by this ruling. |
| Item 3 — low landscape REVERSED (home_screen.dart) | RULE-CHANGED | The side layout approved in the 8151160070 fix round stood the painting on the RIGHT; this ruling reverses it: painting LEFT, text column + fox RIGHT (the landscape-tablet sketch). MENU-T1-05 re-locked to the hero's own right half (the disc no longer hugs the screen's right edge); MENU-T1-01's wordmark assert now measures the plaque BOX (new key `home-plaque`) because the wordmark is ink-centred on the plaque since item 6. |
| Item 4 — opening performance (home_screen.dart, app.dart) | NEW | The stage-lights intro on the standing Home, armed once per session by app.dart for the first Home after the splash only. Dark phase 0–0.65s (#0A0603 at 0.9, every cell wood, the hole solid black, nothing flips); the dark lifts in flicker steps to 1.8s; two beams sweep ±68° → ±25° over 1.15s and then sway for good; cells flip wood→painting over 0.78s staggered by distance from the warm point, alternating direction, lifting to 1.26× at mid-flip; the panel fades in part by part (theme 2.55, title 2.63, creator 2.72, count 2.80, button 2.88, Archive 3.01); the fox hops at 3.40s. After: an idle flip every 7.6–10.8s (first rest 5.6s), never the missing cell. A tap or a resize stops it at once; the stopping TAP then ACTS — it goes on to item 5's flight (adjudicated by verdict 8182449134 reading this item; the earlier reading, under which the stopping tap was swallowed, is superseded — see the 8182449134 fix-round section); a resize only stops it. Reduce Motion never arms it. New file home_intro_test.dart pins the phases on the fake clock. |
| Item 5 — the last piece flies (home_screen.dart) | NEW | On Continue/Play the wooden piece leaves the fox card, flies 0.94s, turns over at 56% of the way (wood face, then the painting's own missing cell), lands in the hole, and the game opens 0.3s after the fit. One 1240ms controller runs travel + wait (a Future.delayed born in a ticker callback lands in the real zone and never fires under the fake clock). The landed piece then STANDS in the hole until the opened game has covered Home (a further 300ms, the route transition), and only then steps away (F3 completed, verdict 8182449134); the Menu disc and the Archive line wait out a flight like the Swap chip does (same verdict). A second tap mid-flight does nothing; Swap waits out a flight; Reduce Motion opens at once. New file home_flight_test.dart. Downstream timing adaptations, declared: gallery_wall_test.dart item-21 walk waits the flight out before expecting the open, and (8182449134 round) waits the step-away out before its next Swap; vintage_shell_test.dart — the eight Continue tap sites now run 1600ms (was 600) and the two wait-loops advance the fake clock 25ms a step (they only pumped, so the flight never progressed). |
| Item 6 — Berkshire Swash plaque (assets/fonts/, pubspec.yaml, font_licenses.dart, home_screen.dart) | NEW + EXTENDED | BerkshireSwash-Regular.ttf (sha256 f0c80837…) and its OFL copied from docs/proposals/ALBUM-UI/prototype/fonts/ into assets/fonts/; the family joins pubspec and the licence list (UI1-LIC-01 extended to assert it). The plaque is a fixed 156×60: "PaperFox" in Berkshire Swash 400 at 28.1, "JIGSAW PUZZLES" in Atkinson Bold at 10.1 with 0.14em tracking pulled back half a space to ink-centre; baselines at 31.9 and 48.6 from the plaque's top (Baseline widgets; the plaque width is forced — a Baseline sizes to its child). The plaque is text-scaler-neutral (at 200% the lettering used to swell off the 156×60 board — caught by the landscape geometry cases). New file home_plaque_test.dart. No other PaperFox/PaperFoxtail lettering touched. |
| Item 7 — the rooms' bar (gallery_wall_screen.dart) | RULE-CHANGED | The bar rebuilt to the draft: portrait phone 87 total (rule 1 + cell 78 + 8 under), 12 of air above the rule; landscape phone keeps 62 (53 + 8 + 1) AS PROPOSED in the ruling and declared here. Numeral Fraunces 600 at 31 (27 landscape); name Atkinson Bold 12.5 capped at 3.3% of the width on phones; a cell as wide as its name + 16k; the selected rule 3 thick spanning the middle 80% in masterpieceGold. Tablet k per the ruling (portrait min(1.7, max(1, min(W/384, H/783))); landscape min(1.6, max(1, H/620))). The bar ignores the system text scaler; if the five names outrun a surface the whole bar scales down (never engages at §4 widths with the real faces). New file gallery_theme_bar_test.dart measures the rendered bar with the real faces. |
| Item 8 — no little lock (gallery_wall_screen.dart) | RULE-CHANGED, settles X10(ii) | X10(ii) is settled as DROP: the size-11 Icons.lock beside a room's numeral is deleted in every state; the data flag stays (only its rendering went). The purchase line and ShelfLockDisc (X3 Sample A) are untouched; no 19/25 gate badge replaces it. Asserted by gallery_theme_bar_test.dart (no lock icon stands in the bar's band, next level locked included). |
| Item 9 — the glow's rounding (gallery_wall_screen.dart) | CHANGED | The glow's BoxDecoration gains borderRadius 7, hugging the frame; asserted in gallery_theme_bar_test.dart. |
| gallery_wall_test.dart — shell fixture | EXTENDED | manifest() gains landmarks_1_02 (item 1's fixed unowned pair must exist in the catalog for Home to stand a rotation painting; it carries the standing painting's title so the cases' words hold) and the Archive count follows: "0 of 2 Prints Restored". |

## Fix round — verdict 8175943450 (review of head 9c6b6b1, 29/12/2026)

The review of the nine-item head returned CHỈNH
with nine findings (F1–F9), a pass of wording
hygiene (names of models, of people, and one
personal folder path standing in this PR's added
lines), and nits. Every finding was re-checked
against the code before it was touched; the
dispositions:

| Case / site | Class | Note |
| --- | --- | --- |
| Wording hygiene — the whole PR diff | CLEANED | Every added line of the PR was re-scanned (89 files): names of models (15 lines: the review's 12, plus one each in tool/check_e_step.sh and test/features/gallery_wall/gallery_wall_test.dart it could not read, plus one more in progress.md), the design tool's name (42 lines), people's names (76 lines in 23 files — the review's own count, confirmed line for line), and personal folder paths (progress.md and the test files' evidence notes) are all gone from the added lines; the re-scan reads zero. Replacement wording is neutral ("the review", "the draft", "the ruling"). The seven review fixtures that named a person now read `'reviewer'` (no assertion read the string). |
| F1 — the flight cut and covered outside the board (home_screen.dart) | FIXED, two causes | (a) The hero frame's ClipRRect clipped the flight: the clip now lives INSIDE the board, around the picture, its lines and the theatre only. (b) The flight's own pixel case then caught a second cover the review had not named: the overlay rode the BOARD's Stack, and the panel — painted after the hero — covered the piece where its path crossed the panel, fox disc included. The overlay now rides the screen's ROOT Stack, over hero and panel, in root coordinates (the flight record gains `cellInBoard` for the face's slicing). home_flight_test.dart gains the pixel proof in BOTH themes: mid-flight, the pixel at the piece's centre over the panel reads as the piece's wood (light r=90 against the panel's ~250; dark |r−62|<12 against the panel's ≤36) — red before in both themes, green after. |
| F2 — the flight left from the whole fox disc (home_screen.dart `_beginAct`) | FIXED | The drawn piece on the card art was measured (visual grounding + pixel sampling of card_fox.png): it stands at fractions .64/.53 to .92/.78 of the disc. `flight.from` is now that sub-rect. The first case of home_flight_test.dart is REWRITTEN to pin it (the piece's rect equals the drawn piece's rect within 6dp) — declared here because the old assert pinned the disc, which was the defect. |
| F3 — the flying piece was a rounded rectangle (home_screen.dart `_flightOverlay`) | FIXED | Both faces now carry the missing cell's own silhouette: the wood face is painted by `_FlightPiecePainter` from `heroPiecePath(heroPieceShape(missing))`; the painting face is clipped by `_PieceSilhouetteClipper` on the same path, with the outline stroked over it. home_flight_test.dart gains the silhouette case: for both faces, the path reaches past the cell's right edge by the tab (contains the point at +0.5 depth) and notches in at the top middle (excludes the point at 4% depth), and its bounds are wider than its rect. |
| F4 — a tap during the theatre only stops it (home_screen.dart `_actOrStop`) | REBUTTED, no code change | The behaviour the finding questions is the settled law of item 4, recorded in this file's item-4 row: "A tap or a resize stops it at once (the stopping tap is swallowed)". The code matches the law, and home_intro_test.dart already pins the swallowing. Changing it would break the contract, not fix a defect. |
| F5 — the stage dark stood under the wood cells (home_screen.dart `_introOverlay`) | FIXED | The cells split into two layers on the shared `_introCellProgress` (extracted from `_introCell`, one source of truth): cells whose turn has not started — the missing cell among them — stand UNDER the dark; turning cells stand over it. home_intro_test.dart gains the pixel proof in BOTH themes: at 0.3s (dark at 0.9, no turn begun) the centre of cell (0,0) reads r<40 (the blend) instead of bare wood (light 90, dark 62). |
| F6 — the idle turn swept 0→180° (home_screen.dart `_idleCellTile`) | FIXED | The angle now runs out and back (π·p to the quarter at p=0.5, then −π·(1−p)); the wood band [0.321, 0.681] is unchanged (it straddles the quarter symmetrically), and the theatre's cells and the flight already turned this way. home_intro_test.dart gains the cosine case: it follows one idle cell by its face key and asserts the turn's cosine never drops below −0.05 in the wood band and reads >0.3 front-on late in the flip (the old sweep read −0.89 at 85%). |
| F7 — the featured crop pinned to the box's top (hero_painting_image.dart `homeFeaturedSourceRect`) | FIXED | The window is CENTRED vertically in the crop box. Grounds: the item-1 table fixes an Alignment x per painting and no y; the crop script's own convention (the prep tool's `cover(...)`) runs hy = .5 for every pick — the centre. The doc comment's "y = 0" claim is corrected. home_featured_test.dart: the first geometry case is renamed to the centred law (its portrait numbers are unchanged — a full-height window centres to the same top), and a wide-frame case is added (space_1_12 in 400×200: top 204.9, the window's centre on the box's centre; the pinned law read 99.2). |
| F8 — the rotation advanced on every return to Home (app.dart, home_screen.dart provider) | FIXED | The contract deals the next painting per APP OPEN; the shell rebuilt the root on every return and each load advanced. The provider gains `rotationAdvance`: when the shell answers false, the load stands the REMEMBERED painting again. The shell holds the open's advance in `_rotationAdvancePending`, spent by the wrapped onRotationPaintingShown the moment a rotation painting stands. gallery_wall_test.dart's rotation group gains the provider case (advance=false stands the remembered painting; advance=true advances), and the new home_return_test.dart drives the real shell — Home, to the wall, system back — and reads the same title standing after the trip. |
| F9 — the rooms' bar cells huddled at the left (gallery_wall_screen.dart `_themeBar`) | FIXED | The name widths are now the cells' SHARES: when they fit, each cell is Expanded by its share and the bar stands stretched end to end (the draft's bar); the natural widths and the whole-bar scale-down remain for a surface narrower than the names together. gallery_theme_bar_test.dart gains the end-to-end case at 390×844 and 800×1280 (first cell at the bar's left edge, last at its right). |
| Nit — the missing test coverage | ADDED | The four named gaps: per-open advance (the F8 cases above), the play.webp choice at the Home seam (home_hero_test.dart: the standing HeroPaintingImage carries the asset's playPath, never the thumb), the painting standing after a return (home_return_test.dart), and pixel checks of the theatre and the flight (the F5 and F1 cases). |
| Nit — the beam and wood details at home_screen.dart:1487–1514 against the draft | CHECKED, no change | Read against the draft's numbers one by one: the stage dark is #0A0603 at 0.9 held 0–0.65s; the flicker steps end at 1.8s (0.65 + 1.15); the beams sweep ±68° → ±25° over 1.15s; the sway runs −25°→−19.5° (centre −22.25, amplitude 2.75, 9s) and 25°→20° (centre 22.5, amplitude 2.5, 11.5s); the cell wood is the palette's wood, the same tone the flying piece carries. Every value matches the draft's prototype constants; nothing to fix. |
| Golden files | REGENERATED (4) | Four dark goldens moved for this round's own reasons and were regenerated on the VM (Flutter 3.50.1, name-filtered update, two captures byte-identical): home_dark (28px, 0.01% — the F1 clip's new corner), gallery_wall_owned/unowned/masterpiece_dark (4950px, 1.50% each — the F9 bar stretch, the same bar in all three). word_play_dark failed once in a loaded cluster run (its 1-pixel image had not decoded by capture time) and passes standalone and in the file's own run — a local timing flake, its golden untouched. tests.lock re-locked for the changed test and golden files. |

## Fix round — verdict 8182449134 (review of head 465bcd4, 29/12/2026)

The review of the 8175943450 fix-round head
returned CHỈNH with three findings (F4 as an
adjudication, F3 and F5 as completions) and
nits. Every finding was re-checked against the
code before it was touched; the dispositions:

| Case / site | Class | Note |
| --- | --- | --- |
| F4 — the stopping tap (home_screen.dart `_actOrStop`) | FIXED, law changed by adjudication | The round before REBUTTED this finding on the settled law as then read ("the stopping tap is swallowed", the item-4 row). Verdict 8182449134 adjudicates item 4 of 8166379728 the other way: the tap stops the theatre at once and then does item 5's work (the flight). `_actOrStop` now stops the theatre (if it is running) and acts, always. DECLARED as a controlled change to a locked test: the home_intro_test.dart case that pinned the swallow is rewritten — after the stopping tap the theatre stands whole AND the piece is in the air, and the game opens after the flight; the item-4 row above is updated to the adjudicated reading. The room records plainly: it rebutted this point in the round before, and now changes the behaviour on the verdict's adjudication. |
| F3 — the flying piece's face clipped, the hole back early (home_screen.dart `_flightFace`, `_beginAct`) | FIXED (completion) | (a) The face's inner picture stack carried `clipBehavior: Clip.hardEdge`, cutting the face to the cell's rectangle: the tab reaching past the rectangle lost its painting. The stack now clips nothing; the silhouette ClipPath around the face is the only clip. (b) The flight was cleared in the same beat as the opening, so the hole stood open again while the pushed play route was still sliding over Home: the game now opens first and the piece steps away 300ms later (flightCoverSettle, the MaterialPageRoute transition), standing in the hole until Home is covered. home_flight_test.dart: the first case gains the covering assertions (at the opening the piece still stands over the cell; after the settle it is gone); a NEW 3x3 case exercises the right tab the 6x6 never had (its missing cell's right edge is a blank — both faces' paths contain the point past the right edge, and the face's picture stack reads Clip.none); the trailing pumps of two cases run the step-away out. Downstream adaptation, declared: gallery_wall_test.dart's item-21 walk waits the step-away out (400ms) before its next Swap, the Swap chip's flight guard being the mechanism. |
| F5 — the beams under the cells (home_screen.dart `_introOverlay`) | FIXED (completion) | The layer order is now the draft's own, read off the prototype's styles (pieces z2, light z4, house dark z5): the cells in ONE keyed layer lowest, the idle tile with them, the beams and pool OVER the cells, the flickering dark over everything while the theatre runs. The two-layer split of the round before (waiting under the dark, turning over it) is retired — nothing stands between the cell layers any more. home_intro_test.dart: the two 0.3s dark-phase pixel cases stand (the dark at 0.9 still covers all); a NEW pixel case reads a wood cell mid-flicker (1.45s, the 0.42 step) in pixels — r in (45, 85) against bare ~109 and the un-stepped ~19 — where the flicker case before read only the dark widget's colour property. |
| Nit — the cell list had no key | FIXED | The theatre's cell list carries `ValueKey('intro-cells')`. |
| Nit — the wood cell covered the piece lines (home_screen.dart `_introCell`, `_idleCellTile`) | FIXED | The wood face is the piece's own silhouette — filled with the palette's wood and edged with the piece outline, the flight piece's own treatment — never a plain rectangle: its outline IS the board's line at that cell, and its notches let the board's lines show through. Both the theatre's cells and the idle cell. A home_intro_test.dart case reads the wood painter's path (bounds wider and taller than the cell, centre filled). |
| Nit — the left beam jumped ~2.75° at the theatre's end (home_screen.dart `_beamAngle`) | FIXED | The sway's sine is phase-shifted to stand at its extreme when the sway clock starts (cosine form): the left beam starts at −25° and the right at +25°, the sweep's own end angles; the ranges and periods are unchanged. A home_intro_test.dart case reads both angles on the theatre's last frame (closeTo ±25 within 1.0; the centred sine read −22.25/+22.5). |
| Nit — Menu and Archive acted during a flight (home_screen.dart) | FIXED | The two surfaces lock by DIFFERENT mechanisms, stated exactly (the first wording lumped them; verdict 8187709150): the Menu disc stays WIRED — its press handler checks the flight at tap time and turns the press away while a piece is in the air (the Swap chip's own rule); the Archive line is UNWIRED AT BUILD TIME for as long as the flight stands (its tap handler is null in the built tree) and is wired again by the rebuild after the piece steps away. Both act again once the piece has stepped away. A home_flight_test.dart case pins both, mid-flight and after. |
| Nit — stale comments (home_screen.dart) | FIXED | Three comments rewritten to the code as it stands: the HomePaintingView doc (the panel prints the theme and number; no caption stands under the painting), the hero board's clip note (the flight overlay rides the root Stack, not "below"), and the flight overlay's doc (the root Stack since F1; the piece leaves from the drawn piece on the card since F2, not the whole disc). |
| Nit — parentheses around the artist's name at line 365 | CHECKED, not found | At head 465bcd4, home_screen.dart:365 is `_creatorLine`, which prints `creator, year` — no parentheses. A grep of the PR's whole Home/wall/mode-select surface (lib/features/home, lib/features/gallery_wall, lib/features/mode_select, lib/app.dart) finds no place that prints parentheses around a creator's name. Nothing to remove; if the review meant another file or line, the room asks for the exact spot. |
| PR title and description | CLEANED | The title's and the body's model and design-tool names are removed through the GitHub API, so nothing of them enters the history at the squash. The body's facts are otherwise unchanged. |

## Fix round — verdict 8187709150 (review of head 26b242f, 30/12/2026)

The review returned CHỈNH with three findings
(creator-name parentheses, the flicker's steps,
the left beam's sway), three code points to
check, documentation corrections and nits.
Every point was re-checked against the code
before it was touched; the dispositions:

| Case / site | Class | Note |
| --- | --- | --- |
| 1 — the creator's parenthetical reaches the author lines (asset_loader.dart, home_screen.dart `_creatorLine`, vintage_play_screen.dart `_credit`) | FIXED — and the room declares its own miss | The round before answered this nit "CHECKED, not found": it grepped for code that PRINTS parentheses and found none, and stopped there. The parentheses were never printed by the code — they ride in the manifest DATA (creator.name) and flowed straight through `_creatorLine` onto the panel. The room records plainly: it missed this in the round before, no excuses. The manifest keeps the full cataloguing name; a new helper `displayCreatorName` (asset_loader.dart) drops the parenthesised part for the printed line, and every surface that prints the line goes through it: Home's panel line and rotation line (`_creatorLine`) and the vintage play screen's credit. The shipped manifest carries exactly eight such names across eight records (Fitz Henry Lane (formerly Fitz Hugh Lane); Hans Baldung (called Hans Baldung Grien); Nicolaes Visscher (I) ×2; Henricus Hondius (II); Nicolaes Visscher (II); Johannes Janssonius van Waesberge (I); Henri Rousseau (le Douanier)) — pinned by the new creator_name_test.dart: the helper on each name, a sweep of content/manifest.json asserting exactly those eight, and a widget case holding the Home panel to "Henri Rousseau, 1903". The locked S1-01 file test/data/asset_loader_test.dart is untouched. |
| 2 — the flicker steps (home_screen.dart `_darkOpacity`) | FIXED | The old table divided the 1.15s into five equal steps at none of the draft's marks, and its index clamped at 4 of 0..5, so its own final 0.0 never stood. The prototype runs its `lights` keyframes `1150ms both linear` (app.css): the value is now interpolated LINEARLY between the keyframes' own marks (0/10/17/30/38/100% → 0.9/0.5/0.84/0.42/0.6/0). home_intro_test.dart: the flicker case is rewritten to read the dark's alpha at the marks themselves and at two leg midpoints (0.7 at u=0.05, 0.3 at u=0.69 — both separate the two laws); the F5 mid-flicker pixel case moves to 1.30s, where the interpolated law stands at the same 0.42 the old step table read at 1.45s, so its calibrated range (45, 85) holds unchanged. |
| 3 — the left beam's sway (home_screen.dart) | FIXED | The draft runs each beam on its own animation (`sway1 9s ease-in-out infinite alternate`, `sway2 11.5s …`): the single shared 23s clock is retired; each beam now has its own controller running ONE leg (9s / 11.5s) in reverse-repeat, eased with Curves.easeInOut. The old clock ran each beam's full cycle in a leg's span (twice the draft's speed) and, 23 not being a multiple of 9, jumped the left beam ~5.3° at every wrap. home_intro_test.dart gains two cases: the rhythm (left beam at its centre −22.25° half a leg in, at −19.5° at the leg's end, back at −25° after the return leg; the right beam still travelling at 9s) and continuity (both beams sampled every 200ms for 26s of sway — past the old wrap — no step of a degree or more). |
| Check (a) — flightCoverSettle 300ms vs the shell's awaited push | CONFIRMED REAL, FIXED | app.dart's openers (`_openContinue`, `_openPuzzleFromWall`) await the loader / DAO / entitlement BEFORE pushing, so on a slow phone the fixed 300ms-from-the-call timer stepped the piece away before any route existed and the hole stood open again. The step-away now OBSERVES the cover: a 50ms poll watches Home's route; once another route stands over it, the piece steps away after the same 300ms settle; a pop-back before the settle restarts the wait; a 5s fallback steps the piece away if no cover ever comes (a dropped navigation must not block later flights). home_flight_test.dart: the Continue case's stub now pushes a route 800ms after the open — at open+300ms the piece still stands in the hole (red on the old code), mid-transition it still covers, and only after the cover settles is it gone; the Menu/Archive case pushes at once and pops back before its Archive tap. Declared downstream adaptations: cases whose harness pushes no route now run out the fallback (the F4 intro case, the second-tap and Play flight cases, the 3x3 F3 case's tail), and gallery_wall_test.dart's item-21 walk waits the fallback out before its next Swap, the Swap chip's flight guard being the mechanism. |
| Check (b) — the flight face's decode width recomputed per frame | CONFIRMED REAL for the featured face, FIXED; the thumb path checked and cleared | HeroPaintingImage recomputed its decode width from the frame on every frame; the flying face's frame changes size every frame, so its decode re-resolved as it flew and could stand on the placeholder tone. The flight now pins the decode (HeroPaintingImage.fixedDecodeWidth, the 1600 master width), and an invisible prime of that same decode stands in the flight overlay from the first frame, so the face's mount at the turn reads the resolved image from the cache. The thumb path (AdaptiveThumbImage) was checked: its Image plays gaplessly across provider changes, so a re-decode never shows the flat tone there — no change. |
| Check (c) — the turning cells' faces cut by Clip.hardEdge | CONFIRMED against the draft, FIXED | The draft draws each turning face clipped by the piece path on a canvas wider than the cell (prototype app.js: piecePath + clip), so a tab keeps its painting. The intro/idle cells' faces stood in a hard-edge stack that cut the picture to the cell's rectangle. `_cellFace` now clips by the piece's silhouette (the flight face's own treatment) with the inner stack unclipped. A home_intro_test.dart case holds a turned cell's face: its clip path reaches past the cell's right edge and its picture stack reads Clip.none. |
| Doc — the Menu/Archive row of the 8182449134 section | CORRECTED | The row now states the two mechanisms exactly: the Menu disc stays wired and its handler turns the press away at tap time; the Archive line is unwired at build time for the flight's duration. |
| Doc — the case count (progress.md) | CORRECTED | Measured on a pristine tree at head 26b242f (this round, four clusters): 190 + 1,352 + 261 + 461 = 2,264 cases, all passed. The summary comment's 2,264 was right; progress.md's 2,335 overcounted by 71 and is corrected in place, with the correction declared in the entry itself. |
| Doc — progress.md's Home-rework entry | CORRECTED | The entry for the Draft-4 Home rework (chat 28/12/2026) now carries the label that it is not §0 — §0 counts only as Paul's own GitHub comment on the final head. |
| Nit — the piece's opening point 64–92 | FIXED | The settled span is 68–92 × 53–78 of the fox disc: pieceFrom's left edge moves 0.64 → 0.68, and the Continue case's expectation and comment move with it. |
| Nit — the dead right-tab branch in the 6x6 flight case | FIXED | The branch was gated on a right tab the 6x6 missing cell never has (its right edge is a blank, right = −1), so it never ran. The premise is now pinned (shape.right == −1, failing loudly if it ever changes) and the blank's own shape is held: nothing past the right edge, and the notch cut into the edge's middle. The case's face read moves to the landed piece — mid-turn the face stands near edge-on and its bounding box is a sliver whose re-derived path says nothing about the silhouette. A right TAB on the flight remains held by the 3x3 case. |
| Nit — stale comments | FIXED | home_intro_test.dart's header (the pixel reading stands mid-flicker, not "at 1.0s stepped-down") and its beams-pool note (the pool stands OVER the cells; at 0.3s it has barely risen and the 0.9 dark covers all); hero_painting_image.dart's crop-box doc (the cover window is centred vertically in the box, F7 — not pinned to the top). The home_screen.dart flicker comment was rewritten with item 2. |

## Fix round — verdict 8198147952 (review of head f867c87, 30/12/2026)

The verdict first corrects one of its own earlier readings: verdict 8187709150 spoke of the light pool's mark as if it matched the draft's 150ms — the draft's own numbers are a 650ms dark phase, then the pool's fadein (1000ms) delayed by 150ms, so the pool lights at 0.80s. Every finding was re-checked against the code and the prototype before it was touched; the dispositions:

| Case / site | Class | Note |
| --- | --- | --- |
| 1 — the light pool lit at 0.15s, 650ms early (home_screen.dart `_poolOpacity`) | FIXED | The first build read the prototype's 150ms fadein delay as an offset from the theatre's own start, so the pool began climbing at 0.15s and stood risen as the dark lifted at 0.65s. The prototype starts the fadein only when its second phase begins (app.css `#stage.intro-1 .light .pool`: `fadein 1000ms 150ms both`; app.js `INTRO_DARK = 650`), so the pool climbs 0.80s → 1.80s. `_poolOpacity` now stands at 0 until 0.80s and climbs over the same second; its doc says so. home_intro_test.dart gains a case reading the beams painter's pool at the marks — 0 at 0.79s, 0.5 at 1.30s, 1 at 1.80s: RED on the old code (0.64 standing at 0.79s), green now. (The row's title first read "lit 150ms early" — the first build lit the pool at 0.15s, 650ms before the mark; corrected at 8201312965. The case's 1.30s reading moved to the draft's ease-out, ~0.68, in the 8201228560 round below.) The mid-flicker pixel case is recalibrated for the half-risen pool at 1.30s (reads 63, measured; its (45, 85) window stands), and the 0.3s cases' note now says the pool has not begun. |
| 2 — the play screen's credit routed through the ALBUM-1 helper (vintage_play_screen.dart `_credit`) | REVERTED — out of scope | The 8187709150 round routed the vintage play screen's credit through `displayCreatorName` together with Home's lines (item 1 of that round's section above). The contract (the ALBUM-1 contract's section 1 scope list — the play screen stands in #205's keeping, out of this step — and section 2.5's closing rule, names in play and on the completion screen follow #205's law) puts the play screen in #205's keeping and this step does not modify it, and the verdict rules the routing outside ALBUM-1's scope. `_credit` is back to `widget.asset.creator.trim()` — the exact line shipped before that round. The helper stays for Home's own lines (the panel and the rotation line through `_creatorLine`), which the contract does cover. Dropping the parenthetical from the PLAY screen's credit belongs to a play-screen step (the #205/#216 line), not to ALBUM-1; the room records the revert plainly, so the earlier section's row is not left standing as if nothing had changed. The revert itself was Paul's ruling in the coordination chat (30/12/2026) — not §0. |
| 3 — this file's Menu/Archive row (line 306) said the flight case "pins both, mid-flight and after" | FIXED by completing the case | After the flight the case re-tapped only the Archive line; the Menu disc was never re-tapped, so the sentence outran the test. The case in home_flight_test.dart now re-taps the Menu disc after the return from the game and holds `calls.menus` at one — the sentence stands true as written, so the row's wording is unchanged. The completed case is green on the pre-round code too: the behaviour was already right, only its pin was missing. |
| 4 — the PR description contradicted the code and the contract (lines 29 and 35), with stale facts at lines 3, 20, 22, 40 | FIXED through the GitHub API | Line 29 said the rotation, Swap and the opening logo stood outside the feat — they were built by the later rounds on Paul's chat ruling (8166379728, the nine-task round); it now says so. Line 35 said a 19/25 gate badge stands on the theme bar under proposal X10 — task 8 of the nine-task round removed the theme bar's small lock and closed X10(ii) as remove-with-no-replacement; it now says so. Line 3 carries the contract's current head; line 20 the lock as it stands (189 entries); lines 22–25 the suite as it now runs at this feat's heads (full suite on the Linux VM, all passing — the first round's Windows numbers and their 17 environmental reds are retired); line 40 the static gates as they stand (green on CI at head `f867c87`, run 52588368044 — the gate paragraph's old failure list is retired). Line 1 no longer lists the static gates among what is pending. |
| Nit — progress.md's 8187709150 entry carried "[FILL]" and a mutant count that outran its own list | CORRECTED in place | The "[FILL]" is replaced by the measured count it stood for (2,264 at `26b242f`: 190 + 1,352 + 261 + 461). The mutant line now reads what was true: six cases red on the old code (the six names it always listed) plus creator_name_test.dart failing to load (the helper did not exist there) — not "7 cases". The correction is declared inside the entry itself. |
| Nit — home_flight_test.dart's header still read ".64/.53" | FIXED | The header now reads the settled opening point ".68/.53 to .92/.78" and cites the settling verdict (8187709150), matching the code at `pieceFrom`. |

## Fix round — verdict 8201228560 (review of head 0f92e48, 30/12/2026) and its correction 8201312965

The correction amends three figures of the verdict (the PR's deleted-file count, the draft's right-beam figure at 1.00s, and the first build's pool mark) without changing the CHỈNH. Every finding was re-checked against the code and the prototype (app.css lines 249–251, 265–267) before it was touched; the dispositions:

| Case / site | Class | Note |
| --- | --- | --- |
| 1 — the beams' brightness rode the light pool (home_screen.dart `_BeamsPainter._beam` drew at `0.34 * pool`) | FIXED | When the pool's mark moved to 0.80s the beams lit late with it: at 1.00s the left beam stood at ~0.20 against the draft's ~1.00. The beams now take their brightness from a new `_beamOpacity`, on each beam's own beam-in clock: 1150ms from its own start (0.71s left, 0.85s right), eased cubic-bezier(.2,.8,.25,1), full at the keyframes' 25% mark (app.css `beam-in1`/`beam-in2`). The painter gains `beamLeft`/`beamRight`; the pool and the vignette keep the pool's strength (the draft fades `.pool` and `.vig` together). home_intro_test.dart gains a case reading both beams at the marks — 0/0 at 0.70s, ~0.93/0 at 0.85s, 1/~0.95 at 1.00s with the pool standing at ~0.31 beside them, 1/1 at 1.15s. Mutants: on the old code `0f92e48` the case stands red (with the re-pinned pool case — exactly two red in the file); with `_beamOpacity` mutated to return the pool's strength on the new code it stands red again. |
| Nit — the pool's climb was locked linear; the draft's fadein is ease-out (home_screen.dart `_poolOpacity`, home_intro_test.dart) | FIXED | `_poolOpacity` now applies `Curves.easeOut` (the CSS `ease-out` curve) to the 0.80s→1.80s climb; the pool case's 1.30s reading moves 0.5 → ~0.68 and its comment says why. The mid-flicker pixel case is recalibrated for the eased climb and the beams standing over the cells: reads 65 (measured; it read 63 on the linear climb), its (45, 85) window stands. |
| Nit — "lit 150ms early" / "not 0.65s" stood in four places (home_screen.dart `_poolOpacity` doc, this file's 8198147952 row, progress.md's 8198147952 entry, the pool case's name) | CORRECTED in place | The first build lit the pool at 0.15s — 650ms before the draft's 0.80s mark (correction 8201312965). All four texts now say so; no code changed at those points beyond items 1 and the ease-out above. |
| Nit — the PR description's counts (GitHub API) | FIXED | Line 3's base is the current merge-base `1116dc6`, not `1fdbc2e`. Line 17's gallery_wall count is 47 cases, not 18. Line 19's deletion count is the PR's real diff against its base: 24 files deleted (2 lib sources, 9 test files, 13 golden images) — the two UI test files the old text listed as deleted were only modified. Line 38 no longer lists X10 and the warm glow as pending: X10(ii) stands closed in the defaults section and the glow's default stands chosen there. Head, lock count, suite count and the CI line are updated to this round's figures. |
| Nit — `displayCreatorName`'s doc and its test said "only the printed line" / "every display form" (asset_loader.dart, creator_name_test.dart) | FIXED | After the play-screen credit's revert (8198147952 item 2) the helper serves Home's lines only. The doc now scopes it so, and the manifest case's name says the helper drops the parenthetical from each of the eight — the play screen's credit prints the name whole. |

## Fix round — verdict 8207694370 (review of head 9780eb2, 30/12/2026)

The verdict is OK on the code/test scope at `9780eb2` (CI 5/5), with pre-squash nits. Every finding was re-checked against the code and the prototype before it was touched; the dispositions:

| Case / site | Class | Note |
| --- | --- | --- |
| Nit 1 — the PR description's stale base/head/counts (GitHub API) | FIXED | Line 3 now carries the current base — main as it stands after the `82c5530` merge (#216) — and this round's head; the lock reads 192 entries; the suite reads 2,804 cases; the pending section names the merge conditions in order: PR #211 merges first, then §5.2 (A23 acceptance) and §5.3 (the X7 confusion test) still stand open, with the 1b rulings. The code review no longer stands in the pending list: it closed OK on the code/test scope at this verdict. |
| Nit 2 — unlabelled rulings: progress.md's branch-update entry read "đúng quyết hoàn nguyên" and the PR description's line 3 read the draft "đã chốt", neither labelled | FIXED | Both now carry the label where they stand: the revert was Paul's ruling in the coordination chat (chưa phải §0), and Draft 4 was settled in chat (chưa phải §0). The same label is added to this file's 8198147952 revert row. The branch-update entry's tail also still read "Chưa push" two heads after the branch had been pushed; it and the Static-gates entry now record the push (`9780eb2`, CI 5/5) as it stands. |
| Nit — the beams' sweep ANGLE ran linear while the draft eases it (home_screen.dart `_beamAngle`) | FIXED | Checked against the prototype before touching: `beam-in1`/`beam-in2` run `1150ms … cubic-bezier(.2,.8,.25,1)` over the whole animation, the transform included (app.css lines 250–251, 266–267), so at 1.00s the left beam's eased angle is −68 + 43 × 0.746 = −35.9°; the code's linear interpolation stood at −57.2° — the reviewer's ~22° is right (measured difference 21.2°). `_beamAngle` now applies the same `Cubic(0.2, 0.8, 1 / 4, 1.0)` as `_beamOpacity`. home_intro_test.dart gains a case pinning both beams at 1.00s (−35.93° / 47.37°): on the linear mutant it stands red at exactly −57.16°. The sway and the hand-over are untouched (at p = 1 the eased value is 1, so the sweep still lands at ±25°). |
| Nit — the beam cases read the painter's fields, never a pixel: a return to drawing at the pool's strength would stay green (home_intro_test.dart) | FIXED | A new pixel case samples ON the left beam's axis at 1.00s (the point rides the painter's own angle, 20% of the layer's height down, over an un-turned wood cell): the glass reads 85 with the beam at its own brightness, 69 on the pool-strength mutant — the case stands red on that mutant (69 < 77) while the field cases stay green, as the verdict said. (A first sample at 15% depth read 90 on both builds — not because the point lay outside the cone: a sample on the beam's axis is inside the cone by construction. It stood on the bright frame at the theatre's top, whose own brightness masks the beam's contribution at that point, so the beam-strength difference does not show there; the beam formula at that point reads ~86/~68, not 90. The case as pinned is unaffected. The probe that found this is recorded in progress.md.) |
| Nit — `beamSwayCentreLeftDeg` (paper_fox_tokens.dart) no longer read anywhere | FIXED — removed | Verified repo-wide first: the name occurred only at its own definition (lib, test, tool, harness). The constant is deleted and its comment block rewritten; the sway is computed from the sweep's end in `_beamAngle`, which never read it. |
| Not touched, per the round's orders | — | The Home "anonymous" vs play-screen "Anonymous" casing stands as it is (the owner rules on it separately); `ci.yml` untouched (the ALBUM-1 step of `check_e_step.sh` stands hand-verified at 19 IDs, as the verdict itself records). |
| Supplement — verdict 8211808501 (review of PR #211 at its head `e5f9655`) named three MENU cases missing from this file: MENU-T1-03 (menu_home_test.dart) | RESTORED-ADAPTED; the drawer circumstance REMOVED-WITH-SURFACE | The no-back rule stands on the new Home as the case pins it: no `BackButton`, no "Back" semantics label, no `arrow_back` icon on Home (the file's header records T1-03 among the cases that keep their assertions on the new surface). MENU-1's old circumstance — "even while the folio drawer stands open", closed by tapping the folio head or by system Back — has no surface left: the folio drawer was removed with the Shelf, so that circumstance leaves with the surface instead of being carried silently. |
| Supplement — MENU-T1-04 (menu_home_test.dart) | RESTORED-ADAPTED; the drawer-kept clause REMOVED-WITH-SURFACE | The standing case pins the surviving behaviour: one tap on the hamburger opens the Menu page once, and the Menu's back disc returns to Home. The contract's second clause — an open folio drawer stays as it was across the round trip — died with the drawer itself, exactly as the test file's own header records ("T1-04's drawer-kept clause died with the drawer: the case now pins the Menu round trip back to Home itself"); the wall-side return is covered by the ALB-T1 cases, as that header also records. |
| Supplement — MENU-T1-52 (menu_shell_test.dart) | RESTORED-ADAPTED; the analytics assert REMOVED (NO-ANALYTICS-1); the drawer clause REMOVED-WITH-SURFACE | The standing case: from Home, open the Animals wall (a1p3 stands locked, read by its Semantics label); Menu → Store; buy → "Owned"; back by the discs twice → the trip ends on the WALL, a1p3's label stands unlocked and the locked label is gone. Two parts of the contract's old wording do not stand: the `paywall_view` exactly-once assert left when analytics was dropped (NO-ANALYTICS-1's menu_shell_test item), and "the drawer stays" became "the wall survives the round trip" — the case's own title carries that ALBUM-1 substitution in its parenthetical. |

## Fix round — verdict 8213672357 (review of head cd933f0, 30/12/2026)

The verdict is CHỈNH: four blockers, all in this file,
plus nits. Every finding was re-checked against the
code before it was touched; the dispositions:

| Case / site | Class | Note |
| --- | --- | --- |
| Blocker 1 — the SHV-T1-10 row's "the wall opens only a SOLVED Masterpiece" | CORRECTED | False as written: an owner opens EVERY Level 1 painting from the wall (lib/services/accessible_puzzles.dart — ownsBasePack returns the whole Level 1 set), and this PR's own ALB-T1-08 through-the-shell case opens an UNSOLVED Masterpiece off the wall's T6 cell. The row now gives the true ground: the pick is filtered by the same access law as the wall (UI4-T1-02's filter), so the card never names a painting the player could not open themselves. |
| Blocker 2 — the "Masterpiece" pill on Home's Continue card, dropped unnamed | NAMED | The pill assert belonged to the Desk's card (SHV-T1-10, UI5-T1-10): the pill died with the Desk (REMOVED-WITH-SURFACE, named in both rows). A pill on HOME's card is not settled law — the contract carries it as a point awaiting the owner's ruling (§8, step 1b, round 13), and ALB-T1-18 pins the Masterpiece Continue case without a pill until that ruling lands. |
| Blocker 3 — WID-PS-04, WID-TS-06, WID-TS-07, WID-TS-11 "replaced by ALB-T1-19" | NOT-REPLACED | No wall or Home case calls meetsGuideline (grep over the wall, Home and theme tests: 0 calls) and no case measures text contrast on the new surfaces; ALB-T1-19 pins layout and tile sizes only, and UI2-T2 pins light/dark invariance (and was changed by this PR, not untouched). The four rows now say so, and the gaps stand in the still-missing list at the end of this section. |
| Blocker 4 — UI31-T1-12 / UI31-T1-13 lost halves unrecorded | RECORDED | New section above for test/features/completion/completion_masterpiece_test.dart: both completion halves stand; the Shelf-tile pill tail (T1-12) and the Shelf-tile geometry half (T1-13) are REMOVED-WITH-SURFACE. This file's count of covered files rises 11 → 12. |
| The duplicate ALB-T1-08 pair (gallery_wall_test.dart) | MERGED | The two bodies were byte-identical (same masterpiece asset, same ModeSelectScreen wiring, same three asserts); the mode select screen takes no solved flag, so nothing on that surface can distinguish the pair. They stand as ONE case whose name carries both states ("solved or unsolved"); the unsolved ENTRY keeps its own case (the through-the-shell case). Suite delta of this round: −1 for the merge, +2 for the new ALB-T1-06 cases below. |
| ALB-T1-06 gaps named by the contract (rounds 12–13): a solved painting whose save remains; an in-progress Masterpiece (T6) | NEW CASES | Two new ALB-T1-06 cases in gallery_wall_test.dart: the solved-with-save cell carries NO wooden piece and reads "…, solved"; the in-progress Masterpiece cell carries the piece, keeps its "?" and reads "Puzzle 24, masterpiece, in progress". Mutants verified at this machine: dropping `!card.solved` from the marker condition turns the first case red (the second stays green); excluding masterpiece cells turns the second red. |
| ALB-T1-20…26 declarations + the ALBUM-1 gate (check_e_step.sh) | DECLARED + GATE WIDENED | The contract's ALB-T1-20…26 cases stood undeclared under their IDs; the prefixes now stand on the rotation cases (ALB-T1-20: gallery_wall_test.dart + home_featured_test.dart), the theatre and flight cases (ALB-T1-21/22: home_intro_test.dart, home_flight_test.dart), the low-landscape case (ALB-T1-23), the plaque case (ALB-T1-24), the panel-name case (ALB-T1-25) and the Home real-render case (ALB-T1-26). The gate's ALBUM-1 branch now reads the ten pinned files (the wall/shell three plus the seven files the new IDs live in — all in tests.lock, none skipped) and loops 01…26; run by hand with the contract file present from the contract branch: OK. Mutant: striking the ALB-T1-26 prefix makes the gate FAIL on exactly ALB-T1-26. ci.yml still carries no ALBUM-1 line — the gate's preamble requires harness/contracts/ALBUM-1.md in the tree, which lands with PR #211; the ci.yml line belongs to the post-#211 update round, through the ci.yml process. Until then the gate is run by hand each round, as here. |
| Code note — hero_painting_image.dart: didUpdateWidget dropped the held clone undisposed | FIXED | On a painting change the widget set `_image = null` without disposing the clone it held, against the class's own discipline on every other path (the listener path and dispose() both dispose). It now disposes the old clone. CORRECTION (verdict 8222260268, blocker 7): this row's closing claim — "no widget test can observe the fix" — was WRONG and is struck: a widget case CAN observe it (ui.Image.debugDisposed, read through imageProviderOverride), and the verdict 8222260268 round adds exactly that case in home_featured_test.dart (a swap disposes the held clone of the painting left behind). The same round corrects the companion claim made for the Swap sites: the five Swap taps cycle the rotation paintings, none of which carries a featuredCrop, so no Swap case passes the fixed branch — the new case drives the featured path directly instead. |
| Code note — PuzzleTile (puzzle_tile.dart) | REMOVED | Zero Dart references outside its own definition (grep over lib/, test/, tool/, harness/); its last surface (the Shelf's folio drawers) was deleted by this step. Its private seals went with it, and the puzzle_progress.dart import it orphaned is removed; puzzle_select_screen.dart's stale doc is rewritten. What stays in puzzle_tile.dart is what living code still reads: shelfDecodeWidth, AdaptiveThumbImage and ShelfLockDisc (the wall's disc). ADDENDUM (verdict 8222260268, blocker 9): the rewritten doc in puzzle_select_screen.dart still carried one false sentence — that the file stands as "the step gates' pinned path" (a grep counts ZERO references to it in tool/ and .github/ at that head). The verdict offered deleting the file or striking the sentence; the room KEPT the file (it is a 16-line library + re-export of puzzle_tile.dart with zero importers — deleting it is the larger blast radius for no reader) and struck the sentence, recording the choice here. The block in puzzle_tile.dart that recorded PuzzleTile's removal also stood as a doc comment fused to ShelfLockDisc's own documentation; it is a plain comment now, and ShelfLockDisc's doc no longer claims the disc is shared with a triptych cell (verdict 8222260268, nit 5). |
| Code note — Reduce Motion read once at arm time (home_screen.dart) | RECORDED, no change | The flag is read where the contract pins behaviour: at arm time (the first Home after the splash) and again at tap time on the flight path. The sway and the resting flips run on their own clocks once armed; no contract case pins a mid-session settings change, so there is no pinned behaviour to fix against. ADDENDUM (verdict 8222260268, nit 7): the mid-session consequence is now stated, since the row was silent on it — if the player turns Reduce Motion ON mid-session, the armed idle clocks are NOT re-read against the flag (_idleClockStatus/_idleFlipStatus do not re-check it), and Flutter 3.50.1's duration scaling shrinks the rests (the 7.6–10.8s idle beats fall to ~0.38–0.54s): the lone cell flips FASTER, it does not stop. Recorded as the standing behaviour; no code change (still no contract pin for a mid-session change). |
| Code note — app.dart "Next painting" may lose a step | FIXED on verdict 8222260268 (was: RECORDED, no change) | This round's original conclusion — "no interleaving that loses the step could be constructed" — was WRONG and is struck (verdict 8222260268, blocker 1). The interleaving stands in onThemeChanged, not in the Next-painting path itself: the wall reports its standing room once per screen life (_reportStandingTheme), and a remount's report of the SAME room — the wall rebuilt behind a returning game, on the "Next painting" road — rotated the session UNCONDITIONALLY, so a slow entitlement answer in _openPuzzleFromWall's guard found session.alive already false and stood down: the tapped painting never opened. Fixed in the verdict 8222260268 round: the session rotates only on a REAL room change (the remember-write still happens on every report — the in-progress-rule case pins that), and a new shell case in gallery_wall_test.dart pins the slow-answer road (red on the unconditional-rotation mutant, green on the fix). The rest of the original reading stands: _openNextPainting reads _wallSession at call time, after popUntil and the settle delay; _openPuzzleFromWall re-checks session.alive and context.mounted after every await and releases _navInFlight on every exit (the S3-09b pattern). |
| Code note — nextLevelLocked | RECORDED, no change | Computed into ThemeViewModel/GalleryWallData and asserted by another step's locked test (theme_view_model_test.dart), but read by no behaviour since item 8 removed the theme-bar lock. Removing it means changing that step's locked test — outside this PR. |
| Code note — AssetSuggestedProgressProvider / computeSuggestedPrint | RECORDED, no change | No consumer remains in lib/ or test/, but the UI-5/SHELF-VIS contracts name computeSuggestedPrint as the home of the Desk's suggestion law (the SHV-T1-10 row above cites it as the standing record of that law) and theme_progress.dart is a shared file. Recorded; not removed here. |
| Code note — MyApp.themeProvider | RECORDED, no change | A constructor seam no lib code reads (other steps' tests pass overrides into it). Removing it touches those steps' tests — outside this PR. |
| Code note — the Berkshire Swash OFL file | CHECKED, no change | assets/fonts/OFL-BerkshireSwash.txt opens with the font project's own contact line: third-party licence text, not the owner's personal data, and the OFL requires the licence to travel unmodified with the font. (The scan's "/home/" matches are the repo's own features/home paths, as the verdict itself notes.) |
| Citations and labels | CORRECTED | UI4-T1-09 (brightening = ALB-T1-02/11 + ALB-T1-03, not ALB-T1-01/14); the folio paragraph (the disc = ALB-T1-04 + ALB-T1-03, not ALB-T1-02/03; the focal file re-verified byte-identical to main); SHV-T1-02 (ALB-T1-01 + ALB-T1-04, not /02); SHV-T1-08 (its file is ADAPTED by this PR, not untouched); UI1-OVF-06 (the wall's surfaces run from 360×740, not 320dp); the 8198147952 revert row (the contract cited by section — §1 scope list and §2.5 — not by line); the beam pixel note in the 8207694370 section (the 15% sample stood on the bright frame, whose brightness masks the beam there — not "outside the cone's reach"; the formula at that point reads ~86/~68, not 90). MENU-T1-02 and MENU-T1-06 rows added to the menu table. progress.md: the 8175943450 entry's two unlabelled citations and the 8198147952/8201228560 entries' direction labels now carry the chat label (decisions in the coordination chat, not §0); the 8207694370 entry's stale "Chưa push" tail now records head cd933f0 as pushed, CI 5/5. The PR description is re-synced (Home's plaque/disc line, the full list of 15 new test files, the 1b wording for the Home→wall path, the chat label on the 19/25 badge line, this round's figures). |
| Still missing (named gaps — NOT replaced, NOT closed by this round) | OPEN | (i) A meetsGuideline case (labelled + Android tap target) over the wall/Home surfaces — the guideline halves of WID-PS-04 and WID-TS-06/07. (ii) A text-contrast measurement on Home or the wall — WID-TS-11. Both need new harness work on the new surfaces; this round records them instead of claiming replacements that do not exist. |

## Fix round — verdict 8222260268 (on head `40589ad`)

CHỈNH: 10 blockers + 17 nits. Every point is handled
in this one round; what could not be closed is named
in the still-missing list at the end, not dropped.

| Item | Class | Note |
| --- | --- | --- |
| Blocker 1 — the "Next painting" record named the wrong event | FIXED (text + code + case) | The 8213672357 round's code note (above, corrected in place) concluded no interleaving loses the step; the losing event is the wall's SAME-room re-report on a remount rotating the session while a slow entitlement answer is still out. app.dart: the session now rotates only on a real room change; the remember-write still happens on every report. New shell case in gallery_wall_test.dart (group shell (ALB-T1-18)): a gated entitlement + a same-room re-report mid-guard — the tapped painting still opens. Mutant: restoring the unconditional rotation turns the case red. |
| Blocker 2 — accessibility rows claimed replacements that do not exist | CORRECTED + gaps named | SHV-T1-11, UI5-T1-25, SHV-T1-06 split into a carried half and a NOT-REPLACED half (rows above); UI5-T1-14 named NOT-REPLACED in the folio paragraph; UI4-T1-05's merged-node half NOT-REPLACED; UI4-T1-09 rewritten from the case's own words ('a solved tile carries the seal, an unsolved tile the frame — never colour alone'). Every NOT-REPLACED half stands in this section's still-missing list. |
| Blocker 3 — "Home has no accessibility case" was false | CORRECTED | Four standing cases named (WID-ST-13, WID-PP-05, UI2-T3-09, MENU-T1-46) in the host-port section above; WID-PS-04 and WID-TS-11 rescoped: the gap is the WALL and Home-with-a-painting-standing only. |
| Blocker 4 — deleted cases without rows; the header count | CORRECTED | Seven WID-TS rows added (01, 01b, 02, 03, 05, 08, 09) in the theme_select table; the header count is 35 (9 deleted + 26 changed against main `82c5530`); the five host-port files have their own section above. |
| Blocker 5 — SHV-T1-10 cited an ALB-T1-18 case that did not exist | CASE WRITTEN | home_continue_test.dart: 'ALB-T1-18 a Masterpiece Continue card on Home' — the shipped Animals Masterpiece (a1p24, 'Peaceable Kingdom') as the Continue card: the thumb stands as the board's picture, the real name stands, NO pill stands anywhere on Home, and a cell-centre pixel reads the source within ±2 of 255 in BOTH themes (the contract's own clean state (i): Reduce Motion on; the sample avoids the piece lines, the cut edges and the missing cell, and sits ≥40px inside its stripe). The SHV-T1-10 row now cites a case that exists. |
| Blocker 6 — WID-TS-06/07 cited the wrong measuring case and the withdrawn round 3 numbers | CORRECTED | The rows now cite ALB-T1-14 and carry the round 4 table (measured at `b6e59be`, before task 7): 360×740 Landscapes 41.05 the tightest, Space 48.75; 375×667 Space 41.34 at the real grid area 343×420. The two stale-number comments in gallery_wall_test.dart (the optimum block and the layout-fixture block) are rewritten to the same table; the (343, 324) layout-fixture datum itself is untouched — it is the layout function's own fixture, not a wall measurement. |
| Blocker 7 — the hero-dispose record was wrong twice | CORRECTED + case | The 8213672357 code note above is corrected in place: a widget case CAN observe disposal, and the Swap sites never pass the fixed branch (no rotation painting carries a featuredCrop). New case in home_featured_test.dart: a swap disposes the held clone of the painting left behind (debugDisposed, through imageProviderOverride) — green on the fix; the pre-fix code held the clone undisposed by construction. |
| Blocker 8 — the false "the wall opens only a SOLVED Masterpiece" comment in home_continue_test.dart | CORRECTED | The comment in the Masterpiece unit case now states the true law (an owner opens EVERY Level 1 painting from the wall; the secrecy is the UI4-T1-02 access filter), and records that the old sentence is struck on this verdict. The file is re-pinned in tests.lock. |
| Blocker 9 — puzzle_select_screen.dart's false gate-path sentence | CORRECTED (file kept) | The sentence is struck and the file records why it was false (zero references in tool/ and .github/). The file is KEPT as a re-export — the smaller blast radius; the choice is recorded in the PuzzleTile row above. |
| Blocker 10 — gallery_wall_real_render_test.dart's header contradicted itself on ALB-T1 IDs | CORRECTED | The header now says plainly: the wall cases in the file carry no ALB-T1 IDs; the Home case carries ALB-T1-26 because the contract declares that ID for it. The file is re-pinned in tests.lock. |
| Nit 1 — personal names in this round's new text | CORRECTED | Role language throughout the new text: the classification 'Citations and labels' row (1 spot), progress.md's 8175943450 entry (2 spots) and 8213672357 entry (2 spots), and the direction labels the previous round added to the 8198147952/8201228560 entries (2 more of the same kind, converted with them — 7 in all). The PR description's four spots are converted the same way. Older text that predates the rule stands as written, per the owner's ruling. |
| Nit 2 — the ALBUM-1 gate comment said "all three" | CORRECTED | tool/check_e_step.sh: the branch comment now reads "carries all ten pinned test files" (the gate reads ten files). |
| Nit 3 — formatSolvedDate + PuzzleCardViewModel.solvedAt are dead | RECORDED, no change | Grep-verified: no reader in lib/ or test/ outside their definitions (the other hits are the database layer's own solvedAt). UI-4 §2.4 names both, so they are recorded here as kept dead code — the computeSuggestedPrint precedent — not removed under this PR. |
| Nit 4 — AssetPuzzleProgressProvider + AssetThemeProgressProvider are definition-only | RECORDED, no change | Named here with the same status as the other recorded dead code: definitions stand, no living reader in lib/. |
| Nit 5 — ShelfLockDisc's doc + the fused PuzzleTile block | CORRECTED | Done in puzzle_tile.dart (see the PuzzleTile row above): the removal block is a plain comment; the disc's doc describes the wall's disc and its SHELF-VIS-1 defaults without the triptych claim. |
| Nit 6 — HeroPaintingImage._resolveSource leaked the old source's size listener | FIXED | The listener is now held in a field and dropped on a painting change, on dispose, and on the error path (before, it was removed only when it fired). |
| Nit 7 — Reduce Motion mid-session consequence unstated | RECORDED | Stated in the Reduce Motion row above: the armed idle beats shrink to ~0.38–0.54s under Flutter 3.50.1's scaling — faster flips, not a stop. No code change. |
| Nit 8 — the desk paragraph pointed at "the SHV-T1-10 row above"; UI5-T1-10's marks unlisted | CORRECTED | 'Below', and UI5-T1-10's three marks are listed in the desk paragraph (pill, gold border, the label word — the last NOT-REPLACED on Home's card). |
| Nit 9 — SHV-T1-02 classed SUPERSEDED against contract §3 | CORRECTED | REMOVED-WITH-SURFACE (see the row). |
| Nit 10 — SHV-T1-08's dropped triptych clause unnamed | CORRECTED | Named in the SHV-T1-08 row. |
| Nit 11 — ALB-T1-06 still owed the contract's T8, T5, T9 cells | CASES WRITTEN | Three new ALB-T1-06 cases in gallery_wall_test.dart: T8 (Masterpiece solved, still holding a save: opens, no wooden mark, the seal stands, gold border, label '…, masterpiece, solved'), T5 (an ordinary locked tile with a save: the seal stands, no wooden mark, label '…, locked'), T9 (Masterpiece locked with a save: the seal and the gold border stand, no disc, no wooden mark, label '…, masterpiece, locked'). The head already carried T3 (solved with a save) and T6 (Masterpiece in progress). |
| Nit 12 — ALB-T1-23 and ALB-T1-26 measured less than they declare | CASES EXTENDED | ALB-T1-23 (home_landscape_geometry_test.dart) now asserts the painting-left / text-right limb at both low-landscape surfaces and both text scales (the un-ID'd case in home_title_fit_test.dart measured a non-§4 surface; it is not the pin). ALB-T1-26 (gallery_wall_real_render_test.dart) now asserts the Archive line's semantics label at every surface, 200% text included (unanchored: the node merges with the hero's in that tree). |
| Nit 13 — three stale sentences in progress.md's older ALBUM-1 entries | CORRECTED in place | The 8151160070 entry (the struck "wall opens only a SOLVED Masterpiece" reasoning), the 8198147952 entry (the contract cited by line numbers — now cited by section: §1 scope list and §2.5), the 8207694370 entry (the 15% beam sample "outside the cone's reach" — it stood on the bright frame, whose brightness masks the beam there). Each carries its correction where it stands. |
| Nit 14 — the 8175943450 entry quotes a label the source comment never used | CORRECTED in place | The entry now records that 'chạm dừng bị nuốt' is the classification row's shorthand, not the words of comment 8166379728 (task 4 reads: stop at once, every cell back to the painting face, then task 5); the reading itself was settled by adjudication 8182449134. |
| Nit 15 — the 8220767998 summary and the PR description claimed more than was done | CORRECTED | The correction stands in this round's issue #2 summary, answering verdict 8222260268 directly: the earlier summary's 'no point left silent' was wider than the round's own record (this verdict's ten blockers stood in it), and its self-check item 2 claimed no line-number citations while the summary itself cited 'line 118'. The PR description is re-synced to this head. |
| Nit 16 — the follow-on list in 8220767998 was incomplete | RECORDED in full | The full follow-on list stands at the end of this section. |
| Nit 17 — seven test files reformatted without declaration | DECLARED | Across `cd933f0..f4402bb` these seven files changed by formatting only (+751/−797 lines in all, no assertion changed): gallery_wall_real_render_test.dart, home_featured_test.dart, home_flight_test.dart, home_intro_test.dart, home_landscape_geometry_test.dart, home_plaque_test.dart, home_title_fit_test.dart. (gallery_wall_test.dart's +134 in the same span is real change, not format.) |
| Still missing (named gaps — NOT replaced, NOT closed by this round) | OPEN | (i) A meetsGuideline case (labelled + Android tap target) over the WALL and over Home with a painting standing — the guideline halves of WID-PS-04, WID-TS-06/07, UI5-T1-25 and SHV-T1-11. (ii) A text-contrast measurement over the wall and over Home's panel/hero text — WID-TS-11's remaining half (Home's chrome is measured by MENU-T1-46). (iii) The lock disc's contrast (≥3.0 both directions) on the wall — the unmeasured halves of SHV-T1-06 and UI5-T1-14. (iv) A merged-single-semantics-node case for Home's Continue card — UI4-T1-05's remaining half. (v) The wall's 'Loading' semantics state pinned by a case — WID-TS-08. (vi) The wall's Try again reloading, pressed by a case — WID-TS-09's remaining half. (vii) The word 'masterpiece' in Home's Continue hero label — UI5-T1-10's remaining limb. Each needs new harness work on the new surfaces; this round records them instead of claiming replacements that do not exist. |
| Follow-on work (the full list, nit 16) | OPEN | From contract §5.1 and the gate's own terms: (a) an ALB-T1-18 case with the vintage flag OFF; (b) an ALB-T1-13 case standing independent of the wall's other cases; (c) the '· NO. n' line on the side panel (the low-landscape layout) pinned by its own assert; (d) the ALBUM-1 gate widened from 26 to 28 IDs, with home_hero_test.dart and gallery_theme_bar_test.dart added to its pinned file set. These belong to the rounds after this one; they are listed here so the record carries them whole. |
