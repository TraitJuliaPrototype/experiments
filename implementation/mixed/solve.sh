#!/bin/bash
# solve.sh: solve.jl in the four settings, side by side.   tools-local/onnode.sh -c 8 -m 32G -t 0:15:00 -- bash <this>
HM=$(cd "$(dirname "$0")" && pwd); P=$HM/../price; X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp/boxed
for v in plain product all mixed; do ( F=; export A=stage; case $v in plain) A=plain ;; all) F=--compile-by-facts=all ;; mixed) F="--compile-by-facts=all -L $HM/mixed.jl" ;; esac
source $P/common.sh; export TMPDIR=$X/tmp JULIA_DEPOT_PATH=$X/depot-$A:$R/wt/price-depot/$A-up:$R/wt/ux1-depot-plain:$R/.julia-depot:
{ header; $J $F --project=$X/work-$A --trace-compile=$X/solve-$v.trace --trace-compile-timing $HM/solve.jl; } > $X/solve-$v.out 2>&1 ) & done; wait
for v in plain product all mixed; do sed "s/^/$v\t/" $X/solve-$v.out; done > $HM/logs/solve.log
