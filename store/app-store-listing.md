# App Store listing

Everything App Store Connect asks for version 1.0, ready to paste, in the order of its pages. The
character limits are App Store Connect's own, and every count here has been checked. Placeholders in
CAPITALS are for you to fill in.

The one thing still needed from a Mac is a build. Run `tools/testflight.sh` (see
`docs/testflight-setup.md`), then pick that build on the version page.

## App Information

| Field | Value |
| --- | --- |
| Name (30) | Vaskaria |
| Subtitle (30) | Battles of the Three Realms (27) |
| Bundle ID | `com.anderson-sites.bannerfall`. This is the old working title; no player ever sees it. |
| Primary category | Games › Strategy |
| Secondary category | Games › Role Playing |
| Content rights | Answer **Yes, it contains third-party content, and I have the necessary rights**. The music's instrument samples are public domain (CC0). The fonts are under the SIL Open Font License, and the engine is under the MIT licence. All of them are listed in Settings › Credits & licences. |
| Age rating | See [Age rating](#age-rating) below. |
| Copyright | 2026 Anderson Sites LLC |

## Version 1.0 (Prepare for Submission)

The game reports its version as **1.0**: that is `application/config/version` in `project.godot`, which the upload script writes into the build. The version in App Store Connect has to be the same, and it already is.

**Promotional text** (170 allowed, this one is 148). It can be changed later without a new build:

> Lead an army across the Three Realms. Command real-time squad battles with one thumb, keep your captains alive, and carve out a kingdom of your own.

**Description** (4,000 allowed):

> Raise an army and lead it in battle, on a phone, with one thumb.
>
> Vaskaria is a medieval sandbox across the Three Realms. Pick one of three peoples (the Vardish of the northern keeps, the Kharzani of the desert cities, the Ryumon of the isles), hire your first companies, and ride out. Where you go, whom you serve and whom you fight is up to you.
>
> REAL-TIME SQUAD BATTLES
> Command your companies on a field you can read at a glance. Shield walls, braced spears, volleys, flank charges: tap a company to order it, send the whole army forward or hold it with a single tap, and hold the tab at the field's edge to slow time while you think. Ground matters. Hills, woods, fords and narrow passes change who wins.
>
> CAPTAINS WORTH KEEPING
> Every company has a captain with a name, a face and a story. They level up, take wounds, grow close to one another around the campfire, and in Mortal mode they can fall for good. Casual mode turns death into a long recovery.
>
> A WORLD THAT MOVES WITHOUT YOU
> Lords ride to war, besiege castles and change sides. Take contracts as a mercenary, swear fealty for a fief, or raise your own banner and take the crown. Win battles to earn renown, silver and the trust of the people you meet.
>
> FRIENDSHIP AND ROMANCE
> Court, befriend or ignore the people you meet. Share stories at the fire, dance at feasts, and if it comes to it, marry and found a house. Romance invitations can be turned off in Settings.
>
> MADE FOR IPHONE
> Plays in portrait, one-handed. No account, no ads, no internet needed. Your campaign saves as you go, and a battle interrupted by a call picks up where you left it.

**Keywords** (100 allowed, this one is 99; commas, no spaces). The name and subtitle are already searchable, so their words ("Vaskaria", "battles", "Three Realms") are left out. App Review doesn't allow other games' names here, so there are none.

> medieval,tactics,strategy,rpg,sandbox,siege,kingdom,knights,army,squad,commander,offline,war,castle

**Support URL:** https://vaskaria.netlify.app/support.html, the website's copy of `store/support.html`.

**Marketing URL:** optional; leave it blank.

**Version:** 1.0

**Copyright:** 2026 Anderson Sites LLC

**What's New:** not shown for a first version.

### Screenshots and preview

- **iPhone 6.9" display (1290 x 2796):** upload `store/screenshots/01_battle.jpg` through `08_home.jpg`, in that order. App Store Connect scales them down for smaller iPhones, so the 6.9" set is the only one needed. They were taken from the game in December. Make fresh ones with `tools/store/screenshots.sh`.
- **iPad:** none. The build is iPhone only (`targeted_device_family` 0), so App Store Connect doesn't ask for iPad screenshots.
- **App preview** (optional): 886 x 1920, 25 s, made by `tools/store/preview.sh`. It isn't committed because it is about 56 MB. For the poster frame, a battle frame reads best.

### Build

Choose the build that `tools/testflight.sh` uploaded. It shows up about 10 to 30 minutes after the upload, once Apple has processed it. You won't be asked about export compliance: the build's `ITSAppUsesNonExemptEncryption` is `false`, because the game uses no encryption.

### Game Center, In-App Purchases

Leave both off; the game has neither.

### App Review Information

- **Sign-in required:** No. The game has no accounts.
- **Contact:** your first and last name, a phone number and an email address. These are for Apple only, never shown to players.
- **Notes:**

> Vaskaria is a single-player game that works entirely offline. There is no sign-in, no purchase and no account. To reach a battle quickly: on Home, tap "Begin as the Vardish", then "Lead the Vardish", then "Skip tutorial"; on the map, ride at a bandit band near your town and, when it stops you, choose Fight. In the battle, tap Auto-place, then Fight. Settings › Credits & licences lists the engine's, the music's and the fonts' licences.

### Version Release

For a first launch, **Manually release this version** is the safer choice: approval then doesn't put the game on sale until you press Release.

## Pricing and Availability

- **Price:** your call.
  - **Free:** needs only the Free Apps Agreement, which every account already has.
  - **Paid upfront:** needs no code. It does need the Paid Apps Agreement, plus your bank and tax details, in App Store Connect › Business.
  - **In-app purchases:** need a StoreKit plugin first (`docs/paid-features-plan.md`).
- **Availability:** every country or region except **China mainland**. A game on the China mainland store needs China's government game licence and an ICP filing. Without China mainland in the list, its AIGC and Security Assessment declarations (the banners at the top of App Store Connect) don't hold the game back anywhere else.
- **Apple silicon Macs and Apple Vision Pro:** untick both. The game is built and tested for iPhone in portrait.

## App Privacy

- **Privacy Policy URL:** https://vaskaria.netlify.app/privacy.html, the website's copy of `store/privacy-policy.html`.
- **Data collection:** choose **No, we do not collect data from this app** ("Data Not Collected"). The game has no networking, accounts, analytics, ads or tracking.
- The build's privacy manifest says the same: in `export_presets.cfg`, every `privacy/collected_data/*` is off and there are no tracking domains. Its "required reason" entries cover Godot's own use of file timestamps, system boot time and disk space.

## App Compliance

These China mainland declarations are for the China mainland store only. If China mainland is left out of Availability, they can be left unanswered. If you answer them anyway, the truthful answers are:

- **AI-generated content (AIGC):** No. Nothing in the game is generated by AI while it plays.
- **Features needing a Security Assessment:** No. The game has no chat, no user content, no sharing and no networking.

## App Accessibility

These labels are optional. Claim only what the game fully supports in its common tasks:

| Feature | Answer | Why |
| --- | --- | --- |
| Reduced Motion | Yes | Settings › Reduced motion turns off the opening, the menu scaling, the Home drift and the battle shake. |
| Dark Interface | Yes | The menus and pages are dark by default. |
| Larger Text | No | Text goes up to 150%; Apple asks for at least 200%. |
| VoiceOver, Voice Control | No | The game isn't built for them. |
| Differentiate Without Color Alone, Sufficient Contrast | No | Not checked against Apple's criteria; leave these unclaimed. |
| Captions, Audio Descriptions | No | There is no spoken audio or video. |

## Age rating

Apple works out the rating from these answers; the result should be **13+**. The questionnaire was revised in 2025 and again in 2026 (questions on social media and on shared location), so match each answer to its current wording:

| Question | Answer | Why |
| --- | --- | --- |
| Parental controls, age assurance | No | Nothing in the game. |
| Unrestricted web access | No | No browser or links out. |
| User-generated content, messaging and chat, social media, shared location | No | Single-player and offline. |
| Advertising | No | No ads. |
| Cartoon or fantasy violence | Frequent/Intense | Battles are the game: small pixel-art soldiers fight and fall, leaving a little red on the ground. |
| Realistic violence; prolonged, graphic or sadistic violence | None | Nothing realistic, no gore. |
| Weapons (if asked) | Swords, spears and bows in battle; no guns | |
| Profanity or crude humour | Infrequent/Mild | A wounded captain's "Damn it, my leg!"; nothing stronger. |
| Mature or suggestive themes | Infrequent/Mild | Courtship and marriage (nothing sexual), grief for fallen captains, war. |
| Horror or fear themes | None | |
| Alcohol, tobacco or drug use or references | Infrequent/Mild | Toasts with ale, wine, mead and sake at feasts and weddings; no drunkenness. |
| Sexual content or nudity | None | |
| Medical or treatment information; health or wellness | None | |
| Simulated gambling, contests, loot boxes | None | The die shown when a captain falls is a roll for their fate, not a wager. |

## Business (account-wide, once)

- **EU Digital Services Act:** you declare once, for the whole account, whether you sell as a trader. A company such as Anderson Sites LLC does, so its address, phone number and email are shown on EU product pages. Until this is answered, the game can't go on sale in the EU.
- **Agreements, tax and banking:** these are needed only for a paid price or in-app purchases.
