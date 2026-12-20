#!/bin/bash
# The must-refuse corpus (../must-refuse/rows), each row in a process of its own, four at a time: through the bounds
# engine (JULIA_TW_ENGINE=bounds) and through the present engine, on the ne4 builds with the engine compiled in.
#     tools-local/onnode.sh -c 4 -t 1:30:00 -m 24G -- bash wt/ne4-exp/implementation/ne4/corpus.sh <label> [bounds] [present]
source "$(dirname "$0")/common.sh"
label=$1; shift
ROWS=$H/../must-refuse/rows
# (the library compiled once, before the rows run in parallel)
$J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
for eng in ${@:-bounds present}; do
  out=$H/logs/corpus-$eng-$label.log; T=$H/logs/tmp-$eng-$label; mkdir -p $T
  { header; echo "=== engine $eng, one process per row"; } > $out
  ls $ROWS/*.jl | sort | xargs -P 4 -I{} bash -c "
    if [ $eng = bounds ]; then export JULIA_TW_ENGINE=bounds; fi
    CORPUS_QUIET=1 CORPUS_DIR=$ROWS timeout 600 nice -n 10 $J --project=$LIB $H/corpus.jl -v {} > $T/\$(basename {}).out 2>&1
    echo \"exit \$?\" >> $T/\$(basename {}).out"
  for f in $(ls $ROWS/*.jl | sort); do
    grep -v '^exit 0$' $T/$(basename $f).out | filt | grep -v '^\s*$\|^┌\|^│\|^└'
  done >> $out; rm -rf $T
  { echo "rows: $(grep -c '^[A-Z].* PASS ' $out) of $(ls $ROWS/*.jl | wc -l) pass; $(grep -c 'XFAIL' $out) expected failures"
    echo "refused by the bounds engine for its own reason: $(grep -c 'bounds, own reason' $out); by rule 10 at a result typed Any by a not yet: $(grep -c 'bounds, rule 10 at a not-yet result' $out); only as not yet: $(grep -c 'bounds, not yet only' $out)"
    echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } >> $out
  tail -3 $out
done
