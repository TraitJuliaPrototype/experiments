#!/bin/bash
# FT-T2: run a probe on the stage's trees: tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <probe.jl> <label> [JT] [LIB]
R=$(cd "$(dirname "$0")/../../.." && pwd); H=$R/experiments/implementation/ftt2; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1
P=$1; label=$2; JT=${3:-wt/ftt2-julia}; LIB=${4:-wt/ftt2-tw}
export JULIA_DEPOT_PATH=$R/wt/ftt2-depot:$R/.julia-depot:
L=$H/logs/$(basename $P .jl)-$label.log
echo "# $(basename $P) $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h) TraitWorld $(git -C $R/$LIB log -1 --format=%h)$(git -C $R/$LIB diff --quiet || echo +dirty)" > $L
nice -n 10 $R/$JT/julia --startup-file=no --project=$R/$LIB $P $R/experiments >> $L 2>&1
echo "exit $?" >> $L
