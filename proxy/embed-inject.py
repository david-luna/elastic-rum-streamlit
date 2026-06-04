#!/usr/bin/env python3
"""Prepare inject assets and nginx template placeholder from an HTML inject file."""

from __future__ import annotations

import re
import sys
from pathlib import Path


def main() -> None:
    inject_path = Path(sys.argv[1])
    inject_dir = Path(sys.argv[2])
    template_path = Path(sys.argv[3])
    output_template_path = Path(sys.argv[4])

    html = inject_path.read_text()
    inject_dir.mkdir(parents=True, exist_ok=True)

    external_scripts = re.findall(
        r"<script\b[^>]*\bsrc=[\"'][^\"']+[\"'][^>]*>\s*</script>",
        html,
        flags=re.IGNORECASE,
    )
    inline_match = re.search(
        r"<script\b(?![^>]*\bsrc=)[^>]*>(.*?)</script>",
        html,
        flags=re.IGNORECASE | re.DOTALL,
    )

    parts: list[str] = []
    for tag in external_scripts:
        parts.append(tag.replace("'", "&#39;"))

    if inline_match:
        init_js = inline_match.group(1).strip()
        init_path = inject_dir / "init.js"
        init_path.write_text(init_js + "\n")
        parts.append('<script src="/__inject/init.js"></script>')

    snippet = "".join(parts)
    template = template_path.read_text()
    output_template_path.write_text(
        template.replace("__INJECT_HEAD_SNIPPET__", snippet)
    )


if __name__ == "__main__":
    main()
