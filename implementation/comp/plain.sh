#!/bin/bash
# comp: the plain packages' tests, the pairs and the program, on our julia and on v1.13.2.   tools-local/onnode.sh -c 8 -m 40G -t 30:00 -- bash <this>
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB; mkdir -p $H/logs
one() { arm $1; $J --project=$PROJ -e "Base.Precompilation.precompilepkgs(; timing=true)" > $H/logs/precompile-$1.log 2>&1; L=$H/logs/plain-$1.log; { header; for p in Uncertain RingBuffers SortedMaps Numerics TextTables; do $J --project=$PROJ $H/plain/$p/test/runtests.jl; done; echo "exit $?"; } > $L 2>&1
  $J --project=$PROJ $H/plain/pairs.jl > $H/logs/pairs-$1.txt 2>&1; $J --project=$PROJ $H/plain/prog.jl > $H/logs/lab-$1.txt 2>&1; }
one plain & one vanilla & wait
for a in plain vanilla; do echo "== $a"; grep -v "Precompil\|✓" $H/logs/plain-$a.log | tail -${TAIL:-60}; done; cmp $H/logs/pairs-plain.txt $H/logs/pairs-vanilla.txt; cmp $H/logs/lab-plain.txt $H/logs/lab-vanilla.txt
