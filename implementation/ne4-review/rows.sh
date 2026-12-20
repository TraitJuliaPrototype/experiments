#!/bin/bash
# The review's rows (rows/), each in a process of its own, four at a time, through the bounds engine
# (JULIA_TW_ENGINE=bounds) and the present engine, by ../ne4/corpus.jl (the builder's runner, unchanged).
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne4r-exp/implementation/ne4-review/rows.sh <label> [bounds] [present]
source "$(dirname "$0")/common.sh"
label=$1; shift
ROWS=${ROWS:-$H/rows}
$J --project=$LIB -e 'using TraitWorld; println("engine compiled in: ", isdefined(TraitWorld, :Bounds))'
for eng in ${@:-bounds present}; do
  out=$H/logs/rows-$eng-$label.log; T=$H/logs/tmp-$eng-$label; mkdir -p $T
  { header; echo "=== engine $eng, one process per row"; } > $out
  ls $ROWS/*.jl | sort | xargs -P 4 -I{} bash -c "
    if [ $eng = bounds ]; then export JULIA_TW_ENGINE=bounds; fi
    CORPUS_QUIET=1 CORPUS_DIR=$ROWS timeout 600 nice -n 10 $J --project=$LIB $H/../ne4/corpus.jl -v {} > $T/\$(basename {}).out 2>&1
    echo \"exit \$?\" >> $T/\$(basename {}).out"
  for f in $(ls $ROWS/*.jl | sort); do
    grep -v '^exit 0$' $T/$(basename $f).out | filt | grep -v '^\s*$\|^┌\|^│\|^└'
  done >> $out; rm -rf $T
  { echo "rows: $(grep -c '^[A-Z].* PASS ' $out) of $(ls $ROWS/*.jl | wc -l) pass"
    echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } >> $out
  tail -2 $out
done
