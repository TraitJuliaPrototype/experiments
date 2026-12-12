#!/bin/bash
# FT-S2: the probes on the stage's trees.   tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> [names…]
R=$(cd "$(dirname "$0")/../../.." && pwd); label=$1; shift; ulimit -c 0
H=$R/experiments/implementation/fts2; mkdir -p $H/logs
J=$R/wt/fts2-julia/julia; LIB=$R/wt/fts2-tw
export JULIA_DEPOT_PATH=$R/wt/fts2-depot:$R/.julia-depot:; mkdir -p $R/wt/fts2-depot
echo "# $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/fts2-julia log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h)" > $H/logs/probes-$label.log
nice -n 10 $J --startup-file=no --project=$LIB $H/probes.jl "$@" >> $H/logs/probes-$label.log 2>&1
echo "exit $?" >> $H/logs/probes-$label.log
