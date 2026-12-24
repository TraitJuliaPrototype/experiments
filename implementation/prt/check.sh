#!/bin/bash
# the check of every value printed every way, in P parts side by side; the pairs that pass: $OUT/passes.txt.   tools-local/onnode.sh -c 8 -m 40G -t 2:00:00 -- bash <this> <out> [-- way …]
source /p/projects/coen/julia-trait-bound/wt/prt-exp/implementation/prt/env.sh
OUT=$(realpath -m $1); shift; P=${P:-8}; mkdir -p $OUT; rm -f $OUT/part*
names=($(grep -oP '^@value \K\w+' $PH/cases.jl))
$J --startup-file=no --project=$WORK -e 'using TraitWorld' 
for p in $(seq 0 $((P-1))); do
  mine=(); for i in ${!names[@]}; do [ $((i % P)) = $p ] && mine+=(${names[$i]}); done
  PASSES=$OUT/part$p.pass $J --startup-file=no --project=$WORK $PH/check.jl ${mine[@]} "$@" > $OUT/part$p.log 2>&1 &
done; wait
cat $OUT/part*.pass > $OUT/passes.txt
{ head_of; grep -h "^NO\|^RAISED\|^LEFT\|ERROR" $OUT/part*.log | sort; echo "PASS $(cat $OUT/part*.log | grep ^PASS | awk '{p+=$2; r+=$4} END {print p, "REFUSED", r}')"; } > $OUT/check.log
