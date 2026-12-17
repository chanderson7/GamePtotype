#!/bin/bash
# Vaskaria: build the game for iPhone and send it to TestFlight, in one go.
#
#   tools/testflight.sh                 check, export, archive, sign and upload
#   tools/testflight.sh --check         only check that this Mac is ready, change nothing
#   tools/testflight.sh --no-upload     build and sign an .ipa in build/ios-ipa instead of uploading
#   tools/testflight.sh --get-templates download Godot's export templates if they are missing (about 1.3 GB)
#   tools/testflight.sh --version 0.2.0 set the version players see (written to project.godot; commit it)
#
# The build carries StoreKit 2 for the paid peoples: GodotApplePlugins' StoreKit addon, a pinned release that
# this script downloads once into addons/ (checked against its SHA-256; git ignores it).
#
# Needs a Mac with Xcode 26 or later and Godot 4.7. Signing and upload use either the Apple account signed in
# to Xcode (Xcode > Settings > Accounts), or, if you fill one in, an App Store Connect API key (for running
# without anyone logged in, e.g. on a build server). Your own values live in ~/.vaskaria/testflight.env,
# outside the project; the first run creates that file. Setup: docs/testflight-setup.md.
#
# Written for the bash that ships with macOS (3.2): no bash 4 features.

set -euo pipefail

PROJECT="$(cd "$(dirname "$0")/.." && pwd)"
CONFIG="${VASKARIA_CONFIG:-$HOME/.vaskaria/testflight.env}"
BUILD="$PROJECT/build"
OUT="$BUILD/ios"                 # the Xcode project Godot writes
ARCHIVE="$BUILD/Vaskaria.xcarchive"
LOGS="$BUILD/logs"
EXPORT_DIR="$BUILD/ios-ipa"
PRESET="iOS"
PRESETS="$PROJECT/export_presets.cfg"
PLISTBUDDY="${PLISTBUDDY:-/usr/libexec/PlistBuddy}"
# StoreKit 2: GodotApplePlugins v1.11.0 (github.com/xibbon/GodotApplePlugins, MIT). Only its StoreKit addon and
# the Swift runtime that addon needs are unpacked. To move to a newer release, change both lines together.
APPLE_PLUGINS_BUILD="3781b9c19eaf69b2387eacecf4b6f88fc8d07e65"
APPLE_PLUGINS_SHA256="f9128c17c2d0128c2d58168c5bb5c795d351cb1333364179fd7a26c39f95ce21"
APPLE_PLUGINS_URL="https://github.com/xibbon/GodotApplePlugins/releases/download/build-$APPLE_PLUGINS_BUILD/GodotApplePlugins-addons-$APPLE_PLUGINS_BUILD.zip"
APPLE_PLUGINS="GodotApplePluginsStoreKit GodotApplePluginsRuntime"
STOREKIT_MARK="$PROJECT/addons/GodotApplePluginsStoreKit/.vaskaria-build"

CHECK_ONLY=0
UPLOAD=1
GET_TEMPLATES=0
VERSION_ARG=""

while [ $# -gt 0 ]; do
	case "$1" in
		--check) CHECK_ONLY=1 ;;
		--no-upload) UPLOAD=0 ;;
		--get-templates) GET_TEMPLATES=1 ;;
		--version) shift; VERSION_ARG="${1:-}" ;;
		-h|--help) sed -n '2,16p' "$0"; exit 0 ;;
		*) echo "Unknown option: $1 (try --help)"; exit 2 ;;
	esac
	shift
done

# ------------------------------------------------------------------------------------------- printing
bold() { printf '\033[1m%s\033[0m\n' "$*"; }
ok() { printf '  \033[32mok\033[0m    %s\n' "$*"; }
bad() { printf '  \033[31mfix\033[0m   %s\n' "$*"; PROBLEMS=$((PROBLEMS + 1)); }
note() { printf '        %s\n' "$*"; }
die() { printf '\n\033[31m%s\033[0m\n' "$*"; exit 1; }
PROBLEMS=0

# The last lines of a log, shown when a step fails, with the errors first.
show_log() {
	echo
	grep -E "error:|Error:|ERROR|failed|Failed" "$1" | grep -v "^note:" | tail -15 || true
	echo "  ... (last lines of $1)"
	tail -25 "$1"
}

# A value from export_presets.cfg's iOS preset (the first preset, the only iOS one): key=value -> value.
preset_value() {
	grep "^$1=" "$PRESETS" | head -1 | cut -d= -f2- | sed 's/^"\(.*\)"$/\1/'
}

# ------------------------------------------------------------------------------------------- settings
if [ ! -f "$CONFIG" ]; then
	mkdir -p "$(dirname "$CONFIG")"
	cp "$PROJECT/tools/testflight.env.example" "$CONFIG"
	chmod 600 "$CONFIG"
	echo "Made $CONFIG (your own settings, outside the project)."
fi
# Godot's path given on the command line (GODOT=... tools/testflight.sh) wins over the settings file's.
GODOT_GIVEN="${GODOT:-}"
# shellcheck disable=SC1090
. "$CONFIG"
GODOT="${GODOT_GIVEN:-${GODOT:-}}"
# The bundle ID and Team ID: the launcher's (VASKARIA_*), else the settings file's, else the iOS preset's.
BUNDLE_ID="${VASKARIA_BUNDLE_ID:-${BUNDLE_ID:-}}"
BUNDLE_ID="${BUNDLE_ID:-$(preset_value application/bundle_identifier)}"
TEAM_ID="${VASKARIA_TEAM_ID:-${TEAM_ID:-}}"
TEAM_ID="${TEAM_ID:-$(preset_value application/app_store_team_id)}"
ASC_KEY_ID="${ASC_KEY_ID:-}"
ASC_ISSUER_ID="${ASC_ISSUER_ID:-}"
ASC_KEY_PATH="${ASC_KEY_PATH:-}"
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
APP_VERSION="${VERSION_ARG:-${APP_VERSION:-}}"

# The Team ID of the signing certificates Xcode has made on this Mac (their OU field), one per line.
# Used when TEAM_ID is empty everywhere: a Mac signed in to one developer team needs nothing typed in.
keychain_teams() {
	# One line per team: TEAMID<tab>organisation. Expired certificates are skipped.
	local tmp f subject team org
	tmp="$(mktemp -d)"
	security find-certificate -a -p 2>/dev/null \
		| awk -v d="$tmp" '/-----BEGIN CERTIFICATE-----/ { n++ } n { print > (d "/" n ".pem") }'
	for f in "$tmp"/*.pem; do
		[ -f "$f" ] || continue
		subject="$(openssl x509 -noout -subject -nameopt sep_multiline -in "$f" 2>/dev/null || true)"
		case "$subject" in
			*"Apple Development"*|*"Apple Distribution"*|*"iPhone Developer"*|*"iPhone Distribution"*) ;;
			*) continue ;;
		esac
		openssl x509 -noout -checkend 0 -in "$f" >/dev/null 2>&1 || continue
		team="$(echo "$subject" | sed -n 's/^ *OU *= *\([A-Z0-9]\{10\}\) *$/\1/p' | head -1)"
		org="$(echo "$subject" | sed -n 's/^ *O *= *//p' | head -1)"
		[ -n "$team" ] && printf '%s\t%s\n' "$team" "${org:-unknown}"
	done | sort -u -t "$(printf '\t')" -k1,1
	rm -rf "$tmp"
}

# Teams that Xcode > Settings > Accounts knows about (empty if it can't tell).
xcode_teams() {
	defaults read com.apple.dt.Xcode 2>/dev/null \
		| sed -n 's/.*teamID = "\{0,1\}\([A-Z0-9]\{10\}\)"\{0,1\};.*/\1/p' | sort -u
}

# The StoreKit plugin, unpacked into addons/ (about 32 MB to download, 110 MB unpacked).
storekit_ready() {
	[ -f "$STOREKIT_MARK" ] && [ "$(cat "$STOREKIT_MARK")" = "$APPLE_PLUGINS_BUILD" ] \
		&& [ -d "$PROJECT/addons/GodotApplePluginsStoreKit/bin/GodotApplePluginsStoreKit.xcframework" ] \
		&& [ -d "$PROJECT/addons/GodotApplePluginsRuntime/bin/SwiftGodotRuntime.xcframework" ]
}
get_storekit() {
	local tmp addon
	tmp="$(mktemp -d)"
	echo "        downloading the StoreKit plugin (GodotApplePlugins v1.11.0, about 32 MB, once)..."
	curl -fL --progress-bar -o "$tmp/plugins.zip" "$APPLE_PLUGINS_URL" || { rm -rf "$tmp"; return 1; }
	if [ "$(shasum -a 256 "$tmp/plugins.zip" | awk '{print $1}')" != "$APPLE_PLUGINS_SHA256" ]; then
		echo "        the download doesn't match its checksum; not using it."
		rm -rf "$tmp"
		return 1
	fi
	unzip -q "$tmp/plugins.zip" -d "$tmp/x" || { rm -rf "$tmp"; return 1; }
	mkdir -p "$PROJECT/addons"
	for addon in $APPLE_PLUGINS; do
		rm -rf "${PROJECT:?}/addons/$addon"
		ditto "$tmp/x/dist/addons/$addon" "$PROJECT/addons/$addon" || { rm -rf "$tmp"; return 1; }
	done
	echo "$APPLE_PLUGINS_BUILD" >"$STOREKIT_MARK"
	rm -rf "$tmp"
}

# Godot apps on this Mac: Applications, Downloads, Desktop, then Spotlight.
find_godots() {
	{
		for app in /Applications/Godot*.app "$HOME"/Applications/Godot*.app "$HOME"/Downloads/Godot*.app \
			"$HOME"/Downloads/*/Godot*.app "$HOME"/Desktop/Godot*.app; do
			[ -d "$app" ] && echo "$app"
		done
		mdfind "kMDItemCFBundleIdentifier == 'org.godotengine.godot'" 2>/dev/null || true
	} | awk '!seen[$0]++' | while read -r app; do
		for bin in "$app"/Contents/MacOS/*; do
			[ -x "$bin" ] && [ -f "$bin" ] && echo "$bin"
		done
	done
}

# ------------------------------------------------------------------------------------------- checks
bold "Checking this Mac"

if [ "$(uname -s)" != "Darwin" ]; then
	die "This has to run on a Mac: Apple's tools for signing and uploading only exist there."
fi

MACOS="$(sw_vers -productVersion)"
MAC_MAJOR="${MACOS%%.*}"
MAC_MINOR="$(echo "$MACOS" | cut -d. -f2)"
CPU="$(uname -m)"
if [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" = "1" ]; then
	CPU="arm64 (Terminal is running under Rosetta)"
fi
if [ "$MAC_MAJOR" -gt 15 ] || { [ "$MAC_MAJOR" -eq 15 ] && [ "${MAC_MINOR:-0}" -ge 6 ]; }; then
	ok "macOS $MACOS on $CPU"
else
	bad "macOS $MACOS on $CPU: Xcode 26 needs macOS 15.6 or later, and Apple only accepts uploads built with Xcode 26 or later."
	note "An Intel MacBook Air from 2018 or 2019 cannot go past macOS 14, so it cannot upload to TestFlight."
fi

# Use Xcode even when Terminal is set to the Command Line Tools (xcode-select), without needing sudo: point
# DEVELOPER_DIR at the newest Xcode in Applications for this run only.
if [ -z "${DEVELOPER_DIR:-}" ]; then
	case "$(xcode-select -p 2>/dev/null || true)" in
		*/Xcode*.app/Contents/Developer) ;;
		*)
			FOUND_XCODE=""
			for app in /Applications/Xcode*.app "$HOME"/Applications/Xcode*.app; do
				[ -d "$app/Contents/Developer" ] && FOUND_XCODE="$app"
			done
			if [ -z "$FOUND_XCODE" ]; then
				FOUND_XCODE="$(mdfind "kMDItemCFBundleIdentifier == 'com.apple.dt.Xcode'" 2>/dev/null | head -1 || true)"
			fi
			if [ -n "$FOUND_XCODE" ] && [ -d "$FOUND_XCODE/Contents/Developer" ]; then
				export DEVELOPER_DIR="$FOUND_XCODE/Contents/Developer"
				ok "Using $FOUND_XCODE (Terminal is set to the Command Line Tools; that setting is left alone)"
			fi ;;
	esac
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
	bad "Xcode is not installed. Get it from the Mac App Store, open it once, then run this again."
else
	case "${DEVELOPER_DIR:-$(xcode-select -p 2>/dev/null || true)}" in
		*CommandLineTools*)
			bad "Terminal is using the Command Line Tools and no Xcode was found in Applications."
			note "Install Xcode, or run: sudo xcode-select -switch /path/to/Xcode.app" ;;
	esac
	XCODE_VERSION="$(xcodebuild -version 2>/dev/null | head -1 | awk '{print $2}' || true)"
	XCODE_MAJOR="${XCODE_VERSION%%.*}"
	XCODE_MAJOR="${XCODE_MAJOR:-0}"
	if [ -z "$XCODE_VERSION" ]; then
		bad "xcodebuild does not answer. Open Xcode once and let it finish installing."
	elif [ "$XCODE_MAJOR" -ge 26 ]; then
		ok "Xcode $XCODE_VERSION"
	else
		bad "Xcode $XCODE_VERSION: App Store Connect only takes builds made with Xcode 26 or later."
	fi
	if ! xcodebuild -checkFirstLaunchStatus >/dev/null 2>&1; then
		bad "Xcode has not finished its first launch."
		note "Run: sudo xcodebuild -runFirstLaunch    (and accept the licence if asked)"
	fi
	IOS_SDK="$(xcrun --sdk iphoneos --show-sdk-version 2>/dev/null || true)"
	if [ -z "$IOS_SDK" ]; then
		bad "Xcode has no iOS SDK. Open Xcode > Settings > Components and install iOS."
	elif [ "${IOS_SDK%%.*}" -ge 26 ] 2>/dev/null; then
		ok "iOS SDK $IOS_SDK"
	else
		bad "iOS SDK $IOS_SDK: Apple needs the iOS 26 SDK or later."
	fi
fi

GODOT_VERSION=""
if [ -x "$GODOT" ]; then
	GODOT_VERSION="$("$GODOT" --headless --version 2>/dev/null | tail -1 || true)"
fi
case "$GODOT_VERSION" in
	4.7.*) ;;
	*)
		# Not where the settings say, or the wrong version: look for one.
		OTHER=""
		while read -r bin; do
			[ -n "$bin" ] || continue
			v="$("$bin" --headless --version 2>/dev/null | tail -1 || true)"
			case "$v" in
				*mono*) OTHER="$OTHER $v (.NET)" ;;
				4.7.*) GODOT="$bin"; GODOT_VERSION="$v"; break ;;
				?*) OTHER="$OTHER $v" ;;
			esac
		done <<EOF_G
$(find_godots)
EOF_G
		case "$GODOT_VERSION" in
			4.7.*) ;;
			*)
				GODOT_VERSION=""
				if [ -n "$OTHER" ]; then
					bad "Found Godot$OTHER, but this game needs Godot 4.7 (standard, not .NET)."
				else
					bad "Godot is not on this Mac (looked in Applications, Downloads and Desktop)."
				fi
				note "Download Godot 4.7 for macOS from godotengine.org/download and drag it into Applications." ;;
		esac ;;
esac
if [ -n "$GODOT_VERSION" ]; then ok "Godot $GODOT_VERSION (${GODOT%%/Contents/MacOS/*})"; fi

TEMPLATE_DIR=""
if [ -n "$GODOT_VERSION" ]; then
	# The templates' folder is the version up to and including its status:
	#   4.7.stable.official.5b4e0cb0f -> 4.7.stable,   4.7.2.stable.official.abc1234 -> 4.7.2.stable
	# and the release tag swaps the last full stop for a hyphen: 4.7-stable, 4.7.2-stable.
	TEMPLATE_NAME="$(echo "$GODOT_VERSION" | awk -F. '{ o = $1; for (i = 2; i <= NF; i++) { o = o "." $i; if ($i !~ /^[0-9]+$/) break } print o }')"
	TAG="$(echo "$TEMPLATE_NAME" | sed 's/\.\([a-z][a-z0-9]*\)$/-\1/')"
	TEMPLATE_ROOT="${GODOT_TEMPLATES:-$HOME/Library/Application Support/Godot/export_templates}"
	TEMPLATE_DIR="$TEMPLATE_ROOT/$TEMPLATE_NAME"
	if [ ! -f "$TEMPLATE_DIR/ios.zip" ] && [ "$GET_TEMPLATES" -eq 1 ]; then
		echo "        downloading Godot's export templates for $TAG (about 1.3 GB, once)..."
		TMP_TPZ="$(mktemp -d)/templates.tpz"
		curl -fL --progress-bar -o "$TMP_TPZ" \
			"https://github.com/godotengine/godot/releases/download/$TAG/Godot_v${TAG}_export_templates.tpz" \
			|| die "Could not download the templates. In Godot: Editor > Manage Export Templates > Download and Install."
		mkdir -p "$TEMPLATE_DIR"
		unzip -o -j -q "$TMP_TPZ" "templates/ios.zip" "templates/version.txt" -d "$TEMPLATE_DIR"
		rm -f "$TMP_TPZ"
	fi
	if [ -f "$TEMPLATE_DIR/ios.zip" ]; then
		ok "Godot's iOS export template for $TEMPLATE_NAME"
	else
		bad "Godot's export templates for $TEMPLATE_NAME are not installed."
		note "Run this again with --get-templates, or in Godot: Editor > Manage Export Templates > Download and Install."
	fi
fi

# StoreKit, for the paid peoples. Without it the game would still build, and nothing could be bought.
if storekit_ready; then
	ok "StoreKit plugin (GodotApplePlugins v1.11.0)"
elif [ "$CHECK_ONLY" -eq 1 ]; then
	ok "StoreKit plugin: not downloaded yet; the build fetches it (about 32 MB, once)"
elif get_storekit && storekit_ready; then
	ok "StoreKit plugin (GodotApplePlugins v1.11.0), downloaded into addons/"
else
	bad "Could not get the StoreKit plugin from github.com/xibbon/GodotApplePlugins."
	note "Check the connection and run this again. It goes in addons/GodotApplePluginsStoreKit and addons/GodotApplePluginsRuntime."
fi
MIN_IOS="$(preset_value application/min_ios_version)"
if [ "${MIN_IOS%%.*}" -ge 17 ] 2>/dev/null; then
	ok "Minimum iOS $MIN_IOS (StoreKit plugin needs 17)"
else
	bad "The iOS preset's minimum iOS is $MIN_IOS; the StoreKit plugin needs 17.0 (application/min_ios_version in export_presets.cfg)."
fi

if [ -z "$TEAM_ID" ]; then
	TEAMS="$(keychain_teams)"
	# If Xcode is signed in to only some of those teams, keep just those.
	XTEAMS="$(xcode_teams)"
	if [ -n "$XTEAMS" ] && [ "$(echo "$TEAMS" | grep -c .)" -gt 1 ]; then
		KEEP="$(echo "$TEAMS" | grep -F -f <(echo "$XTEAMS") || true)"
		[ -n "$KEEP" ] && TEAMS="$KEEP"
	fi
	if [ "$(echo "$TEAMS" | grep -c .)" -eq 1 ]; then
		TEAM_ID="$(echo "$TEAMS" | cut -f1)"
		ok "Team $TEAM_ID, $(echo "$TEAMS" | cut -f2) (from the signing certificates on this Mac)"
	elif [ -n "$TEAMS" ]; then
		bad "This Mac can sign for more than one team:"
		echo "$TEAMS" | while IFS="$(printf '\t')" read -r t o; do note "$t  $o"; done
		note "Put the one that owns the app in TEAM_ID in $CONFIG (or set VASKARIA_TEAM_ID)."
	else
		bad "No Team ID: it is empty in $CONFIG and in export_presets.cfg, and this Mac has no signing certificates."
		note "Use the 10-character Team ID from developer.apple.com > Account > Membership."
	fi
elif echo "$TEAM_ID" | grep -Eq '^[A-Z0-9]{10}$'; then
	ok "Team ID $TEAM_ID"
else
	bad "Team ID '$TEAM_ID' should be the 10 characters from developer.apple.com > Account > Membership."
fi
if echo "$BUNDLE_ID" | grep -Eq '^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$'; then
	ok "Bundle ID $BUNDLE_ID"
else
	bad "Bundle ID '$BUNDLE_ID' should look like com.anderson-sites.bannerfall (letters, digits, hyphens, full stops)."
fi
USE_KEY=0
if [ -z "$ASC_KEY_ID" ] && [ -z "$ASC_ISSUER_ID" ]; then
	ok "Signing and uploading as the Apple account in Xcode > Settings > Accounts (no API key set)"
	note "If no account is signed in there, the build stops at 2/3 and says so."
elif [ -n "$ASC_KEY_ID" ] && [ -n "$ASC_ISSUER_ID" ] && [ -f "$ASC_KEY_PATH" ]; then
	USE_KEY=1
	ok "App Store Connect API key $ASC_KEY_ID"
	if [ "$(stat -f '%Lp' "$ASC_KEY_PATH" 2>/dev/null || echo 600)" != "600" ]; then
		chmod 600 "$ASC_KEY_PATH"
		note "(made the key file readable by you only)"
	fi
	case "$ASC_KEY_PATH" in
		"$PROJECT"/*) bad "The API key file is inside the project folder. Move it out (to ~/.vaskaria/) so it never reaches git." ;;
	esac
else
	bad "The API key is half set up. Either fill in all of ASC_KEY_ID, ASC_ISSUER_ID and ASC_KEY_PATH (the .p8 file"
	note "must exist), or leave the first two empty to use the Apple account signed in to Xcode."
fi

# The version players see: --version or APP_VERSION, else project.godot's (Settings shows that one in the game).
PROJECT_VERSION="$(grep '^config/version=' "$PROJECT/project.godot" | head -1 | cut -d'"' -f2)"
VERSION="${APP_VERSION:-$PROJECT_VERSION}"
if echo "$VERSION" | grep -Eq '^[0-9]+(\.[0-9]+){0,2}$'; then
	ok "Version $VERSION"
else
	bad "Version '$VERSION' should be numbers and full stops, like 1.0.1."
fi

if [ "$PROBLEMS" -gt 0 ]; then
	die "$PROBLEMS thing(s) to fix before a build can be made."
fi
if [ "$CHECK_ONLY" -eq 1 ]; then
	echo
	bold "This Mac is ready. Run tools/testflight.sh to build and upload."
	exit 0
fi

# A new build number every run: year, month and day, then the minute (e.g. 261213.1542). Apple refuses a
# build number it has already seen for the same version.
BUILD_NUMBER="${BUILD_NUMBER:-$(date -u +%y%m%d).$((10#$(date -u +%H%M)))}"
AUTH=(-allowProvisioningUpdates)
if [ "$USE_KEY" -eq 1 ]; then
	AUTH+=(-authenticationKeyPath "$ASC_KEY_PATH" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID")
fi

# ------------------------------------------------------------------------------------------- 1. Godot
echo
bold "1/3  Exporting the Xcode project from Godot (version $VERSION, build $BUILD_NUMBER)"
# Your Team ID and bundle ID go into the iOS export preset, so exporting from the Godot editor works too, and
# Godot writes only the Xcode project (this script builds and signs it).
perl -pi -e "s/^application\/app_store_team_id=.*/application\/app_store_team_id=\"$TEAM_ID\"/; \
	s/^application\/bundle_identifier=.*/application\/bundle_identifier=\"$BUNDLE_ID\"/; \
	s/^application\/export_project_only=.*/application\/export_project_only=true/" "$PRESETS"
if [ -n "$APP_VERSION" ] && [ "$APP_VERSION" != "$PROJECT_VERSION" ]; then
	perl -pi -e "s/^config\/version=.*/config\/version=\"$APP_VERSION\"/" "$PROJECT/project.godot"
	note "(project.godot now says version $APP_VERSION, so the game's Settings shows it too: commit that change)"
fi
rm -rf "$OUT" "$ARCHIVE" "$EXPORT_DIR"
mkdir -p "$OUT" "$LOGS"
"$GODOT" --headless --path "$PROJECT" --import >"$LOGS/godot-import.log" 2>&1 || true
if ! "$GODOT" --headless --path "$PROJECT" --export-release "$PRESET" "$OUT/Vaskaria.xcodeproj" >"$LOGS/godot-export.log" 2>&1; then
	show_log "$LOGS/godot-export.log"
	die "Godot could not export the project. The full log is $LOGS/godot-export.log"
fi
XCPROJ="$(find "$OUT" -maxdepth 1 -name '*.xcodeproj' | head -1)"
if [ -z "$XCPROJ" ]; then
	show_log "$LOGS/godot-export.log"
	die "Godot finished but left no Xcode project in $OUT."
fi
SCHEME="$(basename "$XCPROJ" .xcodeproj)"
# The paid peoples need StoreKit in the app: stop here rather than upload a build where they can't be bought.
if [ -z "$(find "$OUT" -maxdepth 8 -name 'GodotApplePluginsStoreKit*.xcframework' -print -quit 2>/dev/null)" ]; then
	show_log "$LOGS/godot-export.log"
	die "The export left out the StoreKit plugin (addons/GodotApplePluginsStoreKit). Open the project once in Godot so it loads the plugin, then run this again."
fi
# The version and build number go straight into the app's Info.plist as well as to Xcode below, so they are
# right whichever way Godot's Xcode template reads them.
PLIST="$(find "$OUT" -maxdepth 2 -name '*-Info.plist' | head -1)"
if [ -n "$PLIST" ] && [ -x "$PLISTBUDDY" ]; then
	"$PLISTBUDDY" -c "Set :CFBundleShortVersionString $VERSION" -c "Set :CFBundleVersion $BUILD_NUMBER" "$PLIST"
fi
ok "$XCPROJ"

# ------------------------------------------------------------------------------------------- 2. archive
echo
bold "2/3  Building and signing with Xcode (a few minutes)"
# Automatic signing: Xcode registers the app, and makes and renews the certificates and profiles it needs,
# as the Apple account signed in to Xcode, or with the API key if one is set.
if ! xcodebuild -project "$XCPROJ" -scheme "$SCHEME" -configuration Release \
		-destination "generic/platform=iOS" -archivePath "$ARCHIVE" \
		"${AUTH[@]}" \
		DEVELOPMENT_TEAM="$TEAM_ID" PRODUCT_BUNDLE_IDENTIFIER="$BUNDLE_ID" \
		CODE_SIGN_STYLE=Automatic CODE_SIGN_IDENTITY="Apple Development" \
		PROVISIONING_PROFILE_SPECIFIER="" PROVISIONING_PROFILE="" \
		MARKETING_VERSION="$VERSION" CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
		archive >"$LOGS/xcode-archive.log" 2>&1; then
	show_log "$LOGS/xcode-archive.log"
	if [ "$USE_KEY" -eq 0 ] && grep -qiE "No Accounts|No account for team|sign in|not signed in" "$LOGS/xcode-archive.log"; then
		note "Xcode has no Apple account for team $TEAM_ID: open Xcode > Settings > Accounts, click +, sign in, run again."
	fi
	die "Xcode could not build the archive. The full log is $LOGS/xcode-archive.log"
fi
ok "$ARCHIVE"

# ------------------------------------------------------------------------------------------- 3. upload
echo
if [ "$UPLOAD" -eq 1 ]; then
	bold "3/3  Signing for the App Store and uploading to App Store Connect"
	DESTINATION="upload"
else
	bold "3/3  Signing for the App Store (not uploading)"
	DESTINATION="export"
fi
OPTIONS="$BUILD/ExportOptions.plist"
cat >"$OPTIONS" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>app-store-connect</string>
	<key>destination</key>
	<string>$DESTINATION</string>
	<key>teamID</key>
	<string>$TEAM_ID</string>
	<key>signingStyle</key>
	<string>automatic</string>
	<key>uploadSymbols</key>
	<true/>
	<key>manageAppVersionAndBuildNumber</key>
	<false/>
</dict>
</plist>
PLIST
if ! xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$OPTIONS" \
		-exportPath "$EXPORT_DIR" "${AUTH[@]}" >"$LOGS/xcode-export.log" 2>&1; then
	show_log "$LOGS/xcode-export.log"
	if grep -q "No suitable application records" "$LOGS/xcode-export.log"; then
		note "App Store Connect has no app with the bundle ID $BUNDLE_ID: create it (docs/testflight-setup.md, step 6)."
	fi
	if grep -qiE "bundle version.*(already|must be higher)|ENTITY_ERROR.ATTRIBUTE.INVALID.DUPLICATE" "$LOGS/xcode-export.log"; then
		note "That build number was used before. Wait a minute and run again, or set BUILD_NUMBER=... yourself."
	fi
	if grep -qi "Invalid Signature" "$LOGS/xcode-export.log"; then
		note "\"Invalid Signature\" has been reported with Godot 4.7.2 and Xcode 27.1 (forum.godotengine.org/t/146665)."
	fi
	die "The upload failed. The full log is $LOGS/xcode-export.log"
fi

echo
if [ "$UPLOAD" -eq 1 ]; then
	bold "Uploaded: Vaskaria $VERSION ($BUILD_NUMBER)."
	note "Apple checks it before it appears in TestFlight, usually 5 to 30 minutes; you get an email when it is ready."
	note "Testers in a group with automatic distribution get it without anything more from you."
	note "https://appstoreconnect.apple.com/apps"
else
	bold "Signed: $(find "$EXPORT_DIR" -name '*.ipa' | head -1)"
	note "Not uploaded. To upload this file by hand, drag it into Apple's Transporter app."
fi
