# MarkDShare — Claude Code plugin

Publish markdown to [MarkDShare](https://markdshare.com) and get an instant, shareable web link — right from Claude. Free and anonymous, no account needed.

## Install

```
/plugin marketplace add henryikoh/markdshare-plugin
/plugin install markdshare@markdshare
```

Then just ask Claude:

> "Share this as a MarkDShare link."
> "Publish these notes and give me a link."

## What it does

Claude posts your markdown to MarkDShare's API and hands back a link like `https://markdshare.com/ab12cd34`.

- **Works without an account.** Those links **expire after 7 days** and content is capped at **50 KB**.
- **Log in for links that last.** Say "log in to MarkDShare", then press Connect in your browser. What you share is saved to your free account, which keeps 5 documents for good and any more for up to 30 days.
- Say "log out of MarkDShare" to disconnect, or remove Claude in your [account settings](https://markdshare.com/dashboard/settings).
- Anything shared is **public to anyone with the link** — don't publish secrets.

## How it works

The plugin bundles a `markdshare` skill that calls `POST https://api.markdshare.com/api/docs` with your markdown and returns `data.url`. No backend setup required — the API accepts anonymous documents.
