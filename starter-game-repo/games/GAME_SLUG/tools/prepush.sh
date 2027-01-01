#!/usr/bin/env bash
# The one check every thread runs before `git push` (CLAUDE.md, "Before every push"). It runs what GitHub runs on a
# pull request, against the branch merged with the newest main, so a push that passes here passes there:
#   1. merges origin/main into the branch (GitHub tests the PR merged with main; stops on a conflict)
#   2. the scripted vault checks (tools/vault-checks.sh) and the library's own checks (library/_tools): seconds
#      A change of documents only (docs/, library/, .claude/, root *.md) stops here: no game check reads it.
#   3. the gate job: check.sh with the exact tool versions pinned in rokit.toml (rojo, luau-lsp, selene, stylua)
#   4. the tests job: tools/cloudcheck strict types, unit tests, the switch script's own test and the UI gate
#      (phone and tablet sizes)
#
# Works on a cloud thread with no Rokit: missing tools are fetched once from their GitHub release pages at the
# rokit.toml versions into ~/.cache/roblox-game-tools/<tool>-<version>. On a PC with Rokit, Rokit's own tools are used.
# Selene needs Roblox's API list (roblox.yml). Where the network blocks Selene's own fetch (cloud threads), the copy
# main keeps is downloaded; only when that fails too is Selene skipped with a warning. Every other step must pass.
#
#   bash games/GAME_SLUG/tools/prepush.sh            # from anywhere in the repo
#   bash games/GAME_SLUG/tools/prepush.sh --no-merge # skip step 1 (only when main was merged a moment ago)
#   bash games/GAME_SLUG/tools/prepush.sh --quick    # skip the UI gate (code that never touches src/client/UI)
set -euo pipefail

MERGE=1
QUICK=0
for arg in "$@"; do
	case "$arg" in
	--no-merge) MERGE=0 ;;
	--quick) QUICK=1 ;;
	*)
		echo "unknown option $arg" >&2
		exit 2
		;;
	esac
done

ROOT=$(git rev-parse --show-toplevel)
GAME="$ROOT/games/GAME_SLUG"
cd "$ROOT"

# The push guard: git runs tools/githooks/pre-push before every push from this clone. It refuses a push
# to main and a force push unless the owner's go-ahead is on the command. Set here, so every thread has it by its
# first push; the path is relative, so each worktree uses its own copy of the hook.
HOOKS=games/GAME_SLUG/tools/githooks
if [ -f "$ROOT/$HOOKS/pre-push" ] && [ "$(git config --get core.hooksPath || true)" != "$HOOKS" ]; then
	git config core.hooksPath "$HOOKS"
	echo "Installed the push guard ($HOOKS/pre-push)."
fi

# GitHub tests the commit, not this folder: a change not committed (or a new file not added) would pass here only
if [ -n "$(git status --porcelain --untracked-files=normal)" ]; then
	echo "Uncommitted or untracked files. Commit (or stash) them first, so this checks what you will push:" >&2
	git status --short >&2
	exit 1
fi

# 1. Newest main, as GitHub will test it
if [ "$MERGE" = 1 ]; then
	echo "== merge origin/main"
	git fetch -q origin main
	if ! git merge --no-edit -q origin/main; then
		echo "Merge with main has conflicts. Resolve them (or git merge --abort), then run this again." >&2
		exit 1
	fi
fi

# 2. The vault checks a script can catch: scratch files, vendored changes, files cut off mid line, a switch with no
# go-live line, a new UI file with no gate scene, key and id shapes, a remote one side never names, a function nobody
# calls. Cheap (it reads only the changed files), so it runs first and on documents too. Each miss names its fix.
if git rev-parse -q --verify origin/main >/dev/null; then
	echo "== vault checks"
	bash "$GAME/tools/vault-checks.sh"
fi

# Python: pick the interpreter by running it, not by `command -v`. On Windows `python3` is often the Microsoft Store
# alias, which is on PATH but prints a hint and exits non-zero; the launcher `py -3` or `python` works.
PY=""
for cand in "python3" "py -3" "python"; do
	# shellcheck disable=SC2086
	if $cand -c 1 >/dev/null 2>&1; then
		PY="$cand"
		break
	fi
done
if [ -z "$PY" ]; then
	echo "No working Python found (tried python3, py -3, python). On Windows install Python 3 from python.org or turn off the Store alias for python3. The library checks need it." >&2
	exit 1
fi

# The library's own checks: every link resolves, every area guide keeps its shape, every skill, script and workflow
# has its row, every vault page is wired. Under a second each. A new script or skill needs its row in the same PR.
# walk.py runs with --kit here, so a fill-in mark still open does not block a push; setup is done when
# `python3 -I library/_tools/walk.py` passes without it.
echo "== library checks"
# shellcheck disable=SC2086
{
	$PY -I "$ROOT/library/_tools/links.py" "$ROOT" --skip docs games assets &&
		$PY -I "$ROOT/library/_tools/walk.py" --kit &&
		$PY -I "$ROOT/library/_tools/skills.py" &&
		$PY -I "$ROOT/library/_tools/tools.py" &&
		$PY -I "$ROOT/library/_tools/vault.py" selftest
} || {
	echo "Pre-push check failed: fix the lines above (a new skill, script or workflow needs its row in library/_shared/skills.md or tools.md in the same pull request)." >&2
	exit 1
}

# Documents only: when every file that differs from main is a document (the list is .github/scripts/docs-paths.sh),
# no game check reads the change, and such a pull request merges itself on green.
# shellcheck source=../../../.github/scripts/docs-paths.sh
source "$ROOT/.github/scripts/docs-paths.sh"
if git rev-parse -q --verify origin/main >/dev/null && git diff --name-only origin/main HEAD | docs_only; then
	echo "== documents only: $(git diff --name-only origin/main HEAD | wc -l | tr -d ' ') files differ from main, none the game checks read"
	echo "Pre-push check passed (documents only). Push now, before main moves again."
	exit 0
fi

# 3. The pinned tools
pinned() { grep -E "^$1 *=" "$ROOT/rokit.toml" | sed -E 's/.*@([0-9.]+)".*/\1/'; }
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/roblox-game-tools"
fetch() { # tool version url binary
	local dir="$CACHE/$1-$2"
	if [ ! -x "$dir/$4" ]; then
		echo "Fetching $1 $2 (once)..."
		mkdir -p "$dir"
		curl -fsSL -o "$dir/tool.zip" "$3"
		(cd "$dir" && unzip -oq tool.zip && rm -f tool.zip && chmod +x "$4")
	fi
	PATH="$dir:$PATH"
}
want() { # tool version: true when the tool on PATH is missing or another version
	! command -v "$1" >/dev/null 2>&1 || ! "$1" --version 2>/dev/null | grep -qFw "$2"
}
OS=$(uname -s)
if [ "$OS" = "Linux" ]; then
	V=$(pinned rojo)
	want rojo "$V" && fetch rojo "$V" "https://github.com/rojo-rbx/rojo/releases/download/v$V/rojo-$V-linux-x86_64.zip" rojo
	V=$(pinned luau-lsp)
	want luau-lsp "$V" && fetch luau-lsp "$V" "https://github.com/JohnnyMorganz/luau-lsp/releases/download/$V/luau-lsp-linux-x86_64.zip" luau-lsp
	V=$(pinned selene)
	want selene "$V" && fetch selene "$V" "https://github.com/Kampfkarren/selene/releases/download/$V/selene-$V-linux.zip" selene
	V=$(pinned stylua)
	want stylua "$V" && fetch stylua "$V" "https://github.com/JohnnyMorganz/StyLua/releases/download/v$V/stylua-linux-x86_64.zip" stylua
	export PATH
fi
for t in rojo luau-lsp selene stylua; do
	V=$(pinned "$t")
	if want "$t" "$V"; then
		echo "$t $V is not on PATH. On a PC run 'rokit install' in the repo root (docs/setup-guide.md)." >&2
		exit 1
	fi
done

# The gate job, as CI runs it. Selene alone may be skipped when Roblox's API list cannot be fetched.
cd "$GAME"
# a cloud thread cannot generate Selene's Roblox list itself: take the copy main's check run keeps as the asset
# roblox.yml of the GitHub release selene-std (check.yml, job keep-selene-std; run artifacts are not reachable from a
# cloud thread). Taken again once a day, and an old copy is replaced only when the new download worked.
if ! [ -f roblox.yml ] || [ -n "$(find roblox.yml -mmin +1440 2>/dev/null)" ]; then
	if command -v gh >/dev/null 2>&1; then
		ASSET=$(gh api repos/<owner>/<game-repo>/releases/tags/selene-std \
			-q '.assets[] | select(.name == "roblox.yml") | .url' 2>/dev/null || true)
		if [ -n "$ASSET" ]; then
			NEW=$(mktemp)
			if gh api -H "Accept: application/octet-stream" "$ASSET" >"$NEW" 2>/dev/null && [ -s "$NEW" ]; then
				mv "$NEW" roblox.yml
			else
				rm -f "$NEW"
			fi
		fi
	fi
fi
if ! [ -f roblox.yml ] && ! selene generate-roblox-std >/dev/null 2>&1; then
	echo "WARNING: Selene skipped (no Roblox list: blocked here and none kept on main yet); GitHub runs it, so a lint error can still go red."
	TMP_CHECK=$(mktemp)
	trap 'rm -f "$TMP_CHECK"' EXIT
	sed -e 's/^step "selene" selene src$/echo "== selene skipped"/' -e "s|^cd \"\$(dirname \"\$0\")\"\$|cd \"$GAME\"|" check.sh >"$TMP_CHECK"
	bash "$TMP_CHECK"
else
	bash ./check.sh
fi

# 4. The tests job
cd "$GAME/tools/cloudcheck"
# a fresh install when the lock file changed (for example with the merge of main) since the last one
if [ ! -d node_modules ] || [ package-lock.json -nt node_modules/.package-lock.json ]; then
	npm ci --silent
fi
echo "== strict types"
node analyze.mjs --tests
echo "== unit tests"
node run-tests.mjs
echo "== switch script test"
node "$GAME/tools/opencloud/flags-test.mjs"
bash "$GAME/tools/vault-checks.sh" --selftest
# only when the merge rules or the labels file changed: the tests of the files that act with nobody watching
if git rev-parse -q --verify origin/main >/dev/null; then
	changed=$(git diff --name-only origin/main HEAD)
	if grep -qE '^\.github/(scripts/(automerge|docs-paths)\.sh|upload-(allow|blocked)\.txt)$|automerge-test\.sh$' <<<"$changed"; then
		echo "== automerge rules"
		bash "$GAME/tools/automerge-test.sh"
	fi
	if grep -qxF .github/labels.json <<<"$changed"; then
		echo "== labels file"
		$PY -I "$ROOT/.github/scripts/labels-check.py"
	fi
fi
if [ "$QUICK" = 0 ]; then
	echo "== UI gate"
	node uigate.mjs --out "${TMPDIR:-/tmp}/uigate"
	node uigate.mjs --tablets --out "${TMPDIR:-/tmp}/uigate-tablets"
fi
echo "Pre-push check passed. Push now, before main moves again."
