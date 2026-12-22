#!/bin/bash
# w352-review (E-714): threads.jl and pass.jl, `next` against the fix. thr.sh  (log logs/thr${SUFFIX}.log)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/thr${SUFFIX:-}.log
echo "# thr $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) cores $(nproc --all) SLURM $SLURM_CPUS_PER_TASK ${EXTRA:-}" > $L
j() { l=$1; t=$2; shift 2; DEP=$R/wt/w352r-depot/$l; env JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib ${EXTRA:-X=1} timeout -k 5 ${LIMIT:-60} $R/$t/julia --startup-file=no "$@" > $DEP/thr.out 2>&1; rc=$?
      grep -E "^(threads|pass): .*(blocks|median)|signal|rror" $DEP/thr.out | head -4 | cut -c1-400 | sed "s/^/$l: /" >> $L; [ $rc = 0 ] || echo "$l: exit $rc ($*); last: $(grep -E '^(pass|threads)' $DEP/thr.out | tail -1)" | sed "s#$H/##" >> $L; }
for lt in ${BUILDS:-next:julia-next fix:wt/w352-julia}; do l=${lt%%:*}; t=${lt#*:}
  for T in ${TS:-0 -1 1 2}; do j $l $t -t $((${T#-}+1)) $H/prog/pass.jl $T 40; done
  j $l $t -t 1 $H/prog/threads.jl quiet 0 8
  for w in ${WAYS:-refail shared func}; do for k in $(seq ${K:-2}); do j $l $t -t 4 $H/prog/threads.jl $w 3 15; done; done
done
echo "# end $(date -Is)" >> $L
