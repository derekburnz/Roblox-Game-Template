#!/usr/bin/env python3
"""Every script and workflow has a row in library/_shared/tools.md. Exit 1 when one has none.

    python3 -I library/_tools/tools.py [ROOT]

A tool nobody can find gets written a second time. So a new script is done only when it is routed: named in
tools.md, in backticks, by its path from the repo root. Looked at: every file under tools/, library/_tools/,
.claude/hooks/, .github/workflows/, .github/scripts/ and the game's own tools/ folder (games/<slug>/tools/), the
check gate beside it, and any scripts/ or tools/ folder inside an area folder. Left out: node_modules, dot-files,
and data files (.json, .txt, .md, .lock, .csv, .luau) that sit beside a script.
Before tools/init-game.sh has run, the hooks are still in dot-claude/hooks/ and are read there.
It also fails on a row that names a path under those folders which no longer exists.

Standard library only.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

HOMES = ["tools", "library/_tools", ".claude/hooks", ".github/workflows", ".github/scripts"]
DATA = {".json", ".txt", ".md", ".lock", ".csv", ".toml", ".luau"}
SPAN = re.compile(r"`([^`\n]+)`")


def main() -> int:
    root = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parents[2]
    table = root / "library/_shared/tools.md"
    if not table.is_file():
        print("tools: library/_shared/tools.md is missing")
        return 1
    named = {span.strip().rstrip(".,;:") for span in SPAN.findall(table.read_text(encoding="utf-8"))}
    homes = [root / h for h in HOMES]
    if not (root / ".claude").is_dir():
        homes.append(root / "dot-claude/hooks")
    games = sorted(p for p in (root / "games").glob("*") if p.is_dir())
    homes += [g / "tools" for g in games]
    gates = [p for g in games for p in sorted(g.glob("check.*"))]
    homes += [p for p in (root / "library/areas").glob("*/*") if p.is_dir() and p.name in {"tools", "scripts"}]
    problems: list[str] = []
    found: set[str] = set()
    for home in homes:
        if not home.is_dir():
            continue
        for folder, names, files in os.walk(home):
            names[:] = sorted(n for n in names if n != "node_modules" and not n.startswith((".", "__")))
            for name in sorted(files):
                path = Path(folder) / name
                if name.startswith(".") or path.suffix.lower() in DATA:
                    continue
                shown = path.relative_to(root).as_posix()
                found.add(shown)
                if shown not in named:
                    problems.append(f"{shown}: no row in library/_shared/tools.md")
    for name in sorted(named):
        if any(name == h or name.startswith(h + "/") for h in HOMES + ["games", "dot-claude/hooks"]) and "<" not in name:
            if name not in found and not (root / name).exists():
                problems.append(f"library/_shared/tools.md names `{name}`, which does not exist")
    for path in gates:
        shown = path.relative_to(root).as_posix()
        found.add(shown)
        if shown not in named:
            problems.append(f"{shown}: no row in library/_shared/tools.md")
    for line in problems:
        print(line)
    print(f"tools: {len(found)} script(s) and workflow(s), {len(problems)} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
