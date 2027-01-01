#!/usr/bin/env bash
# Upload a place file to Roblox through Open Cloud place publishing, so a publish needs no Studio window.
# Run by .github/workflows/publish.yml; also works from Git Bash on a PC with the same variables set.
#
#   ROBLOX_PUBLISH_KEY   Open Cloud API key with universe-places Write on the experience (never commit it)
#   UNIVERSE_ID          the experience id (not secret)
#   PLACE_ID             its start place id (not secret)
#
# Usage, from games/GAME_SLUG:  tools/opencloud/publish.sh Saved|Published [place.rbxl]
#   Saved      adds a version to the place history; players keep the current live version
#   Published  makes it the live version; new servers start on it, running servers keep theirs
# Builds the place file with `rojo build default.project.json` first when it does not exist.
set -euo pipefail
cd "$(dirname "$0")/../.."

VERSION_TYPE=${1:-Saved}
PLACE_FILE=${2:-GAME_PREFIX.rbxl}
: "${ROBLOX_PUBLISH_KEY:?set ROBLOX_PUBLISH_KEY (docs/setup-guide.md step 8)}"
: "${UNIVERSE_ID:?set UNIVERSE_ID to the experience id}"
: "${PLACE_ID:?set PLACE_ID to the start place id}"

case "$VERSION_TYPE" in
Saved | Published) ;;
*)
	echo "version type must be Saved or Published, got: $VERSION_TYPE" >&2
	exit 2
	;;
esac

if [ ! -f "$PLACE_FILE" ]; then
	rojo build default.project.json -o "$PLACE_FILE"
fi

# Roblox answers 5xx, or 409 "Server is busy", now and then, so those and 429 get six more tries over about
# fifteen minutes. A 409 that lasts means the place is open in Roblox Studio (the first game lost three publishes in
# one afternoon to that): the last lines say so. A retry after one that went through anyway only adds a version with
# the same file.
for wait in 20 40 80 160 300 300 0; do
	response=$(curl -sS -w '\n%{http_code}' -X POST \
		"https://apis.roblox.com/universes/v1/$UNIVERSE_ID/places/$PLACE_ID/versions?versionType=$VERSION_TYPE" \
		-H "x-api-key: $ROBLOX_PUBLISH_KEY" \
		-H "Content-Type: application/octet-stream" \
		--data-binary @"$PLACE_FILE")
	status=${response##*$'\n'}
	body=${response%$'\n'*}
	case "$status" in
	5?? | 429 | 409) ;;
	*) break ;;
	esac
	[ "$wait" = 0 ] && break
	echo "Open Cloud answered HTTP $status; trying again in ${wait}s." >&2
	sleep "$wait"
done

if [ "$status" != 200 ]; then
	echo "Open Cloud answered HTTP $status: $body" >&2
	case "$status" in
	401 | 403) echo "The key needs universe-places Write on universe $UNIVERSE_ID, and its IP list must allow 0.0.0.0/0 for GitHub runners." >&2 ;;
	409) echo "Still busy after fifteen minutes. This happens while the place is open in Roblox Studio: close Studio on this place, then run the publish again." >&2 ;;
	429) echo "Rate limited; run it again in a minute." >&2 ;;
	esac
	exit 1
fi

version=$(printf '%s' "$body" | grep -oE '"versionNumber": *[0-9]+' | grep -oE '[0-9]+$')
echo "$VERSION_TYPE version $version of place $PLACE_ID ($(du -h "$PLACE_FILE" | cut -f1))"
if [ -n "${GITHUB_OUTPUT:-}" ]; then
	echo "version=$version" >>"$GITHUB_OUTPUT"
fi
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
	echo "- $VERSION_TYPE place version **$version**" >>"$GITHUB_STEP_SUMMARY"
fi
