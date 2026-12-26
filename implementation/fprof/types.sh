#!/bin/bash
# types.sh: types.jl in v1.13.2 and `all`, side by side.   tools-local/onnode.sh -c 4 -m 20G -t 0:15:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp
for v in plain all; do ( F= K=plain; export A=stage; case $v in plain) A=plain ;; all) F=--compile-by-facts=all K=facts ;; esac
source $D/../price/common.sh; export TMPDIR=$X/fprof JULIA_DEPOT_PATH=$X/boxed/depot-$A:$R/wt/price-depot/$A-up:$R/wt/ux1-depot-plain:$R/.julia-depot:
{ header; $J $F --project=$X/boxed/work-$A $D/types.jl $K; } > $D/logs/types-$v.log 2>&1 ) & done; wait
