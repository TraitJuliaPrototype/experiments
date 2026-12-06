#!/bin/bash
# E-565: on the fix's build (wt/i268-julia) with the library's worktree: every gate and stage gate, the library's suite
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/e565/fix_full.sh
R=/p/projects/coen/julia-trait-bound; cd $R; source env.sh >/dev/null 2>&1
export JULIA_DEPOT_PATH=$R/.julia-depot/agent-depots/i268/fix:$R/.julia-depot:
L=experiments/implementation/e565/logs
LIB=wt/i268-tw experiments/implementation/gates/run_all.sh wt/i268-julia > $L/gates-fix.log 2>&1; echo "GATES $?" >> $L/gates-fix.log
wt/i268-julia/julia --startup-file=no --project=wt/i268-tw wt/i268-tw/test/runtests.jl > $L/lib-fix.log 2>&1; echo "TW $?" >> $L/lib-fix.log
for f in gates lib; do tail -n 3 $L/$f-fix.log; done
