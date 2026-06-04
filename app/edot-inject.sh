#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INJECT_FILE="${INJECT_FILE:-${SCRIPT_DIR}/edot-script.html}"

if [[ ! -f "$INJECT_FILE" ]]; then
  echo "Error: injection file not found: $INJECT_FILE" >&2
  exit 1
fi

STREAMLIT_DIR="$(python3 - <<'PY'
import os
import streamlit

print(os.path.dirname(streamlit.__file__))
PY
)" || {
  echo "Error: could not locate Streamlit installation (is streamlit installed?)" >&2
  exit 1
}

if [[ -f "${STREAMLIT_DIR}/static/index.html" ]]; then
  INDEX_HTML="${STREAMLIT_DIR}/static/index.html"
else
  INDEX_HTML="$(find "$STREAMLIT_DIR" -name 'index.html' -type f -print -quit || true)"
fi

if [[ -z "${INDEX_HTML:-}" || ! -f "$INDEX_HTML" ]]; then
  echo "Error: index.html not found under Streamlit package at $STREAMLIT_DIR" >&2
  exit 1
fi

if grep -q 'elastic-otel-browser' "$INDEX_HTML"; then
  echo "EDOT script already present in $INDEX_HTML"
  exit 0
fi

python3 - "$INDEX_HTML" "$INJECT_FILE" <<'PY'
import pathlib
import sys

index_path = pathlib.Path(sys.argv[1])
inject_path = pathlib.Path(sys.argv[2])
inject_content = inject_path.read_text()
html = index_path.read_text()

lower = html.lower()
head_pos = lower.find("<head")
if head_pos == -1:
    raise SystemExit("Error: <head> tag not found in index.html")

head_end = html.find(">", head_pos)
if head_end == -1:
    raise SystemExit("Error: malformed <head> tag in index.html")

insert_at = head_end + 1
updated = html[:insert_at] + "\n" + inject_content + html[insert_at:]
index_path.write_text(updated)
print(f"Injected EDOT script into {index_path}")
PY
