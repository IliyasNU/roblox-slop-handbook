#!/usr/bin/env python3
"""Documentation, registry, verification, and structure checks for roblox-slop-handbook (stdlib only, Python 3.11+).

Checks:
  registry      required fields, unique ids and urls, allowed values, date formats
  metadata      front matter on every page, allowed status labels, ISO dates
  skills        SKILL.md front matter (name matches folder, description present, no rbx- prefix)
  citations     every [S:id] exists in the registry
  labels        "Status:" labels are valid; `TESTED` only appears with a described test
  links         relative Markdown links, #anchors, and HTML img/source src/srcset paths resolve
  markdown      one H1 per page, closed code fences, every fence declares a language
  readme        Genre catalogue exists and is the final major (##) section of README.md
  verification  research/verification.toml covers every module and example with valid statuses/paths
  examples      Rojo default.project.json files parse cleanly and every $path exists
  sources       research/SOURCES.md is up to date with research/sources.toml
Exit code 1 if any error is found. Warnings do not fail the run.
"""

from __future__ import annotations

import json
import re
import sys
import tomllib
from pathlib import Path

from handbook_lib import (
    ACCESS_VALUES, CITATION_RE, DATE_RE, ID_RE, KNOWLEDGE_LABELS, PAGE_STATUSES, PUBLISHED_RE,
    REQUIRED_SOURCE_FIELDS, ROOT, SOURCE_TYPES, SOURCES_MD, collect_citations, heading_anchors,
    iter_markdown, load_registry, parse_page, render_sources_md, strip_code, strip_fences,
)

# Pages allowed to mention the TESTED label without describing a test (they define or discuss it).
TESTED_MENTION_ALLOWED = {
    "docs/reference/standards.md", "docs/reference/verification.md", "docs/README.md", "README.md",
    ".github/CONTRIBUTING.md", ".github/PULL_REQUEST_TEMPLATE.md",
    "docs/contributing/first-contribution.md", "docs/contributing/style-guide.md",
    "AGENTS.md", "research/SOURCES.md", "CHANGELOG.md", "docs/reference/roadmap.md",
    "modules/README.md", "research/README.md", "docs/contributing/templates/module-readme.md",
    "docs/contributing/templates/case-study.md", "docs/engineering/testing.md",
}
LINK_RE = re.compile(r"!?\[([^\]]*)\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
HTML_MEDIA_RE = re.compile(r"""(?:src|srcset)=["']([^"']+)["']""")
STATUS_LINE_RE = re.compile(r"Status:\**\s*`([A-Za-z_-]+)`")
VERIFICATION_STATUSES = {"DOCUMENTED", "EXPERIMENTAL", "TESTED", "OUTDATED"}

errors: list[str] = []
warnings: list[str] = []


def error(where: str, message: str) -> None:
    errors.append(f"ERROR   {where}: {message}")


def warn(where: str, message: str) -> None:
    warnings.append(f"WARNING {where}: {message}")


def check_registry(sources: list[dict]) -> set[str]:
    ids: set[str] = set()
    urls: set[str] = set()
    for index, source in enumerate(sources):
        where = f"research/sources.toml#{source.get('id', index)}"
        for key in REQUIRED_SOURCE_FIELDS:
            if key not in source:
                error(where, f"missing field '{key}'")
        source_id = source.get("id", "")
        if not ID_RE.match(source_id):
            error(where, f"invalid id '{source_id}'")
        if source_id in ids:
            error(where, f"duplicate id '{source_id}'")
        ids.add(source_id)
        url = source.get("url", "")
        if url in urls:
            error(where, f"duplicate url '{url}'")
        urls.add(url)
        if not url.startswith("https://"):
            error(where, "url must start with https://")
        if source.get("type") not in SOURCE_TYPES:
            error(where, f"type '{source.get('type')}' not in {sorted(SOURCE_TYPES)}")
        if source.get("access") not in ACCESS_VALUES:
            error(where, f"access '{source.get('access')}' not in {sorted(ACCESS_VALUES)}")
        if source.get("status") not in KNOWLEDGE_LABELS:
            error(where, f"status '{source.get('status')}' not in {sorted(KNOWLEDGE_LABELS)}")
        if not DATE_RE.match(str(source.get("accessed", ""))):
            error(where, "accessed must be YYYY-MM-DD")
        if not PUBLISHED_RE.match(str(source.get("published", ""))):
            error(where, "published must be YYYY, YYYY-MM, YYYY-MM-DD or 'unknown'")
        if source.get("status") == "TESTED":
            error(where, "a source cannot be TESTED; TESTED applies to our own Studio tests")
        if not str(source.get("knowledge", "")).strip():
            error(where, "knowledge must not be empty")
        for key in ("sections", "timestamps"):
            if key in source and not isinstance(source[key], list):
                error(where, f"'{key}' must be a list")
    return ids


def check_markdown_structure(rel: str, text: str, offset: int = 0) -> None:
    fence_open = False
    h1_count = 0
    for number, line in enumerate(text.split("\n"), start=1 + offset):
        stripped = line.lstrip()
        if stripped.startswith("```"):
            if not fence_open:
                language = stripped[3:].strip()
                if not language:
                    error(f"{rel}:{number}", "code fence without a language (use ```text for plain text)")
            fence_open = not fence_open
            continue
        if not fence_open and re.match(r"^#\s+\S", line):
            h1_count += 1
    if fence_open:
        error(rel, "unclosed code fence")
    if h1_count != 1:
        error(rel, f"expected exactly one H1 heading, found {h1_count}")


def check_links(page, anchors_cache: dict[Path, set[str]]) -> None:
    text = strip_code(page.body)
    for match in LINK_RE.finditer(text):
        target = match.group(2)
        if re.match(r"^[a-z]+:", target) or target.startswith("//"):
            continue  # external link (https:, mailto:)
        path_part, _, anchor = target.partition("#")
        if path_part:
            resolved = (page.path.parent / path_part).resolve()
            if not resolved.exists():
                error(page.rel, f"broken link '{target}'")
                continue
        else:
            resolved = page.path
        if anchor:
            if resolved.is_dir() or resolved.suffix != ".md":
                continue
            if resolved not in anchors_cache:
                anchors_cache[resolved] = heading_anchors(resolved.read_text(encoding="utf-8"))
            if anchor not in anchors_cache[resolved]:
                error(page.rel, f"broken anchor '{target}'")

    for match in HTML_MEDIA_RE.finditer(text):
        raw_target = match.group(1).strip().split()[0]
        if re.match(r"^[a-z]+:", raw_target) or raw_target.startswith("//"):
            continue
        resolved = (page.path.parent / raw_target).resolve()
        if not resolved.exists():
            error(page.rel, f"broken media asset '{raw_target}'")


def check_page(page, registry_ids: set[str], anchors_cache: dict[Path, set[str]]) -> None:
    rel = page.rel
    is_skill = page.path.name == "SKILL.md"
    is_github_template = rel == ".github/PULL_REQUEST_TEMPLATE.md"
    if not page.has_front:
        if not is_github_template:
            error(rel, "missing front matter")
    elif is_skill:
        name = page.front.get("name", "")
        if name != page.path.parent.name:
            error(rel, f"skill name '{name}' must match folder '{page.path.parent.name}'")
        if name.startswith("rbx-"):
            error(rel, "the rbx- prefix is reserved for Roblox-authored skills")
        if len(page.front.get("description", "")) < 40:
            error(rel, "skill description is missing or too short to trigger reliably")
    else:
        status = page.front.get("status", "")
        if status not in PAGE_STATUSES:
            error(rel, f"status '{status}' not in {sorted(PAGE_STATUSES)}")
        if not DATE_RE.match(page.front.get("updated", "")):
            error(rel, "front matter 'updated' must be YYYY-MM-DD")
        if not page.front.get("title"):
            error(rel, "front matter 'title' missing")
        if status in {"DOCUMENTED", "RESEARCHED"} and not CITATION_RE.search(page.text):
            error(rel, f"status {status} requires at least one [S:id] citation")
    code_free = strip_code(page.text)
    for source_id in CITATION_RE.findall(code_free):
        if source_id not in registry_ids:
            error(rel, f"unknown source id [S:{source_id}]")
    for label in STATUS_LINE_RE.findall(strip_fences(page.text)):
        if label not in KNOWLEDGE_LABELS:
            error(rel, f"invalid verification label `{label}`")
    if rel not in TESTED_MENTION_ALLOWED and not rel.startswith("docs/contributing/templates/"):
        for number, line in enumerate(page.text.split("\n"), start=1):
            if "`TESTED`" in line and "Test:" not in line:
                error(f"{rel}:{number}", "`TESTED` used without a described test ('Test: ...')")
    offset = page.text.count("\n") - page.body.count("\n")
    check_markdown_structure(rel, page.body, offset)
    check_links(page, anchors_cache)


def check_readme_catalogue() -> None:
    """Verify README.md has Genre catalogue as its final major (##) section."""
    readme = (ROOT / "README.md").read_text(encoding="utf-8")
    body = strip_fences(readme)
    h2s = re.findall(r"^##\s+(.+?)\s*$", body, re.MULTILINE)
    if not h2s:
        error("README.md", "no H2 sections found")
        return
    if h2s[-1].strip().lower() != "genre catalogue":
        error("README.md", f"final H2 section must be 'Genre catalogue', found '{h2s[-1]}'")


def dated_studio_result(record: str) -> bool:
    """Require a real ISO calendar date followed by a description of the run."""
    from datetime import date

    stamp, _, description = record.strip().partition(" ")
    if not DATE_RE.fullmatch(stamp) or not description.strip():
        return False
    try:
        date.fromisoformat(stamp)
    except ValueError:
        return False
    return True


def check_verification_record() -> None:
    """Validate research/verification.toml covers every module and valid paths/statuses."""
    record_path = ROOT / "research" / "verification.toml"
    if not record_path.is_file():
        error("research/verification.toml", "missing canonical verification record")
        return
    with record_path.open("rb") as handle:
        data = tomllib.load(handle)
    items = data.get("item", [])
    seen_ids: set[str] = set()
    recorded_modules: set[str] = set()
    for item in items:
        item_id = item.get("id", "<missing>")
        where = f"research/verification.toml#{item_id}"
        if item_id in seen_ids:
            error(where, f"duplicate verification id '{item_id}'")
        seen_ids.add(item_id)
        status = item.get("status", "")
        if status not in VERIFICATION_STATUSES:
            error(where, f"invalid status '{status}' (allowed: {sorted(VERIFICATION_STATUSES)})")
        rel_path = item.get("path", "")
        target = (ROOT / rel_path).resolve()
        if not rel_path or not target.is_relative_to(ROOT) or not target.exists():
            error(where, f"missing path '{rel_path}'")
        if status == "TESTED" and not dated_studio_result(str(item.get("studio_single_client", ""))):
            error(where, "TESTED requires studio_single_client starting with YYYY-MM-DD followed by the run details")
        if item.get("kind") == "module":
            recorded_modules.add(rel_path)

    actual_modules = {p.relative_to(ROOT).as_posix() for p in sorted((ROOT / "modules").glob("*/*.luau"))}
    for missing in sorted(actual_modules - recorded_modules):
        error("research/verification.toml", f"module '{missing}' is missing from verification.toml")


def check_example_projects() -> None:
    """Validate Rojo default.project.json files under examples/."""
    def walk_tree(node: object, base_dir: Path, rel_file: str) -> None:
        if isinstance(node, dict):
            if "$path" in node and isinstance(node["$path"], str):
                target = (base_dir / node["$path"]).resolve()
                if not target.is_relative_to(ROOT) or not target.exists():
                    error(rel_file, f"missing Rojo $path '{node['$path']}'")
            for value in node.values():
                walk_tree(value, base_dir, rel_file)

    for proj in sorted((ROOT / "examples").rglob("*.project.json")):
        rel_file = proj.relative_to(ROOT).as_posix()
        try:
            parsed = json.loads(proj.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            error(rel_file, f"invalid JSON: {exc}")
            continue
        walk_tree(parsed.get("tree", {}), proj.parent, rel_file)


def check_routes_and_specs() -> None:
    """Check root-relative skill imports and prevent silently skipped spec files."""
    skills = sorted((ROOT / "agent-skills").glob("*/SKILL.md"))
    references = 0
    for path in skills:
        body = path.read_text(encoding="utf-8")
        for heading in ("Inputs", "Load", "Workflow", "Deliverable", "Validation", "Done when"):
            if f"## {heading}\n" not in body:
                error(path.name, f"{path.parent.name} lacks {heading}")
        # Workflow and deliverable sections may name output files in another project.
        dependencies = body.partition("## Load\n")[2].split("\n## ", 1)[0]
        for name, anchor in re.findall(r"`([\w./-]+\.(?:md|toml|luau))(?:#([\w-]+))?`", dependencies):
            target = (ROOT / name).resolve()
            references += 1
            if not target.is_relative_to(ROOT) or not target.is_file():
                error(path.parent.name, f"missing skill dependency {name}")
            elif anchor and anchor not in heading_anchors(target.read_text(encoding="utf-8")):
                error(path.parent.name, f"missing heading {name}#{anchor}")
    runner = (ROOT / "tests/run.luau").read_text(encoding="utf-8")
    specs = sorted(p.stem for p in (ROOT / "tests").glob("*.spec.luau"))
    imports = sorted(re.findall(r'^\s*require\("\./([\w.-]+\.spec)"\)', runner, re.MULTILINE))
    if imports != specs:
        error("tests/run.luau", "register each spec exactly once using a relative require")
    routes = (ROOT / "AGENTS.md").read_text(encoding="utf-8").partition("## Fast routes")[2].split("\n## ", 1)[0]
    rows = [
        line for line in routes.splitlines()
        if line.startswith("|") and not line.startswith("|---") and not line.startswith("| Task |")
    ]
    if not rows:
        error("AGENTS.md", "Fast routes table has no task rows")
    for row in rows:
        cols = [col.strip() for col in row.strip().strip("|").split("|")]
        if len(cols) != 3 or not cols[0] or not cols[2]:
            error("AGENTS.md", f"malformed Fast routes row: {row}")
            continue
        links = [match.group(2) for match in LINK_RE.finditer(cols[1])]
        skill_links = [target for target in links if target.startswith("agent-skills/") and target.endswith("/SKILL.md")]
        doc_links = [target for target in links if not target.startswith("agent-skills/")]
        if not skill_links:
            error("AGENTS.md", f"Fast routes row '{cols[0]}' must link a skill in agent-skills/*/SKILL.md")
        if not doc_links:
            error("AGENTS.md", f"Fast routes row '{cols[0]}' must link at least one handbook guide or sample")
        for target in links:
            path_part, _, anchor = target.partition("#")
            resolved = (ROOT / path_part).resolve()
            if not resolved.is_relative_to(ROOT) or not resolved.is_file():
                error("AGENTS.md", f"Fast routes row '{cols[0]}' has missing file '{target}'")
            elif anchor and resolved.suffix == ".md" and anchor not in heading_anchors(resolved.read_text(encoding="utf-8")):
                error("AGENTS.md", f"Fast routes row '{cols[0]}' has missing anchor '{target}'")
    print(f"Checked {len(rows)} routes, {len(skills)} skills, {references} skill paths and {len(specs)} spec registrations.")


def main() -> int:
    check_routes_and_specs()
    check_readme_catalogue()
    check_verification_record()
    check_example_projects()
    sources = load_registry()
    registry_ids = check_registry(sources)
    anchors_cache: dict[Path, set[str]] = {}
    pages = [parse_page(path) for path in iter_markdown()]
    for page in pages:
        check_page(page, registry_ids, anchors_cache)

    cited = collect_citations()
    for source in sources:
        if source.get("id") not in cited:
            warn("research/sources.toml", f"source '{source.get('id')}' is not cited anywhere")
        if source.get("access") == "inaccessible" and source.get("id") in cited:
            for rel in cited[source["id"]]:
                if rel not in {"research/audits/2026-12-initial-source-audit.md", "research/queue.md"}:
                    error(rel, f"cites inaccessible source [S:{source['id']}] as support")

    expected = render_sources_md(sources, cited)
    if not SOURCES_MD.exists() or SOURCES_MD.read_text(encoding="utf-8") != expected:
        error("research/SOURCES.md", "out of date; run python3 scripts/build_sources.py")

    for line in warnings:
        print(line)
    for line in errors:
        print(line)
    print(f"\nChecked {len(pages)} pages and {len(sources)} sources: "
          f"{len(errors)} errors, {len(warnings)} warnings.")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
