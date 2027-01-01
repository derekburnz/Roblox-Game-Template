#!/usr/bin/env python3
"""Find markdown links that point at nothing. Exit 1 when any is found.

    python3 -I library/_tools/links.py [ROOT] [--skip FOLDER ...]

ROOT defaults to the repo root, two folders above this file. Every .md file under ROOT is read, outside
dot-folders, node_modules and the folders named with --skip (a name, or a path from ROOT).

For each [text](target), image and [label]: target line it checks that the target exists:
  - a web or mail link is left alone, and so is a target with a fill-in mark (< > { }): that is a template line
  - a target that starts with / is taken from ROOT, any other from the page's own folder
  - a #heading must match a heading of the page it points into, by GitHub's own naming of headings
Fenced code blocks and `inline code` are not read.

Standard library only.
"""
from __future__ import annotations

import os
import re
import sys
import urllib.parse
from pathlib import Path

ALWAYS_SKIP = {"node_modules"}
FENCE = re.compile(r"^\s{0,3}(```|~~~)")
INLINE_CODE = re.compile(r"`[^`\n]*`")
LINK = re.compile(r"!?\[(?:[^\[\]]|\[[^\[\]]*\])*\]\(\s*(<[^>\n]*>|[^)\s]+)(?:\s+\"[^\"]*\")?\s*\)")
REFERENCE = re.compile(r"^\s{0,3}\[[^\]]+\]:\s*(\S+)")
SCHEME = re.compile(r"^[A-Za-z][A-Za-z0-9+.-]*:")
HEADING = re.compile(r"^\s{0,3}#{1,6}\s+(.*?)\s*#*\s*$")


def pages(root: Path, skip: set[str]):
    for folder, names, files in os.walk(root):
        rel = Path(folder).relative_to(root).as_posix()
        names[:] = sorted(
            n for n in names
            if not n.startswith(".") and n not in ALWAYS_SKIP and n not in skip
            and (n if rel == "." else f"{rel}/{n}") not in skip
        )
        for name in sorted(files):
            if name.lower().endswith(".md"):
                yield Path(folder) / name


def prose(text: str):
    """Each line with its number, with code blocks dropped and inline code blanked."""
    fence = None
    for number, line in enumerate(text.splitlines(), 1):
        mark = FENCE.match(line)
        if mark:
            if fence is None:
                fence = mark.group(1)
            elif mark.group(1) == fence:
                fence = None
            continue
        if fence is None:
            yield number, line


def anchors(path: Path, cache: dict) -> set[str]:
    """The names GitHub gives a page's headings."""
    if path not in cache:
        found: set[str] = set()
        counts: dict[str, int] = {}
        for _, line in prose(path.read_text(encoding="utf-8", errors="replace")):
            heading = HEADING.match(line)
            if not heading:
                continue
            title = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", heading.group(1))
            title = re.sub(r"[`*_]", "", title).strip().lower()
            slug = re.sub(r"[^\w\- ]", "", title).replace(" ", "-")
            seen = counts.get(slug, 0)
            counts[slug] = seen + 1
            found.add(slug if seen == 0 else f"{slug}-{seen}")
        cache[path] = found
    return cache[path]


def main() -> int:
    args = sys.argv[1:]
    skip: set[str] = set()
    if "--skip" in args:
        at = args.index("--skip")
        skip = {a.strip("/") for a in args[at + 1:]}
        args = args[:at]
    root = Path(args[0]).resolve() if args else Path(__file__).resolve().parents[2]
    cache: dict = {}
    checked = 0
    broken: list[str] = []
    for page in pages(root, skip):
        text = page.read_text(encoding="utf-8", errors="replace")
        for number, line in prose(text):
            line = INLINE_CODE.sub("", line)
            targets = [m.group(1) for m in LINK.finditer(line)]
            reference = REFERENCE.match(line)
            if reference:
                targets.append(reference.group(1))
            for raw in targets:
                target = raw.strip("<>") if raw.startswith("<") and raw.endswith(">") else raw
                if not target or SCHEME.match(target) or target.startswith("//"):
                    continue
                if any(mark in target for mark in "<>{}"):
                    continue
                checked += 1
                where, _, anchor = target.partition("#")
                where = urllib.parse.unquote(where)
                if not where:
                    dest = page
                elif where.startswith("/"):
                    dest = root / where.lstrip("/")
                else:
                    dest = page.parent / where
                shown = f"{page.relative_to(root).as_posix()}:{number}: {target}"
                if not dest.exists():
                    broken.append(f"{shown}  (no such file)")
                elif anchor and dest.is_file() and dest.suffix.lower() == ".md":
                    if urllib.parse.unquote(anchor).lower() not in anchors(dest, cache):
                        broken.append(f"{shown}  (no such heading)")
    for line in broken:
        print(line)
    print(f"links: {checked} checked, {len(broken)} broken")
    return 1 if broken else 0


if __name__ == "__main__":
    sys.exit(main())
