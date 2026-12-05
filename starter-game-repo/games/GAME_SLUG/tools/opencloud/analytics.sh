#!/usr/bin/env bash
# Print the game's numbers from Roblox analytics (Open Cloud Analytics Query API, beta), so a thread reads where
# players quit without Creator Hub. Read only. Sections:
#   1. every funnel the game logs, players per step, with the share of step 1 left and the loss since the step
#      before. The biggest loss is the first thing to fix. Send funnels with AnalyticsService:LogOnboardingFunnelStepEvent
#      or LogFunnelStepEvent (see src/server/Services/Telemetry.luau).
#   2. players per day, new and returning; average session length; day 1 retention
#   2b. the Creator Hub benchmark items: playtime per player, day 7 retention, paying users, payer conversion
#      (estimated) and Robux per paying user
#   3. how long new players' first sessions lasted (Roblox's session time buckets)
#   4. the most logged custom events, with how many players logged each
#   5. audience: players new and returning and day 1 retention by Platform, Country, AgeGroupV2 and Gender
# The API takes 30 queries a minute, so a run paces itself and can take a few minutes.
# Run by .github/workflows/analytics.yml; also works from Git Bash on a PC with the same variables set.
#
#   ROBLOX_PUBLISH_KEY   Open Cloud API key with universe.analytics:read on the experience (docs/setup-guide.md
#                        step 8). For a group-owned game the key must be created by the group owner or under the group,
#                        or Roblox answers 403 "User does not have permission to view the metrics".
#   UNIVERSE_ID          the experience (the repo variable ROBLOX_UNIVERSE_ID)
#
# Usage:  tools/opencloud/analytics.sh [days] [funnel]
#   days    whole UTC days back from today (default 14). Today is left out: Roblox fills a day about a day late.
#   funnel  only this funnel (default: every funnel)
# Every raw answer is printed after "== raw", since the API is in beta and its shapes may change. Fields are as in the
# Open Cloud reference (create.roblox.com/docs/cloud/reference/features/analytics).
# Needs curl and jq (both on GitHub's ubuntu runners).
#
# Worked example (what the first game learned): read new players first and the stats of the players you care about
# most. For a game that lives on Home recommendations, day 1 retention and the first ten minutes of new players are
# the numbers that decide whether Roblox shows it to more people. Lead every read with them, then the rest as context.
# Keep custom event names short and few: Roblox caps how many distinct names a game may log, and names past the cap
# are dropped without an error.
set -euo pipefail

DAYS=${1:-}
DAYS=${DAYS:-14}
FUNNEL=${2:-}
: "${UNIVERSE_ID:?set UNIVERSE_ID (the repo variable ROBLOX_UNIVERSE_ID, docs/setup-guide.md step 8)}"
: "${ROBLOX_PUBLISH_KEY:?set ROBLOX_PUBLISH_KEY (docs/setup-guide.md step 8)}"

[[ $DAYS =~ ^[1-9][0-9]*$ ]] && [ "$DAYS" -le 365 ] || {
	echo "days must be 1 to 365, got: $DAYS" >&2
	exit 2
}
end=$(date -u +%Y-%m-%dT00:00:00Z)
start=$(date -u -d "$DAYS days ago" +%Y-%m-%dT00:00:00Z)
api=https://apis.roblox.com/analytics-query-api

reply=$(mktemp)
raw=$(mktemp)
out=$(mktemp)
trap 'rm -f "$reply" "$raw" "$out"' EXIT

# pace: the metrics and dimension-values POSTs share a limit of 30 a minute per key owner (polling the answers has
# its own, far higher one). Keep at most 28 in any 60 seconds, waiting out the oldest when that many went out.
posted=()
pace() {
	local now kept=() t
	while :; do
		now=$(date +%s)
		kept=()
		for t in "${posted[@]}"; do
			[ $((now - t)) -lt 60 ] && kept+=("$t")
		done
		posted=("${kept[@]}")
		[ "${#posted[@]}" -lt 28 ] && break
		sleep $((60 - (now - posted[0])))
	done
	posted+=("$now")
}

# call method url [json] -> sets $status and $body, and fails on an answer other than 200 or 202. Roblox answers 5xx
# or 429 now and then, so those get three more tries over about half a minute. A key without the analytics
# permission stops the whole run.
call() {
	local method=$1 url=$2 data=${3:-} wait
	for wait in 5 10 20 0; do
		if [ "$method" = POST ]; then
			pace
			status=$(curl -sS -o "$reply" -w '%{http_code}' -X POST "$url" -H "x-api-key: $ROBLOX_PUBLISH_KEY" \
				-H 'Content-Type: application/json' --data "$data") || status=000
		else
			status=$(curl -sS -o "$reply" -w '%{http_code}' "$url" -H "x-api-key: $ROBLOX_PUBLISH_KEY") || status=000
		fi
		case "$status" in
		5?? | 429 | 000) ;;
		*) break ;;
		esac
		[ "$wait" = 0 ] && break
		echo "Open Cloud answered HTTP $status; trying again in ${wait}s." >&2
		sleep "$wait"
	done
	body=$(cat "$reply")
	case "$status" in
	200 | 202) ;;
	401 | 403)
		echo "Open Cloud answered HTTP $status: $body" >&2
		echo "The key needs universe-analytics universe.analytics:read on universe $UNIVERSE_ID (docs/setup-guide.md step 8)." >&2
		[ -z "${GITHUB_STEP_SUMMARY:-}" ] || echo "### The key cannot read analytics yet: docs/setup-guide.md step 8" >>"$GITHUB_STEP_SUMMARY"
		exit 1
		;;
	*) return 1 ;; # the caller reports it and goes on with the next section
	esac
}

# operation kind request label -> POSTs request to $api/v1/universes/$UNIVERSE_ID/<kind> (metrics or
# dimension-values) and sets $result to the finished operation's .response, or returns 1 with the reason in $result.
# A slow query answers 202 with a path, polled every 2 s for up to 2 minutes.
operation() {
	local kind=$1 request=$2 label=$3 tries=0 path
	if ! call POST "$api/v1/universes/$UNIVERSE_ID/$kind" "$request"; then
		result="$label: HTTP $status: $body"
		return 1
	fi
	while [ "$(jq -r 'if .response or .error then true else (.done // false) end' <<<"$body")" != true ]; do
		path=$(jq -r '.path // empty' <<<"$body")
		if [ -z "$path" ] || [ "$tries" -ge 60 ]; then
			result="no answer for $label (HTTP $status): $body"
			return 1
		fi
		tries=$((tries + 1))
		sleep 2
		if ! call GET "$api/$path"; then
			result="$label: HTTP $status: $body"
			return 1
		fi
	done
	printf '%s %s\n' "$request" "$body" >>"$raw"
	if jq -e '.error' <<<"$body" >/dev/null; then
		result="$label failed: $(jq -c '.error' <<<"$body")"
		return 1
	fi
	result=$(jq -c '.response' <<<"$body")
}

# only dimension value -> the filter list that keeps one value of a dimension, for query's fourth argument
only() {
	jq -nc --arg dimension "$1" --arg value "$2" '[{dimension: $dimension, operation: "In", values: [$value]}]'
}

# query metric granularity [breakdown,...] [filters] -> sets $result to the metric's .response (see operation).
# filters is a JSON list of QueryFilter, such as only's.
query() {
	local request
	request=$(jq -nc --arg metric "$1" --arg granularity "$2" --arg breakdown "${3:-}" --arg start "$start" \
		--arg end "$end" --argjson filter "${4:-[]}" '{metric: $metric, granularity: $granularity, startTime: $start,
			endTime: $end}
		+ (if $breakdown == "" then {} else {breakdown: ($breakdown | split(","))} end)
		+ (if $filter == [] then {} else {filter: $filter} end)
		+ (if $breakdown != "" and $granularity == "None" then {limit: 500} else {} end)')
	operation metrics "$request" "$1"
}

# values metric dimension -> sets $result to the values Roblox has for that dimension of that metric in the window,
# one per line, or returns 1 with the reason (see operation). For a dimension that can only be a filter, this is
# how to learn what to filter on.
values() {
	local request
	request=$(jq -nc --arg metric "$1" --arg dimension "$2" --arg start "$start" --arg end "$end" \
		'{metric: $metric, dimensions: [$dimension], startTime: $start, endTime: $end, limit: 500}')
	operation dimension-values "$request" "$1 $2 values" || return 1
	result=$(jq -r --arg d "$2" '.values[]? | select((.dimension // $d) == $d) | .values[]? | .value // empty
		| tostring | select(. != "")' <<<"$result" | sort -u)
}

# total -> the sum of every data point in $result, as a whole number (one point for a query with no breakdown or
# granularity)
total() {
	jq -r '[.values[]? | (.dataPoints // [])[] | .value // 0] | add // 0 | floor' <<<"$result"
}

# The rows of $result as tab-separated lines: each breakdown's value (its label when Roblox has one), then each data
# point as time=value, or the one value when the query has no granularity.
rows() {
	jq -r '.values[]? | [(.breakdowns // [])[] | (.displayValue // .value // "" | tostring)]
		+ [(.dataPoints // [])[] | if .time then "\(.time[0:10])=\(.value)" else (.value | tostring) end] | @tsv' \
		<<<"$result"
}

say() { printf '%s\n' "$*" >>"$out"; }
failed() { say "_${result//|/\\|}_" && say ""; }

say "## Analytics, ${start:0:10} to the end of $(date -u -d "1 day ago" +%Y-%m-%d) (UTC)"
say ""
say "Roblox fills a day about a day late, and records only live servers (not Studio)."
say ""

# 1. Funnels. FunnelUserTotalCount by FunnelStep, one funnel at a time (FunnelName is a filter only, and a required
# one). Roblox keys steps by number, so never renumber a shipped funnel: give the new order a new funnel name
# (onboarding_v2) and read both while the old one drains.
funnelTable() { # funnel: the table for one funnel, or its error
	local funnel=$1 line step label users first=0 previous=0 share lost
	local -a lines=()
	say "#### $funnel"
	say ""
	if ! query FunnelUserTotalCount None FunnelStep "$(only FunnelName "$funnel")"; then
		failed
		return
	fi
	# Fields are joined with | rather than tabs, since read folds runs of tabs and would lose an empty label.
	mapfile -t lines < <(jq -r '.values[]? | (.breakdowns // []) as $b
		| ($b | map(select(.dimension == "FunnelStep"))[0] // $b[0] // {}) as $s
		| [($s.value // "" | tostring), ($s.displayValue // "" | tostring),
			((.dataPoints // [])[0].value // 0 | tostring)] | join("|")' <<<"$result" | sort -t'|' -k1,1n)
	if [ "${#lines[@]}" = 0 ]; then
		say "No steps of $funnel logged in this window."
		say ""
		return
	fi
	say "| Step | Name | Sessions | Of step 1 | Lost since the step before |"
	say "|---:|---|---:|---:|---:|"
	for line in "${lines[@]}"; do
		IFS='|' read -r step label users <<<"$line"
		users=${users%.*}
		[ "$first" -gt 0 ] || first=$users
		share=$(awk -v a="$users" -v b="$first" 'BEGIN { if (b > 0) printf "%d%%", a * 100 / b; else print "-" }')
		lost=$(awk -v a="$users" -v b="$previous" 'BEGIN { if (b > 0 && b >= a) printf "%d (%d%%)", b - a, (b - a) * 100 / b; else print "-" }')
		say "| $step | ${label:-} | $users | $share | $lost |"
		previous=$users
	done
	say ""
}

say "### Funnels: sessions per step"
say ""
say "_An onboarding funnel has one session per player, so it counts players. Any other funnel counts runs._"
say ""
if values FunnelUserTotalCount FunnelName; then
	mapfile -t funnels < <(printf '%s\n' "$result" | sed '/^$/d' | awk '{ print (tolower($0) ~ /onboarding/ ? 0 : 1) "\t" $0 }' \
		| sort -t$'\t' -k1,1n -k2,2 | cut -f2-)
	if [ -n "$FUNNEL" ]; then
		funnels=("$FUNNEL")
	elif [ "${#funnels[@]}" = 0 ]; then
		say "No funnel steps logged in this window."
		say ""
	fi
	for funnel in "${funnels[@]}"; do
		funnelTable "$funnel"
	done
else
	failed
fi

# 2. Players, sessions and day 1 retention per day.
say "### Players and sessions per day"
say ""
declare -A newUsers=() returning=() session=() d1=()
days=()
for ((i = DAYS; i >= 1; i--)); do
	days+=("$(date -u -d "$i days ago" +%Y-%m-%d)")
done
if query DailyActiveUsers OneDay IsNewUser; then
	while IFS=$'\t' read -r isNew points; do
		for point in $points; do # time=value pairs, split on the tabs
			if [[ ${isNew,,} == true || ${isNew,,} == new* ]]; then
				newUsers[${point%%=*}]=${point#*=}
			else
				returning[${point%%=*}]=${point#*=}
			fi
		done
	done < <(rows)
else
	failed
fi
if query AverageSessionLengthMinutes OneDay; then
	for point in $(rows); do
		session[${point%%=*}]=$(awk -v v="${point#*=}" 'BEGIN { printf "%.1f", v }')
	done
else
	failed
fi
if query ForwardD1Retention OneDay; then
	for point in $(rows); do
		d1[${point%%=*}]=$(awk -v v="${point#*=}" 'BEGIN { if (v <= 1) v *= 100; printf "%.0f%%", v }')
	done
else
	failed
fi
say "| Day | New players | Returning | Avg session (min) | Day 1 retention |"
say "|---|---:|---:|---:|---:|"
for day in "${days[@]}"; do
	say "| $day | ${newUsers[$day]:--} | ${returning[$day]:--} | ${session[$day]:--} | ${d1[$day]:--} |"
done
say ""

# 2b. The six Creator Hub benchmark items: average playtime,
# day 1 and day 7 retention, payer conversion, revenue per paying user and qualified play-through. Day 1 is in the
# table above. The Query API answers ForwardD7Retention, PayingUsers, AverageRevenuePerPayingUser (Robux after
# Roblox's share) and AveragePlayTimeMinutesPerDAU. It has no PayerConversionRate, QualifiedPlayThroughRate or Revenue
# metric, so payer conversion is worked out here as paying users over the day's players, and qualified play-through
# and the genre 50th and 90th percentile lines stay Creator Hub only.
say "### Benchmark items per day"
say ""
declare -A playtime=() d7=() payers=() arppu=()
if query AveragePlayTimeMinutesPerDAU OneDay; then
	for point in $(rows); do
		playtime[${point%%=*}]=$(awk -v v="${point#*=}" 'BEGIN { printf "%.1f", v }')
	done
else
	failed
fi
if query ForwardD7Retention OneDay; then
	for point in $(rows); do
		d7[${point%%=*}]=$(awk -v v="${point#*=}" 'BEGIN { if (v <= 1) v *= 100; printf "%.1f%%", v }')
	done
else
	failed
fi
if query PayingUsers OneDay; then
	for point in $(rows); do
		payers[${point%%=*}]=${point#*=}
	done
else
	failed
fi
if query AverageRevenuePerPayingUser OneDay; then
	for point in $(rows); do
		arppu[${point%%=*}]=${point#*=}
	done
else
	failed
fi
# Payer conversion is an estimate: paying users over new plus returning players, which is right only when those two
# add up to the day's players. Day 7 retention uses the same rule as pct(): a value of 1 or less is read as a fraction.
say "| Day | Playtime per player (min) | Day 7 retention | Paying users | Payer conversion (est.) | Robux per paying user |"
say "|---|---:|---:|---:|---:|---:|"
for day in "${days[@]}"; do
	conversion=$(awk -v p="${payers[$day]:-}" -v n="${newUsers[$day]:-0}" -v r="${returning[$day]:-0}" \
		'BEGIN { if (p != "" && n + r > 0) printf "%.2f%%", p * 100 / (n + r); else print "-" }')
	say "| $day | ${playtime[$day]:--} | ${d7[$day]:--} | ${payers[$day]:--} | $conversion | ${arppu[$day]:--} |"
done
say ""
say "_Qualified play-through and the genre 50th and 90th lines are only on Creator Hub (Overview, Acquisition)._"
say ""
say "A dash is a day Roblox sent nothing for: no players, or not filled yet."
say ""

# 3. First sessions: how long new players stayed before they left, in Roblox's buckets.
say "### How long new players' first sessions lasted"
say ""
if query TotalSessionsEndedInBucket None SessionTimeBucket; then
	# each bucket comes back as one point stamped with the window's start, so keep only its value
	say "| Session length bucket (s) | Sessions |"
	say "|---:|---:|"
	while IFS=$'\t' read -r bucket count; do
		count=${count#*=}
		say "| $bucket | ${count%.*} |"
	done < <(rows | sort -t$'\t' -k1,1n)
	say ""
else
	failed
fi

# 4. Custom events: the most logged, with how many players logged each. CustomEventName is a filter only, so each
# event is two queries of its own (times, then players).
say "### Custom events"
say ""
if values CustomEventCount CustomEventName; then
	mapfile -t events < <(printf '%s\n' "$result" | sed '/^$/d')
	eventRows=()
	eventError=
	for event in "${events[@]}"; do
		times='?'
		players='?'
		if query CustomEventCount None "" "$(only CustomEventName "$event")"; then
			times=$(total)
		else
			eventError=${eventError:-$result}
		fi
		if query CustomEventCountUser None "" "$(only CustomEventName "$event")"; then
			players=$(total)
		else
			eventError=${eventError:-$result}
		fi
		eventRows+=("$event|$times|$players")
	done
	if [ "${#events[@]}" = 0 ]; then
		say "No custom events logged in this window."
		say ""
	else
		say "| Event | Times | Players |"
		say "|---|---:|---:|"
		while IFS='|' read -r event times players; do
			say "| $event | $times | $players |"
		done < <(printf '%s\n' "${eventRows[@]}" | sort -t'|' -k2,2nr)
		say ""
		if [ -n "$eventError" ]; then
			say "A ? is a query Roblox refused. The first refusal:"
			say ""
			result=$eventError
			failed
		fi
	fi
else
	failed
fi

# 5. Audience. Players are summed over the window's days, so one player on three days counts three times
# (player-days); retention and session length are the average of the days Roblox filled. Every breakdown is one
# dimension at a time (plus IsNewUser), never two crossed, so no cell gets smaller than the report needs.
say "### Audience"
say ""
say "Players are player-days: each day's players added up over the window. Day 1 retention and session length are"
say "the average of the days Roblox filled. Roblox sends only the top values of a breakdown."
say "Those averages are not weighted by players: a day with one player counts as much as a day with a hundred, so"
say "check the per-day table before acting on a split."
say ""
pct() { awk -v v="$1" 'BEGIN { if (v == "") { print "-"; exit } if (v <= 1) v *= 100; printf "%.0f%%", v }'; }
# byNew dim: $result's rows as "value<TAB>new<TAB>returning", the biggest first (DailyActiveUsers by dim,IsNewUser)
byNew() {
	jq -r --arg d "$1" '[.values[]? | (.breakdowns // []) as $b
		| {k: (($b | map(select(.dimension == $d))[0] // $b[0] // {}) | (.displayValue // .value // "?") | tostring),
			n: (($b | map(select(.dimension == "IsNewUser"))[0] // $b[1] // {}) | (.value // "") | tostring
				| ascii_downcase | test("^(true|new)")),
			v: ([(.dataPoints // [])[] | .value // 0] | add // 0)}]
		| group_by(.k) | map({k: .[0].k, new: (map(select(.n)) | map(.v) | add // 0),
			ret: (map(select(.n | not)) | map(.v) | add // 0)})
		| sort_by(-(.new + .ret)) | .[] | [.k, (.new | floor), (.ret | floor)] | @tsv' <<<"$result"
}
# mean dim: $result's rows as "value<TAB>average of its data points", for a metric broken down by dim
mean() {
	jq -r --arg d "$1" '.values[]? | (.breakdowns // []) as $b
		| [(($b | map(select(.dimension == $d))[0] // $b[0] // {}) | (.displayValue // .value // "?") | tostring),
			([(.dataPoints // [])[] | .value | select(. != null)] | if length > 0 then add / length else "" end
				| tostring)] | @tsv' <<<"$result"
}
for dim in Platform Country AgeGroupV2 Gender; do
	say "#### By $dim"
	say ""
	declare -A dayOne=() minutes=()
	order=()
	if query ForwardD1Retention OneDay "$dim"; then
		while IFS=$'\t' read -r key value; do
			dayOne[$key]=$value
		done < <(mean "$dim")
	else
		failed
	fi
	if [ "$dim" = Platform ] || [ "$dim" = Gender ]; then
		if query AverageSessionLengthMinutes OneDay "$dim"; then
			while IFS=$'\t' read -r key value; do
				minutes[$key]=$value
			done < <(mean "$dim")
		else
			failed
		fi
	fi
	if ! query DailyActiveUsers OneDay "$dim,IsNewUser"; then
		failed
		unset dayOne minutes
		continue
	fi
	mapfile -t order < <(byNew "$dim")
	if [ "${#order[@]}" = 0 ]; then
		say "No players by $dim in this window."
		say ""
		unset dayOne minutes
		continue
	fi
	if [ "$dim" = Platform ] || [ "$dim" = Gender ]; then
		say "| $dim | New players | Returning | Day 1 retention | Avg session (min) |"
		say "|---|---:|---:|---:|---:|"
	else
		say "| $dim | New players | Returning | Day 1 retention |"
		say "|---|---:|---:|---:|"
	fi
	for line in "${order[@]}"; do
		IFS=$'\t' read -r key fresh back <<<"$line"
		row="| ${key//|/\\|} | $fresh | $back | $(pct "${dayOne[$key]:-}") |"
		if [ "$dim" = Platform ] || [ "$dim" = Gender ]; then
			value=${minutes[$key]:-}
			row="$row $( [ -n "$value" ] && awk -v v="$value" 'BEGIN { printf "%.1f", v }' || printf -- -) |"
		fi
		say "$row"
	done
	say ""
	unset dayOne minutes
done

cat "$out"
echo "== raw (request, then answer, one query per line)"
cat "$raw"
[ -z "${GITHUB_STEP_SUMMARY:-}" ] || cat "$out" >>"$GITHUB_STEP_SUMMARY"
