#!/bin/bash
# t527: the programs of m510's review (../../m510-review) on a tree.    TREE=wt/<tree> [LIB=wt/<library>] [LABEL=<label>] run.sh
source "$(dirname "$0")/../common.sh"; cd $H/earlier; export JULIA_NUM_THREADS=1
if [ $L != vanilla ]; then
  $J -e 'using TraitWorld'
  for p in odd user callset over; do { header; timeout 900 $J $p.jl; echo "exit $?"; } > logs/$p-$L.log 2>&1 & done; wait
  for m in "" NODECL; do
    o=logs/fuzz$m-$L.log; header > $o; t=$R/${DEP:-wt/t527-depot}/earlier/fuzz$m-$L; mkdir -p $t
    [ -n "$m" ] && export NODECL=1
    export J t
    seq 1 200 | xargs -P ${PAR:-14} -I{} bash -c 'timeout -k 5 900 $J fuzz.jl {} 4 > $t/{} 2>&1; r=$?; [ $r = 0 ] || echo "seed {} exit $r CRASH WRONG" >> $t/{}'
    for i in $(seq 1 200); do head -c 3000 $t/$i; echo; tail -1 $t/$i; done >> $o
    echo "seeds right $(grep -aE '^seed.* right$' $o | sort -u | wc -l), wrong $(grep -aE '^seed.*WRONG$' $o | sort -u | wc -l), internal errors $(grep -ac 'Internal error' $o)" >> $o
  done
  unset NODECL
fi
for s in 1 2 3; do
  timeout 900 $JT/julia --startup-file=no plainmeet.jl $s 20000 > logs/plainmeet-$s-$L.log 2> logs/plainmeet-$s-$L.err &
  timeout 900 $JT/julia --startup-file=no plaininfer.jl $s 1500 > logs/plaininfer-$s-$L.log 2> logs/plaininfer-$s-$L.err &
done; wait
