#!/usr/bin/env python3
"""List backticked repo paths in the guides that no longer exist. A report: read each hit before you change it.

    python3 -I library/_tools/paths.py [ROOT] [--strict]

links.py checks markdown links. Guides name most files in backticks instead, and nothing else looks at those. This
reads every .md file under ROOT (default: the repo root) outside dot-folders, node_modules and library/_templates,
and takes each `inline code` span that looks like a path from the repo root: it has a slash, no spaces and no
fill-in mark, and its first part is a real entry at the top of the repo. Such a path must exist.

Not looked at: fenced code blocks, the table in library/_shared/moved.md (it names old paths on purpose), and
paths with < > { } * or $ in them.

Exit 0 always, or 1 on any hit with --strict. Standard library only.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

FENCE = re.compile(r"^\s{0,3}(```|~~~)")
SPAN = re.compile(r"`([^`\n]+)`")
PATHLIKE = re.compile(r"^\.?[\w\-]+(?:/[\w.\-]+)*/?$")
SKIP_PAGES = {"library/_shared/moved.md"}
SKIP_FOLDERS = {"node_modules", "library/_templates"}


def main() -> int:
    args = [a for a in sys.argv[1:] if a != "--strict"]
    strict = "--strict" in sys.argv[1:]
    root = Path(args[0]).resolve() if args else Path(__file__).resolve().parents[2]
    tops = {p.name for p in root.iterdir()}
    hits = 0
    for folder, names, files in os.walk(root):
        rel = Path(folder).relative_to(root).as_posix()
        names[:] = sorted(
            n for n in names
            if not n.startswith(".") and n not in SKIP_FOLDERS
            and (n if rel == "." else f"{rel}/{n}") not in SKIP_FOLDERS
        )
        for name in sorted(files):
            if not name.lower().endswith(".md"):
                continue
            page = Path(folder) / name
            shown = page.relative_to(root).as_posix()
            if shown in SKIP_PAGES:
                continue
            fence = None
            for number, line in enumerate(page.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
                mark = FENCE.match(line)
                if mark:
                    fence = mark.group(1) if fence is None else (None if mark.group(1) == fence else fence)
                    continue
                if fence is not None:
                    continue
                for span in SPAN.findall(line):
                    path = span.strip().rstrip(".,;:")
                    if "/" not in path or not PATHLIKE.match(path):
                        continue
                    if path.split("/", 1)[0] not in tops:
                        continue
                    target = root / path
                    if not target.exists() or (path.endswith("/") and not target.is_dir()):
                        hits += 1
                        print(f"{shown}:{number}: `{path}` does not exist")
    print(f"paths: {hits} dead")
    return 1 if hits and strict else 0


if __name__ == "__main__":
    sys.exit(main())
