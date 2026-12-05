#!/usr/bin/env bash
# List the game's badges, or create badges through Open Cloud's legacy badges
# API, so they need no Creator Hub. Run by .github/workflows/badges.yml.
#
#   badges.sh list                 every badge of the universe (public API, no key): id, name, enabled, how many
#                                  players hold it and got it in the last day, description
#   badges.sh create key[,key...]  creates each listed badge from badges.txt, at most 5 a run, with its icon from
#                                  assets/GAME_SLUG/exports/icons/, enabled
#   badges.sh disable id[,id...]   turns each listed badge off, at most 10 a run; it stays on
#                                  the universe and players who hold it keep it, it just leaves the game page
#
# Free only: every create sends expectedCost=0, so once the day's free badges are used up Roblox refuses the create
# (error 18, "expected cost mismatch") instead of charging (R$100 each). Nothing here can spend Robux. A key whose
# name already exists on the universe is skipped, so a re-run never makes a duplicate.
#
#   ROBLOX_PUBLISH_KEY  Open Cloud key with legacy-universe.badge:manage-and-spend-robux (the workflow passes OWNER_KEY)
#   UNIVERSE_ID         default below
#   PAYMENT_SOURCE      1 user, 2 group (default; the experience is group owned). With expectedCost=0 nothing is paid.
#
# Prints badge ids, names and errors only, never the key. Needs curl and jq (both on GitHub's ubuntu runners).
set -euo pipefail

UNIVERSE_ID=${UNIVERSE_ID:?set UNIVERSE_ID, the repo variable ROBLOX_UNIVERSE_ID (docs/setup-guide.md step 8)}
PAYMENT_SOURCE=${PAYMENT_SOURCE:-2}
here=$(cd "$(dirname "$0")" && pwd)
icons=$here/../../../../assets/GAME_SLUG/exports/icons

# The badges, one per line in badges.txt next to this script: key|name|description|icon file. The key matches the
# game's Config.Badges entry; the name and one plain line are what players see; the icon is a 512x512 PNG in
# assets/GAME_SLUG/exports/icons/. Lines starting with # are skipped.
# Worked example line: firstCatch|First Catch|Catch your first cat.|GAME_PREFIX_Icon_Badge_FirstCatch.png
TABLE=$(grep -v '^[[:space:]]*\(#\|$\)' "$here/badges.txt" 2>/dev/null || true)

usage() {
	echo "usage: badges.sh list | disable id[,id...] | create key[,key...] (at most 5; keys: $(cut -d'|' -f1 <<<"$TABLE" | paste -sd, -))" >&2
	exit 2
}

existing_names() {
	local cursor="" page
	while :; do
		page=$(curl -sS --fail-with-body "https://badges.roblox.com/v1/universes/$UNIVERSE_ID/badges?limit=100&sortOrder=Asc${cursor:+&cursor=$cursor}")
		jq -r '.data[].name' <<<"$page"
		cursor=$(jq -r '.nextPageCursor // empty' <<<"$page")
		[ -n "$cursor" ] || break
	done
}

list() {
	local cursor="" page
	while :; do
		page=$(curl -sS --fail-with-body "https://badges.roblox.com/v1/universes/$UNIVERSE_ID/badges?limit=100&sortOrder=Asc${cursor:+&cursor=$cursor}")
		# with how many players hold it and how many got it in the last day (counts only), so a badge that is
		# never awarded stands out
		jq -r '.data[] | "\(.id)  \(.name)  (\(if .enabled then "on" else "off" end))  awarded \(.statistics.awardedCount // "?") (last day \(.statistics.pastDayAwardedCount // "?"))  \(.description)"' <<<"$page"
		cursor=$(jq -r '.nextPageCursor // empty' <<<"$page")
		[ -n "$cursor" ] || break
	done
}

create() {
	: "${ROBLOX_PUBLISH_KEY:?set ROBLOX_PUBLISH_KEY (the workflow passes OWNER_KEY)}"
	local keys=$1 count made=0 failed=0
	IFS=, read -ra list_keys <<<"$keys"
	count=${#list_keys[@]}
	if [ "$count" -lt 1 ] || [ "$count" -gt 5 ]; then
		echo "Give 1 to 5 keys (5 free badges a day)." >&2
		exit 2
	fi
	local have
	have=$(existing_names)
	local reply
	reply=$(mktemp)
	for key in "${list_keys[@]}"; do
		local row name desc icon status
		row=$(awk -F'|' -v k="$key" '$1 == k' <<<"$TABLE")
		if [ -z "$row" ]; then
			echo "$key: not in the table" >&2
			failed=$((failed + 1))
			continue
		fi
		IFS='|' read -r _ name desc icon <<<"$row"
		if grep -Fxq "$name" <<<"$have"; then
			echo "$key: \"$name\" exists already, skipped"
			continue
		fi
		if [ ! -f "$icons/$icon" ]; then
			echo "$key: no icon at assets/GAME_SLUG/exports/icons/$icon" >&2
			failed=$((failed + 1))
			continue
		fi
		status=$(curl -sS -o "$reply" -w '%{http_code}' -X POST \
			"https://apis.roblox.com/legacy-badges/v1/universes/$UNIVERSE_ID/badges" \
			-H "x-api-key: $ROBLOX_PUBLISH_KEY" \
			-F "name=$name" -F "description=$desc" -F "paymentSourceType=$PAYMENT_SOURCE" \
			-F "expectedCost=0" -F "isActive=true" -F "files=@$icons/$icon;type=image/png") || status=000
		if [ "$status" = 200 ]; then
			echo "$key = $(jq -r '.id' "$reply"),  -- $name"
			made=$((made + 1))
		else
			echo "$key: HTTP $status $(jq -c '.errors // .' "$reply" 2>/dev/null | head -c 300)" >&2
			if grep -q '"code":18' "$reply" 2>/dev/null; then
				echo "Error 18: this badge would cost Robux (today's free badges are used up). Nothing was spent; stopping." >&2
				failed=$((failed + 1))
				break
			fi
			failed=$((failed + 1))
		fi
	done
	rm -f "$reply"
	echo "made $made, failed $failed"
	[ "$failed" -eq 0 ]
}

disable() {
	: "${ROBLOX_PUBLISH_KEY:?set ROBLOX_PUBLISH_KEY (the workflow passes OWNER_KEY)}"
	local ids=$1 done_=0 failed=0 status reply
	[[ $ids =~ ^[0-9]+(,[0-9]+){0,9}$ ]] || {
		echo "Give 1 to 10 badge ids, comma separated." >&2
		exit 2
	}
	reply=$(mktemp)
	IFS=, read -ra list_ids <<<"$ids"
	for id in "${list_ids[@]}"; do
		status=$(curl -sS -o "$reply" -w '%{http_code}' -X PATCH \
			"https://apis.roblox.com/legacy-badges/v1/badges/$id" \
			-H "x-api-key: $ROBLOX_PUBLISH_KEY" -H "Content-Type: application/json" \
			-d '{"enabled":false}') || status=000
		if [ "$status" = 200 ]; then
			echo "$id: off"
			done_=$((done_ + 1))
		else
			echo "$id: HTTP $status $(jq -c '.errors // .' "$reply" 2>/dev/null | head -c 300)" >&2
			failed=$((failed + 1))
		fi
	done
	rm -f "$reply"
	echo "turned off $done_, failed $failed"
	[ "$failed" -eq 0 ]
}

case "${1:-}" in
list) list ;;
disable) [ $# -eq 2 ] || usage; disable "$2" ;;
create) [ $# -eq 2 ] || usage; create "$2" ;;
*) usage ;;
esac
