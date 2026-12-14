#!/usr/bin/env python3
"""Regenerate research/SOURCES.md from research/sources.toml and the [S:id] citations in the docs."""

from __future__ import annotations

import sys

from handbook_lib import SOURCES_MD, collect_citations, load_registry, render_sources_md


def main() -> int:
    sources = load_registry()
    content = render_sources_md(sources, collect_citations())
    SOURCES_MD.write_text(content, encoding="utf-8", newline="\n")
    print(f"Wrote {SOURCES_MD.name} with {len(sources)} sources.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
