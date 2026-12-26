#!/bin/bash
# after.sh: the first solve, the start of a solve and the solves of E-999 under `all`, before (0b4faef7e2) and after the repair of the type joins (branch `fast`,
# built in wt/price-lab).  A depot of its own, whose packages compile first.   tools-local/onnode.sh -c 16 -m 60G -t 0:40:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp; W=$X/boxed/work-price-lab; mkdir -p $W; [ -e $W/Project.toml ] || cp $X/boxed/work-stage/*.toml $W/
run() { export A=$1; source $D/../price/common.sh; export TMPDIR=$X/fprof JULIA_DEPOT_PATH=$X/boxed/depot-$A:$R/wt/price-depot/stage-up:$R/wt/ux1-depot-plain:$R/.julia-depot:; P="$J --compile-by-facts=all --project=$X/boxed/work-$A"; }
( run price-lab; JULIA_NUM_PRECOMPILE_TASKS=12 OPENBLAS_NUM_THREADS=1 $P -e 'using OrdinaryDiffEqTsit5' ) > $D/logs/after-precompile.log 2>&1
for a in stage price-lab; do ( run $a; { header; $P $D/types.jl; $P $D/start.jl init | grep '^us'; $P $D/../mixed/solve.jl; $P $D/join.jl | grep -E '^(typejoin|k[123]) ' ; } > $D/logs/after-$a.log 2>&1 ) & done; wait
