#!/bin/bash
# comp: the plain packages' tests, the pairs and the program, on our julia, on v1.13.2 and on the typed packages; the outputs compared with the plain ones.
#   tools-local/onnode.sh -c 12 -m 60G -t 40:00 -- bash <this> [arm…]
source "$(dirname "$0")/common.sh"; python3 $H/setup.py $WORK $LIB; mkdir -p $H/logs; ARMS=${*:-plain vanilla typed}
one() { arm $1; { header; $J --project=$PROJ -e "Base.Precompilation.precompilepkgs(; timing=true)"; } > $H/logs/precompile-$1.log 2>&1
  { header; for p in Uncertain RingBuffers SortedMaps Numerics TextTables; do t=$H/$S/$p/test/runtests.jl; [ -f $t ] || t=$H/plain/$p/test/runtests.jl; $J --project=$PROJ $t; done; } > $H/logs/tests-$1.log 2>&1
  $J --project=$PROJ $H/plain/pairs.jl > $H/logs/pairs-$1.txt 2> $H/logs/pairs-$1.err; $J --project=$PROJ $H/plain/prog.jl > $H/logs/lab-$1.txt 2> $H/logs/lab-$1.err; }
for a in $ARMS; do one $a & done; wait
for a in $ARMS; do echo "== $a: tests"; grep "^Test Summary" -A1 $H/logs/tests-$a.log | grep -v "Summary\|^--"; done
for a in $ARMS; do for w in pairs lab; do [ $a = plain ] || { echo "== $a: $w, the lines that differ from plain"; diff $H/logs/$w-plain.txt $H/logs/$w-$a.txt; }; done; done
