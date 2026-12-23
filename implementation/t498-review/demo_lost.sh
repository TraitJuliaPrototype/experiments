#!/bin/bash
# prog/demo_lost.jl on the builder's julia, environments and depots, with a depot of the review's before them:   demo_lost.sh <base|fix>   log: logs/demo_lost-<build>.log
source "$(dirname "$0")/../t498/env.sh"; b=$1; use $b; V=$H/../t498-review; E=$DEP/env/demo; [ -f $E/Project.toml ] || exit 2
export JULIA_DEPOT_PATH=$R/wt/t498r-depot-demo:$DEP:$R/.julia-depot:
{ head_ $b; timeout 1500 $J --startup-file=no --project=$E $V/prog/demo_lost.jl 2>&1; echo "exit $?"; } > $V/logs/demo_lost-$b.log; tail -2 $V/logs/demo_lost-$b.log
