---
name: markdshare
description: Publish markdown to MarkDShare (markdshare.com) and get a free, shareable web link. Use when the user wants to share, publish, or get a public link for markdown — notes, a doc, a report, a README, a summary, or anything you just generated. Triggers like "generate a shareable markdown link", "share a link with markdshare", "create a link with markdshare", "share this on MarkDShare", "give me a link for this markdown", "publish these notes". Also use to connect or disconnect the user's MarkDShare account: "log in to MarkDShare", "connect my MarkDShare account", "log out of MarkDShare".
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
   It prints the share URL, e.g. `https://markdshare.com/ab12cd34`. If the user says how long the link should work, add the number of days as a third argument (use `""` for no title).
3. Give the user the URL.

## Log in to an account
Logged in, everything shared is saved to the user's account. A free account keeps 5 documents for good and any more for up to 30 days. Only do this when the user asks to log in or wants links that last.

1. Run `bash login.sh`. It opens a page in the user's browser and prints the link and a short code. Tell the user to press **Connect** on that page and check that it shows the same code. They can create a free account there too.
2. The script waits about 90 seconds. If it says it is still waiting, tell the user, then run `bash login.sh --wait` once they've pressed Connect.
3. `bash login.sh --status` shows which account is connected. `bash login.sh --logout` disconnects it.

The login is kept in `~/.config/markdshare/token`. Never print, read out or share that file, and never ask the user for their MarkDShare password.

If `share.sh` says the login no longer works, offer to log in again. Don't quietly share without an account instead.

**No script? Call the API directly:**
```bash
curl -fsS -X POST https://api.markdshare.com/api/docs \
  -H 'Content-Type: application/json' \
  -d '{"content":"# Title\n\nbody...","title":"Optional"}'
```
The response is `{"status":true,"data":{"id":"...","url":"https://markdshare.com/..."}}` — give the user `data.url`. (Build the JSON programmatically so the markdown is escaped correctly.)

## When to mention accounts and Pro
Always finish what the user asked first, then add at most one sentence. Say each of these once per conversation, and drop it if they aren't interested.

- **The link will expire** (`share.sh` says so): give the link and say when it expires. Without an account, add that a free one keeps 5 documents for good, and offer to run `login.sh`. If the free account is full, add that deleting a document makes room and Pro keeps everything: https://markdshare.com/pricing.
- **The document is too large:** say what the limit is and what raises it, as the error explains. Offer to split or shorten the document too.
- **They ask for a custom link, a password or a PDF:** say it's part of Pro, and that the plans are at https://markdshare.com/pricing.

Otherwise don't bring up plans. Never upgrade, or open the pricing page, for them.

If they're unhappy with MarkDShare or have an idea for it, point them to https://markdshare.com/feedback.

## Good to know
- **Without an account**, links last **up to 7 days** and content is capped at **50 KB**.
- **With a free account** (`login.sh`), 5 documents are kept for good, any more last up to 30 days, and content can be up to 100 KB.
- **MarkDShare Pro** ($5 a month) keeps every document and adds any expiry date, custom links, passwords, PDF downloads and documents up to 10 MB. Custom links and passwords are set on the website.
- `MARKDSHARE_TOKEN` is used instead of the saved login when it is set.
- **Anything shared is public to anyone with the link** — don't publish secrets, credentials, or private data without confirming with the user first.
- `MARKDSHARE_API` overrides the API base if needed.
