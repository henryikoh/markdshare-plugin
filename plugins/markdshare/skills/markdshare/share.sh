#!/usr/bin/env bash
# Publish a markdown file to MarkDShare and print the shareable URL.
#
#   share.sh <markdown-file> [title]
#
# Free + anonymous (no token). For a Pro account, export MARKDSHARE_TOKEN to get
# permanent links / custom slugs / password protection.
set -euo pipefail

file="${1:?usage: share.sh <markdown-file> [title]}"
title="${2:-}"
api="${MARKDSHARE_API:-https://api.markdshare.com}"

# Build the JSON body with python so any markdown (quotes, newlines, backticks)
# is escaped correctly.
body=$(python3 - "$file" "$title" <<'PY'
import json, sys
content = open(sys.argv[1], encoding="utf-8").read()
title = sys.argv[2] if len(sys.argv) > 2 else ""
doc = {"content": content}
if title:
    doc["title"] = title
print(json.dumps(doc))
PY
)

auth=()
if [ -n "${MARKDSHARE_TOKEN:-}" ]; then
  auth=(-H "Authorization: Bearer ${MARKDSHARE_TOKEN}")
fi

curl -fsS -X POST "$api/api/docs" \
  -H "Content-Type: application/json" \
  ${auth[@]+"${auth[@]}"} \
  -d "$body" \
| python3 -c 'import sys,json; d=json.load(sys.stdin); print(d["data"]["url"]) if d.get("status") else sys.exit("MarkDShare error: "+d.get("message","unknown"))'
