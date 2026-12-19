#!/bin/bash
# debug: run n74i1b.jl (gate n74's lines in I1's direction) on a julia tree with a depot: bash n74i1.sh <julia tree> <depot> <label> [env]
R=/p/projects/coen/julia-trait-bound; H=$R/wt/fta3b-exp/implementation/fta3b
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_DEPOT_PATH=$R/$2:$R/.julia-depot: JULIA_PKG_OFFLINE=true VERIFY=0 ODE_PLAIN=0
echo "# n74i1 $3 $(date -Is) $(hostname) julia $(git -C $R/$1 log -1 --format=%h)"
nice -n 10 $R/$1/julia --startup-file=no --project=${4:-$H/env-demo} $H/debug/n74i1b.jl $R/experiments/implementation/w158/port/apps/ode_cb.jl 2>&1
echo "exit $?"
