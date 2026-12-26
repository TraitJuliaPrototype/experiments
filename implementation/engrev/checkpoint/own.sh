#!/bin/bash
R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$R/experiments/implementation; E=$W/engjudge-tmp
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$E/tmp JULIA_SESSION_STORE=0
export JULIA_DEPOT_PATH=$E/depot/probe:$W/engrev-depot/on:$R/.julia-depot: JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
{ echo "node $(hostname), $(date -Is), julia $(git -C $W/turn-julia rev-parse --short=10 HEAD), TraitWorld $(git -C $W/turn-tw rev-parse --short HEAD), engine on"
  timeout 1200 $W/turn-julia/julia --startup-file=no --project=$W/turn-tw -t 1 $E/own.jl; } > $E/logs/probe-own.log 2>&1
sed -i '/^ *@ \|^ *\[[0-9]*\] /d' $E/logs/probe-own.log
