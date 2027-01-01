#!/bin/bash
# ux2's join*.jl and two-models*.jl (two models of the ODE port in one array; `main` over them), unchanged, on the arms before, base and wrap: logs/models-<A>.log.   tools-local/onnode.sh -c 12 -m 90G -t 0:40:00 -- bash <this> [arm …]
H=$(cd "$(dirname "$0")" && pwd)
one() { source $H/common.sh; X=$S/two-$A; O=$S; source $H/../ux2/common.sh; H=$1; ROOT=$W/wrap-root; J="$JT/julia --startup-file=no"
  export TW_ROOT=$ROOT TMPDIR=$O/tmp JULIA_DEPOT_PATH=$O/depot-models-$A:$R/.julia-depot:; mkdir -p $O/depot-models-$A; workdir $X; cd $X
  header; for f in join.jl join-min.jl two-models.jl two-models-p.jl two-models-typed.jl; do echo "== $f"; timeout -s KILL 1500 $J --project=. $H/../ux2/$f 2>&1 | grep -v '^ *\[' | cut -c1-240 | head -40; done; }
for a in ${*:-before base wrap}; do ( export A=$a; one $H > $H/logs/models-$a.log 2>&1 ) & done; wait; for a in ${*:-before base wrap}; do cat $H/logs/models-$a.log; done
