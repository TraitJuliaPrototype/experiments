#!/bin/bash
# a file of programs in N processes:   A=open tools-local/onnode.sh -c 12 -m 48G -- bash <this> p1      -> logs/p1-<arm>.log
source "$(dirname "$0")/common.sh"; N=${N:-12}; O=$S/cases-$A-${SLURM_JOB_ID:-0}-$1; mkdir -p $O
$J --project=$LIB -e 'using TraitWorld'
for i in $(seq 0 $((N - 1))); do ( timeout ${LT:-1500} $J --depwarn=no --project=$LIB $H/cases.jl $H/$1.txt $i $N > $O/$i.out 2> $O/$i.err; x=$?; echo "$i exit $x" >> $O/exits ) & done; wait
{ header; cat $O/*.out; echo "exits: $(sort -n $O/exits | tr '\n' ';')"; grep -h "^ERROR" $O/*.err | head; echo "wrong passes: $(grep -hc '= WRONG PASS' $O/*.out | paste -sd+ | bc), programs: $(grep -hc '^## ' $O/*.out | paste -sd+ | bc)"; } > $H/logs/$1-$A.log
rm -r $O; tail -n 2 $H/logs/$1-$A.log
