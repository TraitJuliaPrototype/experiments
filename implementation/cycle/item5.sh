#!/bin/bash
# item 5: the probes of the start of a solve and of `enumerate`, in v1.13.2 and by facts.   tools-local/onnode.sh -c 4 -m 30G -t 30:00 -- bash <this> <tup|ode> ["arms"]
D=$(cd "$(dirname "$0")" && pwd); w=$1; X=/p/projects/coen/julia-trait-bound/wt/firstuse-tmp
for v in ${2:-plain next}; do ( export A=$v; F=--compile-by-facts=all; [ $v = plain ] && F=; source $D/common.sh; E=$W/cycle-tmp/ode-$v; [ $w = ode ] && [ ! -e $E ] && { mkdir -p $E; cp $X/boxed/work-$([ $v = plain ] && echo plain || echo stage)/*.toml $E/; }
  export JULIA_DEPOT_PATH=${JULIA_DEPOT_PATH%%:*}:$R/wt/ux1-depot-plain:$R/.julia-depot:; P=; [ $w = ode ] && P=--project=$E; { header; $J $F -t1 $P $H/probes/$w.jl time; } > $H/logs/$w-$v.log 2>&1 ) & done; wait
