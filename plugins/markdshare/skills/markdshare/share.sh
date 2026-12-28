#!/usr/bin/env bash
# Publish a markdown file to MarkDShare and print the shareable URL.
#
#   share.sh <markdown-file> [title] [days]
#
# days is how long the link should work, or 0 to keep it for good. Without it,
# the account's plan decides.
#
# Uses the account connected with login.sh, or MARKDSHARE_TOKEN if it is set.
# With neither, the document is shared without an account, for up to 7 days.
set -euo pipefail

file="${1:?usage: share.sh <markdown-file> [title] [days]}"
title="${2:-}"
days="${3:-}"
api="${MARKDSHARE_API:-https://api.markdshare.com}"
case "$days" in
  *[!0-9]*) echo "The days must be a whole number, like 7." >&2; exit 1 ;;
esac
token_file="${XDG_CONFIG_HOME:-$HOME/.config}/markdshare/token"

token="${MARKDSHARE_TOKEN:-}"
if [ -z "$token" ] && [ -s "$token_file" ]; then
  token=$(cat "$token_file")
fi

# Build the JSON body with python so any markdown (quotes, newlines, backticks)
# is escaped correctly.
body_file=$(mktemp)
trap 'rm -f "$body_file"' EXIT
python3 - "$file" "$title" "$days" > "$body_file" <<'PY'
import json, sys
content = open(sys.argv[1], encoding="utf-8").read()
title = sys.argv[2] if len(sys.argv) > 2 else ""
doc = {"content": content}
if title:
    doc["title"] = title
if len(sys.argv) > 3 and sys.argv[3]:
    doc["expires_in_days"] = int(sys.argv[3])
print(json.dumps(doc))
PY

# The token goes through stdin, so it never shows up in the list of processes.
if [ -n "$token" ]; then
  auth="header = \"Authorization: Bearer $token\""
else
  auth=""
fi
printf '%s\n' "$auth" | curl -sS -m 60 -K - -X POST "$api/api/docs" \
  -H "Content-Type: application/json" \
  --data-binary "@$body_file" \
| MARKDSHARE_ANON="$([ -n "$token" ] || echo 1)" python3 -c '
import json, os, sys
try:
    d = json.load(sys.stdin)
except ValueError:
    sys.exit("MarkDShare error: no answer from the server. Try again shortly.")
if d.get("status"):
    print(d["data"]["url"])
    if d["data"].get("expires_at"):
        why = ""
        if os.environ.get("MARKDSHARE_ANON"):
            why = " (shared without an account)"
        elif d["data"].get("expires_by_plan"):
            why = " because this free account already keeps as many documents as it can"
        print("Note: this link expires on " + d["data"]["expires_at"][:10] + why + ".", file=sys.stderr)
else:
    sys.exit("MarkDShare error: " + d.get("message", "unknown"))'
