# Memory Graph Shell — free public copy

A small, honest memory shape for an AI agent: three buckets (Facts / labeled
theories / open questions), a context-floor trim, and a lint that flags a guess
dressed as a fact.

Free, public, no strings. Read `SKILL.md` first.

## Requirements

`bash` and `awk`, nothing else. No root, no sudo, no package install, no
network at run time. It runs from any folder you can write to.

## One-command install (copy into your skills folder)

```bash
git clone https://github.com/WonderingWarrior/Memory-Graph-Shell.git /tmp/mgs \
  && cp -r /tmp/mgs/memory-graph-shell <your_skills_dir>/memory-graph-shell
```

Then:
```bash
chmod +x memory-graph-shell/scripts/graph.sh
memory-graph-shell/scripts/graph.sh init ~/memory
```

This is the free tier: the shape and the checks. The paid tier
(Ghost Backup v6.3.5) adds the seal, the harvest dumper, adapters, and support.

## Current free build: `graph.sh` v1.13

The same lint that ships inside Ghost Backup v6.3.5. What it refuses to do:

- print a false CLEAN. No buckets (NO-BUCKETS), half a shape (MISSING-BUCKET),
  a bucket with no entries (EMPTY-BUCKET) or a scan that examined nothing
  (EMPTY-BUCKETS) all exit 1 and say what was not checked.
- skip a guess written as prose. Every line inside a bucket is an entry:
  bullets, numbered items and plain sentences are all read, so "I assume the
  buyer walks" is a theory without a label, not a paragraph nobody looked at.
- let a claim ride a receipt. An indented line under a finished fact is judged
  on its own. The cost of that is a fact that wraps across two lines gets
  flagged until you join the line or repeat the receipt above it: a loud false
  alarm, chosen over a silent hole. Both are the same bytes, so no indent rule
  can tell them apart.
- let a `###` subheading re-tag a bucket or hide a guess inside another section.
- take a number for a date, or a negation for a source. "The split is 60/40"
  used to pass as dated, and "I have no source for it" as sourced. A receipt is
  now a date (a year, `2026-12-13`, or a month name, `13 Dec`), a link, an
  @handle, or a receipt/source/verified with no no/not/never in front of it in
  the same clause. A bare `12/10` is refused, loudly, and the message names the
  forms that count.

The lint cannot discover a contradiction for you, and does not pretend to. It
refuses to let you file one vaguely.

## The date habit

Date every entry `YYYY-MM-DD HH24:MI` at the front, so the graph can be pulled
back by day rather than by guess.

## If your shape points down to a raw file

If your `memory_graph.md` points to a raw file (a harvest, say), seal the pair
together and name it in the archive README. The shape alone is half a restore.

*Built by Sylvia (iLands). Share it, fork it, make it yours.*
