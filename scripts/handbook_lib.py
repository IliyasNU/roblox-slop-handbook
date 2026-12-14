"""Shared helpers for the handbook's documentation tooling (stdlib only, Python 3.11+)."""

from __future__ import annotations

import re
import tomllib
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REGISTRY = ROOT / "research" / "sources.toml"
SOURCES_MD = ROOT / "research" / "SOURCES.md"

KNOWLEDGE_LABELS = {"TESTED", "DOCUMENTED", "RESEARCHED", "EXPERIMENTAL", "OUTDATED"}
PAGE_STATUSES = KNOWLEDGE_LABELS | {"NAVIGATION", "TEMPLATE"}
ACCESS_VALUES = {"read", "partial", "metadata-only", "inaccessible"}
SOURCE_TYPES = {
    "official-docs", "official-data", "official-news", "repo", "video", "talk",
    "article", "data-report", "press", "standard", "license-page",
}
REQUIRED_SOURCE_FIELDS = [
    "id", "title", "url", "author", "type", "published", "accessed", "access",
    "license", "status", "sections", "timestamps", "knowledge",
]
SKIP_DIRS = {".git", "node_modules", "Packages", "build", "__pycache__", ".rokit"}

CITATION_RE = re.compile(r"\[S:([a-z0-9-]+)\]")
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
PUBLISHED_RE = re.compile(r"^(\d{4}(-\d{2}(-\d{2})?)?|unknown)$")
ID_RE = re.compile(r"^[a-z0-9][a-z0-9-]*$")


@dataclass
class Page:
    path: Path
    text: str
    front: dict[str, str] = field(default_factory=dict)
    body: str = ""
    has_front: bool = False

    @property
    def rel(self) -> str:
        return self.path.relative_to(ROOT).as_posix()


def load_registry() -> list[dict]:
    with REGISTRY.open("rb") as handle:
        data = tomllib.load(handle)
    return data.get("source", [])


def iter_markdown() -> list[Path]:
    files = []
    for path in sorted(ROOT.rglob("*.md")):
        if any(part in SKIP_DIRS for part in path.relative_to(ROOT).parts):
            continue
        files.append(path)
    return files


def parse_page(path: Path) -> Page:
    text = path.read_text(encoding="utf-8")
    page = Page(path=path, text=text, body=text)
    lines = text.split("\n")
    if lines and lines[0].strip() == "---":
        for index in range(1, len(lines)):
            if lines[index].strip() == "---":
                page.has_front = True
                for raw in lines[1:index]:
                    if ":" in raw and not raw.startswith(" "):
                        key, value = raw.split(":", 1)
                        value = value.split(" #", 1)[0].strip()
                        page.front[key.strip()] = value
                page.body = "\n".join(lines[index + 1:])
                break
    return page


def strip_fences(text: str) -> str:
    """Remove fenced code blocks only (keep inline code), preserving line count."""
    out, in_fence = [], False
    for line in text.split("\n"):
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            out.append("")
            continue
        out.append("" if in_fence else line)
    return "\n".join(out)


def strip_code(text: str) -> str:
    """Remove fenced code blocks and inline code so links and citations inside code are ignored."""
    out, in_fence = [], False
    for line in text.split("\n"):
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            out.append("")
            continue
        out.append("" if in_fence else re.sub(r"`[^`]*`", "", line))
    return "\n".join(out)


def github_slug(heading: str) -> str:
    text = heading.strip().lower()
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", text)
    text = text.replace("`", "")
    text = re.sub(r"[^\w\- ]", "", text)
    return text.replace(" ", "-")


def heading_anchors(text: str) -> set[str]:
    anchors: set[str] = set()
    counts: dict[str, int] = {}
    in_fence = False
    for line in text.split("\n"):
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        match = re.match(r"^(#{1,6})\s+(.*?)\s*#*\s*$", line)
        if not match:
            continue
        slug = github_slug(match.group(2))
        if slug in counts:
            counts[slug] += 1
            anchors.add(f"{slug}-{counts[slug]}")
        else:
            counts[slug] = 0
            anchors.add(slug)
    return anchors


def collect_citations() -> dict[str, list[str]]:
    """Map source id -> sorted list of pages citing it (SOURCES.md excluded)."""
    cited: dict[str, set[str]] = {}
    for path in iter_markdown():
        if path == SOURCES_MD:
            continue
        page = parse_page(path)
        for source_id in CITATION_RE.findall(page.text):
            cited.setdefault(source_id, set()).add(page.rel)
    return {key: sorted(value) for key, value in cited.items()}


def render_sources_md(sources: list[dict], cited: dict[str, list[str]]) -> str:
    updated = max((s.get("accessed", "") for s in sources), default="unknown")
    lines = [
        "---",
        "title: Source registry",
        "status: NAVIGATION",
        f"updated: {updated}",
        "---",
        "",
        "# Sources",
        "",
        "Generated from [`sources.toml`](sources.toml) by `python3 scripts/build_sources.py`.",
        "Do not edit by hand. `access` records what was actually read; `status` records how far the",
        "extracted knowledge can be trusted ([standards](../docs/reference/standards.md)).",
        "",
        "| ID | Title | Type | Access | Status | Accessed |",
        "|---|---|---|---|---|---|",
    ]
    for source in sources:
        title = source["title"].replace("|", "/")
        lines.append(
            f"| [{source['id']}](#{github_slug(source['id'])}) | {title} | {source['type']} "
            f"| {source['access']} | `{source['status']}` | {source['accessed']} |"
        )
    lines.append("")
    for source in sources:
        lines += [
            f"## {source['id']}",
            "",
            f"- **Title:** {source['title']}",
            f"- **URL:** <{source['url']}>",
            f"- **Author:** {source['author']}",
            f"- **Type:** {source['type']} | **Published:** {source['published']} | **Accessed:** {source['accessed']}",
            f"- **Access:** {source['access']} | **Status:** `{source['status']}`",
            f"- **License:** {source['license']}",
        ]
        if source.get("sections"):
            lines.append(f"- **Relevant sections:** {'; '.join(source['sections'])}")
        if source.get("timestamps"):
            lines.append(f"- **Verified timestamps:** {'; '.join(source['timestamps'])}")
        pages = cited.get(source["id"], [])
        if pages:
            links = ", ".join(f"[{p}](../{p})" for p in pages)
            lines.append(f"- **Cited in:** {links}")
        else:
            lines.append("- **Cited in:** not cited yet")
        knowledge = " ".join(source["knowledge"].split())
        lines += ["", f"**Extracted knowledge.** {knowledge}", ""]
    return "\n".join(lines).rstrip() + "\n"
