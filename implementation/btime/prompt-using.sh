#!/bin/bash
# prompt-using.sh [label]: the session's `using` at a real prompt, five sessions; then traced: what each input compiles.   DEP, ROOT, JT choose the build
source "$(dirname "$0")/common.sh"; N=${1:-prompt}; X=$U/p-$N; workdir $X
[ -d $U/$DEP/compiled/v1.13/TraitDifferentialEquations ] || ( cd $X; $J --startup-file=no --project=. -e 'using Pkg; Pkg.precompile()' > pre.log 2>&1 )
{ header; session $X $H/prompt-using.jl s
for i in 1 2 3 4 5; do session $X $H/prompt-using.jl s$i; echo "round $i: $(awk -F'\t' 'NR>1 && NR<6 {printf "%s %s  ", $1, $2}' $X/s$i.tsv)"; done
TRACE=1 session $X $H/prompt-using.jl t; echo "== traced: input, seconds, compiled"; cut -f1-3 $X/t.tsv | head -7; cat $X/t.trace | cut -c1-200 | head -60; echo "== the inputs noted"; grep -A14 'foreach(i' $X/s.log | tail -14
cd $X; for i in 1 2 3 4 5; do $J --startup-file=no --project=. -e 't=time_ns(); @eval using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics; print("script: using ", round((time_ns()-t)/1e9; digits=3), " s  ")'; done; echo
header; } > $L/p-$N.log 2>&1; cat $L/p-$N.log
