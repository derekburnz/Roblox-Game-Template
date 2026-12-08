#!/usr/bin/env bash
# Start new work on your thread's branch after its pull request has merged.
#
# A thread keeps one branch. Once its pull request merged, everything on the branch is on main, and the branch only
# needs to move forward to the newest main. This does that with no reset and no force push: it fast-forwards the
# local branch to origin/main and pushes, which only adds commits to the remote branch.
#
# It also quiets the cloud threads' stop check. That check counts commits that are ahead of origin/<branch>, so a
# branch restarted from main used to show every commit main had gained ("71 unpushed commits"). After this script
# the remote branch is at main too, and only your own new commits are counted.
#
# It refuses when the branch, here or on GitHub, still has commits that are not on main: that is unmerged work (an
# open pull request, or commits never pushed), and moving the branch would lose it or replace a pull request's head.
#
#   bash games/GAME_SLUG/tools/newbranch.sh            # from anywhere in the repo, on your thread's branch
#   bash games/GAME_SLUG/tools/newbranch.sh --dry-run  # say what it would do
# Exit codes: 0 done (or already there), 2 the branch has unmerged work, 1 anything else.
set -euo pipefail

DRY=0
for arg in "$@"; do
	case "$arg" in
	--dry-run) DRY=1 ;;
	*)
		echo "unknown option $arg" >&2
		exit 1
		;;
	esac
done

cd "$(git rev-parse --show-toplevel)"
branch=$(git branch --show-current)
case "$branch" in
"")
	echo "Not on a branch (detached HEAD). Check out your thread's branch first." >&2
	exit 1
	;;
main | master)
	echo "This is $branch. Check out your thread's branch first." >&2
	exit 1
	;;
esac
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
	echo "Uncommitted changes. Commit them or put them aside first:" >&2
	git status --short --untracked-files=no >&2
	exit 1
fi

git fetch -q origin main
remote=""
if git fetch -q origin "$branch" 2>/dev/null; then
	remote=$(git rev-parse FETCH_HEAD)
fi

unmerged() { # ref, label
	local count
	count=$(git rev-list --count --no-merges "origin/main..$1")
	if [ "$count" -gt 0 ]; then
		echo "$2 has $count commit(s) that are not on main:" >&2
		git log --no-merges --format='  %h %s' "origin/main..$1" | head -10 >&2
		return 0
	fi
	return 1
}
stop=0
unmerged HEAD "The local branch $branch" && stop=1
if [ -n "$remote" ]; then
	unmerged "$remote" "origin/$branch" && stop=1
fi
if [ "$stop" = 1 ]; then
	echo "That is unmerged work, so the branch stays where it is. Finish or merge its pull request first." >&2
	exit 2
fi

main=$(git rev-parse origin/main)
if [ "$(git rev-parse HEAD)" = "$main" ] && [ "$remote" = "$main" ]; then
	echo "$branch is already at the newest main, here and on GitHub."
	exit 0
fi
if [ "$DRY" = 1 ]; then
	echo "Would move $branch to main ($(git rev-parse --short origin/main)), here and on GitHub, by fast-forward."
	exit 0
fi
# Only merge commits can be ahead of main here (main merged into the branch for a pull request that has since
# merged), so the branch's content is main's. A merge that fast-forwards when it can keeps history honest either way.
git merge -q --no-edit origin/main
git push -q origin "$branch"
echo "$branch is at the newest main ($(git rev-parse --short HEAD)), here and on GitHub. Start your new work."
