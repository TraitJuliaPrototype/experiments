#!/bin/bash
# engjudge: the ports' typed modules and comp's packages, the engine as it is and without its reading of Julia's code at open values.
#     tools-local/onnode.sh -c 12 -m 60G -t 40:00 -- bash wt/engjudge-tmp/run.sh
R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$R/experiments/implementation; E=$W/engjudge-tmp
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$E/tmp JULIA_SESSION_STORE=0 JULIA_NUM_THREADS=1 JULIA_PKG_PRECOMPILE_AUTO=0
J="$W/turn-julia/julia --startup-file=no"
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $W/turn-julia rev-parse --short=10 HEAD), TraitWorld $(git -C $W/turn-tw rev-parse --short HEAD), experiments $(git -C $I rev-parse --short HEAD)"; } > $E/logs/head
for v in read noread; do
  [ $v = noread ] && export VARIANT=noread
  ( export JULIA_DEPOT_PATH=$E/depot/ports:$W/turn-depot/turn-on:$R/.julia-depot: JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
    for m in TableCore CSVCore PlotCore Backend TraitArrayTools ODECore; do $J --project=$W/turn-root/work $E/count.jl port $m > $E/logs/port-$v-$m.log 2>&1 & done; wait )
  ( WORK=$W/turn-comp-work-turn
    export JULIA_DEPOT_PATH=$E/depot/comp:$W/turn-comp-depot-turn/typed-turn-tw:$R/.julia-depot: JULIA_LOAD_PATH="@:$I/ne10/prefs-on:$WORK/env-real:@stdlib"
    for p in Uncertain RingBuffers SortedMaps Numerics TextTables Lab; do $J --project=$WORK/env-typed-turn-tw $E/count.jl comp $p > $E/logs/comp-$v-$p.log 2>&1 & done; wait )
done
grep -h "^MODULE\|^ERROR\|LoadError" $E/logs/port-*.log $E/logs/comp-*.log | cut -c1-300
