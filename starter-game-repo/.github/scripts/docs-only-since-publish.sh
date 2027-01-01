#!/usr/bin/env bash
# Exits 0 (skip) when every file that changed between the last dev publish and the tip of main is a document
# (.github/scripts/docs-paths.sh), so the automatic dev publish has nothing new to build. Exits 1 (publish) in every
# other case, also whenever it cannot tell: no record of the last dev publish, GitHub not answering, main not ahead
# of it, or too many files to list. A mistake can only cost a publish, never skip one.
#
# Used by publish.yml's hold job, for automatic runs only; a run by hand always publishes. The last dev publish is the
# newest run artifact named dev-publish-<full sha> (kept by publish.yml).
# Needs GH_TOKEN with actions: read and contents: read.
set -uo pipefail
cd "$(dirname "$0")"
# shellcheck source=docs-paths.sh
source ./docs-paths.sh

REPO=${GITHUB_REPOSITORY:-<owner>/<game-repo>}
publish() {
	echo "Publish: $1"
	exit 1
}

tip=$(gh api "repos/$REPO/commits/main" --jq .sha 2>/dev/null) || publish "the tip of main could not be read."
[[ $tip =~ ^[0-9a-f]{40}$ ]] || publish "the tip of main could not be read."

found=""
for page in 1 2 3 4 5; do
	lines=$(gh api "repos/$REPO/actions/artifacts?per_page=100&page=$page" --jq \
		'.artifacts[] | select(.expired | not) | select(.name | test("^dev-publish-[0-9a-f]{40}$")) | "\(.created_at) \(.name)"' 2>/dev/null) || break
	found+="$lines"$'\n'
	[ -n "$lines" ] && break
done
last=$(printf '%s' "$found" | grep -v '^$' | sort | tail -n 1 | sed -E 's/.* dev-publish-//')
[[ $last =~ ^[0-9a-f]{40}$ ]] || publish "no record of the last dev publish."

if [ "$last" = "$tip" ]; then
	echo "Skip: the tip of main (${tip:0:7}) is the last dev publish."
	exit 0
fi

compare=$(gh api "repos/$REPO/compare/$last...$tip" 2>/dev/null) || publish "GitHub did not compare ${last:0:7} to ${tip:0:7}."
[ "$(jq -r .status <<<"$compare")" = ahead ] || publish "main (${tip:0:7}) is not simply ahead of the last dev publish (${last:0:7})."
# The compare answer lists at most 300 files; with that many, assume the game changed.
count=$(jq -r '.files | length' <<<"$compare")
[ "$count" -lt 300 ] || publish "$count or more files changed."
names=$(jq -r '.files[] | .filename, (.previous_filename // empty)' <<<"$compare")
if docs_only <<<"$names"; then
	echo "Skip: only documents changed since the last dev publish (${last:0:7} to ${tip:0:7}, $count files)."
	exit 0
fi
publish "game files changed since the last dev publish (${last:0:7} to ${tip:0:7})."
