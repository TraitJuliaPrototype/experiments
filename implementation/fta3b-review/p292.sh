#!/bin/bash
# The review of FT-A3 (b), open issue 292: is the check's limiting of `setproperty!(::Dynamic{StepView}, :u_modified, ::Bool)`
# in gate n74's ODE program with callbacks a property of the stage's source, or of the build? The same probe
# (p292pad.jl, a copy of ../fta3b/debug/n74pad.jl) on several builds, with TraitWorld and TraitDifferentialEquations
# held at step (a)'s (a1892da, 21797a5: ../../../fta3a-exp/implementation/fta3a/env-demo).
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash <this> <label> <julia tree>...
R=/p/projects/coen/julia-trait-bound; H=$R/wt/fta3b-review-exp/implementation/fta3b-review
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
label=$1; shift
E=$R/wt/fta3a-exp/implementation/fta3a/env-demo
export JULIA_DEPOT_PATH=$R/wt/fta3b-review-depot:$R/wt/fta3b-depot-dbg:$R/wt/fta3a-depot:$R/wt/fta3a-depot-shadow-g:$R/wt/fta3a-review-depot-next:$R/.julia-depot:
export JULIA_PKG_OFFLINE=true VERIFY=0 ODE_PLAIN=0
for J in "$@"; do
  echo "# p292 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | tree $J julia $($R/$J/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short, " build_id(Base) ", Base.module_build_id(Base))')"
  for rec in every none; do
    REC=$rec PAD=0 nice -n 10 $R/$J/julia --startup-file=no --project=$E $H/p292pad.jl $R/experiments/implementation/w158/port/apps/ode_cb.jl 2>&1 | grep -E "^PAD|ERROR|rror" | cut -c1-400
  done
done
echo "# done $(date -Is)"
