#!/usr/bin/env bash
# Read or change the live switches (src/shared/LiveFlags.luau) in their DataStore, so a feature can be turned on
# or off in every running server within about a minute, with no publish and no restart.
# Every switch lives in one entry (LiveFlags.ALL_ENTRY, a JSON object keyed by switch name), which servers read once
# a minute. Each change is read, changed and written back with the entry's etag, so two runs never undo each other.
# Run by .github/workflows/flags.yml and by the publish run; also works from Git Bash with the same variables.
# Needs curl and jq.
#
#   ROBLOX_PUBLISH_KEY   Open Cloud key with universe-datastores.objects:read, :create and :update
#   UNIVERSE_ID          the experience id (not secret)
#   STORE_SUFFIX         optional: "_dev" for the switches Studio playtests read
#   LIVE_UNIVERSE_ID     the live experience id: new-show and new-on refuse it, compare reads it
#   DEV_UNIVERSE_ID      compare only: the dev experience id (default: UNIVERSE_ID)
#   DEV_KEY, LIVE_KEY    compare only: the keys for the dev and live experiences (each falls back to ROBLOX_PUBLISH_KEY)
#   HOLD_FILE            optional: the list of switches new-on leaves off (dev-switch-hold.txt beside this script)
#   OPEN_CLOUD_URL       optional: another base address (the script's own test points it at a stand-in server)
#
# Usage:  flags.sh show | set <switch> true|false | clear <switch> | new-show | new-on | compare
#   clear takes the switch out, which puts it back at its default.
#   new-on turns on every new switch in the DEV experience: each off-by-default switch that has no value yet and is
#   not named in dev-switch-hold.txt. A switch that was ever set (true or false) is left as it is, so
#   "set <switch> false" keeps one off, and so does a line in the hold file. new-show lists what new-on would turn
#   on and changes nothing. Both refuse the live experience: live switches change only on the owner's word.
#   compare reads the dev and the live entry (nothing is written) and lists every switch whose value differs: ON in
#   dev and not on in live (the go-live gap), then ON in live and not in dev.
set -euo pipefail

: "${ROBLOX_PUBLISH_KEY:?set ROBLOX_PUBLISH_KEY (docs/setup-guide.md step 8)}"
: "${UNIVERSE_ID:?set UNIVERSE_ID to the experience id}"

LIVEFLAGS=${LIVEFLAGS:-$(dirname "$0")/../../src/shared/LiveFlags.luau}
[ -f "$LIVEFLAGS" ] || { echo "LiveFlags.luau not found at $LIVEFLAGS" >&2; exit 1; }
STORE=$(grep -oE '^LiveFlags\.STORE = "[A-Za-z0-9_]+"' "$LIVEFLAGS" | grep -oE '"[A-Za-z0-9_]+"' | tr -d '"')
[ -n "$STORE" ] || { echo "LiveFlags.STORE not found in $LIVEFLAGS" >&2; exit 1; }
# Studio playtests read the store with "_dev" after its name (LiveFlagService), so STORE_SUFFIX=_dev sets those.
STORE=$STORE${STORE_SUFFIX:-}
ALL=$(grep -oE '^LiveFlags\.ALL_ENTRY = "[A-Za-z0-9_]+"' "$LIVEFLAGS" | grep -oE '"[A-Za-z0-9_]+"' | tr -d '"')
[ -n "$ALL" ] || { echo "LiveFlags.ALL_ENTRY not found in $LIVEFLAGS" >&2; exit 1; }
# Every switch with its default: one file each in src/shared/LiveFlagSwitches/.
SWITCHES=$(bash "$(dirname "$0")/switch-list.sh" "$LIVEFLAGS")
mapfile -t KEYS < <(awk '{print $1}' <<<"$SWITCHES")
mapfile -t OFF_KEYS < <(awk '$2 == "off" {print $1}' <<<"$SWITCHES")
BASE_URL=${OPEN_CLOUD_URL:-https://apis.roblox.com}
entry_url() { echo "$BASE_URL/cloud/v2/universes/$1/data-stores/$STORE/entries/$ALL"; }

LIVE_UNIVERSE_ID=${LIVE_UNIVERSE_ID:-}
HOLD_FILE=${HOLD_FILE:-$(dirname "$0")/dev-switch-hold.txt}

usage() {
	echo "usage: flags.sh show | set <switch> true|false | clear <switch> | new-show | new-on | compare" >&2
	echo "switches (one file each in src/shared/LiveFlagSwitches/): ${KEYS[*]}" >&2
	exit 2
}
is_key() {
	local k
	for k in "${KEYS[@]}"; do [ "$k" = "$1" ] && return 0; done
	return 1
}
starts_off() {
	local k
	for k in "${OFF_KEYS[@]}"; do [ "$k" = "$1" ] && return 0; done
	return 1
}

reply=$(mktemp)
trap 'rm -f "$reply"' EXIT
call() {
	local method=$1 url=$2 wait
	shift 2
	for wait in ${FLAGS_RETRY_WAITS:-5 10 20} 0; do
		status=$(curl -sS -o "$reply" -w '%{http_code}' -X "$method" "$url" -H "x-api-key: $ROBLOX_PUBLISH_KEY" "$@") ||
			status=000
		case "$status" in
		5?? | 429 | 000) ;;
		*) break ;;
		esac
		[ "$wait" = 0 ] && break
		echo "Open Cloud answered HTTP $status; trying again in ${wait}s." >&2
		sleep "$wait"
	done
	body=$(cat "$reply")
}
fail() {
	echo "Open Cloud answered HTTP $status: $body" >&2
	case "$status" in
	401 | 403) echo "The key needs universe-datastores.objects:read, :create and :update on universe $UNIVERSE_ID (docs/setup-guide.md step 8)." >&2 ;;
	esac
	exit 1
}

# The one entry: ALL_VALUE is its JSON object ("{}" when it is missing or not an object), ALL_ETAG its etag.
load_all() {
	call GET "$(entry_url "$UNIVERSE_ID")"
	ALL_VALUE='{}' ALL_ETAG=""
	if [ "$status" = 200 ]; then
		if jq -e '.value | type == "object"' <<<"$body" >/dev/null; then
			ALL_VALUE=$(jq -c '.value' <<<"$body")
		fi
		ALL_ETAG=$(jq -r '.etag // empty' <<<"$body")
	elif [ "$status" != 404 ]; then
		fail
	fi
}
# Writes $1 as the one entry. With an etag, Open Cloud refuses the write if the entry changed since it was read;
# that refusal returns 1, so the caller reads again and tries on top of what the other run left.
write_all() {
	local data
	data=$(jq -cn --argjson v "$1" --arg e "$ALL_ETAG" 'if $e == "" then {value: $v} else {value: $v, etag: $e} end')
	call PATCH "$(entry_url "$UNIVERSE_ID")?allowMissing=true" -H "Content-Type: application/json" --data "$data"
	case "$status" in
	200) ;;
	409 | 412) return 1 ;;
	*) fail ;;
	esac
	ALL_VALUE=$1
	ALL_ETAG=$(jq -r '.etag // empty' <<<"$body")
}
# Changes the one entry with a jq filter and its arguments, up to three times when another run wrote in between.
change_all() {
	local try
	for try in 1 2 3; do
		load_all
		if write_all "$(jq -c "$@" <<<"$ALL_VALUE")"; then return 0; fi
		echo "$ALL changed while this run was writing it; reading it again (try $try of 3)." >&2
	done
	echo "Could not write $ALL: it kept changing. Run the flags workflow again." >&2
	exit 1
}

# dev-switch-hold.txt: the switches new-on leaves off in dev. One name per line, the reason after a "#".
HELD=()
load_held() {
	local name
	HELD=()
	[ -f "$HOLD_FILE" ] || return 0
	while read -r name _; do
		case "$name" in "" | "#"*) continue ;; esac
		if is_key "$name"; then
			HELD+=("$name")
		else
			echo "::warning::$(basename "$HOLD_FILE") names \"$name\", which is not a switch. Take the line out."
		fi
	done <"$HOLD_FILE"
}
is_held() {
	local k
	for k in "${HELD[@]}"; do [ "$k" = "$1" ] && return 0; done
	return 1
}
# The new switches, one per line: off by default, no value in the one entry, not held.
new_keys() {
	local key
	for key in "${KEYS[@]}"; do
		starts_off "$key" || continue
		is_held "$key" && continue
		jq -e --arg k "$key" 'has($k)' <<<"$ALL_VALUE" >/dev/null && continue
		echo "$key"
	done
}
dev_only() {
	if [ -z "$LIVE_UNIVERSE_ID" ]; then
		echo "::error::$1 needs LIVE_UNIVERSE_ID, so that it can refuse the live experience."
		exit 2
	fi
	if [ "$UNIVERSE_ID" = "$LIVE_UNIVERSE_ID" ]; then
		echo "::error::$1 is for the dev experience only. Live switches change on the owner's word (flags.sh set)."
		exit 2
	fi
}
summary() {
	[ -z "${GITHUB_STEP_SUMMARY:-}" ] || echo "$1" >>"$GITHUB_STEP_SUMMARY"
}
meaning_of() {
	local key=$1 raw=$2
	if starts_off "$key"; then
		if [ "$raw" = true ]; then echo "ON in every server"; else echo "off (its default)"; fi
	elif [ "$raw" = false ]; then
		echo "OFF in every server"
	else
		echo "on (its default)"
	fi
}
show_key() {
	local key=$1 raw
	raw=$(jq -r --arg k "$key" 'if has($k) then (.[$k] | tojson) else "(no value)" end' <<<"$ALL_VALUE")
	echo "$key = $raw ($(meaning_of "$key" "$raw"))"
	summary "- \`$key\` = \`$raw\`: $(meaning_of "$key" "$raw")"
}

case "${1:-}" in
show)
	load_all
	echo "== $STORE, entry $ALL (servers pick a change up within about 60 s)"
	for key in "${KEYS[@]}"; do show_key "$key"; done
	;;
set)
	key=${2:-} value=${3:-}
	is_key "$key" || usage
	case "$value" in true | false) ;; *) usage ;; esac
	change_all --arg k "$key" --argjson v "$value" '.[$k] = $v'
	echo "Wrote $key = $value"
	show_key "$key"
	;;
clear)
	key=${2:-}
	is_key "$key" || usage
	change_all --arg k "$key" 'del(.[$k])'
	echo "Cleared $key"
	show_key "$key"
	;;
new-show | new-on)
	dev_only "$1"
	load_held
	load_all
	mapfile -t todo < <(new_keys)
	if [ "$1" = new-on ] && [ "${#todo[@]}" -gt 0 ]; then
		# one write for all of them; when another run wrote in between, the list is worked out again from what it left
		written=""
		for try in 1 2 3; do
			[ "$try" = 1 ] || { load_all && mapfile -t todo < <(new_keys); }
			[ "${#todo[@]}" -gt 0 ] || break
			names=$(printf '%s\n' "${todo[@]}" | jq -Rc . | jq -sc .)
			if write_all "$(jq -c --argjson names "$names" 'reduce $names[] as $k (.; .[$k] = true)' <<<"$ALL_VALUE")"; then
				written=1
				break
			fi
			echo "$ALL changed while this run was writing it; reading it again (try $try of 3)." >&2
		done
		if [ -z "$written" ] && [ "${#todo[@]}" -gt 0 ]; then
			echo "Could not write $ALL: it kept changing. The next publish tries again." >&2
			exit 1
		fi
	fi
	if [ "${#todo[@]}" = 0 ]; then
		echo "No new switches: every off-by-default switch has been set before or is held."
		summary "- New switches in dev: none to turn on"
	elif [ "$1" = new-on ]; then
		echo "Turned on ${#todo[@]} new switch(es) in $STORE: ${todo[*]}"
		summary "- New switches turned **on** in dev (${#todo[@]}): ${todo[*]}"
	else
		echo "new-on would turn on ${#todo[@]} switch(es) in $STORE: ${todo[*]}"
		summary "- New switches that new-on would turn on (${#todo[@]}): ${todo[*]}"
	fi
	held_off=()
	for key in "${HELD[@]}"; do
		jq -e --arg k "$key" '.[$k] == true' <<<"$ALL_VALUE" >/dev/null || held_off+=("$key")
	done
	if [ "${#held_off[@]}" -gt 0 ]; then
		echo "Held off by $(basename "$HOLD_FILE") (${#held_off[@]}): ${held_off[*]}"
		summary "- Held off in dev by \`$(basename "$HOLD_FILE")\` (${#held_off[@]}): ${held_off[*]}"
	fi
	;;
compare)
	# Read only. The value of each switch in each experience: the entry's value, else its default.
	DEV_ID=${DEV_UNIVERSE_ID:-$UNIVERSE_ID}
	[ -n "$LIVE_UNIVERSE_ID" ] || { echo "::error::compare needs LIVE_UNIVERSE_ID" >&2; exit 2; }
	[ "$DEV_ID" != "$LIVE_UNIVERSE_ID" ] || { echo "::error::compare needs two different experiences" >&2; exit 2; }
	fetch_all() { # <universe id> <key> -> prints the entry's JSON object, "{}" when missing
		ROBLOX_PUBLISH_KEY=$2
		UNIVERSE_ID=$1
		call GET "$(entry_url "$1")"
		if [ "$status" = 200 ]; then
			jq -c 'if (.value | type) == "object" then .value else {} end' <<<"$body"
		elif [ "$status" = 404 ]; then
			echo '{}'
		else
			fail
		fi
	}
	dev_json=$(fetch_all "$DEV_ID" "${DEV_KEY:-$ROBLOX_PUBLISH_KEY}")
	live_json=$(fetch_all "$LIVE_UNIVERSE_ID" "${LIVE_KEY:-$ROBLOX_PUBLISH_KEY}")
	load_held
	# the reason after "#" in the hold file, for a held switch
	reason_of() { awk -v k="$1" '$1 == k { sub(/^[^#]*#[ \t]*/, ""); print; exit }' "$HOLD_FILE" 2>/dev/null; }
	on_in() { # <json> <key> -> 0 when the switch is on there
		local raw
		raw=$(jq -c --arg k "$2" 'if has($k) then .[$k] else "(none)" end' <<<"$1")
		case "$raw" in true) return 0 ;; false) return 1 ;; esac
		starts_off "$2" && return 1
		return 0
	}
	gap=() kept=() reverse=() same=0
	for key in "${KEYS[@]}"; do
		d=0 l=0
		on_in "$dev_json" "$key" && d=1
		on_in "$live_json" "$key" && l=1
		if [ "$d" = 1 ] && [ "$l" = 0 ]; then
			gap+=("$key")
		elif [ "$d" = 0 ] && [ "$l" = 1 ]; then
			reverse+=("$key")
		else
			same=$((same + 1))
		fi
		if [ "$d" = 0 ] && [ "$l" = 0 ] && is_held "$key"; then kept+=("$key"); fi
	done
	echo "== dev ($DEV_ID) against live ($LIVE_UNIVERSE_ID), ${#KEYS[@]} switches, same in both: $same (read only)"
	echo "-- ON in dev, not on in live (${#gap[@]}):"
	for key in "${gap[@]}"; do
		why=$(reason_of "$key")
		echo "$key${why:+  # held in dev, on by hand: $why}"
	done
	echo "-- ON in live, not on in dev (${#reverse[@]}):"
	for key in "${reverse[@]}"; do echo "$key"; done
	echo "-- Kept off in both on purpose (hold list) (${#kept[@]}):"
	for key in "${kept[@]}"; do echo "$key  # $(reason_of "$key")"; done
	summary "### Switches, dev against live (read only)"
	summary "- Same in both: $same. ON in dev, not on in live: **${#gap[@]}**. ON in live, not on in dev: **${#reverse[@]}**."
	summary "- Go-live gap (ON in dev, not on in live): ${gap[*]:-none}"
	summary "- ON in live, not on in dev: ${reverse[*]:-none}"
	summary "- Kept off in both on purpose (hold list): ${kept[*]:-none}"
	;;
*) usage ;;
esac
