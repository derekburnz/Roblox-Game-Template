#!/usr/bin/env bash
# switch-list.sh: every live switch as "<key> off" or "<key> on", one per line, in LiveFlags.KEYS order: one switch
# per file in src/shared/LiveFlagSwitches/, in name order, with the default its file returns. The same rule
# LiveFlags.luau follows at run time, so flags.sh, the publish run and the checks all read one list.
#   bash switch-list.sh [path/to/LiveFlags.luau]     (default: the one in this repo)
# Exit 1 when the file is missing, no switch is read, a switch's name is not letters and digits, or a switch file
# does not return { default = "off" | "on" }.
set -euo pipefail

LIVEFLAGS=${1:-${LIVEFLAGS:-$(dirname "$0")/../../src/shared/LiveFlags.luau}}
[ -f "$LIVEFLAGS" ] || { echo "LiveFlags.luau not found at $LIVEFLAGS" >&2; exit 1; }
FOLDER=$(dirname "$LIVEFLAGS")/LiveFlagSwitches

count=0
if [ -d "$FOLDER" ]; then
	while IFS= read -r file; do
		key=$(basename "$file" .luau)
		case "$key" in
		*[!A-Za-z0-9]* | "")
			echo "switch-list: $file: a switch's name is letters and digits only" >&2
			exit 1
			;;
		esac
		default=$(grep -oE '^return \{ default = "(off|on)" \}' "$file" | grep -oE '"(off|on)"' | tr -d '"' || true)
		if [ -z "$default" ]; then
			echo "switch-list: $file does not end with return { default = \"off\" } or { default = \"on\" }" >&2
			exit 1
		fi
		echo "$key $default"
		count=$((count + 1))
	done < <(find "$FOLDER" -maxdepth 1 -name '*.luau' | LC_ALL=C sort)
fi
[ "$count" -gt 0 ] || { echo "no switches read from $FOLDER" >&2; exit 1; }
