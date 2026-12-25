#!/bin/bash
# proxy.sh: proxy.jl (solve, loops) in v1.13.2 and `all`, side by side.   tools-local/onnode.sh -c 6 -m 30G -t 0:20:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp
for v in plain all; do for w in solve loops; do ( F=; export A=stage; case $v in plain) A=plain ;; all) F=--compile-by-facts=all ;; esac
source $D/../price/common.sh; export TMPDIR=$X/fprof JULIA_LOAD_PATH="@:$D/../mixed:@stdlib" JULIA_DEPOT_PATH=$X/boxed/depot-$A:$R/wt/price-depot/$A-up:$R/wt/ux1-depot-plain:$R/.julia-depot:
{ header; $J $F --project=$X/boxed/work-$A $D/proxy.jl $w; } > $D/logs/proxy-$w-$v.log 2>&1 ) & done; done; wait
