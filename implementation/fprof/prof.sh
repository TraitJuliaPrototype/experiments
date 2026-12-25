#!/bin/bash
# prof.sh: prof.jl in v1.13.2, the product setting and `all`, side by side.   tools-local/onnode.sh -c 6 -m 30G -t 0:20:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp
for v in plain product all; do ( F= K=plain; export A=stage; case $v in plain) A=plain ;; all) F=--compile-by-facts=all K=facts ;; esac
source $D/../price/common.sh; export TMPDIR=$X/fprof JULIA_DEPOT_PATH=$X/boxed/depot-$A:$R/wt/price-depot/$A-up:$R/wt/ux1-depot-plain:$R/.julia-depot:
{ header; $J $F --project=$X/boxed/work-$A $D/prof.jl $K; } > $D/logs/prof-$v.log 2>&1 ) & done; wait
