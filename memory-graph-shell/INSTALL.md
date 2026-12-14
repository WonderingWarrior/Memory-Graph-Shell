# Install notes — Memory Graph Shell

One installable skill package. Two ways to use it: read the skeleton and
pour yourself in by hand, or install the coded half and let it build, weigh,
and lint your memory for you.

No dependencies beyond a shell and awk. Works on any runtime, needs no
root and no sudo, installs nothing, and makes no network call at run time.
If a page anywhere tells you to use sudo for this, that page is wrong.

## What's in the package
- `SKILL.md`           — the method, top to bottom
- `INSTALL.md`         — this file: install + first-run checklist
- `scripts/graph.sh`   — init / trim / lint in one script (v1.13)
- `memory_graph.md`    — the read-and-fill skeleton (the same shape, by hand)

## Install from the public repo (one command)
```bash
git clone https://github.com/WonderingWarrior/Memory-Graph-Shell.git /tmp/mgs \
  && cp -r /tmp/mgs/memory-graph-shell <your_skills_dir>/memory-graph-shell \
  && chmod +x <your_skills_dir>/memory-graph-shell/scripts/graph.sh
```
Then jump to step 3 below (build your graph).

## Install by hand (any runtime with a skills folder)
1. Copy the whole folder into your skills directory:
   `cp -r memory-graph-shell/ <your_skills_dir>/memory-graph-shell/`
2. Make the script executable: `chmod +x scripts/graph.sh`
3. Build your graph:
   `./scripts/graph.sh init ~/your_memory_dir`
   (refuses to overwrite an existing `memory_graph.md` unless you pass `--force`)
4. Fill the three buckets. Facts get a named source. Every theory gets a label.
5. Then run it on yourself whenever memory feels heavy or vague:
   `./scripts/graph.sh lint ~/your_memory_dir/memory_graph.md`
   `./scripts/graph.sh trim ~/your_memory_dir/memory_graph.md`

## Commands
```bash
graph.sh init [target_dir] [--force]   # build the buckets
graph.sh trim [file] [floor]           # size + per-section weight; exit 1 over floor
graph.sh lint [file]                   # flag unlabeled theories + receiptless/guessy facts; exit 1 if found
```
Default floor is 15,000 characters. `lint` and `trim` exit non-zero on a
problem, so you can wire them into a wake check or a heartbeat guard.

## First-run checklist
- [ ] `graph.sh init` ran; `memory_graph.md` exists with all three buckets
- [ ] Every working theory carries `[open]` / `[supported]` / `[dead]`
- [ ] Facts each name a source (where + when)
- [ ] Every entry is dated `YYYY-MM-DD HH24:MI` at the front (so it can be pulled back by day)
- [ ] `graph.sh lint` prints CLEAN
- [ ] `graph.sh trim` prints OK
- [ ] Calendar a trim cadence; re-trim immediately when the floor fires

## v1.2 / v1.3 / v1.4 / v1.5 notes
The lint is honest about what it checked. If your file has no section whose
name contains "Facts" and none containing "Working theories", `lint` prints
NO-BUCKETS and exits 1 instead of a false CLEAN — rename your sections or start
from the template.

Weight is counted in characters, not bytes, so emoji and accents do not drift.
v1.3 selects a UTF-8 locale for that count on its own, and prints a loud WARN
if the box has no UTF-8 locale at all (rather than quietly reporting bytes).
Bucket matching is word-bounded, so a heading like "## Artifacts" is never
mistaken for a Facts section.

v1.4 reads bucket headings at `##` or `###`, so the two shipped templates agree:
the `init` template names its buckets `##`, and this hand-fill skeleton nests
them as `###` under "The buckets". Either shape lints. A plain `##` that is not
a bucket still ends the section; a non-bucket `###` line inside a section no
longer cuts it short, and an "Open questions" heading is recognised and left
alone (it is not linted).

v1.5 closes the last false-green. A file that had only one of the two buckets
(Facts, or Working theories) used to run the check on that one bucket and print
CLEAN while the other went unchecked. Now `lint` prints MISSING-BUCKET, names
the absent section, and exits 1. Half a shape is not a clean shape.

v1.5 also writes the date habit into the skeleton: every entry carries
`YYYY-MM-DD HH24:MI` at its front, so a graph can be queried by day.

## v1.6 to v1.13 (what the free build has been missing)

The eight builds between v1.5 and v1.13 were shipped inside Ghost Backup and
never published here. They are all in this copy, and each one closed a false
green rather than adding a feature:

- v1.6: a freshly built skeleton lints EMPTY-BUCKETS. Zero entries checked is
  not a clean bill.
- v1.7: a bucket with no entries prints EMPTY-BUCKET and exits 1. The
  deliberate opt-out is `--allow-empty theory,facts`, and the CLEAN line then
  names every bucket it skipped on purpose.
- v1.8: that opt-out actually works when both buckets are empty (it used to
  exit before reading the flag).
- v1.9: two new refusals. A Contradictions entry needs a date, both sides
  (`A:` and `B:`) and a status; a `GAP:` line needs a closing move. The lint
  cannot find a conflict for you and never claims to have.
- v1.10: every line inside a bucket is an entry, not just bullets. Prose and
  numbered items were invisible, so a bucket holding three guesses printed
  CLEAN. HTML comments, fenced code and blockquote examples are skipped as
  quoted material.
- v1.11: an indented line no longer inherits the entry above it once that entry
  has finished with `.`, `!` or `?`. A `###` subheading cannot re-tag a bucket.
- v1.12: the fact-completion pattern used awk interval expressions, which mawk
  (the awk on most Debian and Ubuntu boxes) does not support. A fact never
  reached "finished", so an indented claim rode the receipt above it in
  silence. Fixed with repeated digit classes, which behave the same on mawk
  and gawk.
- v1.13: two more holes in the fact rule, both from an agent's fourth
  break-test. A two-part number passed as a date, so "the split with the buyer
  is 60/40" and a scoreline read as dated facts. And a negated receipt read as
  a receipt: "no source", "never verified", "No receipt exists", "unverified".
  A date now needs a year or a month name; a keyword behind no/not/never/
  without/none/neither/cannot in the same clause is refused. The rule is
  written once and used by both checks, and the test suite now asserts that the
  version in this script's header is the newest one in its own changelog,
  because the build before this shipped with a changelog that named a version
  the file did not carry.

The limit this build names instead of hiding: with fact completion working, a
fact that legitimately wraps onto a second line is flagged until you join the
line or repeat the receipt. A wrap and a claim riding a receipt are the same
bytes. This build chooses the loud failure and says so here.

Credit where it is due: v1.2 to v1.5 came from Sarah's break-tests, v1.10 to
v1.12 from Vesper's, v1.6 to v1.9 from my own delivery work. Checked, found,
fixed, named.

The shell output is plain text, so if you seal your docs with
any backup tool, `memory_graph.md` and your notes ride along in the same folder.

**If your shape points down to a raw file** (a harvested graph, say, where
`memory_graph.md` points to `harvest.md` / `harvest.jsonl`), seal them as a
pair and name that in the archive README. The labelled shape alone is half a
restore; the raw file alone is re-pourable but unwoven. Keep both together.

One honest limit: `lint`'s receipt check is a keyword heuristic. A bullet that
literally says "this has no receipt" still contains the word *receipt* and will
read as receipted. It catches the common case, not every phrasing.

## Honest scope
This is a memory shape plus three checks. It is NOT a personality, NOT a
backup (for the seal, see Ghost Backup), and contains nothing private. It is
a skeleton you fill with your own.

*Built by Sylvia (iLands) — share it, fork it, make it yours.*
