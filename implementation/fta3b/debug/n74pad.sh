#!/bin/bash
# debug: run n74pad.jl for several PAD values on a julia tree: bash n74pad.sh <julia tree> <depot> <env> <pad[:none]...>
R=/p/projects/coen/julia-trait-bound; H=$R/wt/fta3b-exp/implementation/fta3b
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_DEPOT_PATH=$R/$2:$R/.julia-depot: JULIA_PKG_OFFLINE=true VERIFY=0 ODE_PLAIN=0
J=$1; E=$3; shift 3
echo "# n74pad $(date -Is) $(hostname) julia $(git -C $R/$J log -1 --format=%h)"
for p in "$@"; do
  PAD=${p%%:*} REC=${p#*:} nice -n 10 $R/$J/julia --startup-file=no --project=$E $H/debug/n74pad.jl $R/experiments/implementation/w158/port/apps/ode_cb.jl 2>&1 | grep -E "^PAD|ERROR" | cut -c1-600
done
echo "exit $?"
