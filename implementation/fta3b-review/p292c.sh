#!/bin/bash
# The review of FT-A3 (b), open issue 292, part 3: the stage's own probe on the stage's current build (julia fta3b
# 2f63aac852, built 03:30 to 03:44) with the stage's own environment (TraitWorld fta3b 59fb616, wt/fta3b-tde), as
# ../fta3b/debug/n74pad.sh ran it on 7a4553cdfb; the stage's depot read after a depot of the review's own.
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash <this> <label>
R=/p/projects/coen/julia-trait-bound; H=$R/wt/fta3b-review-exp/implementation/fta3b-review
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
label=$1; J=wt/fta3b-julia; E=$R/wt/fta3b-exp/implementation/fta3b/env-demo
export JULIA_DEPOT_PATH=$R/wt/fta3b-review-depot/p292c:$R/wt/fta3b-depot-dbg:$R/.julia-depot: JULIA_PKG_OFFLINE=true VERIFY=0 ODE_PLAIN=0
echo "# p292c $label $(date -Is) $(hostname) | julia $(git -C $R/$J log -1 --format=%h) TraitWorld $(git -C $R/wt/fta3b-tw log -1 --format=%h) tde $(git -C $R/wt/fta3b-tde log -1 --format=%h)"
for rec in every none; do
  REC=$rec PAD=0 nice -n 10 $R/$J/julia --startup-file=no --project=$E $H/p292pad.jl $R/experiments/implementation/w158/port/apps/ode_cb.jl 2>&1 | grep -E "^PAD|ERROR" | cut -c1-300
done
echo "# done $(date -Is)"
