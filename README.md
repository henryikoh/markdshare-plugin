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

- **Free + anonymous** — no login.
- Free links **expire after 7 days**; content capped at **50 KB**.
- For **permanent links, custom slugs, or password protection**, upgrade to [MarkDShare Pro](https://markdshare.com) and set `MARKDSHARE_TOKEN`.
- Anything shared is **public to anyone with the link** — don't publish secrets.

## How it works

The plugin bundles a `markdshare` skill that calls `POST https://api.markdshare.com/api/docs` with your markdown and returns `data.url`. No backend setup required — the API accepts anonymous documents.
