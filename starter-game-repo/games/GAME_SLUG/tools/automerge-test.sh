#!/usr/bin/env bash
# Tests for .github/scripts/automerge.sh, above all its upload gate rule, and the issues it closes after a merge.
#
# The upload gate rule merges a pull request with nobody pressing anything, so a hole in it could let a change
# through unseen. This script runs automerge.sh against a pretend `gh` (no network, no token) with one pull request
# per case, and checks it merges only the cases it should: a pull request that only adds good lines to
# .github/upload-allow.txt, from this repo's own branch, with green checks. Run by check.yml and by prepush.sh.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
SCRIPT="$ROOT/.github/scripts/automerge.sh"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
M="$WORK/m"
mkdir -p "$WORK/bin"

# The pretend gh: it answers each call automerge.sh makes from the case's files and notes a merge in calls.log.
cat >"$WORK/bin/gh" <<'GH'
#!/usr/bin/env bash
args="$*"
echo "gh $args" >>"$MOCK/calls.log"
case "$args" in
"pr view "*) cat "$MOCK/pr.json" ;;
"pr list "*) echo 7 ;;
"api repos/o/r/pulls/7/files"*) cat "$MOCK/files.json" ;;
"api repos/o/r/contents/.github/upload-allow.txt?ref=main"*) cat "$MOCK/allow-main.txt" ;;
"api repos/o/r/contents/.github/upload-allow.txt?ref=abc"*) cat "$MOCK/allow-head.txt" ;;
"api repos/o/r/contents/.github/upload-blocked.txt?ref=main"*) cat "$MOCK/blocked.txt" ;;
"api repos/o/r/commits/abc/check-runs"*) cat "$MOCK/runs.json" ;;
"api -X PUT repos/o/r/pulls/7/merge"*) echo MERGED >>"$MOCK/calls.log" ;;
"api repos/o/r/issues/7/comments"* | "api -X DELETE"* | "workflow run"*) : ;;
"api -X PATCH repos/o/r/issues/"*)
	n=${args#api -X PATCH repos/o/r/issues/}
	echo "CLOSED ${n%% *}" >>"$MOCK/calls.log"
	;;
"api repos/o/r/issues/"*)
	# One issue as GitHub gives it; a number the case has no file for is a 404.
	n=${args#api repos/o/r/issues/}
	cat "$MOCK/issue-${n%% *}.json" 2>/dev/null || exit 1
	;;
*)
	echo "automerge-test: a gh call the test does not know: gh $args" >&2
	exit 9
	;;
esac
GH
chmod +x "$WORK/bin/gh"

A=$(printf '1%.0s' {1..64})
B=$(printf '2%.0s' {1..64})
X=$(printf '9%.0s' {1..64})

# A fresh good upload gate pull request: one line added to the allow list, green checks, no label.
fresh() {
	rm -rf "$M"
	mkdir "$M"
	echo '{"state":"OPEN","isDraft":false,"baseRefName":"main","headRefName":"claude/qa-thread","headRefOid":"abc","mergeable":"MERGEABLE","labels":[],"author":{"login":"o"},"isCrossRepository":false,"title":"Upload gate: two pictures from PR 5"}' >"$M/pr.json"
	echo '[{"filename":".github/upload-allow.txt","status":"modified","deletions":0}]' >"$M/files.json"
	printf '# head\n%s  assets/a/one.png\n' "$A" >"$M/allow-main.txt"
	printf '# head\n%s  assets/a/one.png\n%s  assets/a/two.png\n' "$A" "$B" >"$M/allow-head.txt"
	printf '# blocked\n%s  bad.png (removed)\n' "$X" >"$M/blocked.txt"
	{
		echo '{"name":"Rojo sourcemap, luau-lsp, Selene, StyLua","status":"completed","conclusion":"success","started_at":"1"}'
		echo '{"name":"Unit tests, strict types, UI gate","status":"completed","conclusion":"success","started_at":"1"}'
	} >"$M/runs.json"
}

wrong=0
tried=0
# expect <yes|no> <name>: runs automerge.sh on the case in $M and checks whether it merged (and never publishes
# for an upload gate merge: the allow list is not part of the game).
expect() {
	local want=$1 name=$2 got=no out
	tried=$((tried + 1))
	out=$(MOCK="$M" PATH="$WORK/bin:$PATH" GITHUB_REPOSITORY=o/r GITHUB_REPOSITORY_OWNER=o HEAD_BRANCH=gate \
		GH_TOKEN=x DOCS_AUTOMERGE="${DOCS_AUTOMERGE:-}" UPLOAD_GATE_AUTOMERGE="${GATE_VAR:-}" UPLOAD_GATE_PREFIX="${GATE_PREFIX-claude/}" \
		AUTO_PUBLISH=true bash "$SCRIPT" 2>&1) || {
		echo "automerge-test: \"$name\" ended with an error: $out" >&2
		wrong=$((wrong + 1))
		return 0
	}
	if grep -q '^MERGED' "$M/calls.log"; then got=yes; fi
	if [ "$got" != "$want" ]; then
		echo "automerge-test: \"$name\" merged=$got, wanted $want. Output: $out" >&2
		wrong=$((wrong + 1))
	fi
	if [ "${LABELED:-}" != yes ] && grep -q 'workflow run publish' "$M/calls.log"; then
		echo "automerge-test: \"$name\" started a publish for an upload gate merge" >&2
		wrong=$((wrong + 1))
	fi
	# PUBLISH=yes|no: whether a merge with the label should start the dev publish (a documents-only one does not)
	if [ -n "${PUBLISH:-}" ]; then
		local published=no
		if grep -q 'workflow run publish' "$M/calls.log"; then published=yes; fi
		if [ "$published" != "$PUBLISH" ]; then
			echo "automerge-test: \"$name\" published=$published, wanted $PUBLISH" >&2
			wrong=$((wrong + 1))
		fi
	fi
}

fresh
expect yes "a good upload gate pull request"
fresh
GATE_VAR=false expect no "the repo variable turns the rule off"
fresh
sed -i 's/"isCrossRepository":false/"isCrossRepository":true/' "$M/pr.json"
expect no "from a fork"
fresh
sed -i 's/"login":"o"/"login":"someone-else"/' "$M/pr.json"
expect no "opened by another account"
fresh
sed -i 's#"headRefName":"claude/qa-thread"#"headRefName":"gameplay/1234-fix"#' "$M/pr.json"
expect no "from a branch that is not a Claude session branch"
fresh
sed -i 's#"headRefName":"claude/qa-thread"#"headRefName":"claude/project-thread-new"#' "$M/pr.json"
expect yes "from the next day's Review-QA branch"
fresh
sed -i 's/"title":"Upload gate: two pictures from PR 5"/"title":"Add two pictures"/' "$M/pr.json"
expect no "a title that does not start with Upload gate:"
fresh
sed -i 's/"title":"Upload gate: two pictures from PR 5"/"title":"Fix: Upload gate: x"/' "$M/pr.json"
expect no "Upload gate: not at the start of the title"
fresh
GATE_PREFIX="" expect no "no branch prefix set"
fresh
echo '[{"filename":".github/upload-allow.txt","status":"modified","deletions":0},{"filename":"x.luau","status":"modified","deletions":0}]' >"$M/files.json"
expect no "a second file changed"
fresh
echo '[{"filename":".github/upload-allow.txt","status":"modified","deletions":1}]' >"$M/files.json"
expect no "a line removed or changed"
fresh
echo '[{"filename":".github/workflows/x.yml","status":"added","deletions":0}]' >"$M/files.json"
expect no "another file than the allow list"
fresh
echo '[{"filename":".github/upload-allow.txt","status":"renamed","deletions":0}]' >"$M/files.json"
expect no "the allow list renamed"
fresh
printf 'not a line of the list\n' >>"$M/allow-head.txt"
expect no "a line that is not sha256 and a path"
fresh
printf '%s  assets/../.github/x.png\n' "$B" >>"$M/allow-head.txt"
expect no "a path that climbs out of assets"
fresh
printf '%s  games/x.png\n' "$B" >>"$M/allow-head.txt"
expect no "a path outside assets"
fresh
printf '%s  assets/a/bad.png\n' "$X" >>"$M/allow-head.txt"
expect no "a sha256 on the block list"
fresh
cp "$M/allow-main.txt" "$M/allow-head.txt"
expect no "nothing added"
fresh
sed -i 's/"labels":\[\]/"labels":[{"name":"on-hold"}]/' "$M/pr.json"
expect no "labeled on-hold"
fresh
sed -i 's/"isDraft":false/"isDraft":true/' "$M/pr.json"
expect no "a draft"
fresh
sed -i 's/"baseRefName":"main"/"baseRefName":"other"/' "$M/pr.json"
expect no "not based on main"
fresh
sed -i '2s/"conclusion":"success"/"conclusion":"failure"/' "$M/runs.json"
expect no "a required check failed"
fresh
sed -i '2d' "$M/runs.json"
expect no "a required check has not run"
fresh
sed -i 's/MERGEABLE/CONFLICTING/' "$M/pr.json"
expect no "a conflict with main"
fresh
sed -i 's/"state":"OPEN"/"state":"MERGED"/' "$M/pr.json"
expect no "already merged"
# The label path is as before: any reviewed pull request with the label and green checks merges and publishes.
fresh
sed -i 's/"labels":\[\]/"labels":[{"name":"automerge"}]/' "$M/pr.json"
echo '[{"filename":"x.luau","status":"modified","deletions":3}]' >"$M/files.json"
LABELED=yes PUBLISH=yes expect yes "the automerge label on any pull request"
# Documents only (.github/scripts/docs-paths.sh): merges, but starts no dev publish.
fresh
sed -i 's/"labels":\[\]/"labels":[{"name":"automerge"}]/' "$M/pr.json"
echo '[{"filename":"library/areas/ui/CONTEXT.md","status":"modified","deletions":1},{"filename":"docs/a.md","status":"added","deletions":0},{"filename":"AGENTS.md","status":"modified","deletions":2},{"filename":".claude/skills/x/SKILL.md","status":"modified","deletions":0}]' >"$M/files.json"
LABELED=yes PUBLISH=no expect yes "a documents-only pull request with the label"
fresh
sed -i 's/"labels":\[\]/"labels":[{"name":"automerge"}]/' "$M/pr.json"
echo '[{"filename":"library/areas/ui/CONTEXT.md","status":"modified","deletions":1},{"filename":".github/workflows/check.yml","status":"modified","deletions":0}]' >"$M/files.json"
LABELED=yes PUBLISH=yes expect yes "documents plus one file outside them"
fresh
sed -i 's/"labels":\[\]/"labels":[{"name":"automerge"}]/' "$M/pr.json"
echo '[{"filename":"games/GAME_SLUG/src/x.luau","status":"renamed","previous_filename":"docs/x.luau","deletions":0}]' >"$M/files.json"
LABELED=yes PUBLISH=yes expect yes "a file renamed out of docs into the game"
fresh
echo '[{"filename":"x.luau","status":"modified","deletions":3}]' >"$M/files.json"
expect no "no label and not an upload gate pull request"
# The quick documents path: plain documents from a Claude branch merge with no label and start no publish.
docs() {
	fresh
	sed -i 's/"title":"Upload gate: two pictures from PR 5"/"title":"Docs: fix a link"/' "$M/pr.json"
	printf '%s' "$1" >"$M/files.json"
}
docs '[{"filename":"library/areas/ui/CONTEXT.md"},{"filename":"docs/a.md"},{"filename":".claude/skills/ui-review/SKILL.md"},{"filename":"README.md"}]'
PUBLISH=no expect yes "plain documents with no label"
docs '[{"filename":"library/areas/ui/CONTEXT.md"}]'
DOCS_AUTOMERGE=false PUBLISH=no expect no "plain documents with DOCS_AUTOMERGE false"
for f in library/_tools/links.py library/_tools/media.sh docs/x.json library/areas/gameplay/tool.py CLAUDE.md AGENTS.md CHOICES.md .claude/settings.json .claude/hooks/hard-rules.sh .claude/agents/x.md .claude/skills/x/run.sh .github/workflows/check.yml games/GAME_SLUG/src/x.luau docs/growth/store-page.md docs/design/GAME_SLUG/prices.md library/areas/growth/odds-table.md docs/growth/go-live-checklist.md library/_shared/owner.md; do
	docs '[{"filename":"docs/a.md"},{"filename":"'"$f"'"}]'
	expect no "documents plus $f"
done
docs '[{"filename":"docs/a.md","previous_filename":"games/GAME_SLUG/src/a.luau"}]'
expect no "a game file renamed into docs"
docs '[{"filename":"docs/a.md"}]'
sed -i 's#"headRefName":"claude/qa-thread"#"headRefName":"gameplay/1-x"#' "$M/pr.json"
expect no "documents from a branch that is not a Claude branch"
docs '[{"filename":"docs/a.md"}]'
sed -i 's/"login":"o"/"login":"someone-else"/' "$M/pr.json"
expect no "documents opened by another account"
docs '[{"filename":"docs/a.md"}]'
sed -i 's/"isCrossRepository":false/"isCrossRepository":true/' "$M/pr.json"
expect no "documents from a fork"
docs '[{"filename":"docs/a.md"}]'
sed -i 's/"isDraft":false/"isDraft":true/' "$M/pr.json"
expect no "documents in a draft"
docs '[{"filename":"docs/a.md"}]'
sed -i '2s/"conclusion":"success"/"conclusion":"failure"/' "$M/runs.json"
expect no "documents with a failed check"

# Issues the pull request names. GitHub closes a "Closes #N" issue as the account that merged, and the
# workflow's account may close only its own issues, so the script closes them after its own merge.
# named <text>: a plain documents pull request with that text, and issues 12 to 15 open.
named() {
	docs '[{"filename":"docs/a.md"}]'
	jq --arg b "$1" '.body = $b' "$M/pr.json" >"$M/pr.new" && mv "$M/pr.new" "$M/pr.json"
	for n in 12 13 14 15; do echo '{"number":'"$n"',"state":"open"}' >"$M/issue-$n.json"; done
}
# closed <numbers, comma separated, or none> <name>: after expect, which issues the script closed.
closed() {
	local want=$1 name=$2 got
	tried=$((tried + 1))
	got=$(grep -oE '^CLOSED [0-9]+' "$M/calls.log" | cut -d' ' -f2 | paste -sd, - || true)
	if [ "${got:-none}" != "$want" ]; then
		echo "automerge-test: \"$name\" closed ${got:-none}, wanted $want" >&2
		wrong=$((wrong + 1))
	fi
}
named 'Closes #12

Also fixes #13, and see #14 for the rest. Resolves: #15'
expect yes "a documents pull request that names issues"
closed 12,13,15 "closes each issue named with a closing word, not one only mentioned"
named 'CLOSES #12 and closed #12 again'
expect yes "a closing word in capitals, one issue named twice"
closed 12 "closes an issue once, whatever the case of the word"
named 'This discloses #12, has the prefix #13 and is about issue #14.'
expect yes "numbers after words that only hold a closing word"
closed none "leaves alone a number after discloses or prefix"
named 'Closes #12'
echo '{"number":12,"state":"closed"}' >"$M/issue-12.json"
expect yes "the named issue is already closed"
closed none "does not close a closed issue again"
named 'Closes #12'
echo '{"number":12,"state":"open","pull_request":{"url":"x"}}' >"$M/issue-12.json"
expect yes "the named number is a pull request"
closed none "never closes a pull request"
named 'Closes #99 and closes #13'
expect yes "a named issue that cannot be read"
closed 13 "skips an issue it cannot read and closes the next"
named 'Closes #12'
sed -i '2s/"conclusion":"success"/"conclusion":"failure"/' "$M/runs.json"
expect no "names an issue but a check failed"
closed none "closes nothing when it did not merge"
fresh
jq '.body = "Closes #12"' "$M/pr.json" >"$M/pr.new" && mv "$M/pr.new" "$M/pr.json"
echo '{"number":12,"state":"open"}' >"$M/issue-12.json"
expect yes "an upload gate pull request that names an issue"
closed 12 "an upload gate merge closes its issue too"
fresh
sed -i 's/"labels":\[\]/"labels":[{"name":"automerge"}]/' "$M/pr.json"
jq '.body = "Fixes #12"' "$M/pr.json" >"$M/pr.new" && mv "$M/pr.new" "$M/pr.json"
echo '[{"filename":"x.luau","status":"modified","deletions":3}]' >"$M/files.json"
echo '{"number":12,"state":"open"}' >"$M/issue-12.json"
LABELED=yes PUBLISH=yes expect yes "a labeled pull request that names an issue"
closed 12 "a merge by the label closes its issue too"

if [ "$wrong" != 0 ]; then
	echo "automerge-test: $wrong of $tried cases came out wrong" >&2
	exit 1
fi
echo "automerge-test: $tried cases, all as expected"
