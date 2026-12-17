# Vaskaria: from this project to TestFlight with one command

**Shortest way:** copy `tools/Build and Upload Vaskaria.command` to the Desktop and double-click it. It clones the project into `~/Vaskaria` (or updates it), downloads Godot's export templates if needed, and builds and uploads, with the bundle ID `com.anderson-sites.bannerfall` and the Anderson Sites LLC team (`HR8DRGNMZW`). It needs steps 1 to 3 and a signed-in Xcode (step 7) to have been done once on that Mac.

The launcher builds the `main` branch. To build another branch, run it from Terminal with the branch named:

```
VASKARIA_BRANCH=claude/friendly-babbage-nbqbpx ~/Desktop/"Build and Upload Vaskaria.command"
```

After that one-time setup, every build is:

```
cd ~/Vaskaria
git pull
tools/testflight.sh
```

The script checks the Mac, fetches the StoreKit plugin (step 11), exports the Xcode project from Godot, builds and signs it with Xcode, and uploads it to App Store Connect, as the Apple account signed in to Xcode. Apple then processes it (usually 5 to 30 minutes) and TestFlight puts it on your testers' phones.

Adapted from the same script in the `warshipcraft` project (Ironwake). Written Dec 13, 2026. Every step up to Apple's own was run here with Godot's real export of this game (the Xcode project, the Info.plist with version and build number, the team and bundle ID, the privacy manifest and the 36 MB of game data) and stand-ins for Apple's tools; signing and the upload have not run yet, because they need a Mac and your account.

## 1. Check your Mac

Apple menu > About This Mac. You need **macOS Sequoia 15.6 or later**, because since April 28, 2026 Apple only accepts uploads built with Xcode 26 or later, and Xcode 26 needs macOS 15.6.

- **Apple silicon (M1 or later):** fine.
- **Intel Macs:** only those that run Sequoia, and the newest Xcode they run is **26.3**. Xcode 27 runs only on Apple silicon, so if Apple raises the minimum to Xcode 27 next spring, an Intel Mac can no longer upload.

## 2. Install Xcode

1. Get Xcode from the Mac App Store (on an Intel Mac, download **Xcode 26.3 (Universal)** from developer.apple.com/download/all instead).
2. Open Xcode once and let it finish installing. If asked which platforms to add, tick iOS.
3. In Terminal:
   ```
   sudo xcode-select -switch /Applications/Xcode.app
   sudo xcodebuild -runFirstLaunch
   ```

## 3. Install Godot and get the project

1. Download **Godot 4.7, standard (not .NET)** for macOS from godotengine.org and drag it into Applications. It must be the same version the project uses.
2. Get the project:
   ```
   git clone https://github.com/chanderson7/GamePtotype.git ~/Vaskaria
   cd ~/Vaskaria
   ```
3. Godot's export templates (about 1.3 GB, once): run `tools/testflight.sh --get-templates --check`, or in Godot: Editor > Manage Export Templates > Download and Install.

## 4. Team ID (done)

`HR8DRGNMZW`, Anderson Sites LLC, is in the iOS preset (`export_presets.cfg`) already. For another team, put its 10-character Team ID (developer.apple.com > Account > Membership details) in `TEAM_ID` in the settings file (step 8).

## 5. Bundle ID (done)

`com.anderson-sites.bannerfall` is registered at developer.apple.com > Certificates, IDs & Profiles > Identifiers. It is the app's permanent identity and cannot change after the first upload. (It keeps the game's old working title; players never see it.)

## 6. App in App Store Connect (done)

The app **Vaskaria** exists in App Store Connect with that bundle ID.

## 7. Sign in to Xcode

Xcode > Settings > **Accounts** > **+** > Apple Account, and sign in with the account that belongs to Anderson Sites LLC. The team should appear on the right. The script signs and uploads as this account, and Xcode makes the signing certificates by itself the first time.

That is all a Mac you build on yourself needs. **An App Store Connect API key is optional**: it is for running the script where nobody is signed in to Xcode, such as a build server. If you want one later: App Store Connect > Users and Access > Integrations > App Store Connect API > Team Keys > **+**, access Admin; download the `.p8` (once only) into `~/.vaskaria/`, and put its Key ID, the Issuer ID and the file's path in the settings file. Anyone holding that file can upload builds and manage your apps, so keep it out of the project, out of git and out of chats.

## 8. Check

```
cd ~/Vaskaria
tools/testflight.sh --check
```

The first run makes `~/.vaskaria/testflight.env`, your own settings outside the project. Nothing in it needs filling in for this game: the bundle ID is there, and the Team ID comes from the preset. Every line should say `ok`; anything marked `fix` says what to do.

## 9. Build and upload

```
tools/testflight.sh
```

It prints three stages and ends with "Uploaded: Vaskaria 1.0 (261216.1542)". The first run takes longest (Godot imports the project, Xcode makes your certificates). If macOS asks for your login password so `codesign` can use a new key, enter it and choose **Always Allow**.

- Each run gets a new build number from the date and time, so Apple never sees the same one twice.
- To change the version players see: `tools/testflight.sh --version 1.0.1`. It writes the version into `project.godot` (so the game's Settings shows it too); commit that change.
- To make a signed `.ipa` without uploading: `tools/testflight.sh --no-upload` (it lands in `build/ios-ipa/`).
- Logs of every stage are in `build/logs/`.

## 10. Get it onto phones with TestFlight (once)

1. App Store Connect > Vaskaria > **TestFlight** > Internal Testing > **+**. Name the group, tick **Enable automatic distribution**, and add yourself (testers must be users on your App Store Connect team; up to 100).
2. On your iPhone, install **TestFlight** from the App Store and accept the invitation email.
3. From then on, each upload arrives on the phone by itself once Apple has processed it.

Testers outside your team need an External Testing group (by email or a public link), with the Test Information filled in, and the first build for them goes through a short Beta App Review.

## 11. In-app purchases: the Kharzani and the Ryumon

The game is free and whole as the Vardish. Beginning a campaign as the Kharzani or the Ryumon is a one-time purchase:

| Product ID | Type | Price | Reference name |
|---|---|---|---|
| `vaskaria.people.kharzani` | Non-Consumable | $3.99 | The Kharzani |
| `vaskaria.people.ryumon` | Non-Consumable | $3.99 | The Ryumon |
| `vaskaria.people.both` | Non-Consumable | $5.99 | Both peoples |

**What the script does.** The purchases go through StoreKit 2, using the [GodotApplePlugins](https://github.com/xibbon/GodotApplePlugins) plugin (MIT licence). The plugin is about 110 MB, so it isn't in git. On the first run the script downloads a pinned release (about 32 MB), checks its SHA-256 checksum, and unpacks it into `addons/`. Later runs reuse it. After Godot's export, the script stops if the StoreKit framework is missing from the Xcode project. The plugin needs **iOS 17 or later**, so that is the game's minimum now.

**What you do in App Store Connect, once.** Until these are done, the game opens and plays, but the Buy buttons say the App Store hasn't answered.

1. **Business › Agreements:** accept the **Paid Apps Agreement**, and fill in the bank account and tax forms. Sales, including TestFlight's test purchases, need it to show **Active**.
2. Optional, but worth it: **App Store Small Business Program** (developer.apple.com/app-store/small-business-program). Apple's commission drops from 30% to 15% for a developer earning under $1 million a year.
3. **Vaskaria › Monetization › In-App Purchases › +**, three times, with the product IDs, types and reference names in the table. The product ID must be typed exactly, and can never be reused. For each one:
   - **Availability:** all countries or regions (the same as the app).
   - **Price:** the US price in the table; Apple sets the other countries' prices from it.
   - **App Store Localization (English (U.S.)):** the display name and description from `store/app-store-listing.md` › In-app purchases.
   - **Review Information:** a screenshot of the people sheet (`store/iap/`), and the review note from the listing.
   - Its status should then read **Ready to Submit**. TestFlight shows only products that have reached it.
4. On the **version page** (1.0), under **In-App Purchases and Subscriptions**, add all three, so they go to App Review with the build. A first in-app purchase can only be approved together with an app version.

**Trying it in TestFlight.** On a TestFlight build, purchases use Apple's sandbox: the payment sheet says so, and nothing is charged. Check these on a phone:

- Buy the Kharzani. The sheet closes, and Home reads "Begin as the Kharzani".
- The Ryumon's sheet no longer offers both peoples.
- Delete the app, install it again from TestFlight, and use Settings › Restore purchases. The Kharzani come back.
- Cancel a purchase. The sheet stays open and says nothing.
- Use airplane mode. A people you own stays open; Buy says the App Store hasn't answered.

## When something goes wrong

| What the script says | What to do |
|---|---|
| `fix macOS ...` or `fix Xcode ...` | See steps 1 and 2. |
| `Terminal is using the Command Line Tools` | `sudo xcode-select -switch /Applications/Xcode.app` |
| `export templates ... not installed` | `tools/testflight.sh --get-templates` |
| Godot could not export | Read `build/logs/godot-export.log`. Usually the templates do not match the Godot version. |
| Xcode could not build the archive, with "No Accounts" or "No account for team" | Sign in under Xcode > Settings > Accounts (step 7) with the account that belongs to that Team ID. With an API key: it must be a **Team** key with **Admin** access, and the Key ID, Issuer ID and file must belong together. |
| "No profiles for ..." or "doesn't match any App ID" | The bundle ID differs from the one registered in step 5. |
| "No suitable application records" | The app in App Store Connect (step 6) has a different bundle ID. |
| Build number already used | Wait a minute and run again. |
| `fix Could not get the StoreKit plugin` | The download failed or didn't match its checksum. Check the internet connection and run again. To start clean, delete `addons/GodotApplePlugins*` first. |
| `The export left out the StoreKit plugin` | Read `build/logs/godot-import.log` and `godot-export.log` for a GDExtension error. Usually Godot isn't 4.7. |
| `fix The iOS preset's minimum iOS is ...` | `application/min_ios_version` in `export_presets.cfg` must be 17.0 or more. |
| In the game, Buy says "The App Store hasn't answered yet" | The products aren't available yet: see step 11. Check that the Paid Apps Agreement is Active, that the three products are Ready to Submit with exactly these IDs, and that the phone is online. |
| "Invalid Signature" on the upload | Reported with Godot 4.7.2 and Xcode 27.1 ([forum thread](https://forum.godotengine.org/t/ios-app-store-upload-fails-with-invalid-signature-on-main-executable-godot-4-7-2-xcode-27-1/146665)). Send the log (`build/logs/xcode-export.log`). |
| Upload succeeded but no email after an hour | Check the email on your Apple account for a message from App Store Connect about a problem with the build. |

## What this does not do yet

- Wait for Apple's processing and report the result: it ends when the upload is accepted.
- Screenshots, description, age rating and privacy answers for a public App Store release (they are drafted in `store/`).
- Create the in-app purchases in App Store Connect (step 11). The script can't do it, and the game finds them by product ID.
- Run on a schedule or on every push. The script runs unchanged on a hosted Mac (for example GitHub Actions' macOS runners); there it needs the optional API key, with the settings file's values stored as that service's secrets.
