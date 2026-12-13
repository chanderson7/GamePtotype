#!/bin/bash
# Double-click in Finder: gets or updates the Vaskaria project in ~/Vaskaria, then builds it for iPhone and
# uploads it to TestFlight with tools/testflight.sh. Copy this file anywhere (the Desktop is handy).

REPO="https://github.com/chanderson7/GamePtotype.git"
BRANCH="${VASKARIA_BRANCH:-main}"
DIR="$HOME/Vaskaria"
export VASKARIA_BUNDLE_ID="${VASKARIA_BUNDLE_ID:-com.anderson-sites.bannerfall}"
export VASKARIA_TEAM_ID="${VASKARIA_TEAM_ID:-HR8DRGNMZW}"   # Anderson Sites LLC

finish() {
	echo
	read -r -n 1 -s -p "Press any key to close this window."
	echo
	exit "$1"
}

echo "==> Vaskaria: getting the latest project ($BRANCH)"
if [ -d "$DIR/.git" ]; then
	git -C "$DIR" fetch origin "$BRANCH" && git -C "$DIR" checkout -q "$BRANCH" \
		&& git -C "$DIR" pull --ff-only origin "$BRANCH" || { echo "Could not update $DIR (local changes?)."; finish 1; }
else
	git clone -b "$BRANCH" "$REPO" "$DIR" || { echo "Could not download the project from GitHub (sign in to GitHub?)."; finish 1; }
fi

cd "$DIR" || finish 1
tools/testflight.sh --get-templates "$@"
finish $?
