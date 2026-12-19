#!/bin/bash
# The review of FT-A3 (b), open issue 292, part 2: on one julia build, does the check's result for gate n74's ODE
# program with callbacks depend on the packages' images? Each run precompiles TraitWorld and TraitDifferentialEquations
# (step (a)'s, as p292.sh) into a fresh depot of its own (so with new module build ids, and so new hashes of the
# packages' types), then runs p292pad.jl (record on, and off).
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash <this> <label> <julia tree> <n>
R=/p/projects/coen/julia-trait-bound; H=$R/wt/fta3b-review-exp/implementation/fta3b-review
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
label=$1; J=$2; n=$3
E=$R/wt/fta3a-exp/implementation/fta3a/env-demo
export JULIA_PKG_OFFLINE=true VERIFY=0 ODE_PLAIN=0
echo "# p292b $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | tree $J julia $($R/$J/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short, " build_id(Base) ", Base.module_build_id(Base))')"
for k in $(seq 1 $n); do
  D=$R/wt/fta3b-review-depot/p292b-$label-$k; rm -rf $D; mkdir -p $D
  export JULIA_DEPOT_PATH=$D:$R/.julia-depot:
  bid=$(nice -n 10 $R/$J/julia --startup-file=no --project=$E -e 'using TraitWorld, TraitDifferentialEquations; print("TraitWorld ", Base.module_build_id(TraitWorld) % UInt32, " ODECore ", Base.module_build_id(TraitDifferentialEquations.ODECore) % UInt32)' 2>&1 | tail -1)
  for rec in every none; do
    out=$(REC=$rec PAD=0 nice -n 10 $R/$J/julia --startup-file=no --project=$E $H/p292pad.jl $R/experiments/implementation/w158/port/apps/ode_cb.jl 2>&1 | grep -E "^PAD|ERROR" | cut -c1-200)
    echo "run $k ($bid) $out"
  done
  rm -rf $D
done
echo "# done $(date -Is)"
