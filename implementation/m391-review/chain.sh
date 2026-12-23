#!/bin/bash
# m391-review (E-874): prog/chain.jl over builds.   [BUILDS="next m494" K=6 S=25] chain.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; head_ "chain S=${S:-25}" >> $log
for b in ${BUILDS:-next m494}; do warm $b; echo "# $b: $(rev_ $b)" >> $log; for m in ${M:-define none}; do for k in $(seq ${K:-6}); do
 echo "env $(envof $b) timeout -s KILL 150 $(tree $b)/julia -t 5,0 --startup-file=no $H/prog/chain.jl ${S:-25} $m 2>&1 | grep -aE '^chain|rror' | head -3 | cut -c1-400 | sed 's/^/$b $k: /'"; done; done; done | xargs -P ${PAR:-$(( ${SLURM_CPUS_PER_TASK:-10} / 5 ))} -d '\n' -n 1 bash -c | tee -a $log
