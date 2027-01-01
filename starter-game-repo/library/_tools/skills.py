#!/usr/bin/env python3
"""Every skill a guide names exists and has a row in library/_shared/skills.md. Exit 1 otherwise.

    python3 -I library/_tools/skills.py [ROOT]

A brief that names a skill which is not there sends a thread off to guess. Checked:
  - each row of the table in skills.md: a skill whose From column is not "host" has .claude/skills/<name>/SKILL.md
  - each folder under .claude/skills/ with a SKILL.md has a row
  - each "skill `name`" written in CLAUDE.md, AGENTS.md or a page under library/ (outside _templates) has a row
A project with no skills passes with nothing to check. Standard library only.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

MENTION = re.compile(r"\bskills?\s+((?:`[a-z0-9][a-z0-9:_-]*`(?:\s*(?:,|and)\s*)?)+)", re.I)
NAME = re.compile(r"`([a-z0-9][a-z0-9:_-]*)`")


def main() -> int:
    root = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parents[2]
    table = root / "library/_shared/skills.md"
    rows: dict[str, str] = {}
    if table.is_file():
        for line in table.read_text(encoding="utf-8").splitlines():
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if line.startswith("|") and len(cells) >= 3 and cells[0] not in {"Skill", ""} and not set(cells[0]) <= set("-: "):
                name = cells[0].strip("`")
                if "<" not in name:
                    rows[name] = cells[2].lower()
    # Before tools/init-game.sh has run, the skills are still in dot-claude/skills/.
    home = root / ".claude/skills"
    if not home.is_dir():
        home = root / "dot-claude/skills"
    folders = {p.parent.name for p in home.glob("*/SKILL.md")}
    problems: list[str] = []
    for name, source in sorted(rows.items()):
        if not source.startswith("host") and name not in folders:
            problems.append(f"skills.md lists `{name}`, but .claude/skills/{name}/SKILL.md does not exist")
    for name in sorted(folders - set(rows)):
        problems.append(f".claude/skills/{name}/: no row in library/_shared/skills.md")
    pages = [root / "CLAUDE.md", root / "AGENTS.md"]
    pages += [p for p in (root / "library").rglob("*.md") if "_templates" not in p.parts]
    for page in pages:
        if not page.is_file():
            continue
        for number, line in enumerate(page.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            for group in MENTION.findall(line):
                for name in NAME.findall(group):
                    if name not in rows:
                        problems.append(f"{page.relative_to(root).as_posix()}:{number}: names skill `{name}`, "
                                        "which has no row in library/_shared/skills.md")
    for line in problems:
        print(line)
    print(f"skills: {len(rows)} listed, {len(folders)} in .claude/skills, {len(problems)} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
