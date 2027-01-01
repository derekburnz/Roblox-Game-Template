#!/usr/bin/env bash
# Make a new game's repo from this template, in one step.
#
#   tools/make-game.sh <target-folder> <game-slug> <GamePrefix> "<Game Name>" <owner>/<game-repo>
#   example: tools/make-game.sh ../sky-farm sky-farm SkyFarm "Sky Farm" someuser/sky-farm
#
#   target-folder  a fresh clone of the new, empty game repo, or an empty folder. It may hold .git, a README, a
#                  LICENSE and a .gitignore from GitHub's "new repository" page; anything else stops the run.
#   the other four are the arguments of starter-game-repo/tools/init-game.sh, which this runs for you.
#
# It copies everything inside starter-game-repo/ into the target, then fills in the game's names there. It writes
# only inside the target folder and changes nothing in this repo. The copied README.md and .gitignore replace the
# ones GitHub made; a LICENSE in the target is left as it is.
set -euo pipefail

usage() {
	sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//' >&2
	exit 2
}
[ $# -eq 5 ] || usage
TARGET=$1
shift

HERE=$(cd "$(dirname "$0")/.." && pwd)
STARTER=$HERE/starter-game-repo
[ -d "$STARTER/games/GAME_SLUG" ] || {
	echo "starter-game-repo/games/GAME_SLUG not found: run this from a copy of the template." >&2
	exit 1
}

# The four names are checked before anything is copied, so a bad one leaves nothing behind.
bash "$STARTER/tools/init-game.sh" --check "$@"

mkdir -p "$TARGET"
TARGET=$(cd "$TARGET" && pwd)
case "$TARGET/" in "$HERE"/*)
	echo "The target folder is inside the template. Give a folder outside it, for example ../my-game." >&2
	exit 1
	;;
esac
extra=$(ls -A "$TARGET" | grep -vxE '\.git|README\.md|LICENSE|LICENSE\.md|\.gitignore|\.gitattributes' || true)
if [ -n "$extra" ]; then
	echo "The target folder already holds files, so nothing was copied:" >&2
	printf '  %s\n' $extra >&2
	exit 1
fi

# everything inside the starter, dot-files included, without any installed node_modules
(cd "$STARTER" && tar -cf - --exclude=node_modules .) | (cd "$TARGET" && tar -xf -)
(cd "$TARGET" && bash tools/init-game.sh "$@")

echo
echo "The game repo is in $TARGET."
echo "Next: commit and push it to main, then follow library/coordinator/new-project.md (the coordinator) and"
echo "docs/setup-guide.md (the owner)."
