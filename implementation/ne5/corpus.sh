#!/bin/bash
# The must-refuse corpus (../must-refuse/rows, with the review of ne4's rows Q1 to Q29 and this stage's variants), each row
# in a process of its own, four at a time: the bounds engine (SETTING=on, the preference: the engine of every module's
# end) and the present engine (SETTING=off, the library as users get it), on julia ne3 and TraitWorld ne5.
#     tools-local/onnode.sh -c 4 -t 2:00:00 -m 24G -- bash wt/ne5-exp/implementation/ne5/corpus.sh <label> [bounds] [present] [-- rows…]
source "$(dirname "$0")/common.sh"
label=$1; shift
ROWS=$H/../must-refuse/rows
engines=(); while [ $# -gt 0 ] && [ "$1" != -- ]; do engines+=("$1"); shift; done; [ "$1" = -- ] && shift
[ ${#engines[@]} -eq 0 ] && engines=(bounds present)
if [ $# -gt 0 ]; then files=$(for x in "$@"; do ls $ROWS/$x*.jl 2>/dev/null; done | sort -u); else files=$(ls $ROWS/*.jl | sort); fi
for eng in "${engines[@]}"; do
  if [ $eng = bounds ]; then export SETTING=on; else export SETTING=off; fi
  source "$(dirname "$0")/common.sh"
  $J --project=$LIB -e 'using TraitWorld; println("engine compiled in: ", isdefined(TraitWorld, :Bounds))'
  out=$H/logs/corpus-$eng-$label.log; T=$H/logs/tmp-$eng-$label; mkdir -p $T
  { header; echo "=== engine $eng, one process per row"; } > $out
  echo "$files" | xargs -P 4 -I{} bash -c "
    CORPUS_QUIET=1 CORPUS_DIR=$ROWS timeout 900 nice -n 10 $J --project=$LIB $H/corpus.jl -v {} > $T/\$(basename {}).out 2>&1
    echo \"exit \$?\" >> $T/\$(basename {}).out"
  for f in $files; do
    grep -v '^exit 0$' $T/$(basename $f).out | filt | grep -v '^\s*$\|^┌\|^│\|^└'
  done >> $out; rm -rf $T
  { echo "rows: $(grep -c '^[A-Z].* PASS ' $out) of $(echo "$files" | wc -l) pass; $(grep -c 'XFAIL' $out) expected failures"
    echo "must refuse or report, refused by the bounds engine for its own reason: $(grep -E 'must (refuse|report)' $out | grep -c 'bounds, own reason'); by rule 10 at a not-yet result: $(grep -E 'must (refuse|report)' $out | grep -c 'bounds, rule 10 at a not-yet result'); only as not yet: $(grep -E 'must (refuse|report)' $out | grep -c 'bounds, not yet only')"
    echo "tripwire: $(grep -c '^  tripwire hit' $out) hits in $(grep -c '^  tripwire: ' $out) rows' processes; rows with hits: $(grep '^  tripwire: ' $out | grep -vc ', 0 hits')"
    echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } >> $out
  tail -4 $out
done
