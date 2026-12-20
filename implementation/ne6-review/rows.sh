#!/bin/bash
# The review's rows (rows/*.jl, the corpus's format), each in a process of its own, four at a time, with ../ne6/corpus.jl
# (the tripwire's count, the frames past both walks and the undecided answers after each row); the bounds engine (SETTING=on) unless SETTING=off.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne6r-exp/implementation/ne6-review/rows.sh <label> [row prefixes…]
#     ROWS=<dir> …: another directory of rows (the corpus's: ../must-refuse/rows)
#     RUNNER=<script> …: the runner (default ../ne6/corpus.jl; ctl_table.jl: the review's control of the tripwire)
source "$(dirname "$0")/common.sh"
label=$1; shift
ROWS=${ROWS:-$H/rows}
if [ $# -gt 0 ]; then files=$(for x in "$@"; do ls $ROWS/$x*.jl 2>/dev/null; done | sort -u); else files=$(ls $ROWS/*.jl | sort); fi
out=$H/logs/rows-$label.log; T=$H/logs/tmp-$label; mkdir -p $T
$J --project=$LIB -e 'using TraitWorld; println("engine compiled in: ", isdefined(TraitWorld, :Bounds))' 2>&1 | tail -1
{ header; echo "=== rows of $ROWS, one process per row"; } > $out
echo "$files" | xargs -P 4 -I{} bash -c "
  CORPUS_QUIET=1 CORPUS_DIR=$ROWS timeout 900 nice -n 10 $J --project=$LIB ${RUNNER:-$H/../ne6/corpus.jl} -v {} > $T/\$(basename {}).out 2>&1
  echo \"exit \$?\" >> $T/\$(basename {}).out"
for f in $files; do
  grep -v '^exit 0$' $T/$(basename $f).out | filt | grep -v '^\s*$\|^┌\|^│\|^└'
done >> $out; rm -rf $T
{ echo "rows: $(grep -c '^[A-Z].* PASS ' $out) of $(echo "$files" | wc -l) pass; $(grep -c 'XFAIL' $out) expected failures; FAIL: $(grep '^[A-Z][A-Z0-9]* .* FAIL ' $out | cut -d' ' -f1 | tr '\n' ' ')"
  echo "tripwire: $(grep -c '^  tripwire hit' $out) hits in $(grep -c '^  tripwire: ' $out) rows' processes"
  echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } >> $out
tail -3 $out
