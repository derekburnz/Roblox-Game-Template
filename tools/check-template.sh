#!/usr/bin/env bash
# The template's own check: does a game made from it start clean? Run before every pull request to this repo.
#
#   bash tools/check-template.sh            steps 1 to 4; the Node steps are skipped when node is not installed
#   bash tools/check-template.sh --no-node  leave the Node steps out (the unit tests, the UI gate, the switch test)
#   bash tools/check-template.sh --gate     also step 5, the Rokit gate. Needs rojo, luau-lsp, selene and stylua on
#                                           PATH at the versions in starter-game-repo/rokit.toml, and a network
#                                           that reaches Roblox's API list (Selene fetches it). CI runs this.
#
# 1. The starter as shipped: its library checks pass (links, guides, skills list, tools list, vault pages) and
#    every workflow and issue form parses.
# 2. A trial game: tools/make-game.sh builds one in a clone of a new repo, as the README says to. No name token
#    may be left, the library checks must pass there too, and the scripted checks must pass their own tests. The
#    other targets are tried as well: a clone with no commit yet, a plain folder, a bad name, a second run.
# 3. The trial game in git: a pull request that adds a switch with no go-live file must fail the vault checks,
#    and the same change with its three files must pass.
# 4. With Node: the trial game's strict type check, unit tests, UI gate and switch script test.
#
# 5. With --gate: the trial game's check gate (Rojo sourcemap, luau-lsp, Selene, StyLua).
#
# It writes only in a temp folder, which it removes.
set -euo pipefail

NODE=1
GATE=0
for arg in "$@"; do
	case "$arg" in
	--no-node) NODE=0 ;;
	--gate) GATE=1 ;;
	*)
		echo "unknown option $arg (see the top of this file)" >&2
		exit 2
		;;
	esac
done
HERE=$(cd "$(dirname "$0")/.." && pwd)
STARTER=$HERE/starter-game-repo
PY=$(command -v python3 || command -v python || true)
[ -n "$PY" ] || {
	echo "python3 is needed." >&2
	exit 1
}
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fail=0
step() { echo "== $*"; }
bad() {
	echo "FAILED: $*" >&2
	fail=1
}

library_checks() { # root, extra link skips...
	local root=$1
	shift
	"$PY" -I "$root/library/_tools/links.py" "$root" --skip docs games assets "$@" | tail -n 4 || return 1
	"$PY" -I "$root/library/_tools/walk.py" "$root" --kit | tail -n 4 || return 1
	"$PY" -I "$root/library/_tools/skills.py" "$root" | tail -n 4 || return 1
	"$PY" -I "$root/library/_tools/tools.py" "$root" | tail -n 4 || return 1
	"$PY" -I "$root/library/_tools/vault.py" selftest | tail -n 4 || return 1
}

step "1. the starter as shipped: library checks"
# dot-claude is skipped by the link check: the copied outside skills are never edited, and three of their own
# heading links are broken upstream. In a game repo the folder is .claude, which the link check leaves out anyway.
library_checks "$STARTER" dot-claude || bad "a library check on starter-game-repo"

step "1. the starter as shipped: workflows, issue forms and scripts parse"
if "$PY" -c 'import yaml' 2>/dev/null; then
	"$PY" - "$HERE" <<'PYEOF' || bad "a workflow or issue form does not parse"
import glob, sys, yaml
root = sys.argv[1]
files = []
for pattern in ("starter-game-repo/.github/workflows/*.yml", "starter-game-repo/.github/ISSUE_TEMPLATE/*.yml",
                ".github/workflows/*.yml", ".github/ISSUE_TEMPLATE/*.yml"):
    files += glob.glob(f"{root}/{pattern}")
for path in files:
    with open(path, encoding="utf-8") as handle:
        yaml.safe_load(handle)
print(f"{len(files)} YAML files parse")
PYEOF
else
	echo "(PyYAML is not installed: the YAML parse was skipped)"
fi
while IFS= read -r script; do
	bash -n "$script" || bad "$script has a syntax error"
done < <(find "$HERE/tools" "$STARTER" -name node_modules -prune -o -type f \( -name '*.sh' -o -name pre-push \) -print)
"$PY" -I "$STARTER/.github/scripts/labels-check.py" || bad "the labels file"

step "2. a trial game from tools/make-game.sh, into a clone as the README says"
# The target is a clone of a repo as GitHub's "new repository" page makes it: a README, a LICENSE and a .gitignore
# on main. The copied files are not in git yet there, which a plain folder never shows.
ident() { git -C "$1" config user.email trial@example.invalid && git -C "$1" config user.name "Template check"; }
ORIGIN=$WORK/origin.git
git init -q --bare -b main "$ORIGIN"
git init -q -b main "$WORK/seed"
ident "$WORK/seed"
(
	cd "$WORK/seed"
	printf '# trial-game\n' >README.md
	printf 'A licence the owner picked.\n' >LICENSE
	printf 'node_modules/\n' >.gitignore
	git add -A
	git commit -q -m "Initial commit"
	git -c push.negotiate=false push -q "$ORIGIN" main
)
TRIAL=$WORK/trial-game
git clone -q "$ORIGIN" "$TRIAL"
ident "$TRIAL"
bash "$HERE/tools/make-game.sh" "$TRIAL" trial-game TrialGame "Trial Game" someone/trial-game >"$WORK/make.log" 2>&1 || {
	cat "$WORK/make.log" >&2
	bad "tools/make-game.sh into a clone"
}
tail -n 4 "$WORK/make.log"
grep -q 'A licence the owner picked' "$TRIAL/LICENSE" || bad "the target's own LICENSE was replaced"

step "2. the other targets: an empty clone, a plain folder, a bad name, a second run"
made() { # folder slug: the names were filled in and the skills folder moved
	[ -d "$1/games/$2/src" ] && [ ! -e "$1/games/GAME_SLUG" ] && [ -d "$1/.claude/skills" ] && [ ! -e "$1/dot-claude" ]
}
git init -q -b main "$WORK/empty-clone"
bash "$HERE/tools/make-game.sh" "$WORK/empty-clone" other-game OtherGame "Other Game" someone/other-game >"$WORK/make2.log" 2>&1 &&
	made "$WORK/empty-clone" other-game || {
	tail -n 5 "$WORK/make2.log" >&2
	bad "tools/make-game.sh into a clone with no commit yet"
}
bash "$HERE/tools/make-game.sh" "$WORK/plain" plain-game PlainGame "Plain Game" someone/plain-game >"$WORK/make3.log" 2>&1 &&
	made "$WORK/plain" plain-game || {
	tail -n 5 "$WORK/make3.log" >&2
	bad "tools/make-game.sh into a plain folder"
}
if bash "$HERE/tools/make-game.sh" "$WORK/bad-name" Bad_Slug BadName "Bad Name" someone/bad-name >/dev/null 2>&1; then
	bad "a bad game slug was accepted"
elif [ -e "$WORK/bad-name" ]; then
	bad "a bad game slug left files behind in the target"
fi
if bash "$HERE/tools/make-game.sh" "$WORK/plain" plain-game PlainGame "Plain Game" someone/plain-game >/dev/null 2>&1; then
	bad "a second run into a folder that holds a game was not refused"
fi
echo "an empty clone and a plain folder: made. A bad name: refused, nothing left behind. A second run: refused."

left=$(grep -rIlE 'GAME_SLUG|GAME_PREFIX|<game-slug>|<GamePrefix>|<Game Name>|<owner>/<game-repo>' "$TRIAL" \
	--exclude=init-game.sh --exclude-dir=node_modules || true)
[ -z "$left" ] || {
	printf '%s\n' "$left" | head -n 20 >&2
	bad "a name token is left in the trial game"
}
[ -d "$TRIAL/.claude/skills" ] && [ ! -e "$TRIAL/dot-claude" ] || bad "dot-claude/ did not become .claude/"
[ -d "$TRIAL/games/trial-game/src" ] || bad "the game folder was not renamed"
library_checks "$TRIAL" || bad "a library check on the trial game"
marks=$("$PY" -I "$TRIAL/library/_tools/walk.py" "$TRIAL" | grep -c 'not filled yet' || true)
other=$("$PY" -I "$TRIAL/library/_tools/walk.py" "$TRIAL" | grep -vc 'not filled yet\|^walk:' || true)
echo "fill-in marks left for the coordinator: $marks (setup is done when there are none)"
[ "$other" = 0 ] || bad "walk.py reports something other than fill-in marks on the trial game"
bash "$TRIAL/games/trial-game/tools/automerge-test.sh" | tail -n 1 || bad "the automerge rules test"

step "3. the trial game in git: the vault checks on a real change"
(
	cd "$TRIAL"
	git add -A
	git commit -q -m "Trial game"
	bash games/trial-game/tools/vault-checks.sh --selftest | tail -n 1
	git checkout -q -b feature
	printf -- '--!strict\n-- trialThing: a switch for the template check.\nreturn { default = "off" }\n' \
		>games/trial-game/src/shared/LiveFlagSwitches/trialThing.luau
	git add -A
	git commit -q -m "A switch with no go-live file"
	if bash games/trial-game/tools/vault-checks.sh main HEAD >"$WORK/vault-bad.log" 2>&1; then
		echo "a switch with no go-live file passed the vault checks" >&2
		exit 1
	fi
	grep -c 'trialThing' "$WORK/vault-bad.log" | sed 's/^/a switch with no go-live file: refused, lines naming it: /'
	printf -- '- `trialThing` (template check): needs nothing.\n' >docs/growth/go-live/trialThing.md
	printf -- '- The trial switch (switch `trialThing`): proven by spec `tests/specs/LiveFlags.spec.luau`.\n' \
		>library/_shared/code-map/trial-thing.md
	git add -A
	git commit -q -m "Its go-live line and code-map line"
	bash games/trial-game/tools/vault-checks.sh main HEAD | tail -n 2
) || bad "the vault checks on the trial game"

if [ "$NODE" = 1 ] && command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1; then
	step "4. the trial game's Node checks"
	(
		cd "$TRIAL/games/trial-game/tools/cloudcheck"
		npm ci --silent
		node analyze.mjs --tests | tail -n 1
		node run-tests.mjs | tail -n 1
		node uigate.mjs --out "$WORK/uigate" | tail -n 1
		node uigate.mjs --tablets --out "$WORK/uigate-tablets" | tail -n 1
		node ../opencloud/flags-test.mjs | tail -n 1
	) || bad "a Node check on the trial game"
else
	echo "== 4. Node checks skipped (no node, or --no-node)"
fi

if [ "$GATE" = 1 ]; then
	step "5. the trial game's check gate"
	(
		cd "$TRIAL/games/trial-game"
		bash ./check.sh
	) || bad "the check gate on the trial game"
else
	echo "== 5. the Rokit gate was not run (pass --gate where the pinned tools are installed)"
fi

if [ "$fail" != 0 ]; then
	echo "Template check FAILED: see the lines above." >&2
	exit 1
fi
echo "Template check passed."
