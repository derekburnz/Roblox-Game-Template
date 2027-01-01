#!/usr/bin/env python3
"""The scripted half of the cold start test. Exit 1 when a fresh thread could not find its way from files alone.

    python3 -I library/_tools/walk.py [ROOT] [--kit] [--context-kb N]

The cold start test: a thread with no memory opens the repo root and must find where it is, what its job is, what
to read, what to write and how the work is checked. A person still walks one area by hand in each tidy pass
(library/coordinator/CONTEXT.md). This script holds the parts a script can see:
  1. CLAUDE.md and AGENTS.md exist and stay small (8 KB and 4 KB).
  2. Every page AGENTS.md links exists, and every area folder with a CONTEXT.md is linked from AGENTS.md.
  3. Each area's CONTEXT.md keeps the shape of library/_templates/context.md: a "One job:" line, a "Do NOT load:"
     line, the headings Inputs, Owns, Process, Check, Known traps and Files here, and a size under 8 KB
     (--context-kb changes that). The coordinator's guide needs One job, Inputs, Check, Known traps, Files here.
  4. Every backticked path on an Inputs line exists.
  5. The top of library/ holds CLAUDE.md and folders only.
  6. Setup is finished. --kit skips this part; only the kit's own repo uses it.
     - CLAUDE.md has the kit's shape, the headings Never and Rules. A CLAUDE.md the project had before the kit
       was copied in fails here until its rules are merged into that shape.
     - One board was picked: not both board/README.md and tools/claim.sh, and no "<!-- board:" comment left.
     - No fill-in mark is left in a page or a config file: the text "<FILL:" outside library/_templates/.
     The last two look only where the kit's own files live (PLACES below), never in the project's other files.

Standard library only.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

AREA_HEADINGS = ["Inputs", "Owns", "Process", "Check", "Known traps", "Files here"]
COORDINATOR_HEADINGS = ["Inputs", "Check", "Known traps", "Files here"]
LINK = re.compile(r"\[[^\]]*\]\(([^)\s#]+)(?:#[^)]*)?\)")
SPAN = re.compile(r"`([^`\n]+)`")
PATHLIKE = re.compile(r"^\.?[\w\-]+(?:/[\w.\-]+)+/?$")
FENCE = re.compile(r"^\s{0,3}(```|~~~)")
TEXT = {".md", ".txt", ".json", ".yml", ".yaml"}
PLACES = ["CLAUDE.md", "AGENTS.md", "library", "docs/decisions", "docs/reviews", "board", "tools", ".claude",
          ".github"]


def headings(text: str) -> list[str]:
    return [line[3:].strip() for line in text.splitlines() if line.startswith("## ")]


def check_contract(root: Path, page: Path, wanted: list[str], area: bool, cap_kb: float, problems: list[str]) -> None:
    shown = page.relative_to(root).as_posix()
    text = page.read_text(encoding="utf-8", errors="replace")
    have = headings(text)
    if not re.search(r"^One job:", text, re.M):
        problems.append(f"{shown}: no \"One job:\" line")
    if area and not re.search(r"^Do NOT load:", text, re.M):
        problems.append(f"{shown}: no \"Do NOT load:\" line")
    for name in wanted:
        if not any(h == name or h.startswith(name + " ") for h in have):
            problems.append(f"{shown}: no \"## {name}\" heading")
    if area and len(text.encode("utf-8")) > cap_kb * 1024:
        problems.append(f"{shown}: {len(text.encode('utf-8')) / 1024:.1f} KB, over {cap_kb:g} KB. "
                        "Move traps to traps/ pages by kind of work and link them")
    in_inputs = False
    for line in text.splitlines():
        if line.startswith("## "):
            in_inputs = line[3:].strip() == "Inputs"
        elif in_inputs:
            for span in SPAN.findall(line):
                path = span.strip().rstrip(".,;:")
                if PATHLIKE.match(path) and not (root / path).exists():
                    problems.append(f"{shown}: Inputs names `{path}`, which does not exist")


def main() -> int:
    args = sys.argv[1:]
    kit = "--kit" in args
    cap_kb = 8.0
    if "--context-kb" in args:
        at = args.index("--context-kb")
        cap_kb = float(args[at + 1])
        del args[at:at + 2]
    args = [a for a in args if a != "--kit"]
    root = Path(args[0]).resolve() if args else Path(__file__).resolve().parents[2]
    problems: list[str] = []

    for name, cap in (("CLAUDE.md", 8), ("AGENTS.md", 4)):
        page = root / name
        if not page.is_file():
            problems.append(f"{name}: missing")
        elif page.stat().st_size > cap * 1024:
            problems.append(f"{name}: {page.stat().st_size / 1024:.1f} KB, over {cap} KB. Move detail to the page "
                            "it belongs to and link it")

    routed: set[str] = set()
    agents = root / "AGENTS.md"
    if agents.is_file():
        for target in LINK.findall(agents.read_text(encoding="utf-8", errors="replace")):
            if re.match(r"^[A-Za-z][A-Za-z0-9+.-]*:", target) or any(mark in target for mark in "<>{}"):
                continue
            if not (root / target).exists():
                problems.append(f"AGENTS.md: routes to {target}, which does not exist")
            routed.add(Path(target).as_posix())

    for context in sorted((root / "library/areas").glob("*/CONTEXT.md")):
        shown = context.relative_to(root).as_posix()
        if shown not in routed:
            problems.append(f"{shown}: no row in AGENTS.md routes here")
        check_contract(root, context, AREA_HEADINGS, True, cap_kb, problems)
    for folder in sorted(p for p in (root / "library/areas").glob("*") if p.is_dir()):
        if not (folder / "CONTEXT.md").is_file():
            problems.append(f"{folder.relative_to(root).as_posix()}/: an area folder with no CONTEXT.md")
    coordinator = root / "library/coordinator/CONTEXT.md"
    if coordinator.is_file():
        check_contract(root, coordinator, COORDINATOR_HEADINGS, False, cap_kb, problems)
    else:
        problems.append("library/coordinator/CONTEXT.md: missing")

    library = root / "library"
    if library.is_dir():
        for entry in sorted(library.iterdir()):
            if entry.is_file() and entry.name != "CLAUDE.md":
                problems.append(f"library/{entry.name}: a loose file at the top of library/. Move it into the "
                                "folder for its subject")

    if not kit:
        rules_page = root / "CLAUDE.md"
        if rules_page.is_file():
            have = headings(rules_page.read_text(encoding="utf-8", errors="replace"))
            for name in ("Never", "Rules"):
                if name not in have:
                    problems.append(f"CLAUDE.md: no \"## {name}\" heading. It is not in the kit's shape: merge its "
                                    "rules into the kit's CLAUDE.md")
        if (root / "board/README.md").is_file() and (root / "tools/claim.sh").is_file():
            problems.append("Both board/README.md and tools/claim.sh are here. Pick one board: "
                            "python3 -I tools/init.py board github, or board local")
        found: list[Path] = []
        for place in PLACES:
            start = root / place
            if start.is_file():
                found.append(start)
                continue
            for folder, names, files in os.walk(start):
                rel = Path(folder).relative_to(root).as_posix()
                names[:] = sorted(n for n in names if n not in {".git", "node_modules"}
                                  and f"{rel}/{n}" != "library/_templates")
                found.extend(Path(folder) / name for name in sorted(files))
        for page in found:
            if page.suffix.lower() not in TEXT:
                continue
            try:
                lines = page.read_text(encoding="utf-8").splitlines()
            except (UnicodeDecodeError, OSError):
                continue
            for number, line in enumerate(lines, 1):
                for mark in re.findall(r"<FILL:[^>]*>?", line):
                    problems.append(f"{page.relative_to(root).as_posix()}:{number}: not filled yet: {mark}")
                if re.search(r"<!-- board:(github|local) -->", line):
                    problems.append(f"{page.relative_to(root).as_posix()}:{number}: a board line not settled "
                                    "yet. Run python3 -I tools/init.py board github, or board local")

    for line in problems:
        print(line)
    print(f"walk: {len(problems)} problem(s)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
