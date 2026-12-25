#!/bin/bash
# The code of images that no world runs, each with its cause (lost.jl): the four ports in two orders, comp's packages in two orders, and the cell of stage ode.
#   A=base|stage [P=main|ode] tools-local/onnode.sh -c 8 -m 60G -t 1:30:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/lost-$A${LABEL:+-$LABEL}-$P.log; header > $L; T=$TMPDIR
[ $P = main ] && { CW=$R/wt/ends-comp-work; TL="@:$R/wt/drops-exp/implementation/ne10/prefs-on:$CW/env-real:@stdlib"; }
run() { n=$1; shift; { echo "== $n"; "$@" 2>&1 | grep "^LOST\|^ENDED\|^DEAD\|^LOAD\|^WIDE\|^RECORDS\|^CELL\|^  [a-z]\|ERROR"; } > $T/lost-$A${LABEL:+-$LABEL}-$P-$n.out; }
$J --project=$WORK -e 'using TraitWorld, TraitDifferentialEquations, TraitTables, TraitCSV, TraitMakie' > /dev/null 2>&1
run ports-1 $J --project=$WORK $H/lost.jl TraitWorld,TraitCSV,TraitTables,TraitMakie,TraitDifferentialEquations &
run ports-2 $J --project=$WORK $H/lost.jl TraitWorld,TraitDifferentialEquations,TraitMakie,TraitTables,TraitCSV &
if [ $P = main ]; then
  ( export JULIA_LOAD_PATH="$TL"; X=$CW/env-typed-ends-tw; $J --project=$X -e 'using Lab, TextTables, SortedMaps, RingBuffers, Numerics, Uncertain' > $T/lost-comp-pre.out 2>&1
    run comp-1 $J --project=$X $H/lost.jl TraitWorld,RingBuffers,SortedMaps,TextTables,Numerics,Uncertain,Lab
    run comp-2 $J --project=$X $H/lost.jl TraitWorld,Uncertain,Numerics,TextTables,SortedMaps,RingBuffers,Lab ) &
  for w in struct nostruct; do run cell-$w $J --project=$LIB $R/wt/ode-exp/implementation/ode/probes/cell/cell.jl $(mktemp -d -p $T cell-XXXX) $w; done
fi
wait; for n in ports-1 ports-2 comp-1 comp-2 cell-struct cell-nostruct; do [ -f $T/lost-$A${LABEL:+-$LABEL}-$P-$n.out ] && cat $T/lost-$A${LABEL:+-$LABEL}-$P-$n.out >> $L; done
awk -F'\t' '/^==/ {n = $0} /^DEAD/ {t[n "\t" $1]++} /^(LOST|ENDED)/ {c = $5; r = sub(/^(\[.*\] )?rests on .* <- /, "", c); w = c ~ /^ended by/ ? "code an earlier load ended" : c ~ /^every/ ? "every membership" : c ~ /^a memb/ ? "a pair" : c ~ /^a call.*meets a new/ ? (c ~ /\[concrete\]/ ? "a new method meets a call, all types concrete" : c ~ /without a list/ ? "a new method meets a call without a list" : "a new method meets a call") : c ~ /^call/ ? (c ~ /\[concrete\]/ ? "a call, all types concrete, finds other methods" : "a call finds other methods") : c ~ /^bind|^a bind/ ? "a binding" : c; c = (r ? "rests on code lost by: " : "") w; k[n "\t" $1 "\t" c]++; t[n "\t" $1]++} END {for (x in t) print "SUM\t" x "\t" t[x]; for (x in k) print "KIND\t" x "\t" k[x]}' $L | sort | tee -a $L
