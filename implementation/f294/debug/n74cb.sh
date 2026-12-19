#!/bin/bash
# debug (f294): gate n74's ODE program with callbacks, whose program check names 2 "no method" faults in Base's
# convert(::Type{Union{Nothing, Tsit5Steps{Float64}}}, …) on some builds (open issue 292): fta3b's n74pad.jl (the
# verifier's faults, with the record on and off) and n74i1.jl (the chain, and whether the call is read at its constant's
# frame or its instance), on a julia tree with a depot, in the workspace's demo environment (w156/env_demo).
#     bash debug/n74cb.sh <julia tree> <depot> <label>
R=/p/projects/coen/julia-trait-bound; H=$(cd "$(dirname "$0")/.." && pwd); F=$H/../fta3b/debug
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_DEPOT_PATH=$R/$2:$R/.julia-depot: JULIA_PKG_OFFLINE=true VERIFY=0 ODE_PLAIN=0
E=$R/experiments/implementation/w156/env_demo; APP=$R/experiments/implementation/w158/port/apps/ode_cb.jl
echo "# n74cb $3 $(date -Is) $(hostname) julia $1 $(git -C $R/$1 log -1 --format=%h)"
for rec in "" none; do
  PAD=0 REC=$rec nice -n 10 $R/$1/julia --startup-file=no --project=$E $F/n74pad.jl $APP 2>&1 | grep -E "^PAD|ERROR" | cut -c1-600
done
nice -n 10 $R/$1/julia --startup-file=no --project=$E $F/n74i1.jl $APP 2>&1 | cut -c1-400
echo "exit $?"
