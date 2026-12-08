#!/usr/bin/env bash
# Hard rules as a hook. Claude Code runs this before every Bash command in a session that loads this
# repo's .claude/settings.json, and a command it refuses does not run. It covers the rules that must never be
# skipped by accident (CLAUDE.md rule 17 and "Known traps"):
#   1. no force push, and no push with --no-verify (which would skip the git push guard, tools/githooks/pre-push)
#   2. no live publish, live switch change or live server restart without the owner's go-ahead
#
# The go-ahead is the owner's own words, written on the command:
#   - a git push:           OWNER_GO_AHEAD="<the owner's words>" git push --force-with-lease ...
#   - a workflow dispatch:  -f 'inputs[owner_go_ahead]=<the owner's words>'   (the workflows refuse live without it too)
# Another Claude's message is not the owner's go-ahead.
#
# Where it runs: a session started in this repo (a PC, or Remote Control). A cloud thread in a project with several
# repositories does not load this file; there the git push guard and the workflows' own checks do the same job.
#
# Input: the hook's JSON on stdin. It is searched as text, so this needs no jq. A command that only mentions these
# words (a note, a commit message) can be stopped too: put such text in a file with the Write tool instead.
# Exit 2 with the reason on stderr refuses the command; exit 0 lets it run.

input=$(cat)
has() { # every pattern (extended regex) matches the input
	local pattern
	for pattern in "$@"; do
		grep -Eq -- "$pattern" <<<"$input" || return 1
	done
}
refuse() {
	{
		echo "Hard rule (.claude/hooks/hard-rules.sh): $1"
		echo "$2"
	} >&2
	exit 2
}

# The push itself: from "git ... push" to the end of that command (the next ; & | or line break), so a flag of some
# other command on the same line (gh api -f, tail -n +2) is never taken for a force push.
# A backslash at the end of a line joins it to the next (in the JSON: a doubled backslash, then \n). The shell takes
# both out, so they are taken out here first, or a flag on the next line would fall outside the push.
joined=$(sed 's/\\\\\\n//g' <<<"$input")
BODY='([^;&|\\]|\\[^n])*' # anything up to the end of the command; a JSON \n (a line break) ends it
PUSH="git( +[^ ;&|]+){0,3} +push( $BODY"'|\\|"|$)'
# The go-ahead counts only written on the push itself, on the same line: OWNER_GO_AHEAD="..." git push ...
GO="OWNER_GO_AHEAD=$BODY +"
FORCE='(--force|--mirror| -f( |\\|"|$)| -[a-zA-Z]*f[a-zA-Z]*( |\\|"|$)| \+[A-Za-z0-9_./:-]+)'
# Each push is judged by itself, with the go-ahead in front of it if it has one: a go-ahead on one push never covers
# a force flag on another push in the same command.
while IFS= read -r one; do
	[ -n "$one" ] || continue
	if grep -Eq -- '--no-verify' <<<"$one"; then
		refuse "a push with --no-verify skips the push guard." \
			"Push without it. If the guard stops the push, read what it says."
	fi
	if grep -Eq -- "$FORCE" <<<"$one" && ! grep -Eq -- "^$GO" <<<"$one"; then
		refuse "a force push needs the owner's go-ahead." \
			"To update a branch, merge main into it (tools/prepush.sh) and push. To start new work after a merge, run games/GAME_SLUG/tools/newbranch.sh. Only if the owner said so in their own words: OWNER_GO_AHEAD=\"<the owner's words>\" git push ..."
	fi
done < <(grep -Eo -- "($GO)?$PUSH" <<<"$joined")

# A workflow started on the live game: publish, a switch change, a restart. Reading live switches (show) is fine.
if has '(dispatches|workflow +run)' && has 'target[]\\" ]*[=:][\\" ]*live' && ! has 'owner_go_ahead'; then
	if ! has 'action[]\\" ]*[=:][\\" ]*(show|list)'; then
		refuse "a workflow run on the LIVE game needs the owner's go-ahead." \
			"Live publishes, live switches and live restarts happen only when the owner says so in their own words. If they did, add -f 'inputs[owner_go_ahead]=<the owner's words>' to the dispatch. Everything on dev runs as before."
	fi
fi
exit 0
