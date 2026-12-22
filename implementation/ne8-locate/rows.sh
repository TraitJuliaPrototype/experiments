#!/bin/bash
# Rows in the corpus's format, each in a process of its own, four at a time, with corpus.jl (the tripwire's count after each
# row, the frames read past the edges, the predicate's undecided answers); the bounds engine (SETTING=on) unless SETTING=off.
#     tools-local/onnode.sh -c 4 -t 2:00:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/rows.sh <label> [row prefixes…]
#     ROWS=<dir>     the rows (default ../must-refuse/rows: the corpus, with the review of ne5's rows and this stage's)
#     RUNNER=<file>  the runner (default corpus.jl; ctl_holds_ne5.jl: ne5's entry predicate restored, the tripwire's control)
source "$(dirname "$0")/common.sh"
label=$1; shift
ROWS=${ROWS:-$H/../must-refuse/rows}
if [ $# -gt 0 ]; then files=$(for x in "$@"; do ls $ROWS/$x*.jl 2>/dev/null; done | sort -u); else files=$(ls $ROWS/*.jl | sort); fi
out=$H/logs/rows-$label.log; T=$H/logs/tmp-$label; mkdir -p $T
$J --project=$LIB -e 'using TraitWorld; println("engine compiled in: ", isdefined(TraitWorld, :Bounds))' 2>&1 | tail -1
{ header; echo "=== rows of $ROWS, one process per row"; } > $out
# (restartable: a row whose output in $T ends its run, an "exit" line, is not run again after a preemption)
echo "$files" | xargs -P 4 -I{} bash -c "
  grep -q '^exit' $T/\$(basename {}).out 2>/dev/null && exit 0
  CORPUS_QUIET=1 CORPUS_DIR=$ROWS timeout 900 nice -n 10 $J --project=$LIB ${RUNNER:-$H/../ne6/corpus.jl} -v {} > $T/\$(basename {}).out 2>&1
  echo \"exit \$?\" >> $T/\$(basename {}).out"
for f in $files; do
  grep -v '^exit 0$' $T/$(basename $f).out | filt | grep -v '^\s*$\|^┌\|^│\|^└'
done >> $out; rm -rf $T
{ echo "rows: $(grep -c '^[A-Z].* PASS ' $out) of $(echo "$files" | wc -l) pass; $(grep -c 'XFAIL' $out) expected failures; FAIL: $(grep '^[A-Z][A-Z0-9]* .* FAIL ' $out | cut -d' ' -f1 | tr '\n' ' ')"
  echo "must refuse or report, refused by the bounds engine for its own reason: $(grep -E 'must (refuse|report)' $out | grep -c 'bounds, own reason'); by rule 10 at a not-yet result: $(grep -E 'must (refuse|report)' $out | grep -c 'bounds, rule 10 at a not-yet result'); only as not yet: $(grep -E 'must (refuse|report)' $out | grep -c 'bounds, not yet only')"
  echo "tripwire: $(grep -c '^  tripwire hit' $out) hits in $(grep -c '^  tripwire: ' $out) rows' processes; rows with hits: $(grep '^  tripwire: ' $out | grep -vc ', 0 hits')"
  echo "frames read past the edges with faults: $(grep '^  past the edges: ' $out | awk '{s+=$4} END {print s+0}'); the predicate's undecided answers: $(grep '^  past the edges: ' $out | awk '{s+=$9} END {print s+0}')"
  echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } >> $out
tail -5 $out
