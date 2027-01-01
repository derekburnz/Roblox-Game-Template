#!/usr/bin/env python3
"""Checks .github/labels.json before it merges: repo-labels.yml only runs on main, so a label GitHub
refuses turned that run red after the merge. No network."""

import json
import re
import sys
from pathlib import Path

# GitHub's own limits for a label
MAX_NAME = 50
MAX_DESCRIPTION = 100


def problems(labels):
    seen = set()
    for label in labels:
        name = label.get("name", "")
        if not 1 <= len(name) <= MAX_NAME:
            yield f"'{name}': a name is 1 to {MAX_NAME} characters"
        if name.lower() in seen:
            yield f"'{name}': listed twice"
        seen.add(name.lower())
        if not re.fullmatch(r"[0-9a-fA-F]{6}", label.get("color", "")):
            yield f"'{name}': the color is six hex digits with no #"
        length = len(label.get("description", ""))
        if length > MAX_DESCRIPTION:
            yield f"'{name}': the description is {length} characters, GitHub takes {MAX_DESCRIPTION}"


def main():
    path = Path(__file__).resolve().parent.parent / "labels.json"
    found = list(problems(json.loads(path.read_text(encoding="utf-8"))["labels"]))
    for line in found:
        print(f"labels.json {line}", file=sys.stderr)
    if found:
        sys.exit(1)
    print("labels check passed: GitHub takes every label in .github/labels.json.")


if __name__ == "__main__":
    main()
