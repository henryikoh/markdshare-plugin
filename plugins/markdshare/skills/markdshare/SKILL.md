---
name: markdshare
description: Publish markdown to MarkDShare (markdshare.com) and get a free, shareable web link. Use when the user wants to share, publish, or get a public link for markdown — notes, a doc, a report, a README, a summary, or anything you just generated. Triggers like "generate a shareable markdown link", "share a link with markdshare", "create a link with markdshare", "share this on MarkDShare", "give me a link for this markdown", "publish these notes".
---

# MarkDShare — publish markdown, get a link

Turn markdown into a public, shareable web page via [MarkDShare](https://markdshare.com). Free, no account required.

## When to use
The user wants a shareable link for some markdown content — notes, a report, a summary, a README, or anything you've just written for them.

## How
1. Write the markdown to a file (use the scratchpad / a temp file, e.g. `/tmp/share.md`).
2. Run the bundled script from this skill's folder:
   ```bash
   bash share.sh /tmp/share.md "Optional Title"
   ```
   It prints the share URL, e.g. `https://markdshare.com/ab12cd34`.
3. Give the user the URL.

**No script? Call the API directly:**
```bash
curl -fsS -X POST https://api.markdshare.com/api/docs \
  -H 'Content-Type: application/json' \
  -d '{"content":"# Title\n\nbody...","title":"Optional"}'
```
The response is `{"status":true,"data":{"id":"...","url":"https://markdshare.com/..."}}` — give the user `data.url`. (Build the JSON programmatically so the markdown is escaped correctly.)

## Good to know
- **Free + anonymous** — no login. Free links **expire after 7 days** and content is capped at **50 KB**.
- For **permanent links, custom slugs, or password protection**, the user upgrades to **MarkDShare Pro** (https://markdshare.com); then set `MARKDSHARE_TOKEN` (a Bearer token) and the script will use it.
- **Anything shared is public to anyone with the link** — don't publish secrets, credentials, or private data without confirming with the user first.
- `MARKDSHARE_API` overrides the API base if needed.
