#!/bin/bash
# m391 (E-847): an interrupt while `using Pkg` validates its cache files (the checksum is read from an IOStream), then the process's
# normal exit: how many of K processes do not end within 40 s.   [BUILDS="vanilla next fix" K=12] exit.sh <log>
. "$(dirname "$0")/lib.sh"; export LOAD_MARK=1; log=$H/logs/$1.log; echo "# exit | $(date -Is) $(hostname)" | tee -a $log
for b in ${BUILDS:-vanilla next fix}; do n=0; ok=0; T=$(mktemp -d -p $R/wt/m391-depot)
  for k in $(seq ${K:-12}); do ( env $(envof $b) timeout -s KILL 40 setsid -w $(tree $b)/julia -t 2,0 --startup-file=no $H/prog/load.jl Pkg 0.$((100 + ${STEP:-6} * k)) > $T/$k 2>&1; echo "exit $?" >> $T/$k ) & done; wait
  echo "$b: $(cat $T/* | grep -c '^load:.*again: loaded') of ${K:-12} load the package again; do not end: $(cat $T/* | grep -c 'exit 137'); crash: $(cat $T/* | grep -c 'signal 11')" | tee -a $log; for x in $T/*; do grep -q "again: loaded\|exit 137\|signal 11" $x || { echo "$b, another end:"; grep -a . $x | head -12 | cut -c1-200; }; done | tee -a $log; rm -rf $T; done
