#!/bin/bash
# load.sh: precompiling the session's own packages from nothing, and `using` them, sampled with all child processes.
#   ARM=next|plain tools-local/onnode.sh -c 4 -m 24G -t 60:00 -- env ARM=next bash load.sh
# next: TraitWorld, TraitTables, TraitCSV, TraitMakie, the ODE port. plain: CSV, DataFrames, OrdinaryDiffEqTsit5 (CairoMakie only loaded: its images take many minutes)
source "$(dirname "$0")/env.sh"; cd $W/work; O=$TMPDIR/load-$ARM; X=$TMPDIR/xdepot-$ARM; rm -rf $X; mkdir -p $X
[ $ARM = next ] && P="TraitWorld TraitTables TraitCSV TraitMakie TraitDifferentialEquations" || P="CSV DataFrames OrdinaryDiffEqTsit5"
[ $ARM = next ] && U="using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations" || U="using CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5"
{ head_of; $J -e 'using Pkg; Pkg.precompile()' 2>&1 | tail -2
for p in $P; do # one package at a time into a fresh depot in front, its dependencies' images as they are
  cat > $O.jl <<J2
p = Base.identify_package("$p"); t = time(); Base.compilecache(p, devnull, devnull); println("$p precompiled in ", round(time() - t; digits = 1), " s")
J2
  JULIA_DEPOT_PATH=$X:$JULIA_DEPOT_PATH sampled $O $J $O.jl 2>/dev/null; echo "### precompile $p"; split $O; rm -rf $X/compiled; done
echo "### load, five times unsampled"; for i in 1 2 3 4 5; do $J -e "t = time_ns(); $U; println(round((time_ns() - t) / 1e6), \" ms\")"; done
echo "### load, sampled (five processes)"; sampled $O bash -c "for i in 1 2 3 4 5; do $J -e '$U'; done"; split $O --top 30
echo "### julia's own start, sampled (five processes)"; sampled $O bash -c "for i in 1 2 3 4 5; do $J -e '0'; done"; split $O; } > $D/logs/load-$ARM.log 2>&1; rm -f $O.data
