#!/bin/bash
# held.sh: what holds after the loads, with the validation of deep code skipped and done: the ports in two orders, stage comp's packages, upstream's
# packages, each in the product setting and (upstream's) under `all`.   tools-local/onnode.sh -c 8 -m 60G -t 3:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; L=$H/logs/held${LABEL:+-$LABEL}.log; CW=$R/wt/ends-comp-work; UP=$R/wt/price-tmp/work-up-lab; mkdir -p $UP; [ -e $UP/Manifest.toml ] || cp $R/wt/ux1-root/work-plain/*.{toml,csv} $UP/
{ header
two() { n=$1; shift; case " ${ONLY:-$n} " in *" $n "*) ;; *) return ;; esac; for a in off on; do ( A=$a; source $H/common.sh; [ "$UPD" ] && export JULIA_DEPOT_PATH=$R/wt/price-depot/price-lab-up:$R/wt/ux1-depot-plain:$R/.julia-depot:
    $J "$@" > /dev/null 2>&1; $J "$@" 2> $TMPDIR/held-$n-$a.err | sort -u > $TMPDIR/held-$n-$a.txt ); done
  comm -13 $TMPDIR/held-$n-off.txt $TMPDIR/held-$n-on.txt > $TMPDIR/held-$n-stale.txt; comm -23 $TMPDIR/held-$n-off.txt $TMPDIR/held-$n-on.txt > $TMPDIR/held-$n-less.txt
  echo "SUM $n: hold with validation $(wc -l < $TMPDIR/held-$n-off.txt) (deep $(grep -c ^D $TMPDIR/held-$n-off.txt)), without $(wc -l < $TMPDIR/held-$n-on.txt); STALE $(wc -l < $TMPDIR/held-$n-stale.txt), less $(wc -l < $TMPDIR/held-$n-less.txt); $(grep -h '^deep' $TMPDIR/held-$n-on.err)"
  head -12 $TMPDIR/held-$n-stale.txt | cut -c1-300 | sed 's/^/    STALE /'; head -4 $TMPDIR/held-$n-less.txt | cut -c1-300 | sed 's/^/    LESS /'; }
two ports-1 --project=$WORK $H/held.jl TraitWorld,TraitCSV,TraitTables,TraitMakie,TraitDifferentialEquations
two ports-2 --project=$WORK $H/held.jl TraitWorld,TraitDifferentialEquations,TraitMakie,TraitTables,TraitCSV
( export JULIA_LOAD_PATH="@:$R/wt/drops-exp/implementation/ne10/prefs-on:$CW/env-real:@stdlib"; two comp-1 --project=$CW/env-typed-ends-tw $H/held.jl TraitWorld,RingBuffers,SortedMaps,TextTables,Uncertain )
( UPD=1; two upstream --project=$UP $H/held.jl CSV,DataFrames,CairoMakie,OrdinaryDiffEqTsit5; two upstream-all --compile-by-facts=all --project=$UP $H/held.jl CSV,DataFrames,CairoMakie,OrdinaryDiffEqTsit5 )
echo "the extension that a dependency has for the package itself (../extprobe): 2 is right, 1 is stale"
for a in off on; do ( A=$a; source $H/common.sh; for s in "" --compile-by-facts=all; do $J $s --project=$H/../extprobe/env $H/../extprobe/run.jl > /dev/null 2>&1; echo "SUM extension, validation $([ $a = on ] && echo skipped || echo done) ${s:-product}: $($J $s --project=$H/../extprobe/env $H/../extprobe/run.jl 2>&1)"; $J $s --project=$H/../extprobe/env2 $H/../extprobe/run2.jl > /dev/null 2>&1; echo "SUM extension seen by another extension, validation $([ $a = on ] && echo skipped || echo done) ${s:-product}: $($J $s --project=$H/../extprobe/env2 $H/../extprobe/run2.jl 2>&1 | tail -1)"; done ); done
cat /proc/loadavg; } > $L 2>&1; grep SUM $L
