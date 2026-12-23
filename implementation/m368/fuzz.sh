#!/bin/bash
# m368 (E-826): the reviewer's fuzz357.jl and fuzz368.jl on `next` and the fix, K seeds each from <first>.
#     tools-local/onnode.sh -c 32 -m 120G -t 0:40:00 -- bash <this> <fuzz357|fuzz368> <seconds> <first seed> <K> [next|fix]
# Log: logs/<fuzz>-<first seed>[-<build>].log
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_NUM_THREADS=1 JULIA_PKG_OFFLINE=true
P=$1; S=$2; F=$3; K=$4; only=${5:-}; L=$H/logs/$P-$F${only:+-$only}.log; prog=$H/prog/$P.jl; [ -f $prog ] || prog=$H/../w352-review/prog/$P.jl
echo "# $P $(date -Is) $(hostname) seeds $F to $((F + K - 1)), $S s each | next $(git -C $R/wt/w352c-julia log -1 --format=%h) fix $(git -C $R/wt/m368-julia log -1 --format=%h)$(git -C $R/wt/m368-julia diff --quiet HEAD || echo +dirty)" > $L.tmp
for c in next:wt/w352c-julia fix:wt/m368-julia; do IFS=: read n t <<< $c; [ -z "$only" ] || [ "$only" = $n ] || continue; DEP=$R/wt/m368-depot-$n; mkdir -p $DEP/pkgs $DEP/out
  ln -sfn $R/wt/ne8b-tw $DEP/pkgs/TraitWorld; ln -sfn $H/prog/pkgs/MD $DEP/pkgs/MD; ln -sfn $H/../w352-review/prog/pkgs/RP $DEP/pkgs/RP
  JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib $R/$t/julia --startup-file=no -e 'using RP, MD' > /dev/null 2>&1
  for k in $(seq $F $((F + K - 1))); do ( JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib timeout -k 5 $(( S * 2 + 90 )) $R/$t/julia --depwarn=no --startup-file=no $prog $k $S > $DEP/out/$P-$k.raw 2>&1; rc=$?
    { grep -E '^fuzz|^    (FNAME|before|history)|^ERROR|signal' $DEP/out/$P-$k.raw | head -60 | cut -c1-900; [ $rc = 0 ] || echo "exit $rc seed $k"; } | sed "s/^/$n: /" > $DEP/out/$P-$k.out ) & done; wait
  cat $(for k in $(seq $F $((F + K - 1))); do echo $DEP/out/$P-$k.out; done) >> $L.tmp
  echo "$n: calls $(grep -h "^$n: fuzz.*seed.*calls" $L.tmp | sed 's/.* \([0-9]*\) calls.*/\1/' | paste -sd+ | bc), mismatches $(grep -h "^$n: fuzz.*mismatches" $L.tmp | sed 's/.*mismatches \([0-9]*\).*/\1/' | paste -sd+ | bc), exits not 0: $(grep -c "^$n: exit" $L.tmp)" >> $L.tmp; done
mv $L.tmp $L
