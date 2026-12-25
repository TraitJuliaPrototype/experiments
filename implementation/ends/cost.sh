#!/bin/bash
# definitions (defs.jl), loads (instructions) and what a load ends, base and stage by turns.   tools-local/onnode.sh -c 2 -m 20G -t 1:30:00 -- cost.sh
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/cost.log; P=$TMPDIR
arm() { A=$1; source $H/common.sh; export JULIA_NUM_THREADS=1; [ $A = base ] && W=$R/wt/ends-base-root/work || W=$R/wt/ends-root/work; JW="$JT/julia -t1 --startup-file=no --project=$W"; JP="$JT/julia -t1 --startup-file=no --project=$R/experiments/ttfx/env_core"; }
PK="TraitWorld TraitCSV TraitTables TraitMakie TraitDifferentialEquations"; ALL="using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations"
( for a in base stage; do arm $a; header; done ) > $L
for a in base stage; do ( arm $a; for i in 1 2; do $JW -e "$ALL"; $JP -e "using ${PLAIN:-DataFrames, OrdinaryDiffEqCore, Makie}"; done > $TMPDIR/warm-$a.txt 2>&1; tail -1 $TMPDIR/warm-$a.txt | cut -c1-200 ); done
for i in 1 2 3; do for a in base stage; do ( arm $a; $JW $H/defs.jl | sed "s/^/$i $a no package  /"; $JW $H/defs.jl TraitWorld | sed "s/^/$i $a TraitWorld  /"; $JW $H/defs.jl $PK | sed "s/^/$i $a all ports   /" ); done; done >> $L 2>&1
for a in base stage; do ( arm $a; ins() { perf stat -r 5 -x, -e instructions:u -o $TMPDIR/ps-$a "${@:2}" > /dev/null 2>&1; echo "$a load $1: $(grep instr $TMPDIR/ps-$a | awk -F, '{printf "%.3f G instructions (+- %s)", $1/1e9, $4}')"; }
  ins "nothing" $JW -e 'nothing'; for p in TraitWorld TraitCSV TraitTables TraitMakie TraitDifferentialEquations; do ins $p $JW -e "using $p"; done; ins "all ports" $JW -e "$ALL"; ins "plain (${PLAIN:-DataFrames, OrdinaryDiffEqCore, Makie})" $JP -e "using ${PLAIN:-DataFrames, OrdinaryDiffEqCore, Makie}"
  for x in "$JW|TraitWorld" "$JW|TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations" "$JP|${PLAIN:-DataFrames, OrdinaryDiffEqCore, Makie}"; do ${x%%|*} -e "const l = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); using ${x#*|}; ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); println(\"$a ended by loading ${x#*|}: \", length(l), \" entries, \", count(x -> x isa Core.MethodInstance || x isa Core.CodeInstance, l), \" code\")"; done ) >> $L 2>&1; done
cat $L
