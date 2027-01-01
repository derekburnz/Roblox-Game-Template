#!/usr/bin/env bash
# One automerge step for one pull request (called by .github/workflows/automerge.yml).
#
# It merges, with a merge commit, only when all of these hold:
#   - the pull request is open, not a draft, based on main, labeled `automerge` and not labeled `on-hold`;
#   - every required check below passed on its newest commit (the commit is pinned in the merge call, so a push
#     that lands meanwhile makes GitHub refuse and that push's own checks come back here).
# A conflict with main, or GitHub refusing the merge, drops the label with a comment so the owning thread finishes
# by hand. Checks still running or failed: nothing happens; the next finished check run comes back here.
#
# Upload gate: a pull request with no `automerge` label merges the same way,
# with nobody pressing anything, when it is an upload gate pull request. That means all of these hold:
#   - it comes from a branch of this repo (never a fork) and was opened by the repo's owner account;
#   - its branch starts with UPLOAD_GATE_PREFIX (a Claude session branch, "claude/") and its title starts with
#     "Upload gate:", the title only Review-QA uses, the thread that looks at every picture before it adds a line.
#     A prefix and not one exact branch name, because Review-QA is replaced daily with a new branch each time. A
#     branch name never proves which thread wrote it anyway: every thread pushes as the owner's account;
#   - it changes one file only, .github/upload-allow.txt, and only adds lines to it (no line is removed or changed);
#   - every line of that file at its newest commit is a comment or "sha256, two spaces, a path under assets/";
#   - no added sha256 is on .github/upload-blocked.txt as main has it.
# It still waits for the required checks, and `on-hold` or a draft still stops it. The merge leaves a comment that
# says why it merged. The repo variable UPLOAD_GATE_AUTOMERGE set to "false" turns this off. What it means: a
# picture can then be uploaded with no last look from the owner, only Review-QA's look and the checks.
# Quick documents path (documents must not wait in the Review-QA queue): a
# pull request with no label also merges once the checks pass when all of these hold:
#   - it comes from a branch of this repo, opened by the owner's account, whose name starts with UPLOAD_GATE_PREFIX;
#   - every file it changes (old names of renamed files too) is a plain document: a .md file under docs/ or
#     library/, a skill's .md file under .claude/skills/, or README.md (QUICK_RE below). Scripts and data files there
#     (library/_tools/links.py runs in every prepush) still go to Review-QA. CLAUDE.md, AGENTS.md, .claude
#     settings, hooks and agents, .github and everything in the game still go to Review-QA;
#   - no path names a store page, price, odds, money or the go-live list, and none is library/_shared/owner.md,
#     which holds the owner's standing words (QUICK_SKIP_RE): those stay with Review-QA.
# Draft and `on-hold` still stop it, a merge leaves a comment, and it starts no publish. The repo variable
# DOCS_AUTOMERGE set to "false" turns it off.
#
# A merge made with the workflow token starts no push workflows, so after merging this starts check.yml on main
# and, when the repo variable AUTO_PUBLISH is "true", publish.yml.
#
# It also closes the issues the pull request names ("Closes #N"): GitHub closes them as the account that merged,
# and the workflow's account may close only issues it opened itself, so every other issue stayed open after a
# merge made here until a thread closed it by hand.
#
# Needs GH_TOKEN and GITHUB_REPOSITORY, plus PR_NUMBER (label event) or HEAD_BRANCH (a finished check run).
set -euo pipefail

REPO=${GITHUB_REPOSITORY:?}
LABEL=automerge
# The job names of check.yml, which main's ruleset requires (docs/setup-guide.md step 9).
REQUIRED=("Rojo sourcemap, luau-lsp, Selene, StyLua" "Unit tests, strict types, UI gate")

PR=${PR_NUMBER:-}
if [ -z "$PR" ]; then
	PR=$(gh pr list --repo "$REPO" --head "${HEAD_BRANCH:?}" --state open --json number --jq '.[0].number // empty')
	if [ -z "$PR" ]; then
		echo "No open pull request for branch $HEAD_BRANCH."
		exit 0
	fi
fi

pr=$(gh pr view "$PR" --repo "$REPO" --json state,isDraft,baseRefName,headRefName,headRefOid,mergeable,labels,author,isCrossRepository,title,body)
has_label() { jq -e --arg l "$1" 'any(.labels[]; .name == $l)' <<<"$pr" >/dev/null; }

ALLOW=.github/upload-allow.txt
BLOCKED=.github/upload-blocked.txt
# One file of the repo at a commit or branch, as text. Fails when the file is not there.
file_at() { gh api "repos/$REPO/contents/$1?ref=$2" -H "Accept: application/vnd.github.raw"; }

# Every file name the pull request changes, old names of renamed files too, one a line. Fails past 3000 files.
pr_names() {
	local names="" page out
	for page in $(seq 1 30); do
		out=$(gh api "repos/$REPO/pulls/$PR/files?per_page=100&page=$page") || return 1
		names+=$(jq -r '.[] | .filename, (.previous_filename // empty)' <<<"$out")$'\n'
		[ "$(jq -r length <<<"$out")" = 100 ] || break
		[ "$page" != 30 ] || return 1
	done
	printf '%s' "$names"
}

QUICK_RE='^((docs|library)/.+\.md|\.claude/skills/[^/]+/[^/]+\.md|\.claude/skills/THIRD_PARTY\.md|README\.md)$'
QUICK_SKIP_RE='store|price|odds|money|monetiz|robux|go-live|^library/_shared/owner\.md$'
# True when this pull request may take the quick documents path (the rules are at the top of this file).
docs_quick() {
	no() {
		echo "Not a quick documents pull request: $1"
		return 1
	}
	[ "${DOCS_AUTOMERGE:-}" != false ] || no "the repo variable DOCS_AUTOMERGE is false." || return 1
	[ "$(jq -r .isCrossRepository <<<"$pr")" = false ] || no "it comes from a fork." || return 1
	[ "$(jq -r .author.login <<<"$pr")" = "${GITHUB_REPOSITORY_OWNER:?}" ] ||
		no "it was not opened by $GITHUB_REPOSITORY_OWNER." || return 1
	[ -n "${UPLOAD_GATE_PREFIX:-}" ] || no "no branch prefix is set (UPLOAD_GATE_PREFIX)." || return 1
	[[ "$(jq -r .headRefName <<<"$pr")" == "$UPLOAD_GATE_PREFIX"* ]] ||
		no "its branch does not start with $UPLOAD_GATE_PREFIX." || return 1
	local names
	names=$(pr_names | grep -v '^$') || no "its file list could not be read." || return 1
	[ -n "$names" ] || no "it changes no file." || return 1
	if grep -qvE "$QUICK_RE" <<<"$names"; then
		no "it changes a file outside the plain documents ($(grep -vE "$QUICK_RE" <<<"$names" | head -1))." || return 1
	fi
	if grep -qiE "$QUICK_SKIP_RE" <<<"$names"; then
		no "a path names a store page, price, odds, the go-live list or the owner page ($(grep -iE "$QUICK_SKIP_RE" <<<"$names" | head -1))." || return 1
	fi
	return 0
}

# True when this pull request is an upload gate pull request (the rules are at the top of this file). Every `no`
# says which rule failed, so the job log shows why a pull request was left alone.
upload_gate() {
	no() {
		echo "Not an upload gate pull request: $1"
		return 1
	}
	[ "${UPLOAD_GATE_AUTOMERGE:-}" != false ] || no "the repo variable UPLOAD_GATE_AUTOMERGE is false." || return 1
	[ "$(jq -r .isCrossRepository <<<"$pr")" = false ] || no "it comes from a fork." || return 1
	[ "$(jq -r .author.login <<<"$pr")" = "${GITHUB_REPOSITORY_OWNER:?}" ] ||
		no "it was not opened by $GITHUB_REPOSITORY_OWNER." || return 1
	[ -n "${UPLOAD_GATE_PREFIX:-}" ] || no "no upload gate branch prefix is set (UPLOAD_GATE_PREFIX)." || return 1
	[[ "$(jq -r .headRefName <<<"$pr")" == "$UPLOAD_GATE_PREFIX"* ]] ||
		no "its branch does not start with $UPLOAD_GATE_PREFIX." || return 1
	[[ "$(jq -r .title <<<"$pr")" == "Upload gate:"* ]] || no "its title does not start with \"Upload gate:\"." || return 1

	local files
	files=$(gh api "repos/$REPO/pulls/$PR/files?per_page=100")
	[ "$(jq -r 'length' <<<"$files")" = 1 ] || no "it changes more than one file." || return 1
	[ "$(jq -r '.[0] | "\(.filename) \(.status) \(.deletions)"' <<<"$files")" = "$ALLOW modified 0" ] ||
		no "its one file is not $ALLOW with lines only added." || return 1

	local head_sha new old added
	head_sha=$(jq -r .headRefOid <<<"$pr")
	new=$(file_at "$ALLOW" "$head_sha") || no "$ALLOW could not be read at $head_sha." || return 1
	old=$(file_at "$ALLOW" main) || no "$ALLOW could not be read on main." || return 1
	if grep -vE '^(#.*|[0-9a-f]{64}  assets/[A-Za-z0-9_./-]+|)$' <<<"$new" | grep -q .; then
		no "a line of $ALLOW is not a comment or \"sha256  assets/...\"." || return 1
	fi
	if grep -q '\.\./' <<<"$new"; then
		no "a path in $ALLOW climbs out of its folder." || return 1
	fi
	# Lines the pull request adds: in its copy and not in main's. Each must be a new approval, never on the block list.
	added=$(grep -vxFf <(printf '%s\n' "$old") <<<"$new" | grep -oE '^[0-9a-f]{64}' || true)
	[ -n "$added" ] || no "it adds no line main does not have." || return 1
	local blocked
	blocked=$(file_at "$BLOCKED" main) || no "$BLOCKED could not be read on main." || return 1
	if grep -qFf <(printf '%s\n' "$added") <<<"$blocked"; then
		no "an added sha256 is on $BLOCKED." || return 1
	fi
	return 0
}

if [ "$(jq -r .state <<<"$pr")" != OPEN ]; then
	echo "PR #$PR is not open."
	exit 0
fi
GATE=false
QUICK=false
if ! has_label "$LABEL"; then
	if upload_gate; then
		GATE=true
		echo "PR #$PR is an upload gate pull request: it merges with no label once the checks pass."
	elif docs_quick; then
		QUICK=true
		echo "PR #$PR changes plain documents only: it merges with no label once the checks pass."
	else
		echo "PR #$PR has no $LABEL label."
		exit 0
	fi
fi
if has_label on-hold || [ "$(jq -r .isDraft <<<"$pr")" = true ] || [ "$(jq -r .baseRefName <<<"$pr")" != main ]; then
	echo "PR #$PR is on hold, a draft or not based on main; automerge leaves it."
	exit 0
fi

# REST calls for the label and the comment: `gh pr edit` also reads project cards, which the workflow token cannot.
drop() {
	if [ "$GATE" = true ] || [ "$QUICK" = true ]; then
		gh api "repos/$REPO/issues/$PR/comments" -f body="$1

This pull request was not merged. Fix it and push, or merge it by hand.

---
_Posted by the automerge workflow (.github/scripts/automerge.sh)_" >/dev/null || true
		echo "Left the pull request: $1"
		return 0
	fi
	gh api -X DELETE "repos/$REPO/issues/$PR/labels/$LABEL" >/dev/null || true
	gh api "repos/$REPO/issues/$PR/comments" -f body="$1

The \`$LABEL\` label is off. Put it back after fixing, and the merge goes ahead once the checks pass.

---
_Posted by the automerge workflow (.github/scripts/automerge.sh)_" >/dev/null || true
	echo "Dropped the label: $1"
}

if [ "$(jq -r .mergeable <<<"$pr")" = CONFLICTING ]; then
	drop "Automerge stopped: this branch conflicts with main. Merge main in, resolve the conflict and push."
	exit 0
fi

# True when every file the pull request changes is a document (.github/scripts/docs-paths.sh).
pr_docs_only() {
	local names
	names=$(pr_names) || return 1
	# shellcheck source=docs-paths.sh
	source "$(dirname "$0")/docs-paths.sh"
	docs_only <<<"$names"
}

# Closes every open issue the pull request's text names with one of GitHub's closing words (close, fix, resolve
# and their forms, then "#N"). A number that is only mentioned, an issue already closed and a pull request are left
# alone. Never stops the script: the merge is done, and a thread can still close an issue by hand.
close_named_issues() {
	local n kind
	for n in $(jq -r '.body // ""' <<<"$pr" |
		grep -oiE '(^|[^a-z])(close[sd]?|fix(e[sd])?|resolve[sd]?):? +#[0-9]+' | grep -oE '[0-9]+$' | sort -un); do
		kind=$(gh api "repos/$REPO/issues/$n" 2>/dev/null |
			jq -r 'if .pull_request then "pull request" else .state end' 2>/dev/null) || continue
		[ "$kind" = open ] || continue
		if gh api -X PATCH "repos/$REPO/issues/$n" -f state=closed -f state_reason=completed >/dev/null; then
			echo "Closed issue #$n, which PR #$PR names."
		else
			echo "::warning::Could not close issue #$n, which PR #$PR names; close it by hand."
		fi
	done
	return 0
}

head=$(jq -r .headRefOid <<<"$pr")
runs=$(gh api "repos/$REPO/commits/$head/check-runs?per_page=100" --paginate --jq '.check_runs[]' | jq -s .)
for name in "${REQUIRED[@]}"; do
	# the newest run of that name wins (a re-run leaves the older one in the list)
	line=$(jq -r --arg n "$name" '[.[] | select(.name == $n)] | sort_by(.started_at) | last // empty | "\(.status) \(.conclusion // "")"' <<<"$runs")
	if [ -z "$line" ]; then
		echo "No \"$name\" run on $head yet; waiting."
		exit 0
	fi
	if [ "$line" != "completed success" ]; then
		echo "\"$name\" on $head is $line; waiting for a green run."
		exit 0
	fi
done

if gh api -X PUT "repos/$REPO/pulls/$PR/merge" -f merge_method=merge -f sha="$head" >/dev/null; then
	echo "Merged PR #$PR at $head."
	close_named_issues
	gh workflow run check.yml --repo "$REPO" --ref main || true
	if [ "$GATE" = true ]; then
		gh api "repos/$REPO/issues/$PR/comments" -f body="Merged by the upload gate rule: this pull request only added lines to \`$ALLOW\`, came from a branch of this repo and its required checks passed on $head. Nobody pressed merge (the upload gate rule at the top of .github/scripts/automerge.sh).

---
_Posted by the automerge workflow (.github/scripts/automerge.sh)_" >/dev/null || true
		# The allow list is not part of the game, so there is nothing to publish.
		exit 0
	fi
	if [ "$QUICK" = true ]; then
		gh api "repos/$REPO/issues/$PR/comments" -f body="Merged by the quick documents rule: this pull request changed only plain documents (no code, settings, store, price or odds files), came from a branch of this repo and its checks passed. The repo variable \`DOCS_AUTOMERGE\` set to \`false\` turns this off.

---
_Posted by the automerge workflow (.github/scripts/automerge.sh)_" >/dev/null || true
		exit 0
	fi
	# A pull request that changed only documents (docs-paths.sh: docs/, library/, .claude/, root *.md) has nothing
	# for the game, so no publish either. Any doubt (the file list unreadable or 3000 files or more) publishes.
	if [ "${AUTO_PUBLISH:-}" = true ] && pr_docs_only; then
		echo "Only documents changed; no publish."
		exit 0
	fi
	if [ "${AUTO_PUBLISH:-}" = true ]; then
		gh workflow run publish.yml --repo "$REPO" --ref main -f version_type=Published -f new_switches=true ||
			echo "::warning::Could not start publish.yml; run it by hand."
	fi
	exit 0
fi

# The head moved while we looked (its own checks come back here), or another run merged it first.
now=$(gh pr view "$PR" --repo "$REPO" --json state,headRefOid)
if [ "$(jq -r .state <<<"$now")" != OPEN ] || [ "$(jq -r .headRefOid <<<"$now")" != "$head" ]; then
	echo "PR #$PR was merged elsewhere or its head moved; nothing to do."
	exit 0
fi
drop "Automerge stopped: GitHub refused the merge. A pull request that changes .github/workflows has to be merged by hand (the workflow token may not), otherwise see this job's log."
