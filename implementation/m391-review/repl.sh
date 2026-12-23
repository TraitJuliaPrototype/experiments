#!/bin/bash
# m391-review (E-872): prog/repl.py over builds.   [BUILDS="vanilla next fix" CASES="slowio …" K=2 PRESS=1 EVERY=0.3 AT=1.0] repl.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; T=$(mktemp -d -p $R/wt/m391r-depot); head_ "repl presses ${PRESS:-1} every ${EVERY:-0.3} s, first at ${AT:-1.0} s ${EXTRA:-}" >> $log
for b in ${BUILDS:-vanilla next fix}; do warm $b; echo "# $b: $(rev_ $b)" >> $log
  for c in ${CASES:-slowio slowio+bg slowspin slowspin+bg sleep sleep+bg loop compile refl async spawn}; do for k in $(seq ${K:-2}); do
    D=$T/$b.$c.$k; mkdir -p $D
    echo "env $(envof $b | sed "s#JULIA_DEPOT_PATH=#JULIA_DEPOT_PATH=$( [[ $c = pre* ]] && echo $D:)#") AT=${AT:-1.0} HEAVY=$H/prog/heavy.jl JULIA_NUM_PRECOMPILE_TASKS=1 ${EXTRA:-X=1} timeout -s KILL 200 python3 $H/prog/repl.py $(tree $b)/julia $c ${PRESS:-1} ${EVERY:-0.3} 2>&1 | tail -3 | sed 's/^/$b $k: /'"; done; done; done > $T/jobs
xargs -P ${PAR:-$(( ${SLURM_CPUS_PER_TASK:-8} / 2 ))} -d '\n' -n 1 bash -c < $T/jobs | sort -s -k1,3 | tee -a $log; rm -rf $T
