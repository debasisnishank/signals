# signals.debasisnishank.com

A dated log of newly released open source: repositories that broke out, and
tools people shipped on Show HN, each filed under the day it first appeared.

The `/news` and `/ideas` pages come from the VPS curation run. CI collects
recent stories from ten publisher feeds, Product Hunt launches and Ask HN
threads into `feed-cache.json`. The existing `cmdc` model on the VPS selects
news and proposes mobile app ideas, storing them in `curated.json`. Every
public evidence URL is copied from collected source data. If curation fails,
the last saved brief stays on the site.

## iOS app

`ios/Signals` is a native SwiftUI client for the same daily news, repository
and app-idea data. Open `ios/Signals/Signals.xcodeproj` in Xcode, select an
iOS 17+ simulator or device, and run it. See its README for signing and data
details.

## How it works

`scripts/refresh-feeds.mjs` runs before `astro build` and writes
`src/data/feed-cache.json`. The page imports that JSON and performs no network
I/O, so a rendering build cannot fail or go blank because an API is down — a
failed fetch keeps the previous cached values and emits a warning annotation
instead.

GitHub Actions rebuilds daily at 06:00 UTC. The only credential is the workflow's
own `GITHUB_TOKEN`, used to raise the search API rate limit.

## The archive

The search window is rolling, so a repository drops out after three weeks even
though it was a real find. `feed-cache.json` therefore also keeps an `archive`
recording each item under the date it was **first** seen, and keeps it there —
that is what makes this a log rather than a leaderboard, and it is where the
"new today" badge and the "+N since" star deltas come from.

The archive only accumulates because the workflow commits the refreshed data
back after each run; a fresh CI checkout would otherwise discard it. Those
pushes use the default `GITHUB_TOKEN`, which does not trigger workflows, so
there is no loop. Entries older than 120 days are pruned.

## Filtering

Star charts are dominated by reading lists, roadmaps and interview prep, which
are popular but are not discoveries, so those are dropped rather than
down-ranked. Also dropped: descriptions that are mostly non-latin, and ones
selling rather than describing (pasted landing pages, price lists). Very short
descriptions are cut unless the repo is popular enough that terseness isn't the
signal.

## Local

```sh
npm install
npm run build     # refresh feeds, then build
npm run dev
```

Styling is deliberately standalone rather than copied from the main site — same
design tokens, only the lines this page needs. See `public/assets/css/site.css`.
