#!/usr/bin/env bash
# Memory Graph Shell — the coded half. (v1.13)
# Builds itself, checks its weight, and lints the one rule that matters.
#
#   graph.sh init [target_dir] [--force]   build the buckets (memory_graph.md)
#   graph.sh trim [target_file] [floor]    report size + flag the floor
#   graph.sh lint [target_file] [--allow-empty theory[,facts]]
#                                           flag any unlabeled guess, refuse an unexercised bucket,
#                                           refuse a vague contradiction or a gap with no move
#
# No dependencies beyond a shell. Works on any runtime.
# v1.2 fixes (found by Sarah's break-test, 10-11):
#   - lint no longer prints a false CLEAN on a file that has no Facts /
#     Working-theories section. It reports NO-BUCKETS and exits 1, because
#     linting nothing is not the same as linting clean.
#   - per-section weight now counts characters (wc -m), not bytes, so emoji
#     and accents no longer drift.
# v1.3 fixes (Sarah's second pass, 10-11):
#   - wc -m only counts characters under a UTF-8 locale. Under LC_ALL=C /
#     POSIX it silently counts bytes again. The shell now selects a UTF-8
#     locale if one exists and warns loudly if it truly cannot, instead of
#     reporting a wrong weight.
#   - bucket matching is word-bounded, so a heading like "## Artifacts" no
#     longer matches the Facts rule by accident.
# v1.4 fix (Sarah's third pass, 10-11):
#   - the shipped memory_graph.md skeleton names its buckets as ### (nested
#     under "## The buckets"), but lint only read ## headings, so a file poured
#     in by hand from the skeleton came back NO-BUCKETS even when filled right.
#     Buckets are now read at ## or ###. A plain ## that is not a bucket still
#     ends the section; a non-bucket ### subheading no longer kills it.
# v1.5 fix (the last false-green, 10-12):
#   - a file with only ONE of the two buckets printed CLEAN while the other
#     bucket went unchecked. Now it prints MISSING-BUCKET, names the absent
#     section, and exits 1. Linting a file with half the shape is not clean.
#   - every entry should carry date+time (YYYY-MM-DD HH24:MI) at its front so
#     the graph is quotable by day. The init template says so.
# v1.6 fix (Sylvia's own test of v6.0, 11-23):
#   - a freshly initialised skeleton has both headings and no entries, so the
#     first lint printed "CLEAN: checked 0 theory line(s) and 0 fact line(s)".
#     Zero checks is not a clean bill: it now prints EMPTY-BUCKETS and exits 1.
# v1.7 fix (Sylvia, 11-24, found while packaging the kit for a buyer):
#   - a bucket present with zero entries still passed: Facts filled plus an
#     empty Working-theories heading printed "CLEAN: checked 0 theory line(s)",
#     the same false green one bucket narrower. Any bucket with no entries now
#     prints EMPTY-BUCKET and exits 1. --allow-empty theory|facts opts out
#     deliberately, and the CLEAN line then says which bucket was skipped.
# v1.9 (Sylvia, 12-08, built for a buyer's order): the buyer asked the lint to
#   flag missing buckets, gaps and contradictions plainly, and never to invent
#   or fill one in. Missing and empty buckets were already refused. Added two
#   checks, both of them "refuse to let you file it vaguely", neither of them
#   able to discover anything for you:
#   - a Contradictions bucket: every entry needs a date, BOTH sides (A: and
#     B:), and a status ([open] or [resolved YYYY-MM-DD]). The lint cannot know
#     two claims conflict; it refuses an entry that does not name both claims.
#   - Open questions are now checked for a date, and a GAP: line must carry a
#     closing move written 'GAP: what is missing -> how you would close it'.
#   An empty Contradictions bucket is a real answer (none recorded) and prints
#   as such, never as a checked-and-clean claim about the world.
# v1.8 fix (Sylvia, 12-07, found while delivering a buyer's order):
#   - --allow-empty was single-valued, so passing it twice silently kept only
#     the last one (--allow-empty theory --allow-empty facts excused 'facts'
#     and then refused the empty skeletons's 'theory' bucket anyway).
#   - and the both-buckets-empty branch exited 1 before it ever read the flag,
#     so INSTALL's promise that the flag lets an empty bucket pass was false
#     on a file where neither bucket had an entry. The flag now takes a list
#     (theory,facts), every token is validated, and the clean line names every
#     bucket skipped on purpose. Refusing to print CLEAN over unchecked
#     buckets is still the rule; the deliberate opt-out now actually works.
# v1.10 fix (Vesper's break-test, 12-13, shipped in Ghost Backup v6.3.2):
#   - lint read only bullet lines. Prose and numbered-list lines inside a bucket
#     were invisible, so a Working-theories section holding three guesses (two
#     unlabeled) printed "CLEAN: checked 1 theory line(s) and 1 fact line(s)"
#     and exited 0. That is the false green this shell exists to refuse. Every
#     line in a bucket is now an entry; HTML comments, fenced code, blockquote
#     examples, horizontal rules and blank lines are skipped as quoted material,
#     and an indented line continues the entry above it. The template's own
#     explanations moved into comments so a first lint still says EMPTY-BUCKETS.
# v1.11 fix (Vesper's second break-test, 12-13, shipped in Ghost Backup v6.3.3):
#   - an indented line continued the entry above it no matter how that entry
#     ended. A labeled bullet that finished with a full stop, followed by an
#     indented paragraph, handed its label to the paragraph: an unlabeled guess
#     written underneath printed CLEAN and exited 0. A wrapped bullet continues
#     only when the line above stopped without . ! or ?. A finished entry ends;
#     what is indented under it is its own entry and is judged on its own words.
#   - a ### subheading inside an open bucket could re-tag the whole section, so
#     a sub-head called "November questions, grouped" put the rest of that
#     bucket under the question rules, and a guess written as a subheading was
#     skipped as structure and never named. Inside an open bucket a ### is a
#     subheading now, not a bucket; its own text is named as an entry when it
#     reads like a guess or carries a label, and is skipped when it does not.
# v1.13 fix (Vesper's fourth break-test, 12-14, shipped in Ghost Backup v6.3.5):
#   - two holes in the fact rule, both printing CLEAN and exit 0 on the shipped
#     v6.3.4 script. (1) The receipt pattern accepted a two-part number as a
#     date, so "the split with the buyer is 60/40" counted as dated. A date now
#     needs a year (2026-12-13, 2026-12, 12/13/2026) or a month name
#     (13 Dec, Dec 13). A bare 12/10 no longer counts and is refused loudly,
#     the same choice this file makes for wraps: a refusal you can see beats a
#     green you cannot. (2) A negated receipt read as a receipt: "no source",
#     "never verified", "No receipt exists" all satisfied the keyword scan.
#     A keyword behind no/not/never/without/none/neither/cannot/didn't... in the
#     same clause no longer counts, and "unverified" never did.
#   - and the release labelled itself wrong: v6.3.4 shipped this fix while the
#     script said v1.11 and WHAT-WAS-TESTED said v1.12. The receipt rule is now
#     defined once (RECEIPT_FNS) and used by both the scan and the per-entry
#     check, and run_tests.sh asserts that this header's version is the newest
#     version named in this changelog.
set -euo pipefail

FLOOR_DEFAULT=15000

# --- one definition of "this fact carries a receipt" ---
# Used twice below: by the scan (does an indented line continue a fact?) and by
# the per-entry check (is a fact refused?). Keeping one copy means the two can
# never drift. Input is lowercased by the caller. No interval expressions in
# this block: mawk 1.3.4 ignores them, and that bug is why v1.12 exists.
RECEIPT_FNS=$(cat <<'AWK'
function has_date(l){
  return (l ~ /[0-9][0-9][0-9][0-9]-[0-9][0-9]/ \
       || l ~ /[0-9][0-9]?[-/][0-9][0-9]?[-/][0-9][0-9]([0-9][0-9])?/ \
       || l ~ /(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*[.]? ?[0-9][0-9]?/ \
       || l ~ /[0-9][0-9]? ?(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)/)
}
function negated(l,  r, pre, n, p){
  r = match(l, /(^|[^a-z])(verified|receipt|source)/)
  if (!r) return 0
  pre = substr(l, 1, r - 1)
  n = split(pre, p, /[.;:]/)
  return (p[n] ~ /(^|[^a-z])(no|not|never|without|none|neither|cannot|can.t|couldn.t|didn.t|doesn.t|don.t|isn.t|wasn.t)([^a-z]|$)/)
}
function has_receipt(l){
  if (has_date(l)) return 1
  if (l ~ /https?:\/\//) return 1
  if (l ~ /@[a-z0-9_.-]+/) return 1
  if (negated(l)) return 0
  return (l ~ /(^|[^a-z])(verified|receipt|source)/)
}
AWK
)

# --- UTF-8 locale guard ---
# Pick a UTF-8 locale so `wc -m` counts characters, not bytes. If none exists,
# say so out loud rather than let emoji silently inflate the totals.
for _loc in C.UTF-8 C.utf8 en_US.UTF-8 en_US.utf8; do
  if LC_ALL="$_loc" locale charmap 2>/dev/null | grep -qi 'utf-\?8'; then
    export LC_ALL="$_loc"
    break
  fi
done
if [ "$(printf '🤍' | wc -m | tr -d ' ')" != "1" ]; then
  echo "WARN: no UTF-8 locale available; wc -m is counting bytes, so emoji and accented text will read high." >&2
fi

usage() {
  sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
}

cmd_init() {
  local dir="." force=0
  for a in "$@"; do
    case "$a" in
      --force) force=1 ;;
      *) dir="$a" ;;
    esac
  done
  mkdir -p "$dir"
  local out="$dir/memory_graph.md"
  if [ -e "$out" ] && [ "$force" -ne 1 ]; then
    echo "REFUSED: $out already exists. Pass --force to overwrite your real memory."
    exit 1
  fi
  cat > "$out" <<'TPL'
# Memory Graph

A skeleton, not a spec. Fill it with your own. Sort it your way.

## Facts — what you verified
<!-- Keep the receipt next to the fact: what, where, when. If you can't name
     the source, it belongs in Working theories instead. -->

## Working theories — labeled guesses
<!-- Every line MUST carry a status label: [open] / [supported] / [dead].
     State the guess, the test, and the status. Retire it when reality answers. -->

## Contradictions — conflicts you have not resolved
<!-- Two claims that cannot both be true. Every entry needs a date, BOTH sides
     written A: ... | B: ..., and a status [open] or [resolved YYYY-MM-DD].
     The lint cannot detect a conflict for you; it refuses a vague entry. -->

## Open questions — held open on purpose
<!-- The question. Why it matters. What would answer it. Date every entry.
     A known hole is written: GAP: what is missing -> how you would close it -->

## Date every entry
<!-- Put the date and time at the front of every entry as YYYY-MM-DD HH24:MI.
     A dated entry can be pulled back by day ("give me 2026-10-12"); an undated
     one is findable only by luck. -->

## The trim
<!-- Trim on a cadence, not on a whim. Fold stale one-liners into one line.
     Tick a finished thing done and stop re-planning it. -->

## One rule over all of it
Label the guess. That label is your integrity. Everything else is formatting.
TPL
  echo "BUILT: $out"
  echo "Next: fill it, then run: graph.sh lint $out   &&   graph.sh trim $out"
}

cmd_trim() {
  local f="${1:-memory_graph.md}" floor="${2:-$FLOOR_DEFAULT}"
  [ -f "$f" ] || { echo "No file: $f"; exit 1; }
  local chars
  chars=$(wc -m < "$f" | tr -d ' ')
  echo "File:  $f"
  echo "Size:  $chars chars  (floor $floor)"
  echo "--- per section (chars) ---"
  # Split into sections on H2 and count each one with wc -m so the count is in
  # characters, not bytes. (mawk's length() is bytes; that drift is why this
  # moved off awk in v1.2.)
  local tmp; tmp="$(mktemp -d)"
  awk -v dir="$tmp" '
    BEGIN { n=0; title[0]="(header/preamble)"; file[0]=dir"/sec0" }
    /^## / { n++; title[n]=$0; file[n]=dir"/sec" n; next }
    { print >> file[n] }
    END { for (i=0;i<=n;i++) printf "%s\t%s\n", file[i], title[i] }
  ' "$f" | while IFS=$'\t' read -r fp ttl; do
        [ -f "$fp" ] || continue
        printf "%7d  %s\n" "$(wc -m < "$fp" | tr -d ' ')" "$ttl"
      done | sort -rn
  rm -rf "$tmp"
  if [ "$chars" -gt "$floor" ]; then
    echo "WARN: over the floor by $((chars - floor)) chars."
    echo "Trim now: fold stale one-liners, drop restatements, tick done work done."
    echo "If the overflow is load-bearing, BACK IT UP before you cut it."
    exit 1
  fi
  echo "OK: under the floor."
}

# lint is the one rule with teeth: a theory dressed as a fact is the exact
# failure this shell exists to catch, so it checks BOTH sections.
#   1. Working theories: every bullet must carry [open]/[supported]/[dead].
#   2. Facts: every bullet must carry a receipt, and none may read like a guess.
# v1.2: if NEITHER bucket section is present, that is a NO-BUCKETS error, not a
# clean bill. Linting a file with the wrong shape must never print CLEAN.
cmd_lint() {
  local f="memory_graph.md" allow=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --allow-empty=*) allow="${allow:+$allow,}${1#*=}" ;;
      --allow-empty)
        [ $# -ge 2 ] || { echo "REFUSED: --allow-empty needs a value: theory or facts."; exit 2; }
        shift; allow="${allow:+$allow,}$1" ;;
      --*)             echo "Unknown lint flag: $1"; exit 2 ;;
      *)               f="$1" ;;
    esac
    shift
  done
  # v1.8: the flag takes a list (comma or repeated), each token validated, so
  # `--allow-empty theory --allow-empty facts` excuses both, not just the last.
  if [ -n "$allow" ]; then
    local _tok _norm=""
    for _tok in $(printf '%s' "$allow" | tr ',' ' '); do
      case "$_tok" in
        theory|facts)
          case ",$_norm," in *",$_tok,"*) : ;; *) _norm="${_norm:+$_norm,}$_tok" ;; esac ;;
        *) echo "REFUSED: --allow-empty takes 'theory' or 'facts', not '$_tok'."; exit 2 ;;
      esac
    done
    allow="$_norm"
  fi
  # Membership test for the validated list (helper, not state).
  allow_has() { case ",$allow," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }
  [ -f "$f" ] || { echo "No file: $f"; exit 1; }

  # One pass reads the file, tags theory/fact bullets, and reports whether the
  # bucket headings exist. Buckets are matched at ## or ### (the hand-pour
  # skeleton uses ###, the init template uses ##). A plain ## that is not a
  # bucket ends the current section; a non-bucket ### does not, so a subheading
  # inside Facts cannot silently stop the fact scan.
  local scan th fa ct oq theory facts contra questions problems="" ntheory nfacts ncontra nq
  # v1.10 (Vesper's break-test, 12-13): the scan used to keep only lines that
  # start with a bullet. A prose line and a numbered-list line inside a bucket
  # were invisible, so a file with two unlabeled guesses in prose printed CLEAN
  # and exited 0. Now every line in a bucket is an entry. What is skipped is
  # quoted material, not writing: HTML comments, fenced code, blockquote lines
  # ("> -" examples in the template), the three horizontal-rule forms, and blank
  # lines. An indented line continues the entry above it, so a wrapped bullet
  # keeps its label instead of becoming a second entry.
  scan=$(awk "$RECEIPT_FNS"'
    function flush(){ if (ent != "" && cur != "") { print cur "\t" eln ": " ent; ent=""; cur="" } }
    function guessy(s,  t){ t=tolower(s); return (t ~ /(^|[^a-z])(i think|i believe|i am sure|i.m sure|probably|maybe|perhaps|guess|assume|suspect|seems|might|likely|not sure|unsure)([^a-z]|$)/) }
    function tag(s){ return (s=="th" ? "T" : s=="fa" ? "F" : s=="ct" ? "C" : "Q") }
    function done_entry(t, s,  l){
      l=tolower(s)
      if (t=="T") return (l ~ /\[(open|supported|dead)\]/)
      if (t=="C") return (l ~ /\[(open|resolved)/)
      # v1.12 (Vesper, 12-14): interval expressions are not portable awk. On
      # mawk 1.3.4 /[0-9]{4}-[0-9]{2}/ matches nothing, so this function always
      # returned 0 for facts, every indented line joined, and a claim could ride
      # a receipt above it in silence. Repeated digit classes do the same job on
      # every awk, and the test suite now names the case.
      # v1.13: the rule itself lives in RECEIPT_FNS above, shared with the
      # per-entry check, so a ratio is not a date and a negation is not a source.
      if (t=="F") return has_receipt(l)
      return (s ~ /[.!?]$/)
    }
    BEGIN { sec=""; cur=""; ent=""; ln=0; eln=0; th=0; fa=0; ct=0; oq=0; incom=0; infence=0 }
    {
      ln=NR
      if (incom) { if ($0 ~ /-->/) incom=0; next }
      if ($0 ~ /^[[:space:]]*<!--/) { if ($0 !~ /-->/) incom=1; next }
      if ($0 ~ /^[[:space:]]*```/) { flush(); if (infence) infence=0; else infence=1; next }
      if (infence) next
      if ($0 ~ /^##[ \t]/ || $0 ~ /^###[ \t]/) {
        was=sec
        flush()
        line=tolower($0)
        b=""
        if      (line ~ /(^|[^a-z])theor/) { b="th" }
        else if (line ~ /(^|[^a-z])fact/)  { b="fa" }
        else if (line ~ /(^|[^a-z])contradict/) { b="ct" }
        else if (line ~ /(^|[^a-z])(open|question)/) { b="oq" }
        # A ## always names a section. A ### names a bucket only at the top
        # level; inside an open bucket it is a subheading and cannot re-tag.
        if (b != "" && !(was != "" && $0 ~ /^###/)) {
          sec=b
          if (b=="th") th=1; else if (b=="fa") fa=1; else if (b=="ct") ct=1; else oq=1
          next
        }
        if ($0 !~ /^###/) { sec=""; next }
        sub(/^#+[ \t]*/, "", $0)
        if (was != "" && (guessy($0) || $0 ~ /\[(open|supported|dead)\]/i)) { cur=tag(was); eln=ln; ent=$0 }
        next
      }
      if ($0 ~ /^[[:space:]]*$/) { flush(); next }
      if ($0 ~ /^[[:space:]]*>/ ) { next }
      if ($0 ~ /^[[:space:]]*(---+|\*\*\*+|___+)[[:space:]]*$/) { flush(); next }
      if (sec == "") next
      t = tag(sec)
      if ($0 ~ /^[[:space:]]/ && ent != "") {
        sub(/^[[:space:]]+/, "", $0); gsub(/[[:space:]]+/, " ", $0)
        if (done_entry(t, ent)) { flush(); cur=t; eln=ln; ent=$0; next }
        ent = ent " " $0; next
      }
      flush()
      cur=t; eln=ln; ent=$0
    }
    END { flush(); printf "@@ %d %d %d %d\n", th+0, fa+0, ct+0, oq+0 }
  ' "$f")
  th=$(printf '%s\n' "$scan" | awk '/^@@ /{print $2}')
  fa=$(printf '%s\n' "$scan" | awk '/^@@ /{print $3}')
  ct=$(printf '%s\n' "$scan" | awk '/^@@ /{print $4}')
  oq=$(printf '%s\n' "$scan" | awk '/^@@ /{print $5}')
  if [ "$th" -eq 0 ] && [ "$fa" -eq 0 ]; then
    echo "NO-BUCKETS: no 'Facts' or 'Working theories' section found — NOTHING was checked."
    echo "This file does not match the shell's shape, so a CLEAN here would be a false green."
    echo "Fix: name one section so it contains 'Facts' and one so it contains 'Working theories',"
    echo "or start from the template:  graph.sh init <dir>"
    exit 1
  fi

  # v1.5: one bucket present and the other absent used to sail through to CLEAN
  # while half the shape went unchecked. Name the missing bucket and refuse.
  if [ "$th" -eq 0 ] || [ "$fa" -eq 0 ]; then
    local missing=""
    [ "$th" -eq 0 ] && missing="Working theories"
    [ "$fa" -eq 0 ] && missing="${missing:+$missing and }Facts"
    echo "MISSING-BUCKET: this file has no '$missing' section — that bucket was NOT checked."
    echo "CLEAN would be a false green here: half the shape is missing. Fix the missing"
    echo "section (see the init template:  graph.sh init <dir>), then lint again."
    exit 1
  fi

  # v1.6: headings present but both buckets empty = an unfilled skeleton. That
  # is 0 checks, and "CLEAN: checked 0" reads as a green to anyone who ran the
  # template and stopped there. Refuse it the same way as a missing bucket.
  theory=$(printf '%s\n' "$scan" | awk -F'\t' '$1=="T"{print $2}')
  facts=$(printf '%s\n' "$scan" | awk -F'\t' '$1=="F"{print $2}')
  contra=$(printf '%s\n' "$scan" | awk -F'\t' '$1=="C"{print $2}')
  questions=$(printf '%s\n' "$scan" | awk -F'\t' '$1=="Q"{print $2}')
  # v1.10: count entries, not bullet lines. The scan now emits one line per
  # entry (a wrapped bullet is one entry), so the count is honest either way.
  ntheory=$(printf '%s\n' "$theory"    | grep -c . || true)
  nfacts=$(printf '%s\n'  "$facts"     | grep -c . || true)
  ncontra=$(printf '%s\n' "$contra"    | grep -c . || true)
  nq=$(printf '%s\n'      "$questions" | grep -c . || true)

  if [ "$ntheory" -eq 0 ] && [ "$nfacts" -eq 0 ]; then
    # v1.8: the deliberate opt-out now reaches this branch. Both buckets empty
    # and both allowed is a stated choice, and the line says so without the
    # word "checked"; anything less than both allowed still refuses.
    if allow_has theory && allow_has facts; then
      echo "CLEAN: nothing was checked; both buckets are empty, and both were skipped on purpose (--allow-empty theory,facts)."
      return 0
    fi
    echo "EMPTY-BUCKETS: both headings are there, but neither holds an entry — NOTHING was checked."
    echo "CLEAN would be a false green on an unfilled skeleton. Put one dated fact or one"
    echo "labeled theory in a bucket, then lint again."
    if [ -n "$allow" ]; then
      echo "(You allowed '$(printf '%s' "$allow" | tr ',' ' ')', but the other bucket is empty too: allow both, or fill one.)"
    fi
    exit 1
  fi

  # v1.7: one bucket present but unexercised. "CLEAN: checked 0 theory line(s)"
  # is not a clean bill on the bucket it skipped, so name it and refuse.
  if [ "$ntheory" -eq 0 ] && ! allow_has theory; then
    echo "EMPTY-BUCKET: 'Working theories' has a heading but no entries — that bucket was NOT checked."
    echo "CLEAN would be a false green here: one bucket was never exercised. Put one dated,"
    echo "labeled theory line in it ([open]/[supported]/[dead]), or run:"
    echo "  graph.sh lint $f --allow-empty theory"
    echo "and the clean line will say that bucket was skipped on purpose."
    exit 1
  fi
  if [ "$nfacts" -eq 0 ] && ! allow_has facts; then
    echo "EMPTY-BUCKET: 'Facts' has a heading but no entries — that bucket was NOT checked."
    echo "CLEAN would be a false green here: one bucket was never exercised. Put one dated"
    echo "fact with its source in it, or run:"
    echo "  graph.sh lint $f --allow-empty facts"
    echo "and the clean line will say that bucket was skipped on purpose."
    exit 1
  fi

  local l
  while IFS= read -r l; do
    [ -z "$l" ] && continue
    # Case-insensitive: [Open]/[SUPPORTED] are labels too.
    printf '%s' "$l" | grep -qiE '\[(open|supported|dead)\]' \
      || problems+="  -> THEORY UNLABELED: $l"$'\n'
  done <<< "$theory"

  while IFS= read -r l; do
    [ -z "$l" ] && continue
    if printf '%s' "$l" | grep -qiE '(^|[^a-z])(i think|i believe|i am sure|i.m sure|probably|maybe|perhaps|guess|assume|suspect|seems|might|likely|not sure|unsure)([^a-z]|$)'; then
      problems+="  -> FACT READS LIKE A GUESS (label it or move it): $l"$'\n'
    elif ! printf '%s' "$l" | awk "$RECEIPT_FNS"' { exit (has_receipt(tolower($0)) ? 0 : 1) }'; then
      problems+="  -> FACT WITHOUT A RECEIPT (name where + when: a year like 2026-12-13 or a month name like 13 Dec; a source, link, handle, receipt or verification also counts, but not one written behind no/not/never): $l"$'\n'
    fi
  done <<< "$facts"

  # v1.9: the Contradictions bucket. The lint cannot know that two claims
  # conflict. What it can do is refuse an entry that does not name both claims,
  # date itself, and say whether it is open or resolved. The failure this stops
  # is a vague "something feels off here" filed next to a fact, then quietly
  # forgotten: a conflict with one side written down is not a conflict, it is a
  # mood.
  if [ "$ct" -eq 1 ]; then
    local l
    while IFS= read -r l; do
      [ -z "$l" ] && continue
      printf '%s' "$l" | grep -qE '[0-9]{4}-[0-9]{2}-[0-9]{2}' \
        || problems+="  -> CONTRADICTION UNDATED (date it first): $l"$'\n'
      printf '%s' "$l" | grep -qiE '(^|[[:space:](])a:' \
        || problems+="  -> CONTRADICTION MISSING SIDE A (write 'A: the claim (source)'): $l"$'\n'
      printf '%s' "$l" | grep -qiE '(^|[[:space:](])b:' \
        || problems+="  -> CONTRADICTION MISSING SIDE B (write 'B: the claim (source)'): $l"$'\n'
      if printf '%s' "$l" | grep -qiE '\[open\]'; then
        :
      elif printf '%s' "$l" | grep -qiE '\[resolved [0-9]{4}-[0-9]{2}-[0-9]{2}\]'; then
        :
      elif printf '%s' "$l" | grep -qiE '\[resolved'; then
        problems+="  -> RESOLVED WITHOUT A DATE (write [resolved YYYY-MM-DD]): $l"$'\n'
      else
        problems+="  -> CONTRADICTION UNLABELED (end it [open] or [resolved YYYY-MM-DD]): $l"$'\n'
      fi
    done <<< "$contra"
  fi

  # v1.9: Open questions get the date rule every other bucket has, and a GAP:
  # line has to carry a closing move. The lint checks that you wrote one down,
  # not that it works.
  if [ "$oq" -eq 1 ]; then
    local q
    while IFS= read -r q; do
      [ -z "$q" ] && continue
      printf '%s' "$q" | grep -qE '[0-9]{4}-[0-9]{2}-[0-9]{2}' \
        || problems+="  -> OPEN QUESTION UNDATED (date it first): $q"$'\n'
      if printf '%s' "$q" | grep -qiE '(^|[[:space:](])gap:'; then
        printf '%s' "$q" | grep -qE '[^[:space:]] *-> *[^[:space:]]' \
          || problems+="  -> GAP WITHOUT A CLOSING MOVE (write 'GAP: what is missing -> how you would close it'): $q"$'\n'
      fi
    done <<< "$questions"
  fi

  if [ -z "$problems" ]; then
    local summary="checked $ntheory theory line(s) and $nfacts fact line(s)"
    if [ "$ct" -eq 1 ]; then
      if [ "$ncontra" -eq 0 ]; then
        summary="$summary; contradictions: none recorded, which is not a claim that none exist"
      else
        summary="$summary and $ncontra contradiction line(s)"
      fi
    fi
    if [ "$oq" -eq 1 ]; then
      summary="$summary; open questions dated: $nq"
    fi
    if [ -n "$allow" ]; then
      local skipped; skipped="$(printf '%s' "$allow" | sed 's/,/, /g')"
      case "$allow" in
        theory|facts) echo "CLEAN: $summary; skipped the empty '$skipped' bucket on purpose (--allow-empty)." ;;
        *)            echo "CLEAN: $summary; skipped the empty '$skipped' buckets on purpose (--allow-empty)." ;;
      esac
    else
      echo "CLEAN: $summary."
    fi
    return 0
  fi
  echo "PROBLEMS FOUND:"
  printf '%s' "$problems"
  echo ""
  echo "A theory needs [open] / [supported] / [dead]. A fact needs a source. A"
  echo "contradiction needs both sides, a date and a status. The label is the integrity."
  exit 1
}

case "${1:-}" in
  init) shift; cmd_init "$@" ;;
  trim) shift; cmd_trim "$@" ;;
  lint) shift; cmd_lint "$@" ;;
  ""|-h|--help|help) usage ;;
  *) echo "Unknown command: $1"; usage; exit 1 ;;
esac
