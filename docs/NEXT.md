# Where to pick up

For a fresh session: read this. The newest work is under **Added 2026-11-14** below; each
item names its tests. Don't re-read the whole codebase.

**Platform: the first release is iPhone only** (decided 2026-11-14). An iPad runs it in its
iPhone window; Android and Steam come later, so their presets are kept but not prepared.

Every feature on [`next-features-roadmap.md`](next-features-roadmap.md) now has at least a
first version, and all seven immersion packages of
[`game-feel-and-immersion-roadmap.md`](game-feel-and-immersion-roadmap.md) have a first slice.
The kingdom has its own plan in [`kingdom-plan.md`](kingdom-plan.md).

**What's left:**
- Painted art: the three capital plates, result/remembrance vignettes and village/castle
  plates ([`artwork-roadmap.md`](artwork-roadmap.md) Packages B and C). They need the external
  illustration workflow the portraits used; the marshal map markers are done in pixel art.
- Deeper slices: rebellion inside a realm; a mix-group sound system for battles. (Crown
  courts and granting crown fiefs are in: `docs/crown-court-and-muster-plan.md`,
  `tests/crown_court_tests.gd`.) (Siege engines are in: `docs/siege-engines-plan.md`.) (The lords' talk was rewritten: every beat in four voices, `scripts/data/lord_lines.gd`.) (Movement cycles
  are in: a four-frame stride; see the end of `game-feel-audit.md`.)
- Release (iPhone): it has run on a real iPhone, and the Apple Developer account is set up.
  See the checklist under **Added 2026-11-14**: the frame rate measured on the oldest
  iPhone to be supported, TestFlight, and a playtest.
- [`playtest-audit.md`](playtest-audit.md), six code-traced passes from different players'
  seats: the default suite and every screen have now run in Godot (no script errors, iPhone
  SE and tall iPhone, 100% and 150% text). Still to confirm: campaign pace (`--autoplay`,
  `--world`), touch and saves on a device, and the `--balance` failures listed below.

## State (on `main`)

- Phase 3 is done; every gate passes.
- Phase 4.1 (owners, wars, 21 settlements, save v5) and 4.2 (lords on the map) are done:
  see their "As built" notes in `docs/phase-4-plan.md`.
- Phase 4.3 is done:
  - Garrisons grow daily from treasuries, save accurately, and show in descriptions.
  - Marshal expeditions: saved membership, timed gathering, joint travel, and aggregate battles.
  - Sieges with walls (castle ×1.6, town ×1.4), ladder/ram prep, defender food starvation,
    relief battles, auto-resolved assaults, and settlement ownership transfer.
  - Attacking survivors stationed into garrison 1:1 (soldier conservation), bound villages follow,
    fief-holders become landless upon seat loss, capital relocates, and 15-man village militia resists raids.
- Phase 4.4 is done:
  - War weariness tracks losses, burnings, captures, and casualties; decays during peace.
  - Peace treaties, 30-day truce enforcement, and daily tribute transfers (20 days).
  - Autonomous war declarations for rested rivals; Ryumon Shogunate balance-of-power intervention when a mainland realm holds >= 4 of 6 mainland seats.
  - War Sheet on the map screen showing active wars, truces, tributes, realm strength/weariness, and recent chronicle events.
  - Fully deterministic save/load persistence. Verified with `tests/politics_tests.gd` (31 tests pass).
- Phase 4.5 is done:
  - Realm & lord relations (-100 to 100), 30-day mercenary contracts ("Offer your sword"), scaled daily stipend, employer war alignment, hostile settlement market bar, warband financial forecast integration. Verified with `tests/mercenary_tests.gd` (37 tests pass).
  - Meeting lords on the road (hostile lord road interception, withdrawal odds / ridden down, friendly lord dialogues, following armies).
  - Combined allied battles: `FIELD_CAP = 12` active squads per side with dynamic rear-edge reinforcements via `reserve_queue`. Allied lord squads fight under autonomous AI `Commander` (`allies_only = true`), drawn with cyan trim, excluded from tray orders.
  - 1:1 conservation of allied casualties via `return_allied_losses()`, auto-resolve loss attribution, spoils and contract capture bounties. Verified with `tests/combined_battle_tests.gd` (48 tests pass).
- Phase 4.6 is done:
  - Lord capture & mortality rolls: 70% capture on guard break / army collapse, 5% rare battlefield death triggering ancestral house heir succession.
  - Captive lords in baggage: held in party custody, rendered in Warband screen and Map HUD header.
  - Ransom negotiation options: after 48h captivity, envoy arrives offering ransom scaled by renown ($150 + \text{renown} \times 2$). Player can Accept Ransom (treasury transfer), Deliver to Employer (contract bounty + relation), Release for Honor (+20 lord / +15 realm relation, +10 renown), or Keep in Chains.
  - AI inter-realm captures and auto-ransoms: AI lords take prisoners in auto-resolve; after 72h treasuries settle ransom and lords return home.
  - Lords who remember & grudges: memorial logs `killed_by_lord_id` and `killed_by_lord_name` when captains die; lords gain grudge, actively hunt the player on the map (`grudge_hunt`), sneer past blood in road dialogues, and fight with altered temperament (+15 morale shock resistance for daring lords).
  - Memorial vengeance: defeating, capturing, or slaying grudge lords resolves the grudge, creates a vengeance chronicle entry, and marks memorial records with `avenged = true` and deeds.
  - Fully deterministic save/load persistence. Verified with `tests/prisoner_and_grudge_tests.gd` (68 tests pass).
- Phase 4.7 is done (Phase 4 complete):
  - Map readability on phone: party size scaling by strength, armies grouped, bandits faded at wide zoom, fluttering heraldic banners by owner, animated siege camps and burned villages.
  - The Chronicle: last 30 world and player events (`ACTIVITY_LIMIT = 30`), categorized into wars, sieges, battles, and company deeds, viewable directly from the map HUD with filter tabs.
  - Sound cues: war horn on declaration, rhythmic siege drums near active sieges, and fanfare stinger on settlement conquest.
  - Performance & path caching: $O(1)$ Dijkstra route caching in `_path_cache`, with automatic invalidation on settlement conquest.
  - Documentation and test suite: verified by `tests/integration_and_polish_tests.gd` (48 tests pass).
- Phase 4 is complete! All milestones (4.1 through 4.7) implemented, integrated, and verified.
- Phase 5 is done (Captains & Men):
  - **5.1 Recoverable Troop Casualties & Healing**: Tactical battle and auto-resolve losses split into 50% killed and 50% wounded. Wounded soldiers travel in baggage (`squad.wounded`), consume rations and wages, and heal naturally over time (1 man per squad every 12h marching; 6h resting in camp/settlements). Recovered troops preserve their earned XP, avoiding town recruitment dilution.
  - **5.2 Casual Mode Campaign Setting**: Explicit toggle in Settings and New Campaign (`casual_mode: bool`). When active, captains who fail the death roll suffer a severe wound (`wounded = 3` battles, lasting scar logged in history) rather than permanent death, while regular soldiers take casualties under standard rules.
  - **5.3 Captain Specializations & Promotions**: Veterans (5 battles or 15 kills) qualify for earned specialization tracks: Scout (+30% sight, exact enemy strength revealed, 50% reduced ambush risk), Quartermaster (-20% food consumption, +15% spoils, halves desertion risk), Drillmaster (+25% squad XP, cuts recruit dilution in half), Champion (+15% squad melee damage, captain +25% HP, reduced fall shock).
  - **5.4 Unique Named Heroes (Companions)**: Three authored wanderers in taverns (Sir Katherine of the Pale in Highcliff, Tariq Windrunner in Khalun, Mori the Unbroken in Kurogane) with distinct portraits, dialogues, backgrounds, and hiring mechanics.
  - **5.5 Bond Reflections & UI Polish**: Authored camp reflection vignettes for C, B, and A bonds; wounded soldiers rendered on Warband roster (`14/20 (+4 wounded)`); profile specialization promotion picker.
  - **Test Verification**: Verified with 4 new dedicated test suites (124 tests total, 0 failures):
    - `tests/casualty_and_healing_tests.gd` (32 tests pass)
    - `tests/casual_mode_tests.gd` (20 tests pass)
    - `tests/captain_development_tests.gd` (31 tests pass)
    - `tests/hero_companion_tests.gd` (41 tests pass)
- **Settlement Jobs & Local Contracts (Feature 8)** is done:
  - Three core reusable contract templates for independent company work between wars:
    1. `hunt`: "Bounty: Hunt Marauders" (160 silver, 5 renown, 5 standing, 72h deadline, nearest live roaming bandit band). Auto-completes upon battle victory; cancels fairly without penalty if target is eliminated by another lord/militia.
    2. `courier`: "Courier: Urgent Dispatch" (110 silver, 3 renown, 5 standing, dynamic travel deadline scaled to distance). Delivers sealed dispatches to magistrates, bailiffs, or elders at distant settlements.
    3. `relief`: "Relief: Village Provisions" (80 silver, 5 renown, 10 standing, 96h deadline). Delivers 15 food rations to dry village granaries, replenishing local recruit offers.
  - Strict 3-job cap (`MAX_ACTIVE_JOBS = 3`) and 72h refresh timer (`REFRESH_HOURS = 72.0`). Safe abandon mechanic prevents silver/standing exploits.
  - UI integrations: notice board offers and deliverable contract claim cards on `settlement_screen.gd`, active tasks and deadlines in `main_menu.gd` Warband screen, and campaign guidance in `game_state.recommendation()`.
  - Chronicle activity feed integration (`job_completed` deed events) and complete save/load persistence.
  - Verified with `tests/settlement_jobs_tests.gd` (70 tests pass, 0 failures).
- **A First Fief Before a Kingdom (Feature 12)** is done:
  - Vassalage & Fealty: sellsword company swearing fealty requires renown >= 50 and standing >= 20 with employer/friendly realm. Converts 30-day mercenary contract into permanent vassalage (`world.player().faction = realm`). Available unassigned crown villages/castles granted by crown decree with cultural titles (*Lord*, *Emir*, *Jito*).
  - Estate Economy & Production: daily settlement taxes (50 base for village, 90 for castle) and granary food rations (12 base for village, 20 for castle). Estate storage holds up to 1,500 silver; collected on-site via `collect_fief_taxes()` and `collect_fief_food()`.
  - Garrison Management & Soldier Healing: player can station roving squads into estate garrison and withdraw them, respecting squad caps and preserving at least 1 field squad. Stationed garrison squads heal 1 wounded soldier daily in `_fief_day()`.
  - Manor Improvements & Reconstruction:
    - `granary`: +15 food/day, storage expanded to 250 rations (300 silver).
    - `fortifications`: +15 militia, +35% defense strength (450 silver).
    - `mill`: +30 silver/day taxes (400 silver).
    - `repair_fief`: reconstructs burned/raided village, clearing damaged state (200 silver).
  - Loss, Recapture & Raid Defense: stationed garrison squads and fortified palisades resist and repulse roaming lord raids in `world_sim._burn()`. Fief marked as `lost = true` when settlement is captured by enemy realm in `set_owner()`; restored to governance when liberated.
  - UI Integrations: dedicated "Your Fief & Manor" overview card on `settlement_screen.gd` with treasury/granary collection, garrison transfer roster, and improvement builders. Warband screen estate overview card on `main_menu.gd`. Strategic recommendation guidance for uncollected taxes and ruined estate reconstruction in `game_state.recommendation()`.
  - Chronicle events (`fief_granted`, `fief_defended`, `fief_lost`) and complete save/load roundtrip persistence.
  - Verified with `tests/fief_tests.gd` (62 tests pass, 0 failures).
  - The fief's picture and Fief tab ([plan](fief-manor-plan.md)): built improvements are painted
    into the settlement vista for every culture's village and castle (a granary, a palisade and
    watchtower, a mill with a turning wheel and market stalls), with a flash and dust when one is
    built. The Fief tab is cards: stores as meters that warn when full, garrison rows with faces
    and wounds, a station sheet instead of a button per squad, Manor rows with a plate of each
    building, and renouncing behind a confirmation. The Warband's fief card shows the place.

## Added 2026-11-14: iPhone-only release prep

Built (tests: `opening_tests`, `menu_tests`, `text_scale_tests`):
- The iOS preset is iPhone only, takes its version from `project.godot`, answers the
  encryption question in the Info.plist; no preset exports `docs/`, `tests/` or `tools/`.
- Settings shows the version at the bottom. Its Developer options and `-- --autoplay`
  (which starts a new campaign over the saves) exist in debug builds only. The battle times
  the renderer only for the performance readout.
- Layout fixes from the screen audit at iPhone sizes: the first-run Begin button stays on
  screen at the bottom; the battle's hint keeps clear of the slow-time tab and waits behind
  a ground or objective card; tab words no longer break in two at big text (a long word's
  tab gets more of the row, "Court · 2" holds together, and `text_scale_tests` now fails a
  word too wide for its line, with 8 px to spare for a phone's rendering: it catches the
  old "Companie / s"); map plates by the screen's edge slide into view and step out of each
  other's way; the map's silver icon keeps its size; the result's captain badge stays on
  the face.

Then, for the App Store:
- **A battle survives the phone closing the game** (`battle_resume_tests`). Every order the
  battle screen gives goes through `BattleSim.command`, which journals it with its step
  (squads and engines by id); the battle is seeded, so `BattleSim.replay` fights it again,
  man for man. `GameState.battle_resume` keeps the battle's setup (packed with
  `var_to_bytes`, so ints and Vector2s come back exactly) from its start, and its journal
  whenever the game goes to the background or closes. After a relaunch Home's Continue
  reads "Back to the battle"; the battle is fought back behind a "Back to the field" cover
  (about 60 ms of it a frame) and waits, paused. A battle the map sets up since always wins
  over a kept one (`battle_waiting` needs the pending battle empty, as it is after a
  load). This also ends the free retry from force-quitting a battle in Ironman.
- **Credits & licences** in Settings (`menu_tests`): the samples (CC0), the fonts (OFL,
  `assets/fonts/OFL.txt`, now in every preset's include filter), Godot's notice and every
  engine part with its licence, from `Engine.get_copyright_info`; a licence's words open on
  a tap, reflowed for the phone.
- **Battery** (`frame_pacer_tests`): `scripts/ui/frame_pacer.gd` (under `Scenes`) draws 30
  frames a second once nothing's been touched for 2 s and the screen isn't moving by itself
  (`keeps_full_pace()`: the battle fought, the map while time runs, Home's opening). Off
  headless and under Movie Maker. The map saves every 30 s on the road (was 5 s; a save is
  about 9 ms here after 40 days), as well as on arriving, encounters and backgrounding.
- **Store material** (`store/`, ignored by Godot): the listing to paste
  (`app-store-listing.md`: subtitle, keywords, description, privacy and age-rating answers,
  review notes), `privacy-policy.html` (fill `SUPPORT_EMAIL`, host it), eight 1290x2796
  screenshots, made by `tools/store/screenshots.sh`; `tools/store/preview.sh` makes the 25 s
  portrait app preview (886x1920, not committed).

**Romance portraits redrawn in the lords' style** (`portrait_scale_tests`,
`game_feel_tests`): Edda, Farah and Kaede are drawn in code by `tools/portrait_kit/`
(`assets/portraits/rig/README.md`), the way `tools/pixel_kit/` draws the lords, on a grid
1.6 times theirs (192x256, shown at 768x1024). So the faces, hair and clothes are one
style, with more detail than the lords: lids, lashes, ringed irises, shaded lips, hair lock
by lock, cloth with folds, patterns and trims.
- Each has five expressions, six blink and glance faces per portrait, and a sway map.
- Each has everyday, court, travel and wedding outfits, as lists of pieces in
  `rig/outfits.json`; hand-drawn pieces go in `rig/<who>/layers/` over `rig/<who>/template.png`.
- `StoryArt.outfit_for` dresses her: court at a feast she's a guest of (the dance always),
  travel once she's driven from her seat, everyday otherwise.
- The paintings they replace are kept in `assets/portraits/source/` for reference; the
  tools that worked from them (`portrait_rig`, `portrait_wardrobe`, `portrait_faces`,
  `portrait_wedding`) are gone.

What sets them apart from the lords, in the same style:
- hair that flows (large tapered locks with sheen; Edda's waves and ribboned plait, Farah's
  ringlets, Kaede's long straight hair worn down, a small knot behind her crown), and swings
  with her head;
  nothing covers it (no hoods or head scarves), and cloth hangs in curved folds from
  rounded shoulders;
- a pose each (head lean and height, a shoulder let down, her own jaw);
- mouths that open on the words while a line is written (`StoryArt.talking`, the strips
  in `assets/portraits/mouth/`);
- a second, fainter light; marks of their own (freckles, kohl, a beauty mark and red
  lips); and something of each one's work (keys, a seal, a brush);
- winter and mourning dress: `StoryArt.outfit_for` now also follows the season
  (`StoryArt.season`: a 96-day year from the campaign's first day, winter its last quarter)
  and a captain of yours fallen in the last three days (memorials now keep their hour).

Next:
- Nothing else follows the seasons yet (the map, the rooms, what people say).
- Hands in frame were tried and taken out (they read poorly drawn this way); if wanted,
  draw them by hand as layers for one expression.
- The pose is made by sliding rows and columns, so a head can lean but not turn; a turned
  shoulder or a three-quarter body would need the clothes redrawn.
- The trailer and the app preview (neither committed) were cut with older portraits.
- More outfits (a riding habit, a festival dress).

Balance after the tethered-melee merge (`run_tests.gd -- --balance`, 2026-11-14), still failing:
- Kharzani v Ryumon trained armies 29–71 (gate 35–65; it was 38–62 before).
- Objectives: ambush 46%, village 0% (gate 60%; both failed before too). Objective play
  now beats Advance all by 24 points (that gate passes now).
- Horse archers win 6 of 16 branch fights (was 8): the branch check fails.
- The 24-seed river fairness check reads 33% but 192 battles give 47%: the merged test
  fights 96 battles a map.
- Passing, but worth a look: attacking good ground with 15% more men wins 20 points less
  often than on open ground (gate 15), yet on open ground those 15% more men now win 45 of
  72 (it was 66 of 72): numbers count for less since the tethered melee.

Still to do for the App Store (the game has run on a real iPhone and the Apple Developer
account is set up):
- Measure on the oldest iPhone to be supported: frame rate (60, never under 30, in the
  biggest battle), memory, heat over 20 minutes, touch. A debug export (Export With Debug)
  keeps Settings › Developer: *Show performance* puts each battle frame's cost at the foot
  of the field, and *Test battle: 12 against 12* is the densest fight. Then raise the
  minimum iOS, or require an A12, to match what holds up. Also time a battle coming back
  after a relaunch there (a long 12-a-side battle takes several seconds to fight back).
- A TestFlight build for playtesters (raise the preset's build number each upload).
- App Store Connect: `store/app-store-listing.md` is the whole submission, page by page. Still
  to do: host `store/privacy-policy.html` and `store/support.html` (fill `SUPPORT_EMAIL`),
  upload a build, the screenshots and the preview. The app icon is still the simple flag from
  `icon.svg`. The version is 1.0, matching App Store Connect.
- How it's sold: nothing in `docs/paid-features-plan.md` is built; selling upfront needs no
  code, in-app purchases need a StoreKit plugin.

## Added 2026-10-31

Each item below has a focused suite in `tests/`; all pass. `tests/run_tests.gd` last passed in full at
`728a772`; the `--balance` gates are being run (see Latest validation).

- **Fixes first:** the map compiles again (`Captains` preload); captains' scars, new-captain
  hero fields and fallen captains round-trip through saves; friendly lords greet you only
  on the road; the hero bio wraps at 150% text; archers caught in melee shoot at 20% (the
  archer/infantry duel had slipped to 7/12 after soldiers stopped overlapping).
- **Journal** (`journal_tests`): `GameState.commitments()` lists jobs, contract, captives, a
  wedding and the fief with objective, reward, cost, time left and what blocks it; Show on
  map, a pinned card, and `ended_commitments` explaining how promises ended.
- **Camp** (`camp_tests`, `scripts/data/camp_moments.gd`): captains at the fire, light by the
  hour, one optional moment from real events, acknowledged by key in `camp_seen`.
- **Sieges** (`siege_tests`, `siege_presence_tests`): `OBJECTIVE_SIEGE` in the battle sim
  (wall row, gate HP battered by men on foot, cover, hold-until-breach AI, "walls held");
  either side can defend (`siege_defender`). Storm the walls under contract, as a vassal or
  crowned; lead an allied army's assault or hold your fief's walls when the world pauses to
  ask (`world.pending_assault`); friendly lords at the walls join (`siege_allies`).
  `world.siege_info()` feeds the map ring and the settlement sheet.
- **Deeds** (`achievements_tests`, `scripts/data/achievements.gd`): ten deeds, once each,
  with progress and a carried name.
- **Crown** (`kingdom_tests`, `campaign_depth_tests`): `WorldData.CROWN` realm created by
  `declare_crown()`; crown holdings, dues, alliances, suing for peace, captive lords sworn to
  the crown.
- **Presentation** (`battle_cues_tests`, `aftermath_tests`, `cast_tests`): wavering, settling,
  edge markers, cue budget and ducking, terrain dust, a Vibration setting; battle and capture
  aftermath on the map for three days; lords with portraits, house banners, voices by
  bearing, and memory of past battles (`met_player`); marshal hosts by culture with state
  badges (`tools/map_sprites.py`).
- **Saves** (`save_compat_tests`): a save from before all of this
  (`tests/fixtures/save_2026-10-31_pre_journal.json`) loads, opens every screen, plays ten
  days and round-trips.

## Menu and onboarding update

Home now has a campaign summary, explicit replacement confirmation, Learn to play, and
Settings. The optional six-step tutorial can be selected at campaign creation or replayed
from Home/Settings. Map Menu opens Warband, Settings or Home. Audio settings are no longer
in Warband. Bonds introduce rank C, B and A milestones with saved pending and acknowledgment
state, and bonded deaths create a remembrance. The map's top-right resource icons are labeled and tappable;
low supplies warn early, and actual desertion pauses play with a saved, actionable warning.

`tests/menu_tests.gd` covers navigation, opt-in/replay, preferences, bond persistence,
resource controls and desertion warnings. Menu tests, relevant save/upkeep/captain checks,
and autoplay pass on Godot 4.7.2; phone-sized menus were rendered and inspected. Phase 4's
next gameplay piece is sieges.

## Experience Package A — The road feels alive

Travel now derives a presentation-only context from the party's actual position, route,
terrain, culture and time. Open road, woods, water, settlement-edge and night ambience crossfade
without affecting simulation RNG. Foot-heavy companies march, mounted companies use hoofbeats,
and map movement leaves restrained foot, dust or wake contact based on the actual route.

Entering from the map stages a factual, dismissible settlement arrival card using the existing
vista, owner and current condition. It clears in under a second, does not replay when returning
from a conversation, and has reduced-motion and text-only behavior. Presentation checks cover
context purity, stable cosmetic selection, sound assets and crossfades, movement types, a single
arrival overlay, accessibility variants and zero campaign-state mutation.

## Experience Package B — Places carry their condition

All 21 settlements now derive one presentation state from saved campaign facts: healthy,
strained, occupied, damaged or recovering. The procedural vista combines the place's original
architecture with its current owner's culture-specific banner, relation treatment, town/castle/
village activity, available-service props, garrison pressure, raid damage, rebuilding timber and
night lamps. The map uses the same damage, recovery and low-garrison facts.

Settlement sheets and arrival cards lead with the same compact condition sentence. Recent
capture or raid wording comes from the saved activity feed. Vardish, Kharzani and Ryumon places
have separate synthesized ambience loops. No presentation state is added to saves: reloads
reconstruct the same result without consuming campaign RNG. Text-only mode retains all condition,
owner, danger, service and garrison information. `tests/presentation_tests.gd` covers all 21
compositions, state transitions, save/reload, audio, missing-art behavior and 150% layout.

## Artwork Package A

Six captain portraits, one fallback and the company camp are integrated across Home, Warband,
battle cards, the first rank-C bond introduction and the memorial. Captain appearance IDs are
deterministic and additive to version 6 saves, do not consume campaign RNG, and survive death in
memorial records. Older campaigns acquire a stable ID when loaded. The illustrations preference
keeps the complete text, controls and tactical standards while hiding decorative art.

Source prompts and asset details are in [`../assets/captain-art-manifest.md`](../assets/captain-art-manifest.md);
the delivery record and next art packages are in [`artwork-roadmap.md`](artwork-roadmap.md).

## Experience improvements 1–3

The first three game-feel priorities are implemented as one connected battle-to-camp flow:

- Battle units have a narrower painted footprint, stronger hit sparks, charge/fall/rout
  bursts, persistent company destination marks, selected-order lines and visible links when
  established bonds are actively supporting nearby captains. These are presentation-only;
  collision, damage, morale and battle RNG are unchanged.
- Every living captain and modern memorial entry opens a full profile from its Warband card.
  The profile carries the stable portrait, status, company, troop role, trait explanations,
  battles, kills, squad progression and bond progress. Fallen profiles retain final words,
  campaign record and mourners.
- The battle result is a scrollable report with an outcome sentence, casualty tally, exact
  campaign rewards including chief/village bonuses, captain fate rolls, bond points/rank-ups,
  and per-company survivor, kill, XP and training information. The same report is saved as
  the last-battle record, using only additive version-6 data.

Focused battle-control and menu checks cover report reconciliation, training/bond/fate
details and profile navigation. The presentation regression remains green. Physical-phone
effect performance and haptics still need device review.

## Experience improvements 4–5

Warband now reads as a company overview. Its camp header carries a culture-colored company
banner, the next daily wage and ration payment is forecast with the remaining supplies, and
the roster can be sorted by role, strength, experience or captain. Active and wounded captains
have separate sections. Each company card shows troop strength, experience and strongest-bond
progress, opens the captain profile from the whole card, and restores the previous scroll
position on return.

Bond progression is visible beyond its combat bonus. Rank C, B and A each receive a paired
portrait milestone with the exact nearby morale and damage effects. Warband bond cards show
shared battles, rank progress and an optional camp conversation. These exchanges use saved
facts such as the last outcome, losses, current wounds and fallen friends, while changing no
resources, combat values or bond points. A bonded death is recorded in the survivor's history
and queues a saved memorial reaction. Old version-6 campaigns load with empty history records.

The focused menu suite and 78 presentation checks pass. Warband, rank-B and bond-conversation
screens were rendered and inspected at 720×1280; the roster and bond cards remain scrollable
and all controls fit at 150% text.

## Experience improvements 6–9

World readability, campaign guidance, sound variety and mobile comfort are implemented as
one campaign-navigation pass:

- Settlement previews and arrival pages now keep ownership, garrison strength, danger,
  available services/recruits and strategic value in readable text. Every settlement has a
  culture- and type-specific procedural arrival vista; current capitals carry a second banner
  and crown, while essential facts remain outside the art and survive text-only mode.
- Lone lords, bandits and active marshal armies have different map silhouettes. Marshal armies
  use a double brass ring and an explicit label. The saved activity feed retains the latest 24
  significant wars, captures, raids, battles and marshal movements after the transient event
  queue is consumed.
- Home and the map expose one factual recommendation based on food, earned training, a nearby
  bond rank, open company capacity, wounded ranks or recent world news. “Show” focuses a real
  place without beginning travel. Vulnerable-garrison recommendations wait for playable siege
  decisions, so the UI does not advertise an action that does not exist yet.
- New synthesized cues distinguish foot and cavalry movement, low morale, promotion and bond
  rank. Camp screens use a quiet fire/wind loop, settlement arrivals use subtle cultural UI
  pitches, and the existing synchronized battle layers still follow battle intensity.
- Map sheets use a two-column touch grid, settlement controls accept keyboard focus, pressed
  and disabled states are clearer, and settlement scroll position survives an audience subpage.
  Focused presentation coverage exercises settlement and map screens at 150% text.

The activity feed is the first Chronicle slice, not the full planned Journal: commitments,
deadlines and contracts remain dependent on their gameplay systems. Siege forces are currently
identified as marshal armies until siege state is implemented.

## Romance and allies feature (R0–R3 and three-candidate cast implemented)

The core Romance & Allies system is implemented per [`romance-and-allies-plan.md`](romance-and-allies-plan.md):
- Stable person & house IDs in `SocialSim`, with three persistent women: Edda at Ravensford, Farah at Qasr Hamra, and Kaede at Kitayama. Farah retains the legacy save key `farid` so existing campaigns remain compatible.
- Complete 5-chapter stories for Edda ("A Place Beneath the Banner"), Farah ("Words With Their Own Weight"), and Kaede ("The Account We Choose"), each with character-specific personal/shared scenes, honest vs. breach outcomes, repair restitution, public marriage, private vows, and sworn friendship pact.
- Support projects with strict escrow accounting (`total == remaining + spent + refunded`), daily recruit funding before realm treasury, capture-triggered refund, and emergency household grants respecting 300-silver lord reserve and 14-day global cooldown.
- UI: Settlement Court audience entry, People & Letters screen (`scenes/people.tscn`), interactive dialogue conversation (`scenes/conversation.tscn`), and "Romance invitations" toggle in Settings.
- Persistence & migration: Version 6 saves with deterministic v4/v5 migration.
- Tested: `tests/relationship_tests.gd` verifies all three complete routes and `tests/menu_tests.gd` covers their shared navigation and campaign HCI.

### Personal conversations (all three implemented)

Edda, Farah, and Kaede each have six optional backstory scenes, accessible through
**Spend time / memories** in People and their audiences. First visits require an introduction
and being at the candidate's current residence; strained relationships pause new visits.
Completed memories replay anywhere.
All responses and summaries receive equal treatment: +1 trust for the first three unique
completions, at most +3 per persistent person per campaign. Nothing else advances or costs
resources. Each unfinished visit can be resumed independently; replays preserve original
choices and relationship context. The final scene requires commitment or friendship.

Records are additive to version 6 saves, with empty defaults for existing campaigns.
Conversation writes use atomic save replacement and roll back on failure. See
[`romance-personal-conversations-plan.md`](romance-personal-conversations-plan.md) for the
content design, research, and implementation record.

Validation: 118 personal-conversation checks, 83 relationship-route checks, 120 presentation
checks, the menu suite, isolated disk-save/failure checks, and phone-sized library/reader views.

## Latest validation

Follow-up delivery (2026-10-29): collision correction is capped at **two** passes; shallow
contacts receive correction but do not trigger a second global pass. The eight collision
checks still pass. `tests/collision_profile.gd` alternates baseline/current order across
three seeds at 272 and 544 soldiers; see the presentation plan for measured results.
Battle controls add a persistent Selected/Whole army scope, Whole company selection,
Hold view/Re-center, frozen framing during gestures and a 0.85-second release grace period.
Unreachable single-squad moves are rejected before changing orders; accepted moves show a marker.
Eight battle-control checks pass and both battle controls and the army sheet were rendered at
405×720. No physical phone was available.

Marshal army checks cover conservation, deterministic muster/march reloads, unique membership,
peace/capture/marshal-loss interruption, muster timeout, group combat and old saves. The bounded
world/battle regression passes, including a simulated year with 73% of lords in the field,
no broke days, and a 1.84 ms world-hour average (2 ms gate). Loading social identity/progression
numbers now restores integer types, preserving exact world-save round trips. Siege captures,
siege food and player contracts remain future work.

Combat collision follow-up: approaching fighters stop just inside weapon reach instead of
stepping toward the target's center. Crowd separation uses full body radii and up to two
terrain-aware correction passes, rebuilding the spatial grid between passes and stopping
early when clear. This reduces persistent overlap without treating corpses as obstacles.
`tests/collision_tests.gd` covers cell boundaries, coincident positions, symmetric correction,
dead units, attack-distance rounding, dense crowds and water edges. Battle outcomes can change
because spacing affects contact; physical-phone performance and broad balance remain follow-ups.
Eight focused checks pass. Deployment/orders, bracing, steering and functional terrain checks
pass, including 684 soldiers remaining off impassable ground and 111 routing escapes.
Combat regressions also pass: shield walls, schiltron, volleys, cavalry disengagement and
repeat charges; braced spearmen beat cavalry and cavalry beat archers in all 12 test seeds each.
The broader terrain timing sweep exceeded its 240-second timeout after functional checks;
no new terrain-overhead gate result is claimed. The small three-battle comparison measured
about 1.08 ms/tick before and 2.12 ms/tick after, excluding rendering.

Presentation first slice: five-expression portrait sets for Edda, Farah, and Kaede;
Ravensford, Qasr Hamra, and Kitayama exteriors; three character-specific interiors;
paragraph reader with saved position/history/summary, and text-size/reduced-motion/art
preferences are implemented. See the implementation record in
[`game-feel-and-presentation-plan.md`](game-feel-and-presentation-plan.md) and
[`../assets/story-art-manifest.md`](../assets/story-art-manifest.md).
120 presentation checks and 118 personal-conversation checks pass, along with relationship
and menu regressions. Rendered 405×720 layouts were reviewed; physical-phone performance
remains untested. This does not complete the wider presentation roadmap or change the
living-world feature order.

Garrisons: focused checks and autoplay pass on macOS with Godot 4.7.2. The full regular
suite passes its functional checks, but hits two timing gates on this Intel Mac: terrain
overhead (hills +28%, woods +50%, pass +27%; limit +25%) and world hours (2.16 ms; limit
2 ms). An isolated rerun of the lord/year checks passes at 1.12 ms per hour, compared with
1.14 ms on the unchanged checkout. Battle code was not changed. The terrain timing failure
remains to be rechecked; the slow phase-end balance suite was not run for this piece.

## How to work here

- Godot 4.7 headless. If it isn't installed, download the standard Linux build into the
  scratchpad. Always run with `timeout`: a script that fails to parse leaves Godot idle
  forever.
- Tests: `godot --headless --path . --script res://tests/run_tests.gd` (about 10 minutes).
  `-- --balance` adds the slow gates (about an hour); run it only at the end of a phase.
- To run a few checks, copy `run_tests.gd` with an `_init()` that calls only those
  `_check_*` functions into `tests/_partial_*.gd` (ignored locally), and delete it after.
- `--check-only` can't see autoloads (`GameState`, `Sound`): "Identifier not found:
  GameState" is expected.
- Godot's JSON doesn't read every float back to the last bit; compare saved worlds as
  the lord save test does, not bit for bit.
- Battle gates are noisy: 48 battles move about ±10 points by chance. Check a surprising
  result on a second batch of seeds before tuning anything.
- The container can restart and kill background runs; re-run them.
- Don't commit `.uid` or `.import` files.
