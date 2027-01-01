#!/usr/bin/env python3
"""Print the vault's check lines for an area, and check the vault's own shape.

    python3 -I library/_tools/vault.py checks <area> [<area> ...]
        The lines of library/vault/checks.md a thread of these areas runs before a pull request, so it need not
        read the whole page: every section whose heading names the area or "all" in its (areas: ...) list, plus
        any line whose linked page covers the area. The areas review-qa and qa get every line.

    python3 -I library/_tools/vault.py selftest
        Fails when the vault would hide something from a thread:
          - a preferences or recurring page with no name, description or areas property
          - a recurring page no check line links, or a check line that links a page which is not there
          - a checks.md section with no (areas: ...) list, or one that names an area with no folder
          - an area that always reads more than three preference pages besides the ones for all
          - a recurring page over 4 KB

A page takes part through the properties at its top: `areas` (area folders it covers, or all) and `match`
(lower-case words from verdicts and issues, for a person or a later script to find the page by).
Exit codes: 0 fine, 1 a problem, 64 bad usage. Standard library only.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
VAULT = ROOT / "library" / "vault"
EVERYTHING = {"review-qa", "qa"}
SECTION = re.compile(r"^## (.*?)\s*\(areas:\s*([^)]*)\)\s*$")
PAGE_LINK = re.compile(r"\((recurring|preferences)/([a-z0-9-]+)\.md\)")


def props(path: Path) -> dict:
    text = path.read_text(encoding="utf-8", errors="replace")
    out: dict = {}
    if text.startswith("---\n"):
        for line in text[4:].split("\n---", 1)[0].splitlines():
            key, sep, value = line.partition(":")
            if not sep:
                continue
            value = value.strip()
            if value.startswith("[") and value.endswith("]"):
                out[key.strip()] = [v.strip().strip("\"'").lower() for v in re.findall(r'"[^"]*"|[^,\[\]]+', value)
                                    if v.strip()]
            else:
                out[key.strip()] = value
    return out


def check_lines() -> list[dict]:
    lines, title, areas = [], "", None
    for line in (VAULT / "checks.md").read_text(encoding="utf-8").splitlines():
        if line.startswith("## "):
            found = SECTION.match(line)
            title = found.group(1) if found else line[3:].strip()
            areas = {a.strip().lower() for a in found.group(2).split(",") if a.strip()} if found else None
        elif line.startswith("- [ ]"):
            lines.append({"section": title, "areas": areas, "text": line,
                          "pages": [f"{kind}/{name}" for kind, name in PAGE_LINK.findall(line)]})
    return lines


def area_names() -> set[str]:
    return {p.name for p in (ROOT / "library" / "areas").glob("*") if p.is_dir()}


def checks(names: list[str]) -> int:
    wanted = {n.lower() for n in names}
    unknown = wanted - area_names() - EVERYTHING
    if unknown:
        print(f"No area folder named {', '.join(sorted(unknown))}. Areas: {', '.join(sorted(area_names()))}.",
              file=sys.stderr)
        return 64
    page_areas = {f"{kind}/{p.stem}": set(props(p).get("areas", []))
                  for kind in ("recurring", "preferences") for p in (VAULT / kind).glob("*.md")}
    print(f"Vault checks for {', '.join(sorted(wanted))} (library/vault/checks.md). **fail**: a miss is CHANGES "
          "NEEDED. **should**: a should-fix. **note**: what not to ask for.\n"
          "Your change also touches another area's files? Name that area too.")
    section = None
    count = 0
    for line in check_lines():
        in_section = line["areas"] is None or "all" in line["areas"] or wanted & line["areas"]
        by_page = any(wanted & page_areas.get(page, set()) for page in line["pages"])
        if wanted & EVERYTHING or in_section or by_page:
            if line["section"] != section:
                section = line["section"]
                print(f"\n## {section}")
            print(line["text"])
            count += 1
    print(f"\n{count} line(s).")
    return 0


def selftest() -> int:
    problems: list[str] = []
    areas = area_names()
    linked: set[str] = set()
    text = (VAULT / "checks.md").read_text(encoding="utf-8")
    for line in text.splitlines():
        if line.startswith("## ") and not SECTION.match(line):
            problems.append(f"checks.md: section \"{line[3:].strip()}\" has no (areas: ...) list")
    for line in check_lines():
        for name in (line["areas"] or set()) - areas - {"all"}:
            problems.append(f"checks.md: section \"{line['section']}\" names area \"{name}\", which has no folder")
        for page in line["pages"]:
            linked.add(page)
            if not (VAULT / f"{page}.md").is_file():
                problems.append(f"checks.md: links {page}.md, which does not exist")
    always: dict[str, int] = {}
    for kind in ("preferences", "recurring"):
        for page in sorted((VAULT / kind).glob("*.md")):
            shown = f"{kind}/{page.name}"
            have = props(page)
            for key in ("name", "description", "areas"):
                if key not in have:
                    problems.append(f"{shown}: no `{key}` property at its top")
            for name in set(have.get("areas", [])) - areas - {"all"}:
                problems.append(f"{shown}: names area \"{name}\", which has no folder")
            if kind == "recurring":
                if f"recurring/{page.stem}" not in linked:
                    problems.append(f"{shown}: no line in checks.md links it")
                if page.stat().st_size > 4096:
                    problems.append(f"{shown}: {page.stat().st_size / 1024:.1f} KB, over 4 KB")
            else:
                for name in set(have.get("areas", [])) - {"all"}:
                    always[name] = always.get(name, 0) + 1
    for name, count in sorted(always.items()):
        if count > 3:
            problems.append(f"area \"{name}\" always reads {count} preference pages; at most three, the rest by subject")
    for line in problems:
        print(line)
    print(f"vault selftest: {len(problems)} problem(s)")
    return 1 if problems else 0


def main() -> int:
    args = sys.argv[1:]
    if len(args) >= 2 and args[0] == "checks":
        return checks(args[1:])
    if args == ["selftest"]:
        return selftest()
    print(__doc__.strip().split("\n\nA page takes part")[0], file=sys.stderr)
    return 64


if __name__ == "__main__":
    sys.exit(main())
