#!/usr/bin/env python3
"""What a fresh thread reads before it opens its issue, per area, in KB. Exit 1 when an area is over the budget.

    python3 -I library/_tools/readcost.py [ROOT] [--budget KB]

Long rule pages are where a rule gets missed, and every thread pays for them again. So the read is measured, and
it has a budget (default 60 KB, about 15,000 tokens). Counted for each area folder under library/areas/:
  - every thread: CLAUDE.md, AGENTS.md, library/_shared/rules.md, library/_shared/owner.md, and the vault's
    preference pages whose `areas` property says all
  - the area: its CONTEXT.md, the preference pages whose `areas` names it, and each page its Inputs lines name
    after the word "always" (a backticked path to a file that exists)
An area over the budget gets its biggest page trimmed or split. Raise the budget only with a reason in
library/_shared/choices.md. Standard library only.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

EVERY = ["CLAUDE.md", "AGENTS.md", "library/_shared/rules.md", "library/_shared/owner.md"]
SPAN = re.compile(r"`([^`\n]+)`")


def areas_of(page: Path) -> list[str]:
    text = page.read_text(encoding="utf-8", errors="replace")
    if not text.startswith("---\n"):
        return []
    head = text[4:].split("\n---", 1)[0]
    found = re.search(r"^areas:\s*\[(.*?)\]\s*$", head, re.M)
    return [a.strip().strip("\"'").lower() for a in found.group(1).split(",") if a.strip()] if found else []


def size(paths: set[Path]) -> int:
    return sum(p.stat().st_size for p in paths)


def main() -> int:
    args = sys.argv[1:]
    budget = 60.0
    if "--budget" in args:
        at = args.index("--budget")
        budget = float(args[at + 1])
        del args[at:at + 2]
    root = Path(args[0]).resolve() if args else Path(__file__).resolve().parents[2]
    prefs = {p: areas_of(p) for p in sorted((root / "library/vault/preferences").glob("*.md"))}
    every = {root / p for p in EVERY if (root / p).is_file()}
    every |= {p for p, names in prefs.items() if "all" in names}
    rows = []
    for context in sorted((root / "library/areas").glob("*/CONTEXT.md")):
        area = context.parent.name
        always = {p for p, names in prefs.items() if area in names}
        in_inputs = False
        for line in context.read_text(encoding="utf-8", errors="replace").splitlines():
            if line.startswith("## "):
                in_inputs = line.strip().lower() == "## inputs"
            elif in_inputs and "always" in line.split(":", 1)[0].lower():
                for span in SPAN.findall(line):
                    target = root / span.strip().rstrip(".,;:")
                    if target.is_file():
                        always.add(target)
        always -= every | {context}
        rows.append((area, size(every), context.stat().st_size, size(always)))
    print(f"{'area':<16}{'every thread':>14}{'CONTEXT.md':>12}{'always pages':>14}{'total KB':>10}{'tokens':>9}")
    over = []
    for area, base, context, always in rows:
        total = (base + context + always) / 1024
        flag = "  OVER" if total > budget else ""
        print(f"{area:<16}{base / 1024:>14.1f}{context / 1024:>12.1f}{always / 1024:>14.1f}{total:>10.1f}"
              f"{round(total * 256):>9}{flag}")
        if flag:
            over.append(area)
    print(f"readcost: budget {budget:g} KB, {len(over)} area(s) over" + (": " + ", ".join(over) if over else ""))
    return 1 if over else 0


if __name__ == "__main__":
    sys.exit(main())
