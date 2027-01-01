#!/usr/bin/env bash
# Which files are documents only: no check reads them and the game build never contains them. One list, used by:
#   .github/scripts/automerge.sh                merges a pull request that changes only these on green checks
#   .github/scripts/docs-only-since-publish.sh  the automatic dev publish skips when only these changed since the last one
#   games/GAME_SLUG/tools/prepush.sh            runs only the library checks for a change of only these
#
#   docs/        design docs, reviews, playtests, growth notes
#   library/     the working library (area guides, rules, templates, memory copy)
#   .claude/     skills and helper roles
#   *.md, LICENSE in the repo root (AGENTS.md, CLAUDE.md, README.md)
#
# A new folder or root file counts as part of the game until it is added here, so a mistake can only cost a check run
# or a publish, never skip one. Source this file; it only defines DOCS_RE and docs_only.

# An extended regular expression for one path, from the repo root.
DOCS_RE='^(docs/|library/|\.claude/|[^/]+\.md$|LICENSE$)'

# docs_only: reads paths, one per line, on stdin. True when there is at least one and every one is a document.
docs_only() {
	local list
	list=$(grep -v '^$' || true)
	[ -n "$list" ] || return 1
	! grep -qvE "$DOCS_RE" <<<"$list"
}
