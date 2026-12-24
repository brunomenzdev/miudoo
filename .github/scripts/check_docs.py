#!/usr/bin/env python3
"""Check relative Markdown links and heading anchors in the repository."""

from __future__ import annotations

import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
LINK_RE = re.compile(r"!?\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
HEADING_RE = re.compile(r"^#{1,6}\s+(.*?)\s*#*\s*$", re.MULTILINE)
FENCE_RE = re.compile(r"^```.*?^```", re.MULTILINE | re.DOTALL)


def slug(heading: str) -> str:
    heading = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", heading)
    heading = re.sub(r"[`*_~]", "", heading).strip().lower()
    heading = re.sub(r"[^\w\- ]", "", heading, flags=re.UNICODE)
    return heading.replace(" ", "-")


def anchors(path: Path) -> set[str]:
    text = FENCE_RE.sub("", path.read_text(encoding="utf-8"))
    result: set[str] = set()
    seen: dict[str, int] = {}
    for heading in HEADING_RE.findall(text):
        base = slug(heading)
        count = seen.get(base, 0)
        seen[base] = count + 1
        result.add(base if count == 0 else f"{base}-{count}")
    return result


def main() -> int:
    markdown = sorted(
        path
        for path in ROOT.rglob("*.md")
        if ".git" not in path.parts and ".scratch" not in path.parts
    )
    anchor_cache = {path: anchors(path) for path in markdown}
    errors: list[str] = []

    for source in markdown:
        text = FENCE_RE.sub("", source.read_text(encoding="utf-8"))
        for raw in LINK_RE.findall(text):
            target = raw.strip("<>")
            parts = urlsplit(target)
            if parts.scheme or target.startswith(("mailto:", "tel:")):
                continue
            relative = unquote(parts.path)
            destination = source if not relative else (source.parent / relative).resolve()
            try:
                destination.relative_to(ROOT)
            except ValueError:
                errors.append(f"{source.relative_to(ROOT)}: link escapes repo: {target}")
                continue
            if not destination.exists():
                errors.append(f"{source.relative_to(ROOT)}: missing target: {target}")
                continue
            fragment = unquote(parts.fragment)
            if fragment and destination.suffix.lower() == ".md":
                if fragment not in anchor_cache.get(destination, anchors(destination)):
                    errors.append(
                        f"{source.relative_to(ROOT)}: missing anchor #{fragment} in "
                        f"{destination.relative_to(ROOT)}"
                    )

    if errors:
        print("Documentation link check failed:")
        print("\n".join(f"- {error}" for error in errors))
        return 1
    print(f"Documentation links OK ({len(markdown)} Markdown files).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
