#!/usr/bin/env python3
"""Counts GDD.md's numbered rows by status label, for beat G3a of the GDD film.

A row is a Markdown table row whose first cell is an F, M, S or A ID (F9.2, M4, S16.3, A14.7).
A label counts when it appears in bold in that row: **tested**, **implemented**, **proposed**, and
**approved by the author** where a human decision was made (none is pending since 2026-12-20, GDD.md
line 23). One row can carry two labels (GDD.md lines 25-26). Every built row was also tested by the
author in play (GDD.md "Status labels"): the rows not marked proposed.

Usage, from the repository root: python3 youtube/claude-liam-blackridge-gdd/build/count_status.py GDD.md
"""
import collections
import re
import sys

LABELS = ["tested", "implemented", "proposed", "approved by the author"]


def main(path: str) -> None:
    rows = []
    for number, line in enumerate(open(path, encoding="utf-8").read().splitlines(), 1):
        match = re.match(r"^\| (F\d+\.\d+|M\d+|S\d+\.\d+|A\d+\.\d+) \|", line)
        if match:
            rows.append((match.group(1), number, [x for x in LABELS if f"**{x}**" in line]))
    print("numbered rows:", len(rows))
    for combo, count in collections.Counter(tuple(r[2]) for r in rows).most_common():
        ids = [r[0] for r in rows if tuple(r[2]) == combo]
        print(f"{count:3}  {' + '.join(combo) or '(no label)'}"
              + ("" if combo == ("tested",) else "  " + ", ".join(ids)))
    for label in LABELS:
        print(f"rows carrying {label}: {sum(label in r[2] for r in rows)}")
    print(f"rows built, tested by the author in play: {sum('proposed' not in r[2] for r in rows)}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "GDD.md")
