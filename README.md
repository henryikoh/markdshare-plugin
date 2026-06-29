# MarkShare — Claude Code plugin

Publish markdown to [MarkShare](https://markdshare.com) and get an instant, shareable web link — right from Claude. Free and anonymous, no account needed.

## Install

```
/plugin marketplace add henryikoh/markshare-plugin
/plugin install markshare@markshare
```

Then just ask Claude:

> "Share this as a MarkShare link."
> "Publish these notes and give me a link."

## What it does

Claude posts your markdown to MarkShare's API and hands back a link like `https://markdshare.com/ab12cd34`.

- **Free + anonymous** — no login.
- Free links **expire after 7 days**; content capped at **50 KB**.
- For **permanent links, custom slugs, or password protection**, upgrade to [MarkShare Pro](https://markdshare.com) and set `MARKSHARE_TOKEN`.
- Anything shared is **public to anyone with the link** — don't publish secrets.

## How it works

The plugin bundles a `markshare` skill that calls `POST https://api.markdshare.com/api/docs` with your markdown and returns `data.url`. No backend setup required — the API accepts anonymous documents.
