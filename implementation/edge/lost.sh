#!/bin/bash
# the code of images that no world runs (../drops/lost.jl): the four ports in two orders, comp's packages in two orders: logs/lost-<A>.log
#   A=next|edge tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- bash <this>        (comp's environment: that of the stage's run of ../comp, wt/edge-comp-work)
source "$(dirname "$0")/common.sh"; L=$H/logs/lost-$A.log; T=$(mktemp -d -p $TMPDIR lost-XXXX); D=$I/drops; X=$W/edge-comp-work/env-typed-edge-tw; TL="@:$I/ne10/prefs-on:$W/edge-comp-work/env-real:@stdlib"
run() { n=$1; shift; { echo "== $n"; "$@" 2>&1 | grep "^LOST\|^ENDED\|^DEAD\|^LOAD\|^WIDE\|^RECORDS\|^  [a-z]\|ERROR"; } > $T/$n; }
$J --project=$WORK -e 'using TraitWorld, TraitDifferentialEquations, TraitTables, TraitCSV, TraitMakie' > /dev/null 2>&1
run ports-1 $J --project=$WORK $D/lost.jl TraitWorld,TraitCSV,TraitTables,TraitMakie,TraitDifferentialEquations &
run ports-2 $J --project=$WORK $D/lost.jl TraitWorld,TraitDifferentialEquations,TraitMakie,TraitTables,TraitCSV &
[ -d $X ] && ( export JULIA_LOAD_PATH="$TL"; $J --project=$X -e 'using Lab, TextTables, SortedMaps, RingBuffers, Numerics, Uncertain' > /dev/null 2>&1
  run comp-1 $J --project=$X $D/lost.jl TraitWorld,RingBuffers,SortedMaps,TextTables,Numerics,Uncertain,Lab; run comp-2 $J --project=$X $D/lost.jl TraitWorld,Uncertain,Numerics,TextTables,SortedMaps,RingBuffers,Lab ) &
wait; { header; cat $T/*; } > $L
awk -F'\t' '/^==/ {n = $0} /^(DEAD|LOST|ENDED)/ {t[n "\t" $1]++} /^LOAD/ {h[n] += $3} END {for (x in t) print "SUM\t" x "\t" t[x]; for (x in h) print "SUM\t" x "\tthe instances that hold after their own load\t" h[x]}' $L | sort | tee -a $L
