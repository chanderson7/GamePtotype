# App Store listing

Everything App Store Connect asks for version 1.0, ready to paste, in the order of its pages. The
character limits are App Store Connect's own, and every count here has been checked. Placeholders in
CAPITALS are for you to fill in.

Two things are still needed. First, a build from a Mac: run `tools/testflight.sh` (see
`docs/testflight-setup.md`), then pick that build on the version page. Second, the three
in-app purchases: create them in App Store Connect from [In-app purchases](#in-app-purchases)
below. The game is free to download and whole as the Vardish. The Kharzani and the Ryumon are
one-time purchases.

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
> Vaskaria is a medieval sandbox across the Three Realms. Begin as the Vardish of the northern keeps, hire your first companies, and ride out. Where you go, whom you serve and whom you fight is up to you.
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
> Plays in portrait, one-handed. No account, no ads, and no internet needed to play. Your campaign saves as you go, and a battle interrupted by a call picks up where you left it.
>
> FREE, AND WHOLE AS THE VARDISH
> The whole game is free as the Vardish: the full map, every lord, contracts, fiefs and the crown, with no ads, timers or energy. Two more peoples can be bought once and kept: the Kharzani of the desert cities and the Ryumon of the isles, each alone or both together for less. Each lets you begin a campaign at its own capital, with its own company, captains and banner, and each can be tried first in a free battle. Nothing for sale makes a battle easier or buys silver, and every people's campaign plays the same world.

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

### Game Center

Leave it off; the game doesn't use it.

### In-App Purchases and Subscriptions

Once the three products below are **Ready to Submit**, add all three here. A first in-app purchase is reviewed together with an app version, so they go with this one.

### App Review Information

- **Sign-in required:** No. The game has no accounts.
- **Contact:** your first and last name, a phone number and an email address. These are for Apple only, never shown to players.
- **Notes:**

> Vaskaria is a single-player game that works offline, with no sign-in or account. The whole game is free as the Vardish. The two in-app purchases (non-consumable) let a player begin a new campaign as the Kharzani or the Ryumon; the bundle gives both.
>
> To find the purchases: on Home, scroll down to the Kharzani card (it has a lock and its price) and tap it. The big button then reads "Unlock the Kharzani", and tapping it opens the Kharzani's sheet, with a free Try a battle, Buy, Both peoples and Restore purchases. The Ryumon card works the same way. After a purchase, the button reads "Begin as the Kharzani". With a campaign under way, the same sheets open from Home › New campaign, where a locked people's button reads "Unlock the Kharzani · $3.99". Restore purchases is also in Settings, under Peoples.
>
> To reach a battle quickly: on Home, tap "Begin as the Vardish", then "Lead the Vardish", then "Skip tutorial". On the map, ride at a bandit band near your town and, when it stops you, choose Fight. In the battle, tap Auto-place, then Fight. Settings › Credits & licences lists the engine's, the music's and the fonts' licences.

### Version Release

For a first launch, **Manually release this version** is the safer choice: approval then doesn't put the game on sale until you press Release.

## In-app purchases

Create them under **Vaskaria › Monetization › In-App Purchases › +**. All three are **Non-Consumable**, because a people is bought once and kept, and Restore brings it back on a new iPhone. The product IDs must be typed exactly as here, because the game looks the products up by them (`scripts/data/products.gd`). A product ID can never be used again, even after it is deleted.

| Reference name (64) | Product ID | Price (US) | Display name (30) | Description (45) |
| --- | --- | --- | --- | --- |
| The Kharzani | `vaskaria.people.kharzani` | $3.99 | The Kharzani (12) | Begin a campaign as the Kharzani, at Khalun (43) |
| The Ryumon | `vaskaria.people.ryumon` | $3.99 | The Ryumon (10) | Begin a campaign as the Ryumon, at Kurogane (43) |
| Both Peoples | `vaskaria.people.both` | $5.99 | Both Peoples (12) | The Kharzani and the Ryumon, for less (37) |

For each one:

- **Availability:** all countries or regions, the same as the app.
- **Price schedule:** choose the US price in the table as the base; Apple sets the other countries' prices from it.
- **Family Sharing:** turn it on if you like. A family member then gets the people too, and the game needs nothing more for it. It can't be turned off again later.
- **App Store localization (English (U.S.)):** the display name and description from the table.
- **Review screenshot:** `store/iap/kharzani.jpg` for the Kharzani and for Both Peoples (its sheet shows both buttons), and `store/iap/ryumon.jpg` for the Ryumon. To take them again: `FPS=5 tools/trailer/record.sh iap_kharzani 4 store` (and `iap_ryumon`), then save the last frame in `/tmp/vaskaria-trailer/clips/iap_kharzani/` as JPEG.
- **Review notes:** "Unlocks beginning a new campaign as this people. On Home, tap the people's card (it shows a lock and the price), then the Unlock button, to open its sheet with Buy and Restore purchases. The sheet's Try a battle button fights a short battle as that people for free, without buying."

The status should then read **Ready to Submit**. Until all three are created and the Paid Apps Agreement is active, the game still plays, and its Buy buttons say the App Store hasn't answered. In a TestFlight build, purchases go through Apple's sandbox, so nothing is charged.

The App Store adds the "In-App Purchases" label to the product page by itself. Products can be promoted on the product page later, but nothing here needs that.

## Pricing and Availability

- **Price:** **Free** (USD 0). The game earns from the in-app purchases above.
- **Paid Apps Agreement:** needed for any in-app purchase, even in TestFlight. Accept it, and fill in your bank account and tax forms, in App Store Connect › Business. It has to show **Active**.
- **Small Business Program:** apply at developer.apple.com/app-store/small-business-program. Apple's commission is then 15% instead of 30%, while the account earns under $1 million a year.
- **Availability:** every country or region except **China mainland**. A game on the China mainland store needs China's government game licence and an ICP filing. Without China mainland in the list, its AIGC and Security Assessment declarations (the banners at the top of App Store Connect) don't hold the game back anywhere else.
- **Apple silicon Macs and Apple Vision Pro:** untick both. The game is built and tested for iPhone in portrait.

## App Privacy

- **Privacy Policy URL:** https://vaskaria.netlify.app/privacy.html, the website's copy of `store/privacy-policy.html`.
- **Data collection:** choose **No, we do not collect data from this app** ("Data Not Collected"). The game has no accounts, analytics, ads or tracking. Purchases go through Apple's StoreKit: the game learns only which peoples an Apple Account owns, keeps that on the iPhone, and sends it nowhere. Purchase data that only Apple handles doesn't count as collected by the app.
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
