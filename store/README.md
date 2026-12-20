# Store

What the App Store needs from the game, kept with it. Godot ignores this folder (`.gdignore`), so none of it is imported or shipped in the app.

| Path | What it is |
| --- | --- |
| `app-store-listing.md` | The whole App Store Connect submission, page by page: name, subtitle, description, keywords, pricing, privacy, compliance, accessibility and age-rating answers, the three in-app purchases, notes for App Review. |
| `support.html` | The support page App Store Connect asks for: contact (contact@anderson-sites.com), saves, settings. Host it beside the privacy policy. |
| `privacy-policy.html` | The privacy policy (the game collects nothing). Host it anywhere public and give App Store Connect its URL. |
| `screenshots/` | Eight 6.9-inch iPhone screenshots (1290 x 2796), in upload order. |
| `iap/` | App Review's screenshot for each in-app purchase: the Kharzani's and the Ryumon's sheets (the Kharzani's also serves Both Peoples). |

Make them again from the game itself (Godot 4.7, ffmpeg, and xvfb-run without a display):

- `tools/store/screenshots.sh [out]`: the screenshots, plus a contact sheet. Battles are fought afresh each run, so look the stills over and move a time in the script if a moment misses; then save them here as JPEG.
- `tools/store/preview.sh [out]`: the 25-second app preview, 886 x 1920 at 30 fps (not committed: about 56 MB).

The shots are defined in `tools/trailer/capture.gd` (`store_battle`, `store_river` and the trailer's own). The website's clips come from there too: `store_battle`, `store_siege` and `store_map`, the map camera following a ride from Highcliff to Qal'at Zeyra.
