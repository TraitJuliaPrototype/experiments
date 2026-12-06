#!/bin/bash
# E-565: on the fix's build (wt/i268-julia), the session's check of the ODE program with callbacks and the new gates (n73, n74), and n44
#     tools-local/onnode.sh -c 8 -t 0:40:00 -- bash experiments/implementation/e565/fix_gates.sh > logs/fix_gates.log
R=/p/projects/coen/julia-trait-bound; cd $R
JL=$R/wt/i268-julia/julia bash experiments/implementation/e565/check.sh fix
export JULIA_DEPOT_PATH=$R/.julia-depot/agent-depots/i268/fix:$R/.julia-depot:
LIB=wt/i268-tw experiments/implementation/gates/run_all.sh wt/i268-julia 'n7[0-4]_*'
LIB=wt/i268-tw experiments/implementation/gates/run_all.sh wt/i268-julia 'n44_*'
